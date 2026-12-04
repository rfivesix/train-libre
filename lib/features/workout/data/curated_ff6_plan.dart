import '../../sharing/share_link_codec.dart';
import 'curated_library.dart';

Map<String, dynamic> _set(
  String? reps, {
  String type = 'normal',
  int? rir,
  double? rpe,
  int? repMin,
  int? repMax,
  double? weight,
}) => {
  'type': type,
  'reps': reps,
  'rir': ?rir,
  'rpe': ?rpe,
  'repMin': ?repMin,
  'repMax': ?repMax,
  'weight': ?weight,
};

Map<String, dynamic> _exercise(
  String id,
  String name,
  int? pause,
  List<Map<String, dynamic>> sets,
) => {'uuid': id, 'name': name, 'pause': ?pause, 'sets': sets};

Map<String, dynamic> _day(
  String name,
  String description,
  List<Map<String, dynamic>> exercises,
) => {
  'v': 1,
  't': 'routine',
  'n': name,
  'titles': {'en': name},
  'descriptions': {'en': description},
  'd': {'exercises': exercises},
};

CuratedTemplate buildFf6Plan() {
  const title = 'Arnold / Upper Lower · 5 days';
  return CuratedTemplate(
    id: 'train-libre.rfivesix-arnold-upper-lower-5',
    version: 1,
    authorId: 'r56',
    author: 'rfivesix',
    type: 'plan',
    difficulty: CuratedDifficulty.advanced,
    titles: {'en': title},
    descriptions: {
      'en': 'A five-day split combining two leg days, chest and back, arms and shoulders, and an upper-body day. It uses free weights and machines, with warm-up sets and demanding working sets.\n\nThis is the plan I (the developer) am currently doing.',
    },
    payload: ShareLinkPayload('plan', title, {
      'kind': 'week',
      'days': [
        _day(
          "Leg Day A",
          "Squats, Romanian deadlifts, leg curls, calves and abs.",
          [
            _exercise("1093", "Indoor Rowing Machine", null, [
              _set("05:00", rir: 5),
            ]),
            _exercise("622", "Standing Calf Raises", 90, [
              _set("15-20", type: "warmup", repMin: 15, repMax: 20),
              _set("8-12", type: "warmup", repMin: 8, repMax: 12),
              _set("10-15", rir: 1, repMin: 10, repMax: 15),
              _set("10-15", rir: 1, repMin: 10, repMax: 15),
              _set("10-15", rir: 1, repMin: 10, repMax: 15),
              _set("10-15", type: "failure", rir: 0, repMin: 10, repMax: 15),
            ]),
            _exercise("615", "Squats", 180, [
              _set("8-10", type: "warmup", repMin: 8, repMax: 10),
              _set("5", type: "warmup", repMin: 5, repMax: 5),
              _set("2-3", type: "warmup", repMin: 2, repMax: 3),
              _set("3-5", rir: 2, repMin: 3, repMax: 5),
              _set("5-6", rir: 2, repMin: 5, repMax: 6),
              _set("5-6", rir: 2, repMin: 5, repMax: 6),
            ]),
            _exercise("1700", "Barbell Romanian Deadlift (RDL)", 180, [
              _set("10-20", type: "warmup", repMin: 10, repMax: 20),
              _set("5-8", type: "warmup", repMin: 5, repMax: 8),
              _set("2-3", type: "warmup", repMin: 2, repMax: 3),
              _set("6-8", rir: 2, repMin: 6, repMax: 8),
              _set("6-8", rir: 2, repMin: 6, repMax: 8),
            ]),
            _exercise("365", "Leg Curls (laying)", 120, [
              _set("8", type: "warmup", repMin: 8, repMax: 8),
              _set("8-12", type: "failure", rir: 0, repMin: 8, repMax: 12),
              _set("8-12", type: "failure", rir: 0, repMin: 8, repMax: 12),
            ]),
            _exercise("173", "Cable Kneeling Crunch", 120, [
              _set("10-15", rir: 1, repMin: 10, repMax: 15),
              _set("10-15", type: "failure", rir: 0, repMin: 10, repMax: 15),
              _set("10-15", type: "failure", rir: 0, repMin: 10, repMax: 15),
            ]),
          ],
        ),
        _day(
          "Chest & Back",
          "Pull-ups, incline dumbbell presses, barbell rows and pec deck flyes.",
          [
            _exercise("475", "Pull-Up", 90, [
              _set("5-8", type: "warmup", repMin: 5, repMax: 8),
              _set(null, type: "failure", rir: 0, rpe: 10.0),
              _set(null, type: "failure", rir: 0, rpe: 10.0),
              _set(null, type: "failure", rir: 0, rpe: 10.0),
            ]),
            _exercise("537", "Incline Bench Press - Dumbbell", 180, [
              _set("10-20", type: "warmup", repMin: 10, repMax: 20),
              _set("5-8", type: "warmup", repMin: 5, repMax: 8),
              _set("6-9", rpe: 9.0, repMin: 6, repMax: 9),
              _set("6-9", rpe: 9.0, repMin: 6, repMax: 9),
              _set(
                "6-9",
                type: "failure",
                rir: 0,
                rpe: 10.0,
                repMin: 6,
                repMax: 9,
              ),
            ]),
            _exercise("83", "Barbell Bent-Over Row", 120, [
              _set("8-12", type: "warmup", repMin: 8, repMax: 12),
              _set("8-12", type: "warmup", repMin: 8, repMax: 12),
              _set("8-12", rpe: 8.5, repMin: 8, repMax: 12),
              _set("8-12", rpe: 8.5, repMin: 8, repMax: 12),
              _set("8-12", rpe: 8.5, repMin: 8, repMax: 12),
              _set("8-12", type: "failure", rpe: 10.0, repMin: 8, repMax: 12),
              _set("8-12", type: "failure", rpe: 10.0, repMin: 8, repMax: 12),
            ]),
            _exercise("135", "Pec Deck Fly (Butterfly)", 120, [
              _set("8-12", type: "warmup", repMin: 8, repMax: 12),
              _set("9-12", rpe: 9.0, repMin: 9, repMax: 12),
              _set("9-12", type: "failure", rpe: 10.0, repMin: 9, repMax: 12),
              _set("9-12", type: "failure", rpe: 10.0, repMin: 9, repMax: 12),
            ]),
          ],
        ),
        _day(
          "Arms & Shoulders",
          "Shoulder presses, lateral raises, triceps extensions and curls.",
          [
            _exercise("1093", "Indoor Rowing Machine", null, [
              _set("05:00", rir: 5, weight: 0.0),
            ]),
            _exercise("567", "Dumbbell Shoulder Press", 120, [
              _set("8-12", type: "warmup", repMin: 8, repMax: 12, weight: 18.0),
              _set("5-8", type: "warmup", repMin: 5, repMax: 8, weight: 18.0),
              _set(
                "6-10",
                rir: 1,
                rpe: 9.0,
                repMin: 6,
                repMax: 10,
                weight: 26.0,
              ),
              _set(
                "6-10",
                rir: 1,
                rpe: 9.0,
                repMin: 6,
                repMax: 10,
                weight: 26.0,
              ),
            ]),
            _exercise("211", "Dumbbell Triceps Extension", 90, [
              _set("8-12", type: "warmup", repMin: 8, repMax: 12),
              _set("8-12", type: "warmup", repMin: 8, repMax: 12),
              _set("8-12", type: "warmup", repMin: 8, repMax: 12),
              _set("8-12", rir: 1, rpe: 9.0, repMin: 8, repMax: 12),
              _set(
                "8-12",
                type: "failure",
                rir: 0,
                rpe: 10.0,
                repMin: 8,
                repMax: 12,
              ),
            ]),
            _exercise("1567", "Alternating Dumbbell Hammer Curl", 90, [
              _set("8-12", type: "warmup", repMin: 8, repMax: 12, weight: 12.0),
              _set("8-12", type: "warmup", repMin: 8, repMax: 12, weight: 22.0),
              _set(
                "8-12",
                rir: 1,
                rpe: 9.0,
                repMin: 8,
                repMax: 12,
                weight: 26.0,
              ),
              _set(
                "8-12",
                type: "failure",
                rir: 0,
                rpe: 10.0,
                repMin: 8,
                repMax: 12,
                weight: 24.0,
              ),
            ]),
            _exercise("1654", "Machine Lateral Raise", 90, [
              _set(
                "10-15",
                type: "warmup",
                repMin: 10,
                repMax: 15,
                weight: 65.0,
              ),
              _set(
                "12-20",
                type: "failure",
                rir: 0,
                rpe: 10.0,
                repMin: 12,
                repMax: 20,
                weight: 65.0,
              ),
              _set(
                "12-20",
                type: "failure",
                rir: 0,
                rpe: 10.0,
                repMin: 12,
                repMax: 20,
                weight: 65.0,
              ),
              _set(
                "12-20",
                type: "failure",
                rir: 0,
                rpe: 10.0,
                repMin: 12,
                repMax: 20,
              ),
            ]),
            _exercise("660", "Cable Straight-Bar Triceps Extension", 90, [
              _set("8-12", type: "warmup", repMin: 8, repMax: 12, weight: 35.0),
              _set(
                "10-15",
                rir: 1,
                rpe: 9.0,
                repMin: 10,
                repMax: 15,
                weight: 37.5,
              ),
              _set(
                "10-15",
                type: "failure",
                rir: 0,
                rpe: 10.0,
                repMin: 10,
                repMax: 15,
                weight: 35.0,
              ),
            ]),
            _exercise("1658", "Preacher Curl - Externally Rotated", 90, [
              _set("8-12", type: "warmup", repMin: 8, repMax: 12, weight: 60.0),
              _set(
                "8-12",
                rir: 1,
                rpe: 9.0,
                repMin: 8,
                repMax: 12,
                weight: 65.0,
              ),
              _set(
                "8-12",
                type: "failure",
                rir: 0,
                rpe: 10.0,
                repMin: 8,
                repMax: 12,
                weight: 55.0,
              ),
            ]),
          ],
        ),
        null,
        _day(
          "Leg Day B",
          "Squats, Romanian deadlifts, leg extensions, calves and abs.",
          [
            _exercise("1093", "Indoor Rowing Machine", null, [
              _set("05:00", rir: 5),
            ]),
            _exercise("622", "Standing Calf Raises", 90, [
              _set("15-20", type: "warmup", repMin: 15, repMax: 20),
              _set("8-12", type: "warmup", repMin: 8, repMax: 12),
              _set("10-15", rir: 1, repMin: 10, repMax: 15),
              _set("10-15", rir: 1, repMin: 10, repMax: 15),
              _set("10-15", rir: 1, repMin: 10, repMax: 15),
              _set("10-15", type: "failure", rir: 0, repMin: 10, repMax: 15),
            ]),
            _exercise("615", "Squats", 180, [
              _set("8-10", type: "warmup", repMin: 8, repMax: 10),
              _set("5", type: "warmup", repMin: 5, repMax: 5),
              _set("2-3", type: "warmup", repMin: 2, repMax: 3),
              _set("6-8", rir: 2, repMin: 6, repMax: 8),
              _set("6-8", rir: 2, repMin: 6, repMax: 8),
              _set("6-8", rir: 2, repMin: 6, repMax: 8),
            ]),
            _exercise("1700", "Barbell Romanian Deadlift (RDL)", 180, [
              _set("10-20", type: "warmup", repMin: 10, repMax: 20),
              _set("5-8", type: "warmup", repMin: 5, repMax: 8),
              _set("2-3", type: "warmup", repMin: 2, repMax: 3),
              _set("6-10", rir: 2, repMin: 6, repMax: 10),
              _set("6-10", rir: 2, repMin: 6, repMax: 10),
              _set("6-10", rir: 2, repMin: 6, repMax: 10),
            ]),
            _exercise("369", "Leg Extension", 120, [
              _set("8-12", type: "warmup", repMin: 8, repMax: 12),
              _set("10-15", type: "failure", rir: 0, repMin: 10, repMax: 15),
              _set("10-15", type: "failure", rir: 0, repMin: 10, repMax: 15),
            ]),
            _exercise("173", "Cable Kneeling Crunch", 120, [
              _set("10-15", rir: 1, repMin: 10, repMax: 15),
              _set("10-15", type: "failure", rir: 0, repMin: 10, repMax: 15),
              _set("10-15", type: "failure", rir: 0, repMin: 10, repMax: 15),
            ]),
          ],
        ),
        _day(
          "Upper Body",
          "Pull-ups, incline dumbbell presses, rows, lateral raises and arms.",
          [
            _exercise("475", "Pull-Up", 90, [
              _set("", rir: 1, repMin: 8, repMax: 12, weight: 0.0),
              _set("", rir: 1, repMin: 8, repMax: 12, weight: 0.0),
              _set(
                "",
                type: "failure",
                rir: 0,
                repMin: 8,
                repMax: 12,
                weight: 0.0,
              ),
            ]),
            _exercise("537", "Incline Bench Press - Dumbbell", 150, [
              _set("10-20", type: "warmup", repMin: 10, repMax: 20),
              _set("5-8", type: "warmup", repMin: 5, repMax: 8),
              _set("6-10", rir: 1, repMin: 6, repMax: 10),
              _set("3-10", type: "failure", rir: 0, repMin: 3, repMax: 10),
              _set("6-10", type: "failure", rir: 0, repMin: 6, repMax: 10),
            ]),
            _exercise("1381", "Machine Upper Back Row", 120, [
              _set("15-20", type: "warmup", repMin: 15, repMax: 20),
              _set("5-8", type: "warmup", repMin: 5, repMax: 8),
              _set("6-10", rir: 1, repMin: 6, repMax: 10),
              _set("6-10", rir: 1, repMin: 6, repMax: 10),
              _set("6-10", type: "failure", rir: 0, repMin: 6, repMax: 10),
            ]),
            _exercise("83", "Barbell Bent-Over Row", null, [
              _set("8-12", type: "warmup", repMin: 8, repMax: 12),
              _set("8-12", type: "warmup", repMin: 8, repMax: 12),
              _set("8-12", rir: 1, repMin: 8, repMax: 12),
              _set("8-12", rir: 1, repMin: 8, repMax: 12),
              _set("8-12", type: "failure", rir: 0, repMin: 8, repMax: 12),
            ]),
            _exercise("1654", "Machine Lateral Raise", 90, [
              _set("10-20", type: "warmup", repMin: 10, repMax: 20),
              _set("12-20", type: "failure", rir: 0, repMin: 12, repMax: 20),
              _set("12-20", type: "failure", rir: 0, repMin: 12, repMax: 20),
            ]),
            _exercise("1424", "Biceps Curl Machine", 90, [
              _set("8-12", type: "warmup", repMin: 8, repMax: 12),
              _set("8-12", type: "failure", rir: 0, repMin: 8, repMax: 12),
              _set("8-12", type: "failure", rir: 0, repMin: 8, repMax: 12),
            ]),
            _exercise("661", "Machine Triceps Extension", 90, [
              _set("8-12", type: "warmup", repMin: 8, repMax: 12),
              _set("8-12", type: "failure", rir: 0, repMin: 8, repMax: 12),
              _set("8-12", type: "failure", rir: 0, repMin: 8, repMax: 12),
            ]),
          ],
        ),
        null,
      ],
    }),
  );
}
