import 'dart:ui' show PathMetric;

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/haptic_feedback_service.dart';
import '../../../../util/design_constants.dart';
import '../../../../widgets/common/platform_adaptive_dropdown.dart';
import '../../domain/models/routine.dart';
import '../../domain/models/routine_folder.dart';

/// Virtual folder key representing the default "My Routines" section.
const String kMyRoutinesFolderKey = '__my_routines__';

/// Item model rendered inside the workout hub's reorderable routine sliver list.
sealed class RoutineHubItem {
  const RoutineHubItem();
}

final class RoutineFolderHeaderItem extends RoutineHubItem {
  final String folderKey;
  final RoutineFolder? folder;
  final int routineCount;
  final bool isCollapsed;
  final bool isFirst;

  const RoutineFolderHeaderItem({
    required this.folderKey,
    required this.folder,
    required this.routineCount,
    required this.isCollapsed,
    required this.isFirst,
  });
}

final class EmptyFolderSlotItem extends RoutineHubItem {
  final String folderKey;
  final String? folderId;
  final bool isCollapsed;

  const EmptyFolderSlotItem({
    required this.folderKey,
    required this.folderId,
    this.isCollapsed = false,
  });
}

final class EmptyDefaultRoutinesItem extends RoutineHubItem {
  final bool isCollapsed;

  const EmptyDefaultRoutinesItem({this.isCollapsed = false});
}

final class RoutineCardItem extends RoutineHubItem {
  final Routine routine;
  final bool isCollapsed;

  const RoutineCardItem({required this.routine, this.isCollapsed = false});
}

/// Builds the flattened list of folder headers, empty-folder slots, and
/// routine cards displayed in `WorkoutHubScreen`.
List<RoutineHubItem> buildRoutineHubItems({
  required List<RoutineFolder> folders,
  required List<Routine> routines,
  required Set<String> collapsedFolderKeys,
}) {
  final folderIds = {for (final f in folders) f.uuid};
  final grouped = <String, List<Routine>>{};

  for (final routine in routines) {
    final key =
        routine.folderId != null && folderIds.contains(routine.folderId!)
        ? routine.folderId!
        : kMyRoutinesFolderKey;
    grouped.putIfAbsent(key, () => []).add(routine);
  }

  for (final list in grouped.values) {
    list.sort(compareRoutinesByFolderOrder);
  }

  final items = <RoutineHubItem>[];

  for (final folder in folders) {
    final folderRoutines = grouped[folder.uuid] ?? const <Routine>[];
    final isCollapsed = collapsedFolderKeys.contains(folder.uuid);
    items.add(
      RoutineFolderHeaderItem(
        folderKey: folder.uuid,
        folder: folder,
        routineCount: folderRoutines.length,
        isCollapsed: isCollapsed,
        isFirst: items.isEmpty,
      ),
    );
    if (folderRoutines.isEmpty) {
      items.add(
        EmptyFolderSlotItem(
          folderKey: folder.uuid,
          folderId: folder.uuid,
          isCollapsed: isCollapsed,
        ),
      );
    } else {
      for (final routine in folderRoutines) {
        items.add(
          RoutineCardItem(routine: routine, isCollapsed: isCollapsed),
        );
      }
    }
  }

  final myRoutines = grouped[kMyRoutinesFolderKey] ?? const <Routine>[];
  final isMyRoutinesCollapsed = collapsedFolderKeys.contains(
    kMyRoutinesFolderKey,
  );
  items.add(
    RoutineFolderHeaderItem(
      folderKey: kMyRoutinesFolderKey,
      folder: null,
      routineCount: myRoutines.length,
      isCollapsed: isMyRoutinesCollapsed,
      isFirst: folders.isEmpty,
    ),
  );

  if (myRoutines.isEmpty && folders.isEmpty) {
    items.add(EmptyDefaultRoutinesItem(isCollapsed: isMyRoutinesCollapsed));
  } else if (myRoutines.isEmpty) {
    items.add(
      EmptyFolderSlotItem(
        folderKey: kMyRoutinesFolderKey,
        folderId: null,
        isCollapsed: isMyRoutinesCollapsed,
      ),
    );
  } else {
    for (final routine in myRoutines) {
      items.add(
        RoutineCardItem(routine: routine, isCollapsed: isMyRoutinesCollapsed),
      );
    }
  }

  return items;
}

