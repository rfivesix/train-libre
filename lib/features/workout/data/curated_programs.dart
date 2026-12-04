import '../../sharing/share_link_codec.dart';
import 'curated_library.dart';

// Original programming based on the ACSM 2026 resistance-training position
// stand: https://pmc.ncbi.nlm.nih.gov/articles/PMC12965823/
// Weekly volume and frequency: https://pubmed.ncbi.nlm.nih.gov/41343037/
// These are practical starting prescriptions, not uniquely optimal doses.
const _guidance = {
  'en': 'Start with 5–10 minutes of easy movement. For marked warm-up sets, use roughly 50% and 70% of your first work-set load; keep them easy and add sets if needed. Work sets: leave about 2 reps in reserve (RIR). When all work sets reach the top of the range with good form and the target RIR, increase the load slightly next time. For unilateral exercises, reps are per side. Reduce the load or volume if recovery or technique suffers.',
};

class _Exercise {
  const _Exercise(
    this.id,
    this.name,
    this.reps,
    this.work,
    this.pause, {
    this.warmup = false,
  });
  final String id, name, reps;
  final int work, pause;
  final bool warmup;

  Map<String, dynamic> toMap() => {
    'uuid': id,
    'name': name,
    'pause': pause,
    if (warmup) 'localizedNotes': _guidance,
    'sets': [
      if (warmup) ...[
        {'type': 'warmup', 'reps': '8'},
        {'type': 'warmup', 'reps': '5'},
      ],
      for (var i = 0; i < work; i++) {'type': 'normal', 'reps': reps, 'rir': 2},
    ],
  };
}

class _Routine {
  const _Routine(
    this.id,
    this.en,
    this.enDescription,
    this.exercises,
    this.difficulty,
  );
  final String id, en, enDescription;
  final List<_Exercise> exercises;
  final CuratedDifficulty difficulty;
  Map<String, String> get titles => {'en': en};
  Map<String, String> get descriptions => {'en': enDescription};
  ShareLinkPayload get payload => ShareLinkPayload('routine', en, {
    'exercises': exercises.map((e) => e.toMap()).toList(),
  });
  Map<String, dynamic> get day => {
    ...payload.toJson(),
    'titles': titles,
    'descriptions': descriptions,
  };
  CuratedTemplate get template => CuratedTemplate(
    id: 'train-libre.$id',
    version: 1,
    authorId: 'r56',
    author: 'rfivesix',
    type: 'routine',
    difficulty: difficulty,
    titles: titles,
    descriptions: {'en': '$enDescription ${_guidance["en"]}'},
    payload: payload,
  );
}

const _beginner = CuratedDifficulty.beginner;
const _intermediate = CuratedDifficulty.intermediate;
const _advanced = CuratedDifficulty.advanced;

