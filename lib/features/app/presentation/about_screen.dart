import '../../../widgets/common/app_scrollbar.dart';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../generated/app_localizations.dart';
import '../../../widgets/common/summary_card.dart';
import '../../../widgets/common/app_link_row.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/app_section_header.dart';
import '../../../util/design_constants.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import 'dart:async';

import '../../../services/telemetry/telemetry_service.dart';
import '../../whats_new/data/whats_new_service.dart';
import '../../whats_new/presentation/whats_new_sheet.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(
      TelemetryService.instance.trackScreenView(
        screenName: ScreenName.aboutApp,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final topPadding = MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(title: l10n.about_train_libre),
      body: Stack(
        children: [
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              final info = snapshot.data;
              final version = info?.version ?? '...';
              final buildNumber = info?.buildNumber ?? '...';

              return AppScrollbar(
                builder: (context, scrollController) => ListView(
                  controller: scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    DesignConstants.spacingXL,
                    topPadding + DesignConstants.spacingXL,
                    DesignConstants.spacingXL,
                    DesignConstants.bottomContentSpacer,
                  ),
                  children: [
                    // App Logo Card
                    SummaryCard(
                      padding: const EdgeInsets.all(DesignConstants.spacingXL),
                      child: Center(
                        child: Column(
                          children: [
                            SvgPicture.asset(
                              'assets/icon/train-libre_icon_dark_green_no_bg.svg',
                              height: 100,
                            ),
                            const SizedBox(height: DesignConstants.spacingL),
                            Text(
                              l10n.appTitle,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Version $version ($buildNumber)',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: DesignConstants.spacingXS),
                            Text(
                              'GNU General Public License v3.0',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: DesignConstants.spacingXXL),
                    AppSectionHeader(title: l10n.about_section),

                    Column(
                      children: [
                        AppLinkRow(
                          title: l10n.whatsNewAboutRow,
                          subtitle: l10n.whatsNewAboutRowSubtitle,
                          onTap: () => _openWhatsNew(context),
                        ),
                        AppLinkRow(
                          title: l10n.used_libraries,
                          onTap: () => _openUsedPackages(context),
                        ),
                        AppLinkRow(
                          title: l10n.licensing_info,
                          onTap: () => _launchURL(
                            'https://github.com/rfivesix/train-libre/blob/main/LICENSE',
                          ),
                        ),
                        AppLinkRow(
                          title: l10n.project_website,
                          onTap: () => _launchURL('https://trainlibre.com/'),
                        ),
                        AppLinkRow(
                          title: l10n.github_repository,
                          onTap: () => _launchURL(
                            'https://github.com/rfivesix/train-libre',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: DesignConstants.spacingXXL),
                    AppSectionHeader(title: l10n.attribution_title),

                    Column(
                      children: [
                        // CC BY-SA 4.0 asks for three things by name: credit
                        // the source with a link back to it, name the licence
                        // with a link to it, and keep the upstream derivation
                        // visible. Hence three rows rather than one — the
                        // wording follows ATTRIBUTION.md in the data repository.
                        AppLinkRow(
                          title: l10n.exerciseDataAttribution,
                          subtitle: 'github.com/rfivesix/OpenExerciseDB',
                          trailingIcon: LucideIcons.external_link,
                          onTap: () => _launchURL(
                            'https://github.com/rfivesix/OpenExerciseDB',
                          ),
                        ),
                        AppLinkRow(
                          title: l10n.exerciseDataLicense,
                          subtitle: 'CC BY-SA 4.0',
                          trailingIcon: LucideIcons.external_link,
                          onTap: () => _launchURL(
                            'https://creativecommons.org/licenses/by-sa/4.0/',
                          ),
                        ),
                        AppLinkRow(
                          title: l10n.exerciseDataUpstream,
                          subtitle: 'wger.de',
                          trailingIcon: LucideIcons.external_link,
                          onTap: () => _launchURL('https://wger.de/'),
                        ),
                        AppLinkRow(
                          title: l10n.openFoodFactsSource,
                          subtitle: 'openfoodfacts.org (ODbL 1.0)',
                          trailingIcon: LucideIcons.external_link,
                          onTap: () => _launchURL('https://openfoodfacts.org/'),
                        ),
                        AppLinkRow(
                          title: l10n.blsFoodSource,
                          subtitle: 'DOI: 10.25826/Data20251217-134202-0',
                          trailingIcon: LucideIcons.external_link,
                          onTap: () => _launchURL(
                            'https://doi.org/10.25826/Data20251217-134202-0',
                          ),
                        ),
                        AppLinkRow(
                          title: l10n.blsFoodLicense,
                          subtitle: 'CC BY 4.0',
                          trailingIcon: LucideIcons.external_link,
                          onTap: () => _launchURL(
                            'https://creativecommons.org/licenses/by/4.0/',
                          ),
                        ),
                        AppLinkRow(
                          title: l10n.blsFoodModifications,
                          subtitle: l10n.blsModificationsDetail,
                          onTap: () => _launchURL(
                            'https://github.com/rfivesix/train-libre-bls-catalog',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Opens the full release history. Unlike the automatic presentation after an
  /// update this does not touch the stored "last seen" version, so a user
  /// browsing here does not suppress the notes of an update still to come.
  void _openWhatsNew(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final releases = WhatsNewService.instance.releasesForLanguage(languageCode);
    unawaited(showWhatsNewSheet(context, releases, markSeen: false));
  }

  void _openUsedPackages(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const _UsedPackagesScreen()));
  }

  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

class _UsedPackagesScreen extends StatelessWidget {
  const _UsedPackagesScreen();

  @override
  Widget build(BuildContext context) {
    final title = MaterialLocalizations.of(context).licensesPageTitle;
    final topPadding = MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(title: title),
      body: Stack(
        children: [
          FutureBuilder<List<_PackageLicenseBundle>>(
            future: _loadLicenses(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final packages = snapshot.data!;
              return AppScrollbar(
                builder: (context, scrollController) => ListView.builder(
                  controller: scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    DesignConstants.spacingL,
                    topPadding + DesignConstants.spacingXL,
                    DesignConstants.spacingL,
                    DesignConstants.bottomContentSpacer,
                  ),
                  itemCount: packages.length,
                  itemBuilder: (context, index) {
                    final package = packages[index];
                    return SummaryCard(
                      margin: const EdgeInsets.only(
                        bottom: DesignConstants.spacingM,
                      ),
                      padding: EdgeInsets.zero,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              _PackageLicenseScreen(bundle: package),
                        ),
                      ),
                      child: ListTile(
                        title: Text(
                          package.name,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${package.entries.length} ${title.toLowerCase()}',
                        ),
                        trailing: const Icon(LucideIcons.chevron_right),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<List<_PackageLicenseBundle>> _loadLicenses() async {
    final licensesByPackage = <String, List<LicenseEntry>>{};
    await for (final license in LicenseRegistry.licenses) {
      for (final package in license.packages) {
        licensesByPackage.putIfAbsent(package, () => []).add(license);
      }
    }

    final bundles =
        licensesByPackage.entries
            .map(
              (entry) =>
                  _PackageLicenseBundle(name: entry.key, entries: entry.value),
            )
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
    return bundles;
  }
}

class _PackageLicenseScreen extends StatelessWidget {
  const _PackageLicenseScreen({required this.bundle});

  final _PackageLicenseBundle bundle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final topPadding = MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(title: bundle.name),
      body: Stack(
        children: [
          AppScrollbar(
            builder: (context, scrollController) => ListView(
              controller: scrollController,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                DesignConstants.spacingL,
                topPadding + DesignConstants.spacingXL,
                DesignConstants.spacingL,
                DesignConstants.bottomContentSpacer,
              ),
              children: [
                for (final entry in bundle.entries)
                  SummaryCard(
                    padding: const EdgeInsets.all(DesignConstants.spacingL),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final paragraph in entry.paragraphs)
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              start:
                                  paragraph.indent * DesignConstants.spacingL,
                              bottom: DesignConstants.spacingM,
                            ),
                            child: SelectableText(
                              paragraph.text,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.55,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PackageLicenseBundle {
  const _PackageLicenseBundle({required this.name, required this.entries});

  final String name;
  final List<LicenseEntry> entries;
}