/// Resolves a `SliverReorderableList.onReorderItem` drop (post-removal
/// coordinates) into the target folder UUID (`null` for "My Routines") and
/// zero-based index within that folder.
({Routine routine, String? targetFolderId, int targetIndex})?
resolveRoutineDrop({
  required List<RoutineHubItem> items,
  required int oldIndex,
  required int newIndex,
}) {
  if (oldIndex < 0 || oldIndex >= items.length) return null;
  final moved = items[oldIndex];
  if (moved is! RoutineCardItem) return null;

  final working = List<RoutineHubItem>.from(items)..removeAt(oldIndex);
  if (working.isEmpty) return null;

  final insertIndex = newIndex.clamp(1, working.length);
  RoutineFolderHeaderItem? targetHeader;
  var targetIndex = 0;

  for (int i = insertIndex - 1; i >= 0; i--) {
    final entry = working[i];
    if (entry is RoutineFolderHeaderItem) {
      targetHeader = entry;
      break;
    }
    if (entry is RoutineCardItem && !entry.isCollapsed) {
      targetIndex++;
    }
  }

  if (targetHeader == null) return null;
  return (
    routine: moved.routine,
    targetFolderId: targetHeader.folder?.uuid,
    targetIndex: targetHeader.isCollapsed ? 0 : targetIndex,
  );
}

/// Pure in-memory update mirroring `moveRoutineToFolder` for optimistic UI
/// updates immediately on drop.
List<Routine> applyOptimisticRoutineMove({
  required List<Routine> routines,
  required int routineId,
  required String? targetFolderId,
  required int targetIndex,
}) {
  final movedIndex = routines.indexWhere((r) => r.id == routineId);
  if (movedIndex == -1) return routines;
  final moved = routines[movedIndex];
  final sourceFolderId = moved.folderId;

  final targetRoutines =
      routines
          .where((r) => r.id != routineId && r.folderId == targetFolderId)
          .toList()
        ..sort(compareRoutinesByFolderOrder);

  final clampedIndex = targetIndex.clamp(0, targetRoutines.length);
  targetRoutines.insert(
    clampedIndex,
    moved.copyWith(folderId: targetFolderId, clearFolderId: targetFolderId == null),
  );

  final updatedById = <int, Routine>{};
  for (int i = 0; i < targetRoutines.length; i++) {
    final r = targetRoutines[i];
    if (r.id != null) {
      updatedById[r.id!] = r.copyWith(
        folderId: targetFolderId,
        clearFolderId: targetFolderId == null,
        sortOrder: i,
      );
    }
  }

  if (sourceFolderId != targetFolderId) {
    final sourceRoutines = routines
        .where((r) => r.id != routineId && r.folderId == sourceFolderId)
        .toList();
    if (sourceRoutines.any((r) => r.sortOrder != null)) {
      sourceRoutines.sort(compareRoutinesByFolderOrder);
      for (int i = 0; i < sourceRoutines.length; i++) {
        final r = sourceRoutines[i];
        if (r.id != null) {
          updatedById[r.id!] = r.copyWith(sortOrder: i);
        }
      }
    }
  }

  return [
    for (final r in routines)
      if (r.id != null && updatedById.containsKey(r.id!))
        updatedById[r.id!]!
      else
        r,
  ];
}

/// Collapsible section header for a routine folder or "My Routines".
class RoutineFolderHeader extends StatelessWidget {
  const RoutineFolderHeader({
    super.key,
    required this.title,
    required this.routineCount,
    required this.isCollapsed,
    required this.isFirst,
    required this.onToggleCollapse,
    this.folder,
    this.onAddRoutine,
    this.onRenameFolder,
    this.onDeleteFolder,
  });

  final String title;
  final int routineCount;
  final bool isCollapsed;
  final bool isFirst;
  final VoidCallback onToggleCollapse;
  final RoutineFolder? folder;
  final VoidCallback? onAddRoutine;
  final VoidCallback? onRenameFolder;
  final VoidCallback? onDeleteFolder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final countText = routineCount > 0 ? ' ($routineCount)' : '';
    final headerText = '$title$countText';

