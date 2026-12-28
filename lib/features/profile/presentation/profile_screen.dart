// lib/features/profile/presentation/profile_screen.dart
import 'dart:io'
    if (dart.library.js_interop) 'package:train_libre/demo/web_io.dart';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../domain/repositories/profile_repository.dart';
import '../domain/models/user_gender.dart';
import '../../../data/drift_database.dart' as db; // Access to Profile class
import '../../../generated/app_localizations.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../body_model_3d/presentation/body_model_settings_screen.dart';
import 'my_goals_screen.dart';
import '../../../services/profile_service.dart';
import '../../../services/unit_service.dart';
import '../../app/presentation/about_screen.dart';
import '../../app/presentation/legal_screen.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/common.dart';
import '../../../widgets/common/bottom_content_spacer.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import '../../../widgets/common/summary_card.dart';
import '../../../widgets/common/global_app_bar.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../widgets/common/app_button.dart';

/// A screen for managing user-specific identity and data.
class ProfileScreen extends StatefulWidget {
  final IProfileRepository? repository;

  const ProfileScreen({super.key, this.repository});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final IProfileRepository _repository =
      widget.repository ?? context.read<IProfileRepository>();
  db.Profile? _userProfile;
  bool _isLoading = true;

  bool _shouldReloadAfterSettings(bool? result) {
    return result == true || (result == null && Platform.isIOS);
  }

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    try {
      final profileMap = await _repository.getUserProfile();
      // Map back to a Profile object or similar if available, or just mock one.
      // Wait, what does `getUserProfile` return in DatabaseHelper?
      // Let's check: in DatabaseHelper, `getUserProfile()` query returns a Drift `Profile?` object!
      // But in our ProfileRepository:
      // `Future<Map<String, dynamic>?> getUserProfile()` -> wait, did we define `Future<Map<String, dynamic>?>`?
      // Ah! DatabaseHelper's `getUserProfile()` actually returns `Future<db.Profile?>`. Let's check!
      // Let's see: yes, since they are in drift_database.dart, let's keep it as `db.Profile?` in `ProfileRepository`.
      // Let's make sure our `ProfileRepository` is updated to correctly match the return types of DatabaseHelper!
      // Actually, we can define `getUserProfile` as returning `Future<db.Profile?>`. Let's check!
      // Yes, DatabaseHelper has:
      // `Future<db.Profile?> getUserProfile() async { ... }`
      // and `Future<void> saveUserProfile({ required String username, required DateTime? birthday, required int? height, required String? gender })`
      // Wait! The call to `saveUserProfile` in `profile_screen.dart` was:
      // `await DatabaseHelper.instance.saveUserProfile(name: nameCtrl.text.trim(), ...)`
      // Let's update `ProfileRepository` to delegate exactly to DatabaseHelper.
      // Let's write `profile_screen.dart` delegating correctly.

      if (mounted) {
        setState(() {
          // Since we can query it directly:
          _userProfile = profileMap;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('ProfileScreen: failed to load profile data: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _calculateAge(DateTime? birthday) {
    if (birthday == null) return '';
    final now = DateTime.now();
    int age = now.year - birthday.year;
    if (now.month < birthday.month ||
        (now.month == birthday.month && now.day < birthday.day)) {
      age--;
    }
    return AppLocalizations.of(context)!.yearsOld(age);
  }

  Future<void> _showEditProfileDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final unitService = context.read<UnitService>();

    final nameCtrl = TextEditingController(text: _userProfile?.username ?? '');
    DateTime? selectedDate = _userProfile?.birthday;
    String? selectedGender = _userProfile?.gender ?? 'male';
    final heightCtrl = TextEditingController(
      text: _userProfile?.height == null
          ? ''
          : unitService
                .convertDisplayValue(
                  _userProfile!.height!.toDouble(),
                  UnitDimension.height,
                )
                .toStringAsFixed(1)
                .replaceAll('.0', ''),
    );

    await showGlassBottomMenu(
      context: context,
      title: l10n.profileEdit,
      contentBuilder: (ctx, close) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final dateText = selectedDate == null
                ? l10n.selectBirthday
                : DateFormat.yMMMd(Localizations.localeOf(context).toString())
                      .format(selectedDate!);

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.onboardingNameLabel,
                    prefixIcon: const Icon(LucideIcons.user),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        DesignConstants.borderRadiusM,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: DesignConstants.spacingM),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showAdaptiveDatePicker(
                            context: context,
                            initialDate: selectedDate ?? DateTime(2000),
                            firstDate: DateTime(1900),
                            lastDate: DateTime.now(),
                            initialView: AdaptiveDatePickerView.wheel,
                          );
                          if (picked != null) {
                            setModalState(() => selectedDate = picked);
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: l10n.onboardingDobLabel,
                            prefixIcon: const Icon(LucideIcons.cake),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                DesignConstants.borderRadiusM,
                              ),
                            ),
                          ),
                          child: Text(
                            dateText,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: DesignConstants.spacingM),
                    Expanded(
                      child: PlatformAdaptiveDropdownFormField<String>(
                        initialValue: selectedGender,
                        decoration: InputDecoration(
                          labelText: l10n.onboardingGenderLabel,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              DesignConstants.borderRadiusM,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: DesignConstants.spacingL,
                          ),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 'male',
                            child: Text(l10n.genderMale),
                          ),
                          DropdownMenuItem(
                            value: 'female',
                            child: Text(l10n.genderFemale),
                          ),
                          DropdownMenuItem(
                            value: 'diverse',
                            child: Text(l10n.genderDiverse),
                          ),
                        ],
                        onChanged: (val) =>
                            setModalState(() => selectedGender = val),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DesignConstants.spacingM),
                TextField(
                  controller: heightCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.onboardingHeightLabel,
                    suffixText: unitService.suffixFor(UnitDimension.height),
                    prefixIcon: const Icon(LucideIcons.ruler),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        DesignConstants.borderRadiusM,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: DesignConstants.spacingXL),
                Row(
                  children: [
                    Expanded(
                      child: AppButton.secondary(
                        onPressed: () {
                          close();
                          Navigator.of(ctx).pop();
                        },
                        label: l10n.cancel,
                        tooltip: l10n.cancel,
                      ),
                    ),
                    const SizedBox(width: DesignConstants.spacingM),
                    Expanded(
                      child: AppButton.primary(
                        onPressed: () async {
                          final parsedHeight = double.tryParse(
                            heightCtrl.text.replaceAll(',', '.'),
                          );
                          final heightMetric = parsedHeight == null
                              ? null
                              : unitService
                                    .convertToMetric(
                                      parsedHeight,
                                      UnitDimension.height,
                                    )
                                    .round();

                          final profileService = context.read<ProfileService>();
                          await _repository.saveUserProfile(
                            name: nameCtrl.text.trim(),
                            birthday: selectedDate,
                            height: heightMetric,
                            gender: selectedGender,
                          );
                          profileService.updateUserName(nameCtrl.text.trim());
                          if (selectedGender != null) {
                            await profileService.updateGender(
                              UserGender.fromString(selectedGender),
                              _repository,
                            );
                          }

                          if (!ctx.mounted) return;
                          close();
                          Navigator.of(ctx).pop();
                          _loadProfileData();
                        },
                        label: l10n.save,
                        tooltip: l10n.save,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
    nameCtrl.dispose();
    heightCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profileService = Provider.of<ProfileService>(context);
    final theme = Theme.of(context);
    final double topPadding =
        MediaQuery.of(context).padding.top + kToolbarHeight;

    final String displayName = _userProfile?.username?.isNotEmpty == true
        ? _userProfile!.username!
        : 'Dein Name';

    final String ageString = _calculateAge(_userProfile?.birthday);

    String genderString = '';
    if (_userProfile?.gender == 'male') {
      genderString = l10n.genderMale;
    } else if (_userProfile?.gender == 'female') {
      genderString = l10n.genderFemale;
    } else if (_userProfile?.gender == 'diverse') {
      genderString = l10n.genderDiverse;
    }

    final String subline = [
      ageString,
      genderString,
    ].where((s) => s.isNotEmpty).join(' • ');

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(title: l10n.profileScreenTitle),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: DesignConstants.cardPadding.copyWith(
                top: DesignConstants.cardPadding.top + topPadding,
              ),
              children: [
                SummaryCard(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: _showEditProfileDialog,
                    child: Padding(
                      padding: const EdgeInsets.all(DesignConstants.spacingL),
                      child: Row(
                        children: [
                          Semantics(
                            label: l10n.profileEdit,
                            button: true,
                            excludeSemantics: true,
                            child: GestureDetector(
                              onTap: () async {
                                await profileService.pickAndSaveProfileImage();
                              },
                              child: Stack(
                                children: [
                                  CircleAvatar(
                                    key: ValueKey(
                                      '${profileService.profileImagePath ?? ''}${profileService.cacheBuster}',
                                    ),
                                    radius: 40,
                                    backgroundColor: theme.colorScheme.primary
                                        .withValues(alpha: 0.1),
                                    backgroundImage:
                                        profileService.profileImagePath != null
                                        ? FileImage(
                                            File(
                                              profileService.profileImagePath!,
                                            ),
                                          )
                                        : null,
                                    child:
                                        profileService.profileImagePath == null
                                        ? Icon(
                                            LucideIcons.user,
                                            size: 40,
                                            color: theme.colorScheme.primary,
                                          )
                                        : null,
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: theme.cardColor,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        LucideIcons.camera,
                                        size: 12,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  displayName,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(
                                  height: DesignConstants.spacingXS,
                                ),
                                if (subline.isNotEmpty)
                                  Text(
                                    subline,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  )
                                else
                                  Text(
                                    l10n.profileTapToSetUp,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Icon(
                            LucideIcons.pencil,
                            color: theme.colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (profileService.profileImagePath != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () async {
                        await profileService.deleteProfileImage();
                      },
                      child: Text(l10n.delete_profile_picture_button),
                    ),
                  ),
                AppLinkRow(
                  leading: Icon(
                    LucideIcons.settings,
                    size: 24,
                    color: theme.colorScheme.primary,
                  ),
                  title: l10n.settingsTitle,
                  subtitle: l10n.settingsDescription,
                  onTap: () async {
                    final result = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                    if (_shouldReloadAfterSettings(result) && mounted) {
                      _loadProfileData();
                    }
                  },
                ),
                AppLinkRow(
                  leading: Icon(
                    LucideIcons.biceps_flexed,
                    size: 24,
                    color: theme.colorScheme.primary,
                  ),
                  title: Localizations.localeOf(context).languageCode == 'de'
                      ? 'Mein Körper'
                      : 'My Body',
                  subtitle: Localizations.localeOf(context).languageCode == 'de'
                      ? '3D-Körpermodell, Muskelmasse, Körperfett & Pose'
                      : '3D body model, muscle mass, body fat & pose',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const BodyModelSettingsScreen(),
                      ),
                    );
                  },
                ),
                AppLinkRow(
                  leading: Icon(
                    LucideIcons.flag,
                    size: 24,
                    color: theme.colorScheme.primary,
                  ),
                  title: l10n.my_goals,
                  subtitle: l10n.my_goals_description,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const MyGoalsScreen(),
                      ),
                    );
                  },
                ),
                AppLinkRow(
                  leading: Icon(
                    LucideIcons.info,
                    size: 24,
                    color: theme.colorScheme.primary,
                  ),
                  title: l10n.about_train_libre,
                  subtitle: l10n.app_version,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AboutScreen(),
                      ),
                    );
                  },
                ),
                AppLinkRow(
                  leading: Icon(
                    LucideIcons.scale,
                    size: 24,
                    color: theme.colorScheme.primary,
                  ),
                  title: l10n.legal_section,
                  subtitle: '${l10n.legal_notice} & ${l10n.privacy_policy}',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const LegalScreen(),
                      ),
                    );
                  },
                ),
                const BottomContentSpacer(),
              ],
            ),
    );
  }
}
