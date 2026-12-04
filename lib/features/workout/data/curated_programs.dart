import '../../sharing/share_link_codec.dart';
import 'curated_ff6_plan.dart';
import 'curated_library.dart';

// Evidence-based programming grounded in:
// - ACSM 2026 resistance-training position stand: https://pmc.ncbi.nlm.nih.gov/articles/PMC12965823/
// - Weekly fractional volume & frequency meta-regression (Pelland et al., 2025/2026): https://pubmed.ncbi.nlm.nih.gov/41343037/
// - Proximity to failure / RIR meta-regression (Robinson et al., 2024): https://pubmed.ncbi.nlm.nih.gov/38970765/
// - Lengthened-position hypertrophy (Maeo et al., 2021/2023) & straight-knee calves (Kinoshita et al., 2023)
// - Time-efficient minimalist resistance training (Iversen et al., 2021)
const _guidance = {
  'en':
      'Start with 5 minutes of easy general movement. Warm-up sets use roughly 50% and 75% of your first work-set load and should feel easy. Work sets use double progression at the listed RIR (2 RIR on heavy free-weight compounds, 1–2 RIR on stable machines and isolations): when every work set reaches the top of the rep range with clean technique, increase the load slightly next session. Unilateral reps are per side.',
};

class _Exercise {
  const _Exercise(
    this.id,
    this.name,
    this.reps,
    this.work,
    this.pause, {
    this.rir = 2,
    this.warmups = 0,
    this.cue,
  });

  final String id, name, reps;
  final int work, pause, rir, warmups;
  final String? cue;

