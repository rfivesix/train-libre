import 'feedback_report_models.dart';

/// Builds properties from the reviewed document, without reading live data.
/// These properties may contain personal and health data and are for the
/// separately confirmed direct submission only.
abstract final class FeedbackReportProperties {
  static Map<String, dynamic> fromDocument(FeedbackReportDocument report) {
    final metadata = report.metadata;
    final properties = <String, dynamic>{
      'report_generated_at': metadata.generatedAt.toUtc().toIso8601String(),
      'app_version': metadata.appVersion,
      'build_number': metadata.buildNumber,
      'platform': metadata.platform,
      'os_version': metadata.osVersion,
    };
    for (final section in report.sections) {
      switch (section.kind) {
        case FeedbackReportSectionKind.userNote:
          if (section.hasContent) {
            properties['user_note'] = section.lines.join('\n');
          }
        case FeedbackReportSectionKind.adaptiveNutrition:
          _diagnostics(properties, section.lines, 'adaptive_nutrition');
        case FeedbackReportSectionKind.backupRestore:
          _diagnostics(properties, section.lines, 'backup_restore');
        case FeedbackReportSectionKind.performance:
          _performance(properties, section.lines, metadata.platform);
      }
    }
    return properties;
  }

  static void _diagnostics(
    Map<String, dynamic> output,
    List<String> lines,
    String section,
  ) {
    // Keep every selected line, including duplicate or non-key/value lines.
    output['diag_${section}_lines'] = List<String>.of(lines);
    for (final line in lines) {
      final pair = _parseLine(line);
      if (pair == null) continue;
      final (key, value) = pair;
      // Preserve the established field names and disambiguate duplicate keys
      // such as feature_available and status across sections.
      output['diag_$key'] = value;
      output['diag_${section}_$key'] = value;
    }
  }

  static (String, Object)? _parseLine(String line) {
    final colon = line.indexOf(':');
    if (colon <= 0) return null;
    final key = line.substring(0, colon).trim();
    if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*$').hasMatch(key)) return null;
    final value = line.substring(colon + 1).trim();
    if (value == 'yes' || value == 'true') return (key, true);
    if (value == 'no' || value == 'false') return (key, false);
    final integer = int.tryParse(value);
    if (integer != null) return (key, integer);
    final decimal = double.tryParse(value);
    return (key, decimal != null && decimal.isFinite ? decimal : value);
  }

  static void _performance(
    Map<String, dynamic> output,
    List<String> lines,
    String platform,
  ) {
    output['perf_platform'] = platform;
    output['perf_report_lines'] = List<String>.of(lines);
    final screens = <String>[];
    final stalls = <String>[];
    final startups = <String>[];
    for (final line in lines) {
      if (line.startsWith('screen[')) {
        screens.add(line);
        continue;
      }
      if (line.startsWith('stall[')) {
        stalls.add(line);
        continue;
      }
      if (line.startsWith('startup[')) {
        startups.add(line);
        continue;
      }
      final pair = _parseLine(line);
      if (pair == null) continue;
      final (key, value) = pair;
      output['perf_$key'] = value;
      switch (key) {
        case 'total_frames':
          output['perf_frames'] = value;
        case 'stalls_recorded':
          output['perf_stalls'] = value;
        case 'janky_frames':
          final match = RegExp(r'^(\d+) \(([\d.]+)%\)$')
              .firstMatch(value.toString());
          if (match != null) {
            output['perf_jank_frames'] = int.parse(match.group(1)!);
            output['perf_jank_pct'] = double.parse(match.group(2)!);
          }
      }
    }
    output['perf_screen_details'] = screens;
    output['perf_stall_details'] = stalls;
    output['perf_startup_runs'] = startups;
    final topScreens = <String>[];
    final screenPattern = RegExp(
      r'^screen\[([^\]]+)\]:.*?frames=(\d+).*?jank=([\d.]+)%.*?worst=([\d.]+)ms.*?cause=(\S+)',
    );
    for (final line in screens) {
      final match = screenPattern.firstMatch(line);
      if (match == null) continue;
      final name = match.group(1)!;
      final frames = int.parse(match.group(2)!);
      final jank = double.parse(match.group(3)!);
      final worst = double.parse(match.group(4)!);
      final cause = match.group(5)!;
      if (topScreens.isEmpty) {
        output['perf_worst_screen'] = name;
        output['perf_worst_screen_frames'] = frames;
        output['perf_worst_screen_jank_pct'] = jank;
        output['perf_worst_frame_ms'] = worst;
        output['perf_worst_screen_cause'] = cause;
      }
      if (topScreens.length < 5) topScreens.add('$name:$jank%:$cause');
    }
    output['perf_top_screens'] = topScreens;
  }
}