// Exercise order prioritizes demanding multi-joint lifts. Warm-ups are separate
// from working volume. Pause values are seconds and apply to the exercise.
const _fullA = _Routine(
  'full-a',
  'Full body A',
  'Squat and horizontal press emphasis.',
  [
    _Exercise('371', 'Leg Press', '8-12', 3, 150, warmup: true),
    _Exercise('75', 'Dumbbell Bench Press', '8-12', 3, 150, warmup: true),
    _Exercise('1117', 'Seated Cable Row', '8-12', 3, 120, warmup: true),
    _Exercise('366', 'Leg Curls (sitting)', '10-15', 2, 90),
    _Exercise('348', 'Dumbbell Lateral Raise', '12-20', 2, 90),
    _Exercise('173', 'Cable Kneeling Crunch', '10-15', 2, 90),
  ],
  _beginner,
);
const _fullB = _Routine(
  'full-b',
  'Full body B',
  'Hip hinge and vertical pull emphasis.',
  [
    _Exercise(
      '1652',
      'Dumbbell Romanian Deadlift',
      '8-12',
      3,
      150,
      warmup: true,
    ),
    _Exercise(
      '355',
      'Lat Pulldown (Straight Back)',
      '8-12',
      3,
      120,
      warmup: true,
    ),
    _Exercise(
      '1441',
      'Incline Dumbbell Overhead Press',
      '8-12',
      3,
      150,
      warmup: true,
    ),
    _Exercise('203', 'Dumbbell Goblet Squat', '10-15', 2, 120),
    _Exercise('622', 'Standing Calf Raises', '10-15', 2, 90),
    _Exercise('92', 'Dumbbell Biceps Curl', '10-15', 2, 90),
  ],
  _beginner,
);
const _fullC = _Routine(
  'full-c',
  'Full body C',
  'Balanced full-body session with unilateral leg work.',
  [
    _Exercise(
      '1706',
      'Bulgarian Squat with Dumbbells',
      '8-12',
      2,
      150,
      warmup: true,
    ),
    _Exercise(
      '537',
      'Incline Bench Press - Dumbbell',
      '8-12',
      3,
      150,
      warmup: true,
    ),
    _Exercise('1725', 'Seated Row (Machine)', '8-12', 3, 120, warmup: true),
    _Exercise('365', 'Leg Curls (laying)', '10-15', 2, 90),
    _Exercise('805', 'Cable Rope Triceps Pushdown', '10-15', 2, 90),
    _Exercise('172', 'Machine Crunch', '10-15', 2, 90),
  ],
  _beginner,
);
const _upperA = _Routine(
  'upper-a',
  'Upper body A',
  'Horizontal pressing and rowing emphasis.',
  [
    _Exercise('73', 'Bench Press', '6-10', 3, 180, warmup: true),
    _Exercise(
      '1283',
      'Incline Chest-Supported Dumbbell Row',
      '8-12',
      3,
      150,
      warmup: true,
    ),
    _Exercise('355', 'Lat Pulldown (Straight Back)', '8-12', 3, 120),
    _Exercise('1441', 'Incline Dumbbell Overhead Press', '8-12', 2, 120),
    _Exercise('348', 'Dumbbell Lateral Raise', '12-20', 2, 90),
    _Exercise('805', 'Cable Rope Triceps Pushdown', '10-15', 2, 90),
    _Exercise('92', 'Dumbbell Biceps Curl', '10-15', 2, 90),
  ],
  _intermediate,
);
const _lowerA = _Routine(
  'lower-a',
  'Lower body A',
  'Squat-focused lower body session.',
  [
    _Exercise('615', 'Squats', '6-10', 3, 180, warmup: true),
    _Exercise(
      '1700',
      'Barbell Romanian Deadlift (RDL)',
      '8-12',
      3,
      180,
      warmup: true,
    ),
    _Exercise('371', 'Leg Press', '10-15', 2, 150),
    _Exercise('366', 'Leg Curls (sitting)', '10-15', 2, 90),
    _Exercise('622', 'Standing Calf Raises', '10-15', 3, 90),
    _Exercise('173', 'Cable Kneeling Crunch', '10-15', 2, 90),
  ],
  _intermediate,
);
const _upperB = _Routine(
  'upper-b',
  'Upper body B',
  'Incline press and vertical pull emphasis.',
  [
    _Exercise(
      '537',
      'Incline Bench Press - Dumbbell',
      '8-12',
      3,
      150,
      warmup: true,
    ),
    _Exercise(
      '355',
      'Lat Pulldown (Straight Back)',
      '8-12',
      3,
      150,
      warmup: true,
    ),
    _Exercise('1117', 'Seated Cable Row', '8-12', 3, 120),
    _Exercise('75', 'Dumbbell Bench Press', '8-12', 2, 150),
    _Exercise('348', 'Dumbbell Lateral Raise', '12-20', 3, 90),
    _Exercise('1336', 'Overhead Dumbbell Triceps Extension', '10-15', 2, 90),
    _Exercise('204', 'Dumbbell Incline Curl', '10-15', 2, 90),
  ],
  _intermediate,
);
const _lowerB = _Routine(
  'lower-b',
  'Lower body B',
  'Leg press, hamstrings and unilateral work.',
  [
    _Exercise('371', 'Leg Press', '8-12', 3, 150, warmup: true),
    _Exercise(
      '1652',
      'Dumbbell Romanian Deadlift',
      '8-12',
      3,
      150,
      warmup: true,
    ),
    _Exercise('1706', 'Bulgarian Squat with Dumbbells', '8-12', 2, 150),
    _Exercise('365', 'Leg Curls (laying)', '10-15', 2, 90),
    _Exercise('590', 'Sitting Calf Raises', '10-15', 3, 90),
    _Exercise('172', 'Machine Crunch', '10-15', 2, 90),
  ],
  _intermediate,
);
const _pushA = _Routine(
  'push-a',
  'Push A',
  'Chest-focused pressing and triceps.',
  [
    _Exercise('73', 'Bench Press', '6-10', 3, 180, warmup: true),
    _Exercise(
      '537',
      'Incline Bench Press - Dumbbell',
      '8-12',
      3,
      150,
      warmup: true,
    ),
    _Exercise('1441', 'Incline Dumbbell Overhead Press', '8-12', 2, 150),
    _Exercise('348', 'Dumbbell Lateral Raise', '12-20', 3, 90),
    _Exercise('805', 'Cable Rope Triceps Pushdown', '10-15', 3, 90),
  ],
  _advanced,
);
const _pullA = _Routine(
  'pull-a',
  'Pull A',
  'Horizontal and vertical pulling with biceps.',
  [
    _Exercise(
      '1283',
      'Incline Chest-Supported Dumbbell Row',
      '8-12',
      3,
      150,
      warmup: true,
    ),
    _Exercise(
      '355',
      'Lat Pulldown (Straight Back)',
      '8-12',
      3,
      150,
      warmup: true,
    ),
    _Exercise('82', 'Bent-Over Lateral Raise', '12-20', 3, 90),
    _Exercise('92', 'Dumbbell Biceps Curl', '8-12', 3, 90),
  ],
  _advanced,
);
const _legsA = _Routine('legs-a', 'Legs A', 'Squat-focused legs and trunk.', [
  _Exercise('615', 'Squats', '6-10', 3, 180, warmup: true),
  _Exercise(
    '1700',
    'Barbell Romanian Deadlift (RDL)',
    '8-12',
    3,
    180,
    warmup: true,
  ),
  _Exercise('371', 'Leg Press', '10-15', 2, 150),
  _Exercise('366', 'Leg Curls (sitting)', '10-15', 2, 90),
  _Exercise('622', 'Standing Calf Raises', '10-15', 3, 90),
  _Exercise('173', 'Cable Kneeling Crunch', '10-15', 3, 90),
], _advanced);
const _pushB = _Routine(
  'push-b',
  'Push B',
  'Shoulder and incline press emphasis.',
  [
    _Exercise(
      '1441',
      'Incline Dumbbell Overhead Press',
      '6-10',
      3,
      180,
      warmup: true,
    ),
    _Exercise(
      '537',
      'Incline Bench Press - Dumbbell',
      '8-12',
      3,
      150,
      warmup: true,
    ),
    _Exercise('75', 'Dumbbell Bench Press', '8-12', 2, 150),
    _Exercise('348', 'Dumbbell Lateral Raise', '12-20', 3, 90),
    _Exercise('1336', 'Overhead Dumbbell Triceps Extension', '10-15', 3, 90),
  ],
  _advanced,
);
const _pullB = _Routine(
  'pull-b',
  'Pull B',
  'Vertical and horizontal pulling with biceps.',
  [
    _Exercise(
      '355',
      'Lat Pulldown (Straight Back)',
      '8-12',
      3,
      150,
      warmup: true,
    ),
    _Exercise('1117', 'Seated Cable Row', '8-12', 3, 150, warmup: true),
    _Exercise('82', 'Bent-Over Lateral Raise', '12-20', 3, 90),
    _Exercise('204', 'Dumbbell Incline Curl', '10-15', 3, 90),
  ],
  _advanced,
);
const _legsB = _Routine(
  'legs-b',
  'Legs B',
  'Leg press, unilateral legs and trunk.',
  [
    _Exercise('371', 'Leg Press', '8-12', 3, 150, warmup: true),
    _Exercise(
      '1652',
      'Dumbbell Romanian Deadlift',
      '8-12',
      3,
      150,
      warmup: true,
    ),
    _Exercise('1706', 'Bulgarian Squat with Dumbbells', '8-12', 2, 150),
    _Exercise('365', 'Leg Curls (laying)', '10-15', 2, 90),
    _Exercise('590', 'Sitting Calf Raises', '10-15', 3, 90),
    _Exercise('172', 'Machine Crunch', '10-15', 3, 90),
  ],
  _advanced,
);