  Map<String, dynamic> toMap() => {
    'uuid': id,
    'name': name,
    'pause': pause,
    if (cue != null) 'localizedNotes': {'en': cue!},
    'sets': [
      if (warmups >= 1) {'type': 'warmup', 'reps': '8'},
      if (warmups >= 2) {'type': 'warmup', 'reps': '5'},
      for (var i = 0; i < work; i++) {'type': 'normal', 'reps': reps, 'rir': rir},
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

// ---------------------------------------------------------------------------
// 1. Minimalist Full Body · 2 days (Beginner, ~45 min per session)
// ---------------------------------------------------------------------------
const _expressSquatPress = _Routine(
  'express-squat-press',
  'Express · Squat & Press',
  'Quad-dominant press, upper chest, vertical pull, hamstrings, side delts and triceps.',
  [
    _Exercise(
      '371',
      'Leg Press',
      '6-10',
      3,
      150,
      warmups: 2,
      cue:
          '2 light warm-up sets (50%, 75%) before work sets. Full controlled knee flexion.',
    ),
    _Exercise(
      '537',
      'Incline Bench Press - Dumbbell',
      '8-10',
      3,
      150,
      warmups: 1,
      cue: '1 light warm-up set. 30° incline; lower to a deep chest stretch.',
    ),
    _Exercise(
      '355',
      'Lat Pulldown (Straight Back)',
      '8-12',
      3,
      120,
      cue: 'Drive elbows down toward hips; control the full overhead stretch.',
    ),
    _Exercise(
      '366',
      'Leg Curls (sitting)',
      '10-12',
      2,
      90,
      rir: 1,
      cue:
          'Control the eccentric to full knee extension for stretched hamstring tension.',
    ),
    _Exercise(
      '1807',
      'Behind-the-Back Cable Lateral Raise',
      '12-15',
      2,
      90,
      rir: 1,
      cue: 'Sweep out in the scapular plane with constant tension from the bottom.',
    ),
    _Exercise(
      '1513',
      'Overhead Cable Tricep Extension',
      '10-15',
      2,
      90,
      rir: 1,
      cue: 'Keep upper arms fixed overhead for a full triceps long-head stretch.',
    ),
  ],
  _beginner,
);

const _expressHingeRow = _Routine(
  'express-hinge-row',
  'Express · Hinge & Row',
  'Posterior-chain hinge, horizontal press, upper-back row, rectus femoris, biceps and calves.',
  [
    _Exercise(
      '1700',
      'Barbell Romanian Deadlift (RDL)',
      '6-10',
      3,
      180,
      warmups: 2,
      cue:
          '2 light warm-up sets (50%, 75%). Push hips back until hamstrings reach full stretch.',
    ),
    _Exercise(
      '129',
      'Chest Press',
      '8-12',
      3,
      120,
      warmups: 1,
      cue: '1 light warm-up set. Pause briefly in the stretched bottom position.',
    ),
    _Exercise(
      '1283',
      'Incline Chest-Supported Dumbbell Row',
      '8-12',
      3,
      120,
      cue:
          'Elbows flared ~45° to load upper back and mid-traps without lower-back fatigue.',
    ),
    _Exercise(
      '369',
      'Leg Extension',
      '10-15',
      2,
      90,
      rir: 1,
      cue: 'Targets rectus femoris; pause briefly at top and lower slowly.',
    ),
    _Exercise(
      '1493',
      'Bayesian Curl',
      '10-15',
      2,
      90,
      rir: 1,
      cue:
          'Step slightly forward so the arm starts behind the torso for a deep biceps stretch.',
    ),
    _Exercise(
      '622',
      'Standing Calf Raises',
      '10-15',
      2,
      90,
      rir: 1,
      cue: 'Straight knees; pause 1–2s in the deep bottom stretch on every rep.',
    ),
  ],
  _beginner,
);

// ---------------------------------------------------------------------------
// 2. Full Body Foundations · 3 days (Beginner)
// ---------------------------------------------------------------------------
const _fullSquatBench = _Routine(
  'full-squat-bench',
  'Full Body · Squat & Bench',
  'Quad press, flat dumbbell press, seated row, seated hamstrings, side delts and core.',
  [
    _Exercise(
      '371',
      'Leg Press',
      '8-10',
      3,
      150,
      warmups: 2,
      cue: '2 light warm-up sets (50%, 75%) before work sets. Full controlled depth.',
    ),
    _Exercise(
      '75',
      'Dumbbell Bench Press',
      '8-10',
      3,
      150,
      warmups: 1,
      cue:
          '1 light warm-up set. Lower dumbbells deep to chest level with elbows tucked ~45°.',
    ),
    _Exercise(
      '1117',
      'Seated Cable Row',
      '8-12',
      3,
      120,
      cue: 'Allow full forward shoulder stretch, then row smoothly to lower ribs.',
    ),
    _Exercise(
      '366',
      'Leg Curls (sitting)',
      '10-12',
      2,
      90,
      cue:
          'Control the lowering phase to full knee extension for stretched tension.',
    ),
    _Exercise(
      '348',
      'Dumbbell Lateral Raise',
      '12-15',
      2,
      90,
      cue: 'Raise slightly forward in the scapular plane without swinging torso.',
    ),
    _Exercise(
      '173',
      'Cable Kneeling Crunch',
      '10-15',
      2,
      90,
      cue: 'Flex the spine by curling ribs toward pelvis; keep hips still.',
    ),
  ],
  _beginner,
);

const _fullHingePull = _Routine(
  'full-hinge-pull',
  'Full Body · Hinge & Pull',
  'Hip hinge, vertical pull, overhead press, quad isolation, straight-knee calves and stretched biceps.',
  [
    _Exercise(
      '1652',
      'Dumbbell Romanian Deadlift',
      '8-10',
      3,
      150,
      warmups: 2,
      cue:
          '2 light warm-up sets (50%, 75%). Hinge hips back with soft knees and neutral spine.',
    ),
    _Exercise(
      '355',
      'Lat Pulldown (Straight Back)',
      '8-12',
      3,
      120,
      warmups: 1,
      cue: '1 light warm-up set. Pull elbows down smoothly toward your sides.',
    ),
    _Exercise(
      '567',
      'Dumbbell Shoulder Press',
      '8-10',
      3,
      150,
      cue:
          'Keep elbows slightly forward of torso; press through a full controlled range.',
    ),
    _Exercise(
      '369',
      'Leg Extension',
      '10-15',
      2,
      90,
      cue: 'Targets rectus femoris; pause briefly at full extension and lower slowly.',
    ),
    _Exercise(
      '622',
      'Standing Calf Raises',
      '10-15',
      2,
      90,
      cue: 'Straight knees; pause 1–2s in the stretched bottom position.',
    ),
    _Exercise(
      '204',
      'Dumbbell Incline Curl',
      '10-12',
      2,
      90,
      cue: 'Keep elbows pinned back behind your torso throughout each rep.',
    ),
  ],
  _beginner,
);

const _fullSplitIncline = _Routine(
  'full-split-incline',
  'Full Body · Split & Incline',
  'Unilateral legs, upper-chest press, machine row, hamstrings, overhead triceps and rear delts.',
  [
    _Exercise(
      '1706',
      'Bulgarian Squat with Dumbbells',
      '8-10',
      3,
      150,
      warmups: 1,
      cue: '1 light warm-up set per leg. Reps are per side; slight forward torso lean.',
    ),
    _Exercise(
      '537',
      'Incline Bench Press - Dumbbell',
      '8-12',
      3,
      150,
      warmups: 1,
      cue: '1 light warm-up set. 30° incline; pause briefly at the bottom stretch.',
    ),
    _Exercise(
      '1725',
      'Seated Row (Machine)',
      '8-12',
      3,
      120,
      cue: 'Chest planted firmly on pad; pull elbows back cleanly without jerking.',
    ),
    _Exercise(
      '365',
      'Leg Curls (laying)',
      '10-12',
      2,
      90,
      cue: 'Keep hips pressed into the pad; avoid arching the lower back.',
    ),
    _Exercise(
      '1513',
      'Overhead Cable Tricep Extension',
      '10-15',
      2,
      90,
      cue: 'Full elbow bend overhead to maximize triceps long-head stretch.',
    ),
    _Exercise(
      '139',
      'Reverse Pec Deck (Rear Delt Fly)',
      '12-15',
      2,
      90,
      cue: 'Sweep hands wide with soft elbows; focus tension on the rear delts.',
    ),
  ],
  _beginner,
);

// ---------------------------------------------------------------------------
// 3. Dumbbell Home · 3 days (Beginner, 100% dumbbell-only)
// ---------------------------------------------------------------------------
const _dbSquatPress = _Routine(
  'db-squat-press',
  'Dumbbell · Squat & Press',
  'Goblet squat, flat bench, one-arm row, RDL, lateral raises and overhead triceps.',
  [
    _Exercise(
      '203',
      'Dumbbell Goblet Squat',
      '8-12',
      3,
      120,
      warmups: 1,
      cue: '1 light warm-up set. Keep chest tall and sink to full comfortable depth.',
    ),
    _Exercise(
      '75',
      'Dumbbell Bench Press',
      '8-12',
      3,
      150,
      warmups: 1,
      cue: '1 light warm-up set. Control the descent to a deep chest stretch.',
    ),
    _Exercise(
      '81',
      'One-Arm Dumbbell Row',
      '8-12',
      3,
      120,
      cue: 'Reps per side. Pull dumbbell toward your hip while bracing on the bench.',
    ),
    _Exercise(
      '1652',
      'Dumbbell Romanian Deadlift',
      '10-12',
      2,
      120,
      cue: 'Keep dumbbells close to thighs; reverse once hips stop traveling back.',
    ),
    _Exercise(
      '348',
      'Dumbbell Lateral Raise',
      '12-15',
      2,
      90,
      cue: 'Lift slightly forward in the scapular plane; control the lowering phase.',
    ),
    _Exercise(
      '1336',
      'Overhead Dumbbell Triceps Extension',
      '10-15',
      2,
      90,
      cue: 'Lower dumbbell deep behind your head for a full long-head stretch.',
    ),
  ],
  _beginner,
);

const _dbHingeDelts = _Routine(
  'db-hinge-delts',
  'Dumbbell · Hinge & Delts',
  'Romanian deadlift, overhead press, chest-supported row, split squats, incline curls and rear delts.',
  [
    _Exercise(
      '1652',
      'Dumbbell Romanian Deadlift',
      '8-10',
      3,
      150,
      warmups: 1,
      cue: '1 light warm-up set. Hinge slowly and feel a strong hamstring stretch.',
    ),
    _Exercise(
      '567',
      'Dumbbell Shoulder Press',
      '8-12',
      3,
      150,
      warmups: 1,
      cue: '1 light warm-up set. Press smoothly overhead without excessive lower-back arch.',
    ),
    _Exercise(
      '1283',
      'Incline Chest-Supported Dumbbell Row',
      '8-12',
      3,
      120,
      cue: 'Set bench to 30°; squeeze shoulder blades at the top of each rep.',
    ),
    _Exercise(
      '1706',
      'Bulgarian Squat with Dumbbells',
      '8-12',
      2,
      150,
      cue: 'Reps per leg. Keep front foot flat and control the bottom stretch.',
    ),
    _Exercise(
      '204',
      'Dumbbell Incline Curl',
      '10-15',
      2,
      90,
      cue: 'Arms hanging behind torso on a 45° bench for stretched-position tension.',
    ),
    _Exercise(
      '828',
      'Incline Bench Reverse Fly',
      '12-15',
      2,
      90,
      cue: 'Chest on incline bench; sweep dumbbells wide to isolate the rear delts.',
    ),
  ],
  _beginner,
);

const _dbLungeIncline = _Routine(
  'db-lunge-incline',
  'Dumbbell · Lunge & Incline',
  'Bulgarian split squats, incline press, rows, glute hip thrusts, hammer curls and skull crushers.',
  [
    _Exercise(
      '1706',
      'Bulgarian Squat with Dumbbells',
      '8-10',
      3,
      150,
      warmups: 1,
      cue: '1 light warm-up set per side. Reps per leg; drive through mid-foot.',
    ),
    _Exercise(
      '537',
      'Incline Bench Press - Dumbbell',
      '8-12',
      3,
      150,
      warmups: 1,
      cue: '1 light warm-up set. 30° incline; pause briefly at the bottom stretch.',
    ),
    _Exercise(
      '81',
      'One-Arm Dumbbell Row',
      '8-12',
      3,
      120,
      cue: 'Reps per side. Let shoulder protract at the bottom, then row cleanly.',
    ),
    _Exercise(
      '1642',
      'Dumbbell Hip Thrust',
      '10-15',
      2,
      120,
      cue: 'Pause 1s at full hip lock-out; keep ribs tucked and chin down.',
    ),
    _Exercise(
      '272',
      'Hammer Curls',
      '10-15',
      2,
      90,
      cue: 'Neutral grip targets brachialis and forearms without elbow swing.',
    ),
    _Exercise(
      '911',
      'Incline Dumbbell Skull Crusher',
      '10-15',
      2,
      90,
      cue: '45° bench; lower dumbbells behind head for stretched triceps tension.',
    ),
  ],
  _beginner,
);

// ---------------------------------------------------------------------------
// 4. Upper / Lower · 4 days (Intermediate)
// ---------------------------------------------------------------------------
const _upperBenchRows = _Routine(
  'upper-bench-rows',
  'Upper · Bench & Rows',
  'Barbell bench, chest-supported row, pec deck fly, lat pulldown, cable lateral raise and arms.',
  [
    _Exercise(
      '73',
      'Bench Press',
      '5-8',
      3,
      180,
      warmups: 2,
      cue: '2 light warm-up sets (50%, 75%) before work sets. Controlled touch to chest.',
    ),
    _Exercise(
      '1283',
      'Incline Chest-Supported Dumbbell Row',
      '8-10',
      3,
      150,
      warmups: 1,
      cue: '1 light warm-up set. Flare elbows ~45° to bias upper-back thickness.',
    ),
    _Exercise(
      '135',
      'Pec Deck Fly (Butterfly)',
      '10-12',
      2,
      90,
      rir: 1,
      cue: 'Deep pec stretch at open position; sweep arms together smoothly.',
    ),
    _Exercise(
      '1510',
      'Neutral Grip Lat Pulldown',
      '8-12',
      2,
      120,
      rir: 1,
      cue: 'Drive elbows down close to torso to bias the lats.',
    ),
    _Exercise(
      '1807',
      'Behind-the-Back Cable Lateral Raise',
      '12-15',
      2,
      90,
      rir: 1,
      cue: 'Cable behind hips gives peak side-delt tension in the stretched position.',
    ),
    _Exercise(
      '1513',
      'Overhead Cable Tricep Extension',
      '10-12',
      2,
      90,
      rir: 1,
      cue: 'Full overhead elbow bend targets the triceps long head.',
    ),
    _Exercise(
      '465',
      'EZ-Bar Preacher Curl',
      '8-12',
      2,
      90,
      rir: 1,
      cue: 'Control the bottom third; avoid bouncing out of full extension.',
    ),
  ],
  _intermediate,
);

const _lowerSquatQuads = _Routine(
  'lower-squat-quads',
  'Lower · Squat & Quads',
  'Back squats, barbell RDL, rectus femoris leg extension, seated leg curl, standing calves and core.',
  [
    _Exercise(
      '615',
      'Squats',
      '5-8',
      3,
      180,
      warmups: 2,
      cue: '2 light warm-up sets (50%, 75%) before work sets. Full controlled depth.',
    ),
    _Exercise(
      '1700',
      'Barbell Romanian Deadlift (RDL)',
      '8-10',
      3,
      180,
      cue: 'Hinge hips back with bar close to shins; reverse at deep hamstring stretch.',
    ),
    _Exercise(
      '369',
      'Leg Extension',
      '10-12',
      3,
      90,
      rir: 1,
      cue: 'Isolates rectus femoris; pause briefly at top and lower slowly.',
    ),
    _Exercise(
      '366',
      'Leg Curls (sitting)',
      '10-12',
      2,
      90,
      rir: 1,
      cue: 'Hip-flexed position maximizes stretched hamstring hypertrophy.',
    ),
    _Exercise(
      '622',
      'Standing Calf Raises',
      '8-12',
      2,
      90,
      rir: 1,
      cue: 'Straight knees; pause 1–2s in the deep bottom stretch.',
    ),
    _Exercise(
      '173',
      'Cable Kneeling Crunch',
      '10-15',
      2,
      90,
      rir: 1,
      cue: 'Round upper back toward knees; control the return without swaying.',
    ),
  ],
  _intermediate,
);

const _upperInclinePullup = _Routine(
  'upper-incline-pullup',
  'Upper · Incline & Pull-Up',
  'Upper-chest incline press, pull-ups, machine shoulder press, cable row, rear delts and arms.',
  [
    _Exercise(
      '537',
      'Incline Bench Press - Dumbbell',
      '6-10',
      3,
      150,
      warmups: 2,
      cue: '2 light warm-up sets (50%, 75%) before work sets. 30° incline for upper chest.',
    ),
    _Exercise(
      '475',
      'Pull-Up',
      '6-10',
      3,
      150,
      warmups: 1,
      cue: '1 light warm-up set (or assisted). Full hang at bottom; pull chest toward bar.',
    ),
    _Exercise(
      '543',
      'Machine Shoulder Press',
      '8-12',
      2,
      120,
      rir: 1,
      cue: 'Stable vertical press; lower handles to ear level under control.',
    ),
    _Exercise(
      '1117',
      'Seated Cable Row',
      '8-12',
      2,
      120,
      rir: 1,
      cue: 'Full forward stretch; row smoothly to lower chest.',
    ),
    _Exercise(
      '139',
      'Reverse Pec Deck (Rear Delt Fly)',
      '12-15',
      2,
      90,
      rir: 1,
      cue: 'Sweep arms wide with soft elbows; avoid shrugging traps.',
    ),
    _Exercise(
      '1493',
      'Bayesian Curl',
      '10-12',
      2,
      90,
      rir: 1,
      cue: 'Arm behind torso for peak biceps tension in the stretched position.',
    ),
    _Exercise(
      '805',
      'Cable Rope Triceps Pushdown',
      '10-12',
      2,
      90,
      rir: 1,
      cue: 'Pin elbows to sides; lock out cleanly without leaning over.',
    ),
  ],
  _intermediate,
);

const _lowerHingeGlutes = _Routine(
  'lower-hinge-glutes',
  'Lower · Hinge & Glutes',
  'Hack squat, barbell hip thrust, Bulgarian split squat, lying leg curl, leg-press calves and abs.',
  [
    _Exercise(
      '1414',
      'Machine Hack Squat',
      '6-10',
      3,
      150,
      warmups: 2,
      cue:
          '2 light warm-up sets (50%, 75%) before work sets. Deep knee-over-toe flexion.',
    ),
    _Exercise(
      '294',
      'Hip Thrust',
      '8-10',
      3,
      150,
      cue: 'Drive through heels; pause 1s at full glute lock-out without arching back.',
    ),
    _Exercise(
      '1706',
      'Bulgarian Squat with Dumbbells',
      '8-10',
      2,
      150,
      cue: 'Reps per leg. Slight forward torso lean loads glutes and quads together.',
    ),
    _Exercise(
      '365',
      'Leg Curls (laying)',
      '10-12',
      3,
      90,
      rir: 1,
      cue: 'Keep hips flat on the bench throughout each rep.',
    ),
    _Exercise(
      '146',
      'Calf Press Using Leg Press Machine',
      '10-15',
      2,
      90,
      rir: 1,
      cue: 'Knees nearly straight; pause 1–2s at maximum ankle stretch.',
    ),
    _Exercise(
      '283',
      'Hanging Leg Raise',
      '8-15',
      2,
      90,
      rir: 1,
      cue: 'Curl pelvis upward at the top rather than just swinging the legs.',
    ),
  ],
  _intermediate,
);

// ---------------------------------------------------------------------------
// 5. Upper / Lower / PPL · 5 days (Intermediate hybrid)
// ---------------------------------------------------------------------------
const _hybridUpperStrength = _Routine(
  'hybrid-upper-strength',
  'Hybrid · Upper Strength',
  'Heavy incline barbell press, wide T-bar row, chest press, wide pulldown, delts and EZ skullcrushers.',
  [
    _Exercise(
      '538',
      'Incline Bench Press - Barbell',
      '5-8',
      3,
      180,
      warmups: 2,
      cue:
          '2 light warm-up sets (50%, 75%) before work sets. Controlled lower to upper chest.',
    ),
    _Exercise(
      '513',
      'T-Bar Row (Wide Grip)',
      '6-10',
      3,
      150,
      warmups: 1,
      cue: '1 light warm-up set. Drive elbows wide for mid-traps and rhomboids.',
    ),
    _Exercise(
      '129',
      'Chest Press',
      '8-10',
      2,
      120,
      rir: 1,
      cue: 'Stable machine press; pause briefly in the bottom stretch.',
    ),
    _Exercise(
      '723',
      'Wide-Grip Lat Pulldown',
      '8-12',
      3,
      120,
      rir: 1,
      cue: 'Lead with elbows down toward hips; avoid excessive backward lean.',
    ),
    _Exercise(
      '1654',
      'Machine Lateral Raise',
      '10-15',
      2,
      90,
      rir: 1,
      cue: 'Smooth constant tension; pause slightly at shoulder height.',
    ),
    _Exercise(
      '246',
      'Skullcrusher EZ-Bar',
      '8-12',
      2,
      90,
      rir: 1,
      cue: 'Lower bar slightly behind forehead for deeper long-head stretch.',
    ),
  ],
  _intermediate,
);

const _hybridLowerStrength = _Routine(
  'hybrid-lower-strength',
  'Hybrid · Lower Strength',
  'Heavy squats, barbell RDL, leg extension, seated leg curl, standing calves and cable crunch.',
  [
    _Exercise(
      '615',
      'Squats',
      '5-8',
      3,
      180,
      warmups: 2,
      cue: '2 light warm-up sets (50%, 75%) before work sets. Brace core; hit full depth.',
    ),
    _Exercise(
      '1700',
      'Barbell Romanian Deadlift (RDL)',
      '6-10',
      3,
      180,
      cue: 'Keep lats tight and bar skimming thighs; stretch hamstrings fully.',
    ),
    _Exercise(
      '369',
      'Leg Extension',
      '10-12',
      3,
      90,
      rir: 1,
      cue: 'Full knee bend at bottom; squeeze quads cleanly at lock-out.',
    ),
    _Exercise(
      '366',
      'Leg Curls (sitting)',
      '10-12',
      2,
      90,
      rir: 1,
      cue: 'Control the eccentric all the way to straight legs.',
    ),
    _Exercise(
      '622',
      'Standing Calf Raises',
      '8-12',
      2,
      90,
      rir: 1,
      cue: 'Pause 1–2s at full stretch; drive high onto big toe.',
    ),
    _Exercise(
      '173',
      'Cable Kneeling Crunch',
      '10-15',
      2,
      90,
      rir: 1,
      cue: 'Curl spine smoothly; keep hips locked in place.',
    ),
  ],
  _intermediate,
);

const _hybridPushHypertrophy = _Routine(
  'hybrid-push-hypertrophy',
  'Hybrid · Push Hypertrophy',
  'Dumbbell bench, shoulder press, cable chest fly, cable lateral raise and full triceps pairing.',
  [
    _Exercise(
      '75',
      'Dumbbell Bench Press',
      '8-10',
      3,
      150,
      warmups: 2,
      cue:
          '2 light warm-up sets (50%, 75%) before work sets. Deep chest stretch at bottom.',
    ),
    _Exercise(
      '567',
      'Dumbbell Shoulder Press',
      '8-10',
      3,
      150,
      cue:
          'Controlled eccentric to shoulder level; avoid slamming dumbbells together.',
    ),
    _Exercise(
      '1689',
      'Cable Fly Middle Chest',
      '10-15',
      3,
      90,
      rir: 1,
      cue: 'Soft elbows; bring hands together across midline with a full stretch.',
    ),
    _Exercise(
      '1807',
      'Behind-the-Back Cable Lateral Raise',
      '12-15',
      2,
      90,
      rir: 1,
      cue: 'Constant tension from the stretched bottom position.',
    ),
    _Exercise(
      '1513',
      'Overhead Cable Tricep Extension',
      '10-12',
      2,
      90,
      rir: 1,
      cue: 'Keep upper arms fixed; full bend behind head for the long head.',
    ),
    _Exercise(
      '805',
      'Cable Rope Triceps Pushdown',
      '10-15',
      2,
      90,
      rir: 1,
      cue: 'Split rope slightly at lock-out; elbows pinned at sides.',
    ),
  ],
  _intermediate,
);

const _hybridPullHypertrophy = _Routine(
  'hybrid-pull-hypertrophy',
  'Hybrid · Pull Hypertrophy',
  'Neutral pulldown, chest-supported row, straight-arm pulldown, rear delts, Bayesian & hammer curls.',
  [
    _Exercise(
      '1510',
      'Neutral Grip Lat Pulldown',
      '8-12',
      3,
      120,
      warmups: 2,
      cue:
          '2 light warm-up sets (50%, 75%). Keep elbows tucked in front of torso.',
    ),
    _Exercise(
      '1283',
      'Incline Chest-Supported Dumbbell Row',
      '8-12',
      3,
      120,
      rir: 1,
      cue: 'Full protraction at bottom; pull elbows back cleanly.',
    ),
    _Exercise(
      '1726',
      'Cable Straight-Arm Pulldown',
      '10-15',
      2,
      90,
      rir: 1,
      cue: 'Isolates lats through shoulder extension; pause briefly at bottom.',
    ),
    _Exercise(
      '139',
      'Reverse Pec Deck (Rear Delt Fly)',
      '12-15',
      2,
      90,
      rir: 1,
      cue: 'Sweep wide without pinching shoulder blades together early.',
    ),
    _Exercise(
      '1493',
      'Bayesian Curl',
      '10-12',
      3,
      90,
      rir: 1,
      cue: 'Arm behind torso for maximum stretched-position biceps tension.',
    ),
    _Exercise(
      '272',
      'Hammer Curls',
      '10-15',
      2,
      90,
      rir: 1,
      cue: 'Controlled tempo; builds brachialis and forearm thickness.',
    ),
  ],
  _intermediate,
);

const _hybridLegsGlutes = _Routine(
  'hybrid-legs-glutes',
  'Hybrid · Legs & Glutes',
  'Hack squat, hip thrust, Bulgarian split squat, lying leg curl, leg-press calves and leg raises.',
  [
    _Exercise(
      '1414',
      'Machine Hack Squat',
      '8-10',
      3,
      150,
      warmups: 2,
      cue: '2 light warm-up sets (50%, 75%). Deep knee flexion; keep heels flat.',
    ),
    _Exercise(
      '294',
      'Hip Thrust',
      '8-12',
      3,
      150,
      cue: 'Full glute squeeze at top; keep ribs tucked and pelvis neutral.',
    ),
    _Exercise(
      '1706',
      'Bulgarian Squat with Dumbbells',
      '8-10',
      2,
      150,
      cue: 'Reps per leg. Controlled descent; drive through mid-foot.',
    ),
    _Exercise(
      '365',
      'Leg Curls (laying)',
      '10-12',
      3,
      90,
      rir: 1,
      cue: 'Press hips into pad; slow 2-second lowering phase.',
    ),
    _Exercise(
      '146',
      'Calf Press Using Leg Press Machine',
      '10-15',
      2,
      90,
      rir: 1,
      cue: 'Straight knees; full ankle dorsiflexion stretch every rep.',
    ),
    _Exercise(
      '283',
      'Hanging Leg Raise',
      '8-15',
      2,
      90,
      rir: 1,
      cue: 'Tilt pelvis upward at top; lower with control without swinging.',
    ),
  ],
  _intermediate,
);

// ---------------------------------------------------------------------------
// 6. Push / Pull / Legs · 6 days (Advanced)
// ---------------------------------------------------------------------------
const _pushChestTriceps = _Routine(
  'push-chest-triceps',
  'Push · Chest & Triceps',
  'Flat barbell bench, slight incline press, pec deck fly, cable lateral raise and full triceps work.',
  [
    _Exercise(
      '73',
      'Bench Press',
      '5-8',
      3,
      180,
      warmups: 2,
      cue:
          '2 light warm-up sets (50%, 75%) before work sets. Controlled pause near chest.',
    ),
    _Exercise(
      '537',
      'Incline Bench Press - Dumbbell',
      '8-10',
      2,
      150,
      cue: '30° incline for clavicular chest; deep stretch at bottom.',
    ),
    _Exercise(
      '135',
      'Pec Deck Fly (Butterfly)',
      '10-12',
      3,
      90,
      rir: 1,
      cue: 'Pure horizontal adduction; slow stretch on every rep.',
    ),
    _Exercise(
      '1807',
      'Behind-the-Back Cable Lateral Raise',
      '12-15',
      3,
      90,
      rir: 1,
      cue: 'Cable behind hips maximizes side-delt tension in the stretched position.',
    ),
    _Exercise(
      '1513',
      'Overhead Cable Tricep Extension',
      '10-12',
      2,
      90,
      rir: 1,
      cue: 'Full elbow bend overhead to bias the triceps long head.',
    ),
    _Exercise(
      '805',
      'Cable Rope Triceps Pushdown',
      '10-15',
      2,
      90,
      rir: 1,
      cue: 'Lock out cleanly with elbows pinned to your ribs.',
    ),
  ],
  _advanced,
);

const _pullUpperBackBiceps = _Routine(
  'pull-upper-back-biceps',
  'Pull · Upper Back & Biceps',
  'Wide T-bar row, wide lat pulldown, upper-back row, rear delt fly, preacher curls and hammers.',
  [
    _Exercise(
      '513',
      'T-Bar Row (Wide Grip)',
      '6-10',
      3,
      150,
      warmups: 2,
      cue:
          '2 light warm-up sets (50%, 75%). Flare elbows to target mid-traps and rhomboids.',
    ),
    _Exercise(
      '723',
      'Wide-Grip Lat Pulldown',
      '8-12',
      3,
      120,
      rir: 1,
      cue: 'Pull elbows down toward hips; full stretch at the top.',
    ),
    _Exercise(
      '1381',
      'Machine Upper Back Row',
      '10-12',
      2,
      120,
      rir: 1,
      cue: 'Chest on pad; protract fully forward then squeeze upper back.',
    ),
    _Exercise(
      '139',
      'Reverse Pec Deck (Rear Delt Fly)',
      '12-15',
      2,
      90,
      rir: 1,
      cue: 'Sweep arms wide with soft elbows; focus on rear delts.',
    ),
    _Exercise(
      '465',
      'EZ-Bar Preacher Curl',
      '8-10',
      3,
      90,
      rir: 1,
      cue: 'Controlled lower into the stretched bottom third; no torso swing.',
    ),
    _Exercise(
      '272',
      'Hammer Curls',
      '10-12',
      2,
      90,
      rir: 1,
      cue: 'Neutral grip targets brachialis and brachioradialis.',
    ),
  ],
  _advanced,
);

const _legsQuadsCore = _Routine(
  'legs-quads-core',
  'Legs · Quads & Core',
  'Back squats, hack squat, rectus femoris leg extension, seated leg curl, standing calves and abs.',
  [
    _Exercise(
      '615',
      'Squats',
      '5-8',
      3,
      180,
      warmups: 2,
      cue: '2 light warm-up sets (50%, 75%) before work sets. Controlled deep squat.',
    ),
    _Exercise(
      '1414',
      'Machine Hack Squat',
      '8-10',
      2,
      150,
      cue: 'Feet low on platform for deep knee flexion and quad stretch.',
    ),
    _Exercise(
      '369',
      'Leg Extension',
      '10-12',
      3,
      90,
      rir: 1,
      cue: 'Essential for rectus femoris; pause briefly at full extension.',
    ),
    _Exercise(
      '366',
      'Leg Curls (sitting)',
      '10-12',
      3,
      90,
      rir: 1,
      cue: 'Hip-flexed stretch delivers superior hamstring hypertrophy.',
    ),
    _Exercise(
      '622',
      'Standing Calf Raises',
      '8-12',
      3,
      90,
      rir: 1,
      cue: 'Straight knees; pause 1–2s in the deep bottom stretch.',
    ),
    _Exercise(
      '173',
      'Cable Kneeling Crunch',
      '10-15',
      2,
      90,
      rir: 1,
      cue: 'Flex spine deliberately; avoid pulling with hip flexors.',
    ),
  ],
  _advanced,
);

const _pushDeltsIncline = _Routine(
  'push-delts-incline',
  'Push · Delts & Incline',
  'Incline barbell press, machine shoulder press, cable fly, machine lateral raise and triceps.',
  [
    _Exercise(
      '538',
      'Incline Bench Press - Barbell',
      '6-8',
      3,
      180,
      warmups: 2,
      cue:
          '2 light warm-up sets (50%, 75%) before work sets. Lower cleanly to upper chest.',
    ),
    _Exercise(
      '543',
      'Machine Shoulder Press',
      '8-10',
      3,
      120,
      rir: 1,
      cue: 'Stable vertical press; full controlled descent to ear level.',
    ),
    _Exercise(
      '1689',
      'Cable Fly Middle Chest',
      '10-15',
      3,
      90,
      rir: 1,
      cue: 'Step forward for a deep pec stretch; bring hands smoothly together.',
    ),
    _Exercise(
      '1654',
      'Machine Lateral Raise',
      '12-15',
      2,
      90,
      rir: 1,
      cue: 'Strict side-delt isolation; control the lowering phase.',
    ),
    _Exercise(
      '246',
      'Skullcrusher EZ-Bar',
      '8-12',
      2,
      90,
      rir: 1,
      cue: 'Lower bar behind head to keep tension on the long head.',
    ),
    _Exercise(
      '1513',
      'Overhead Cable Tricep Extension',
      '10-15',
      2,
      90,
      rir: 1,
      cue: 'Full overhead stretch; keep upper arms steady.',
    ),
  ],
  _advanced,
);

const _pullLatsRearDelts = _Routine(
  'pull-lats-rear-delts',
  'Pull · Lats & Rear Delts',
  'Pull-ups, lat-biased seated cable row, straight-arm pulldown, face pulls and stretched biceps.',
  [
    _Exercise(
      '475',
      'Pull-Up',
      '6-10',
      3,
      150,
      warmups: 2,
      cue: '2 light warm-up sets (or assisted). Full hang at bottom; chest toward bar.',
    ),
    _Exercise(
      '1117',
      'Seated Cable Row',
      '8-12',
      3,
      120,
      rir: 1,
      cue: 'Keep elbows tucked toward hips to bias the lats.',
    ),
    _Exercise(
      '1726',
      'Cable Straight-Arm Pulldown',
      '10-15',
      2,
      90,
      rir: 1,
      cue: 'Pure lat shoulder extension; pause briefly at the bottom.',
    ),
    _Exercise(
      '222',
      'Facepull',
      '12-15',
      2,
      90,
      rir: 1,
      cue:
          'Pull rope toward forehead with external rotation for rear delts and traps.',
    ),
    _Exercise(
      '1493',
      'Bayesian Curl',
      '10-12',
      3,
      90,
      rir: 1,
      cue: 'Arm behind torso for stretched-position biceps overload.',
    ),
    _Exercise(
      '204',
      'Dumbbell Incline Curl',
      '10-15',
      2,
      90,
      rir: 1,
      cue: '45° incline; keep elbows pinned back throughout the set.',
    ),
  ],
  _advanced,
);

const _legsHingeGlutes = _Routine(
  'legs-hinge-glutes',
  'Legs · Hinge & Glutes',
  'Barbell RDL, leg press, barbell hip thrust, lying leg curl, leg-press calves and hanging leg raises.',
  [
    _Exercise(
      '1700',
      'Barbell Romanian Deadlift (RDL)',
      '6-8',
      3,
      180,
      warmups: 2,
      cue:
          '2 light warm-up sets (50%, 75%) before work sets. Hinge to full hamstring stretch.',
    ),
    _Exercise(
      '371',
      'Leg Press',
      '8-12',
      3,
      150,
      cue: 'Controlled deep descent without lower back rounding off the pad.',
    ),
    _Exercise(
      '294',
      'Hip Thrust',
      '8-12',
      3,
      150,
      cue: 'Pause 1s at full hip lock-out; keep ribs tucked.',
    ),
    _Exercise(
      '365',
      'Leg Curls (laying)',
      '10-12',
      2,
      90,
      rir: 1,
      cue: 'Keep hips flat on the pad; control every eccentric.',
    ),
    _Exercise(
      '146',
      'Calf Press Using Leg Press Machine',
      '10-15',
      3,
      90,
      rir: 1,
      cue: 'Straight knees; pause 1–2s in the deep stretched position.',
    ),
    _Exercise(
      '283',
      'Hanging Leg Raise',
      '8-15',
      2,
      90,
      rir: 1,
      cue: 'Posterior pelvic tilt at top; lower with control.',
    ),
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
  buildFf6Plan(),
  _plan(
    'minimalist-full-body-2',
    'Minimalist Full Body · 2 days',
    'Time-efficient 2-day hypertrophy plan (~45 min per session, Monday and Thursday) delivering high-stimulus compound and stretched-position work with minimal fatigue.',
    _beginner,
    [_expressSquatPress, null, null, _expressHingeRow, null, null, null],
  ),
  _plan(
    'full-body-3',
    'Full Body Foundations · 3 days',
    'Balanced 3-day full-body foundation for beginners (Monday, Wednesday and Friday). Covers every major movement pattern with manageable per-session volume and clean progression.',
    _beginner,
    [_fullSquatBench, null, _fullHingePull, null, _fullSplitIncline, null, null],
  ),
  _plan(
    'dumbbell-home-3',
    'Dumbbell Home · 3 days',
    'Complete 3-day full-body hypertrophy plan requiring only dumbbells and an adjustable bench (Monday, Wednesday and Friday). Ideal for home gyms.',
    _beginner,
    [_dbSquatPress, null, _dbHingeDelts, null, _dbLungeIncline, null, null],
  ),
  _plan(
    'upper-lower-4',
    'Upper / Lower · 4 days',
    'Evidence-based 4-day upper/lower split for intermediate lifters (Monday, Tuesday, Thursday and Friday). Trains every muscle twice weekly across complementary angles with zero redundant pressing.',
    _intermediate,
    [
      _upperBenchRows,
      _lowerSquatQuads,
      null,
      _upperInclinePullup,
      _lowerHingeGlutes,
      null,
      null,
    ],
  ),
  _plan(
    'upper-lower-ppl-5',
    'Upper / Lower / PPL · 5 days',
    '5-day hybrid split (Upper/Lower Monday–Tuesday, Push/Pull/Legs Thursday–Saturday). Combines strength-focused compounds early in the week with high-specificity hypertrophy sessions.',
    _intermediate,
    [
      _hybridUpperStrength,
      _hybridLowerStrength,
      null,
      _hybridPushHypertrophy,
      _hybridPullHypertrophy,
      _hybridLegsGlutes,
      null,
    ],
  ),
  _plan(
    'push-pull-legs-6',
    'Push / Pull / Legs · 6 days',
    'High-specificity 6-day Push/Pull/Legs split for experienced lifters (Monday to Saturday, Sunday rest). Pairs distinct biomechanical angles across A/B days with zero junk volume.',
    _advanced,
    [
      _pushChestTriceps,
      _pullUpperBackBiceps,
      _legsQuadsCore,
      _pushDeltsIncline,
      _pullLatsRearDelts,
      _legsHingeGlutes,
      null,
    ],
  ),
  for (final routine in [
    _expressSquatPress,
    _expressHingeRow,
    _fullSquatBench,
    _fullHingePull,
    _fullSplitIncline,
    _dbSquatPress,
    _dbHingeDelts,
    _dbLungeIncline,
    _upperBenchRows,
    _lowerSquatQuads,
    _upperInclinePullup,
    _lowerHingeGlutes,
    _hybridUpperStrength,
    _hybridLowerStrength,
    _hybridPushHypertrophy,
    _hybridPullHypertrophy,
    _hybridLegsGlutes,
    _pushChestTriceps,
    _pullUpperBackBiceps,
    _legsQuadsCore,
    _pushDeltsIncline,
    _pullLatsRearDelts,
    _legsHingeGlutes,
  ])
    routine.template,
]);
