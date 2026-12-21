import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/workout/domain/models/routine.dart';
import 'package:train_libre/features/workout/domain/models/routine_folder.dart';
import 'package:train_libre/features/workout/presentation/widgets/routine_folder_widgets.dart';

void main() {
  const folderA = RoutineFolder(id: 1, uuid: 'f-a', name: 'Push/Pull', orderIndex: 0);
  const folderB = RoutineFolder(id: 2, uuid: 'f-b', name: 'Empty', orderIndex: 1);

  final r1 = Routine(id: 1, name: 'Push A', folderId: 'f-a', sortOrder: 0);
  final r2 = Routine(id: 2, name: 'Pull A', folderId: 'f-a', sortOrder: 1);
  final r3 = Routine(id: 3, name: 'My Routine 1', folderId: null, sortOrder: 0);

  group('buildRoutineHubItems', () {
    test('places folders before My Routines and shows dashed slot for empty folders', () {
      final items = buildRoutineHubItems(
        folders: const [folderA, folderB],
        routines: [r1, r2, r3],
        collapsedFolderKeys: const {},
      );

      expect(items.length, 7);
      expect(items[0], isA<RoutineFolderHeaderItem>());
      expect((items[0] as RoutineFolderHeaderItem).folder?.name, 'Push/Pull');
      expect((items[0] as RoutineFolderHeaderItem).routineCount, 2);
      expect((items[0] as RoutineFolderHeaderItem).isFirst, isTrue);

      expect((items[1] as RoutineCardItem).routine.name, 'Push A');
      expect((items[2] as RoutineCardItem).routine.name, 'Pull A');

      expect((items[3] as RoutineFolderHeaderItem).folder?.name, 'Empty');
      expect((items[3] as RoutineFolderHeaderItem).routineCount, 0);
      expect((items[4] as EmptyFolderSlotItem).folderId, 'f-b');

      expect((items[5] as RoutineFolderHeaderItem).folder, isNull);
      expect((items[5] as RoutineFolderHeaderItem).routineCount, 1);
      expect((items[6] as RoutineCardItem).routine.name, 'My Routine 1');
    });

    test('marks folder children as collapsed and uses cold-start empty item when no folders or routines exist', () {
      final collapsed = buildRoutineHubItems(
        folders: const [folderA, folderB],
        routines: [r1, r2, r3],
        collapsedFolderKeys: const {'f-a', kMyRoutinesFolderKey},
      );

      final cards = collapsed.whereType<RoutineCardItem>().toList();
      expect(cards.length, 3);
      expect(cards.every((c) => c.isCollapsed), isTrue);
      final emptySlots = collapsed.whereType<EmptyFolderSlotItem>().toList();
      expect(emptySlots.length, 1);
      expect(emptySlots.single.isCollapsed, isFalse);

      final coldStart = buildRoutineHubItems(
        folders: const [],
        routines: const [],
        collapsedFolderKeys: const {},
      );
      expect(coldStart.length, 2);
      expect(coldStart[0], isA<RoutineFolderHeaderItem>());
      expect(coldStart[1], isA<EmptyDefaultRoutinesItem>());

      final emptyMyWithFolders = buildRoutineHubItems(
        folders: const [folderB],
        routines: const [],
        collapsedFolderKeys: const {},
      );
      expect(
        emptyMyWithFolders.whereType<EmptyFolderSlotItem>().length,
        2,
      );
    });
  });

  group('resolveRoutineDrop & applyOptimisticRoutineMove', () {
    test('drops routine from My Routines into empty folder above or below dashed slot', () {
      final items = buildRoutineHubItems(
        folders: const [folderA, folderB],
        routines: [r1, r2, r3],
        collapsedFolderKeys: const {},
      );
      // items: [0:H(A), 1:r1, 2:r2, 3:H(B), 4:Empty(B), 5:H(My), 6:r3]
      final dropAboveEmpty = resolveRoutineDrop(
        items: items,
        oldIndex: 6,
        newIndex: 4,
      );
      expect(dropAboveEmpty?.routine.id, 3);
      expect(dropAboveEmpty?.targetFolderId, 'f-b');
      expect(dropAboveEmpty?.targetIndex, 0);

      final dropBelowEmpty = resolveRoutineDrop(
        items: items,
        oldIndex: 6,
        newIndex: 5,
      );
      expect(dropBelowEmpty?.targetFolderId, 'f-b');
      expect(dropBelowEmpty?.targetIndex, 0);
    });

    test('clamps drop above index 0 into first folder index 0', () {
      final items = buildRoutineHubItems(
        folders: const [folderA, folderB],
        routines: [r1, r2, r3],
        collapsedFolderKeys: const {},
      );

      final drop = resolveRoutineDrop(
        items: items,
        oldIndex: 6,
        newIndex: 0,
      );
      expect(drop?.targetFolderId, 'f-a');
      expect(drop?.targetIndex, 0);
    });

    test('supports intra-folder reorder and optimistic state update', () {
      final items = buildRoutineHubItems(
        folders: const [folderA, folderB],
        routines: [r1, r2, r3],
        collapsedFolderKeys: const {},
      );
      // Move r1 (index 1) after r2 (post-removal index 2).
      final drop = resolveRoutineDrop(
        items: items,
        oldIndex: 1,
        newIndex: 2,
      );
      expect(drop?.targetFolderId, 'f-a');
      expect(drop?.targetIndex, 1);

      final updated = applyOptimisticRoutineMove(
        routines: [r1, r2, r3],
        routineId: drop!.routine.id!,
        targetFolderId: drop.targetFolderId,
        targetIndex: drop.targetIndex,
      );
      final folderARoutines =
          updated.where((r) => r.folderId == 'f-a').toList()
            ..sort(compareRoutinesByFolderOrder);
      expect(folderARoutines.map((r) => r.name).toList(), ['Pull A', 'Push A']);
    });

    test('drops routine into collapsed folder at index 0', () {
      final items = buildRoutineHubItems(
        folders: const [folderA, folderB],
        routines: [r1, r2, r3],
        collapsedFolderKeys: const {'f-a'},
      );
      // items: [0:H(A,collapsed), 1:r1(collapsed), 2:r2(collapsed), 3:H(B), 4:Empty(B), 5:H(My), 6:r3]
      final drop = resolveRoutineDrop(
        items: items,
        oldIndex: 6,
        newIndex: 3,
      );
      expect(drop?.targetFolderId, 'f-a');
      expect(drop?.targetIndex, 0);
    });
  });
}
