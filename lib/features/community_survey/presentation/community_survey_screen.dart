import 'dart:async';

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../generated/app_localizations.dart';
import '../../../services/haptic_feedback_service.dart';
import '../../../services/telemetry/telemetry_service.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/app_card_grid.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/summary_card.dart';
import '../../ai_assistant/presentation/ai_global_cloud_visibility.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import '../data/community_survey.dart';
import '../domain/survey_response.dart';

part 'survey_questions.dart';

enum _Invitation { start, later, decline }

Widget _mark(BuildContext context, {bool done = false}) {
  final cs = Theme.of(context).colorScheme;
  return Center(
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 84,
          height: 84,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            color: cs.primary.withValues(alpha: .09),
            border: Border.all(color: cs.primary.withValues(alpha: .21)),
            boxShadow: [
              BoxShadow(
                color: cs.primary.withValues(alpha: .1),
                blurRadius: 38,
              ),
            ],
          ),
          child: SvgPicture.asset(
            'assets/icon/train-libre_icon_dark_green_no_bg.svg',
            colorFilter: ColorFilter.mode(cs.primary, BlendMode.srcIn),
          ),
        ),
        Positioned(
          right: -7,
          bottom: -4,
          child: CircleAvatar(
            radius: 15,
            backgroundColor: cs.primary,
            child: Icon(
              done ? LucideIcons.check : LucideIcons.message_circle_heart,
              color: cs.onPrimary,
              size: 17,
            ),
          ),
        ),
      ],
    ),
  );
}

