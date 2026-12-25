import 'package:material_ui/material_ui.dart';

/// Displays a friendly localized notice when a visitor taps a native-only
/// action (file export, backup/restore, system share sheet, etc.) in the web demo.
void showDemoUnavailableSnackBar(BuildContext context) {
  final lang = Localizations.maybeLocaleOf(context)?.languageCode.toLowerCase();
  final message = switch (lang) {
    'de' => 'In der Live-Demo nicht verfügbar.',
    'fr' => 'Non disponible dans la démo.',
    'it' => 'Non disponibile nella demo.',
    'ja' => 'ライブデモでは利用できません。',
    'es' => 'No disponible en la demo.',
    'nl' => 'Niet beschikbaar in de demo.',
    'sv' => 'Inte tillgänglig i demon.',
    _ => 'Not available in the live demo.',
  };

  final messenger = ScaffoldMessenger.maybeOf(context);
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(message),
        duration: const Duration(seconds: 3),
      ),
    );
}