    return Padding(
      padding: EdgeInsets.only(
        top: isFirst ? 4.0 : DesignConstants.spacingL,
        bottom: DesignConstants.spacingXS,
        left: 4.0,
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
                HapticFeedbackService.instance.lightImpact();
                onToggleCollapse();
              },
              borderRadius: BorderRadius.circular(
                DesignConstants.borderRadiusS,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Row(
                  children: [
                    AnimatedRotation(
                      turns: isCollapsed ? -0.25 : 0.0,
                      duration: MediaQuery.of(context).disableAnimations
                          ? Duration.zero
                          : AnimatedCollapsibleHubItem.animationDuration,
                      curve: Curves.easeInOutCubic,
                      child: Icon(
                        LucideIcons.chevron_down,
                        size: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: DesignConstants.spacingS),
                    Flexible(
                      child: Text(
                        headerText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (folder != null)
            PlatformAdaptivePopupMenu<String>(
              icon: Icon(
                LucideIcons.ellipsis_vertical,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              onSelected: (value) {
                if (value == 'add_routine') {
                  onAddRoutine?.call();
                } else if (value == 'rename') {
                  onRenameFolder?.call();
                } else if (value == 'delete') {
                  onDeleteFolder?.call();
                }
              },
              items: [
                PlatformAdaptivePopupMenuItem(
                  value: 'add_routine',
                  label: l10n.workoutFolderAddRoutine,
                  icon: LucideIcons.plus,
                ),
                PlatformAdaptivePopupMenuItem(
                  value: 'rename',
                  label: l10n.workoutRenameFolder,
                  icon: LucideIcons.pencil,
                ),
                PlatformAdaptivePopupMenuItem(
                  value: 'delete',
                  label: l10n.workoutDeleteFolder,
                  icon: LucideIcons.trash,
                  isDestructive: true,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Smoothly slides and fades a folder child in or out when its parent folder
/// expands or collapses, while taking zero layout height once dismissed.
class AnimatedCollapsibleHubItem extends StatefulWidget {
  const AnimatedCollapsibleHubItem({
    super.key,
    required this.isExpanded,
    required this.child,
  });

  static const Duration animationDuration = Duration(milliseconds: 260);

  final bool isExpanded;
  final Widget child;

  @override
  State<AnimatedCollapsibleHubItem> createState() =>
      _AnimatedCollapsibleHubItemState();
}

class _AnimatedCollapsibleHubItemState extends State<AnimatedCollapsibleHubItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  late bool _renderChild;

  @override
  void initState() {
    super.initState();
    _renderChild = widget.isExpanded;
    _controller = AnimationController(
      vsync: this,
      duration: AnimatedCollapsibleHubItem.animationDuration,
      value: widget.isExpanded ? 1.0 : 0.0,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
      reverseCurve: Curves.easeInOutCubic,
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && mounted) {
        setState(() => _renderChild = false);
      }
    });
  }

  @override
  void didUpdateWidget(covariant AnimatedCollapsibleHubItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded == oldWidget.isExpanded) return;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    _controller.duration = reduceMotion
        ? Duration.zero
        : AnimatedCollapsibleHubItem.animationDuration;
    if (widget.isExpanded) {
      if (!_renderChild) {
        setState(() => _renderChild = true);
      }
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SizeTransition(
        sizeFactor: _animation,
        alignment: Alignment.topCenter,
        child: FadeTransition(
          opacity: _animation,
          child: IgnorePointer(
            ignoring: !widget.isExpanded,
            child: _renderChild ? widget.child : const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

/// Dashed-border "+ Add Routine" slot rendered inside empty folders.
class EmptyFolderRoutineSlot extends StatelessWidget {
  const EmptyFolderRoutineSlot({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.22)
        : Colors.black.withValues(alpha: 0.18);
    final fillColor = isDark
        ? Colors.white.withValues(alpha: 0.025)
        : Colors.black.withValues(alpha: 0.02);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DesignConstants.spacingXS),
      child: CustomPaint(
        painter: _DashedRoundedRectPainter(
          color: borderColor,
          radius: DesignConstants.borderRadiusL,
          strokeWidth: 1.5,
          dashWidth: 6.0,
          dashGap: 5.0,
        ),
        child: Material(
          color: fillColor,
          borderRadius: BorderRadius.circular(DesignConstants.borderRadiusL),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(DesignConstants.borderRadiusL),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 18.0,
                horizontal: DesignConstants.spacingM,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    LucideIcons.plus,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: DesignConstants.spacingS),
                  Text(
                    l10n.workoutFolderAddRoutine,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedRoundedRectPainter extends CustomPainter {
  const _DashedRoundedRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    required this.dashWidth,
    required this.dashGap,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dashWidth;
  final double dashGap;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashWidth != dashWidth ||
        oldDelegate.dashGap != dashGap;
  }
}