CuratedTemplate _plan(
  String id,
  String en,
  String enDescription,
  CuratedDifficulty difficulty,
  List<_Routine?> days,
) => CuratedTemplate(
  id: 'train-libre.$id',
  version: 1,
  authorId: 'r56',
  author: 'rfivesix',
  type: 'plan',
  difficulty: difficulty,
  titles: {'en': en},
  descriptions: {'en': '$enDescription ${_guidance['en']}'},
  payload: ShareLinkPayload('plan', en, {
    'kind': 'week',
    'days': [for (final day in days) day?.day],
  }),
);

List<CuratedTemplate> buildCuratedTemplates() => List.unmodifiable([
  _plan(
    'full-body-3',
    'Full body · 3 days',
    'For beginners: train Monday, Wednesday and Friday, with rest between sessions. For unilateral exercises, perform the listed reps on each side.',
    _beginner,
    [_fullA, null, _fullB, null, _fullC, null, null],
  ),
  _plan(
    'upper-lower-4',
    'Upper / lower · 4 days',
    'For intermediate lifters: upper and lower body twice weekly, with Wednesday and the weekend free. Unilateral reps are per side.',
    _intermediate,
    [_upperA, _lowerA, null, _upperB, _lowerB, null, null],
  ),
  _plan(
    'push-pull-legs-6',
    'Push / pull / legs · 6 days',
    'For experienced lifters who can recover from six sessions: three different sessions repeated with variations; Sunday is rest. Unilateral reps are per side.',
    _advanced,
    [_pushA, _pullA, _legsA, _pushB, _pullB, _legsB, null],
  ),
  for (final routine in [
    _fullA,
    _fullB,
    _fullC,
    _upperA,
    _lowerA,
    _upperB,
    _lowerB,
    _pushA,
    _pullA,
    _legsA,
    _pushB,
    _pullB,
    _legsB,
  ])
    routine.template,
]);