Future<void> showSurveyInvitation(
  BuildContext context, {
  bool developer = false,
}) async {
  if (!CommunitySurvey.supported) return;
  final campaign = await CommunitySurvey.load();
  if (!context.mounted || ModalRoute.of(context)?.isCurrent == false) return;
  final l = AppLocalizations.of(context)!;
  final theme = Theme.of(context);
  final lease = AiGlobalCloudVisibility.suppress();
  try {
    if (!developer && campaign.sent) {
      await showGlassBottomMenu<void>(
        context: context,
        contentBuilder: (ctx, close) => _Thanks(close),
      );
      return;
    }
    final result = await showGlassBottomMenu<_Invitation>(
      context: context,
      contentBuilder: (ctx, close) {
        void select(_Invitation value) => Navigator.of(ctx).pop(value);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              _mark(ctx),
              const SizedBox(height: 22),
              Text(
                l.surveyInvite,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l.surveyLetter,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.4),
              ),
              const SizedBox(height: 8),
              Text(
                'Richard',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(LucideIcons.clock_3, size: 15),
                  const SizedBox(width: 6),
                  Text(l.surveyTime, style: theme.textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: AppButton.primary(
                  label: l.surveyStart,
                  onPressed: () => select(_Invitation.start),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => select(_Invitation.later),
                      child: Text(l.surveyLater),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () => select(_Invitation.decline),
                      child: Text(
                        l.surveyNo,
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    if (result == null || result == _Invitation.later) {
      if (!developer) await campaign.postpone();
      return;
    }
    if (!developer) await campaign.dismiss();
    if (result != _Invitation.start || !context.mounted) return;
    final optedIn = await TelemetryService.instance.isOptedIn();
    if (!context.mounted) return;
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => CommunitySurveyScreen(
          optedIn: optedIn,
          developer: developer,
          submit: (response) => campaign.submit(response, developer: developer),
        ),
      ),
    );
  } finally {
    lease.dispose();
  }
}

class CommunitySurveyScreen extends StatefulWidget {
  const CommunitySurveyScreen({
    super.key,
    required this.optedIn,
    required this.submit,
    this.developer = false,
  });
  final bool optedIn;
  final bool developer;
  final Future<bool> Function(SurveyResponse) submit;
  @override
  State<CommunitySurveyScreen> createState() => _SurveyState();
}

class _SurveyState extends State<CommunitySurveyScreen> {
  final answers = SurveyResponse();
  final order = List.generate(_features.length, (i) => i)..shuffle();
  final comment = TextEditingController();
  final other = TextEditingController();
  final controller = PageController();
  int step = 0;
  bool sending = false,
      failed = false,
      done = false,
      moving = false,
      confirming = false;
  AppLocalizations get l => AppLocalizations.of(context)!;
  ThemeData get theme => Theme.of(context);
  ColorScheme get cs => theme.colorScheme;
  @override
  void dispose() {
    comment.dispose();
    other.dispose();
    controller.dispose();
    super.dispose();
  }

  Future<void> go(int to) async {
    if (moving || sending || done) return;
    FocusScope.of(context).unfocus();
    final reduce = MediaQuery.disableAnimationsOf(context);
    setState(() {
      moving = true;
      step = to;
    });
    if (reduce) {
      controller.jumpToPage(to);
    } else {
      await controller.animateToPage(
        to,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
    if (mounted) setState(() => moving = false);
  }

  Future<void> discard({bool finalChoice = false}) async {
    if (sending || moving || confirming) return;
    if (done || step != 7 && answers.properties.isEmpty) {
      Navigator.pop(context);
      return;
    }
    FocusScope.of(context).unfocus();
    confirming = true;
    final offerSend = finalChoice && answers.properties.isNotEmpty;
    final leave = await showGlassBottomMenu<bool>(
      context: context,
      title: finalChoice ? l.surveySure : l.surveyDiscard,
      contentBuilder: (ctx, close) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            finalChoice
                ? (offerSend
                      ? (widget.optedIn
                            ? l.surveyHelp
                            : "${l.surveyHelp}\n\n${l.surveyOnceShort}")
                      : l.surveyEmpty)
                : l.surveyReassure,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.4),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: offerSend
                ? AppButton.primary(
                    label: l.surveySendInstead,
                    onPressed: () => Navigator.of(ctx).pop(false),
                  )
                : AppButton.secondary(label: l.surveyStay, onPressed: close),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: AppButton.danger(
              label: l.surveyConfirm,
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ),
        ],
      ),
    );
    confirming = false;
    if (!mounted) return;
    if (leave == true) {
      Navigator.of(context).pop();
    } else if (leave == false && offerSend) {
      await send();
    }
  }

  Future<void> send() async {
    if (sending || moving || confirming || answers.properties.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      sending = true;
      failed = false;
    });
    bool ok = false;
    try {
      ok = await widget.submit(answers);
    } catch (_) {
      ok = false;
    }
    if (mounted) {
      setState(() {
        sending = false;
        failed = !ok;
        done = ok;
      });
    }
  }

  void setStateFromField(ValueChanged<String> change, String value) =>
      setState(() => change(value));
  void choose(SurveyField question, String choice) {
    update(() {
      answers.toggle(question, choice);
      if (question == SurveyField.uses &&
          choice == 'other' &&
          !answers.has(question, choice)) {
        other.clear();
      }
    });
  }

  bool get answered => switch (step) {
    0 => answers.values(SurveyField.uses).isNotEmpty,
    1 => answers.values(SurveyField.layout).isNotEmpty,
    2 => answers.values(SurveyField.priorities).isNotEmpty,
    3 => answers.values(SurveyField.watch).isNotEmpty,
    4 => [
      SurveyField.friends,
      SurveyField.sharing,
      SurveyField.discovering,
      SurveyField.people,
      SurveyField.publishing,
    ].any((f) => answers.values(f).isNotEmpty),
    5 => answers.values(SurveyField.ai).isNotEmpty,
    _ => [
      SurveyField.statistics,
      SurveyField.design,
      SurveyField.motivation,
    ].any((f) => answers.values(f).isNotEmpty),
  };
  void update(VoidCallback action) {
    HapticFeedbackService.instance.selectionFeedback();
    setState(action);
  }

  @override
  Widget build(BuildContext context) {
    if (done) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: _Thanks(() => Navigator.pop(context)),
            ),
          ),
        ),
      );
    }
    final last = step == 7;
    final empty = answers.properties.isEmpty;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          if (step > 0) {
            go(step - 1);
          } else {
            discard();
          }
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: GlobalAppBar(
          title: widget.developer ? "${l.surveyTitle} · Debug" : l.surveyTitle,
          showWorkoutShortcut: false,
          automaticallyImplyLeading: false,
          leading: step == 0
              ? null
              : IconButton(
                  tooltip: l.back,
                  icon: const Icon(LucideIcons.chevron_left),
                  onPressed: sending ? null : () => go(step - 1),
                ),
          actions: [
            Center(
              child: Text(
                '${step + 1} / 8',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
            IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: sending ? null : discard,
              icon: const Icon(LucideIcons.x),
            ),
          ],
          bottomHeight: 6,
          bottom: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                for (int i = 0; i < 8; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: i <= step
                            ? cs.primary
                            : cs.onSurface.withValues(alpha: .14),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: IgnorePointer(
                  ignoring: sending,
                  child: PageView.builder(
                    controller: controller,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 8,
                    itemBuilder: (_, index) => ListView(
                      key: PageStorageKey(index),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(
                        DesignConstants.spacingXL,
                        MediaQuery.paddingOf(context).top + kToolbarHeight + 36,
                        DesignConstants.spacingXL,
                        22,
                      ),
                      children: questions(index),
                    ),
                  ),
                ),
              ),
              if (!last || MediaQuery.viewInsetsOf(context).bottom == 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (last && (!widget.optedIn || failed))
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: MediaQuery.sizeOf(context).height * .23,
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (last && failed)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Text(
                                      l.surveyError,
                                      style: TextStyle(color: cs.error),
                                    ),
                                  ),
                                if (last && !widget.optedIn)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          LucideIcons.shield_check,
                                          color: cs.primary,
                                          size: 19,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            l.surveyOnce,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  height: 1.35,
                                                  color: cs.onSurfaceVariant,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      AppButton.primary(
                        key: ValueKey(last ? 'survey-send' : 'survey-next'),
                        isLoading: sending,
                        label: last
                            ? (widget.optedIn ? l.surveySend : l.surveySendOnce)
                            : (answered ? l.onboardingNext : l.surveySkip),
                        icon: last ? LucideIcons.send : LucideIcons.arrow_right,
                        onPressed: last
                            ? (empty ? null : send)
                            : () => go(step + 1),
                      ),
                      if (last)
                        TextButton(
                          onPressed: sending
                              ? null
                              : () => discard(finalChoice: true),
                          child: Text(
                            l.surveyDecline,
                            style: TextStyle(color: cs.error),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thanks extends StatelessWidget {
  const _Thanks(this.close);
  final VoidCallback close;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: .65, end: 1),
          duration: Duration(
            milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 500,
          ),
          curve: Curves.easeOutBack,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: _mark(context, done: true),
        ),
        const SizedBox(height: 28),
        Text(
          l.surveyThanks,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l.surveySent,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 12),
        const Text(
          'Richard',
          style: TextStyle(
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 30),
        SizedBox(
          width: double.infinity,
          child: AppButton.primary(label: l.doneButtonLabel, onPressed: close),
        ),
      ],
    );
  }
}
