// lib/features/exercise_catalog/domain/exercise_search_concepts.dart
import 'dart:math' as math;

/// Normalization, tokenization, and bounded typo distance helpers for exercise search.
abstract final class ExerciseSearchNormalization {
  static final RegExp _nonAlnum = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
  static final RegExp _combiningMarks = RegExp(r'[\u0300-\u036f]');
  static final RegExp _parens = RegExp(r'\s*\([^)]*\)');

  /// Keeps German umlaut transliterations distinct from unrelated plain vowels
  /// while folding common Latin accents and sharp S. Non-Latin scripts (Japanese,
  /// Arabic, Cyrillic, Greek, etc.) are preserved intact.
  static const Map<String, String> folds = {
    'a\u0308': 'ae',
    'o\u0308': 'oe',
    'u\u0308': 'ue',
    'ä': 'ae',
    'ö': 'oe',
    'ü': 'ue',
    'ß': 'ss',
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ã': 'a',
    'å': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'õ': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ç': 'c',
    'ñ': 'n',
    'œ': 'oe',
    'æ': 'ae',
    '\u0300': '',
    '\u0301': '',
    '\u0302': '',
    '\u0303': '',
    '\u0308': '',
    '\u030a': '',
    '\u0327': '',
  };

  /// Reverse German umlaut fold (`ae` -> `ä`, etc.) for matching queries typed
  /// with `ae`/`oe`/`ue` against raw non-folded strings when needed.
  static String foldToPlain(String input) {
    if (input.isEmpty) return '';
    var result = input.toLowerCase();
    for (final entry in folds.entries) {
      result = result.replaceAll(entry.key, entry.value);
    }
    return result
        .replaceAll(_combiningMarks, '')
        .replaceAll(_nonAlnum, ' ')
        .trim();
  }

  /// Normalizes [input] for search indexing and query matching.
  static String normalize(String input) => foldToPlain(input);

  /// Joins normalized tokens without spaces so hyphenated or compound spellings
  /// (`pull-up`, `pull up`, `pullup`) normalize identically.
  static String compact(String input) => normalize(input).replaceAll(' ', '');

  /// Splits normalized [input] into non-empty word tokens.
  static List<String> tokenize(String input) {
    final norm = normalize(input);
    if (norm.isEmpty) return const [];
    return norm
        .split(' ')
        .where((t) => t.isNotEmpty)
        .toList(growable: false);
  }

  /// Strips parenthetical qualifiers such as `(Maschine)` or `(Langhantel)`.
  static String stripParentheses(String input) {
    if (input.isEmpty) return '';
    final stripped = input.replaceAll(_parens, '').trim();
    return stripped.isEmpty ? input.trim() : stripped;
  }

  /// Fast bounded Optimal String Alignment (restricted Damerau-Levenshtein)
  /// distance between [a] and [b]. Returns `maxDistance + 1` as soon as it is
  /// guaranteed to exceed [maxDistance].
  static int damerauLevenshtein(
    String a,
    String b, {
    int maxDistance = 2,
  }) {
    if (a == b) return 0;
    final lenA = a.length;
    final lenB = b.length;
    if ((lenA - lenB).abs() > maxDistance) return maxDistance + 1;
    if (lenA == 0) return lenB <= maxDistance ? lenB : maxDistance + 1;
    if (lenB == 0) return lenA <= maxDistance ? lenA : maxDistance + 1;

    var prevPrev = List<int>.filled(lenB + 1, 0);
    var prev = List<int>.generate(lenB + 1, (j) => j);
    var curr = List<int>.filled(lenB + 1, 0);

    for (var i = 1; i <= lenA; i++) {
      curr[0] = i;
      var rowMin = curr[0];
      final codeA = a.codeUnitAt(i - 1);

      for (var j = 1; j <= lenB; j++) {
        final codeB = b.codeUnitAt(j - 1);
        final cost = codeA == codeB ? 0 : 1;
        var val = math.min(
          math.min(curr[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
        if (i > 1 &&
            j > 1 &&
            codeA == b.codeUnitAt(j - 2) &&
            a.codeUnitAt(i - 2) == codeB) {
          val = math.min(val, prevPrev[j - 2] + 1);
        }
        curr[j] = val;
        if (val < rowMin) rowMin = val;
      }

      if (rowMin > maxDistance) {
        return maxDistance + 1;
      }

      final tmp = prevPrev;
      prevPrev = prev;
      prev = curr;
      curr = tmp;
    }

    return prev[lenB] <= maxDistance ? prev[lenB] : maxDistance + 1;
  }
}

/// Multilingual concept and synonym maps for semantic exercise search.
///
/// All keys and targets are normalized using [ExerciseSearchNormalization.normalize]
/// (lowercase, German umlauts folded to `ae/oe/ue/ss`, accents folded).
abstract final class ExerciseSearchConcepts {
  /// Short acronyms that must match whole tokens or concepts rather than
  /// arbitrary interior substrings inside unrelated words.
  static const Set<String> shortAcronyms = {
    'rdl',
    'ohp',
    'kh',
    'lh',
    'db',
    'bb',
    'bw',
    'kb',
    'sz',
    'ez',
  };

  /// Multilingual muscle, body-region, and category terms mapped to canonical
  /// muscle group / category keys.
  static const Map<String, Set<String>> muscleGroupsByTerm = {
    // Aggregate body regions
    'oberkoerper': {
      'chest',
      'back',
      'shoulders',
      'biceps',
      'triceps',
      'forearms',
      'arms',
    },
    'upper': {
      'chest',
      'back',
      'shoulders',
      'biceps',
      'triceps',
      'forearms',
      'arms',
    },
    'upperbody': {
      'chest',
      'back',
      'shoulders',
      'biceps',
      'triceps',
      'forearms',
      'arms',
    },
    'oeverkropp': {
      'chest',
      'back',
      'shoulders',
      'biceps',
      'triceps',
      'forearms',
      'arms',
    },
    'unterkoerper': {'legs', 'quads', 'hamstrings', 'glutes', 'calves', 'adductors'},
    'lower': {'legs', 'quads', 'hamstrings', 'glutes', 'calves', 'adductors'},
    'lowerbody': {'legs', 'quads', 'hamstrings', 'glutes', 'calves', 'adductors'},
    'underkropp': {'legs', 'quads', 'hamstrings', 'glutes', 'calves', 'adductors'},
    'ganzkoerper': {'chest', 'back', 'legs', 'shoulders', 'abs'},
    'fullbody': {'chest', 'back', 'legs', 'shoulders', 'abs'},

    // Chest
    'brust': {'chest'},
    'brustmuskel': {'chest'},
    'brustmuskeln': {'chest'},
    'brustmuskulatur': {'chest'},
    'chest': {'chest'},
    'pec': {'chest'},
    'pecs': {'chest'},
    'pectoral': {'chest'},
    'pectorals': {'chest'},
    'pectoralis': {'chest'},
    'poitrine': {'chest'},
    'pectoraux': {'chest'},
    'petto': {'chest'},
    'pettorali': {'chest'},
    'pecho': {'chest'},
    'pectorales': {'chest'},
    'broest': {'chest'},
    'borst': {'chest'},
    '胸部': {'chest'},
    '大胸筋': {'chest'},

    // Back
    'ruecken': {'back'},
    'rueckenmuskeln': {'back'},
    'rueckenmuskulatur': {'back'},
    'back': {'back'},
    'lat': {'back'},
    'lats': {'back'},
    'latissimus': {'back'},
    'dos': {'back'},
    'dorsaux': {'back'},
    'schiena': {'back'},
    'dorsali': {'back'},
    'espalda': {'back'},
    'dorsal': {'back'},
    'rygg': {'back'},
    'rug': {'back'},
    '背部': {'back'},
    '広背筋': {'back'},

    // Lower back
    'lowerback': {'lower_back'},
    'lenden': {'lower_back'},
    'erector': {'lower_back'},
    'lombaire': {'lower_back'},
    'lombaires': {'lower_back'},
    'lombari': {'lower_back'},
    'lumbares': {'lower_back'},
    'ryggstraeckare': {'lower_back'},

    // Shoulders
    'schulter': {'shoulders'},
    'schultern': {'shoulders'},
    'shoulder': {'shoulders'},
    'shoulders': {'shoulders'},
    'delt': {'shoulders'},
    'delts': {'shoulders'},
    'deltoid': {'shoulders'},
    'deltoids': {'shoulders'},
    'deltoideus': {'shoulders'},
    'epaule': {'shoulders'},
    'epaules': {'shoulders'},
    'spalla': {'shoulders'},
    'spalle': {'shoulders'},
    'hombro': {'shoulders'},
    'hombros': {'shoulders'},
    'axel': {'shoulders'},
    'axlar': {'shoulders'},
    'schouder': {'shoulders'},
    'schouders': {'shoulders'},
    '肩': {'shoulders'},
    '肩部': {'shoulders'},
    '三角筋': {'shoulders'},

    // Biceps
    'bizeps': {'biceps', 'arms'},
    'bicep': {'biceps', 'arms'},
    'biceps': {'biceps', 'arms'},
    'bicipiti': {'biceps', 'arms'},
    '上腕二頭筋': {'biceps', 'arms'},

    // Triceps
    'trizeps': {'triceps', 'arms'},
    'tricep': {'triceps', 'arms'},
    'triceps': {'triceps', 'arms'},
    'tricipiti': {'triceps', 'arms'},
    '上腕三頭筋': {'triceps', 'arms'},

    // Forearms
    'unterarm': {'forearms', 'arms'},
    'unterarme': {'forearms', 'arms'},
    'forearm': {'forearms', 'arms'},
    'forearms': {'forearms', 'arms'},
    'avantbras': {'forearms', 'arms'},
    'avambracci': {'forearms', 'arms'},
    'antebrazo': {'forearms', 'arms'},
    'antebrazos': {'forearms', 'arms'},
    'underarm': {'forearms', 'arms'},
    'underarmar': {'forearms', 'arms'},
    'onderarm': {'forearms', 'arms'},
    '前腕': {'forearms', 'arms'},

    // Arms
    'arm': {'arms', 'biceps', 'triceps', 'forearms'},
    'arme': {'arms', 'biceps', 'triceps', 'forearms'},
    'arms': {'arms', 'biceps', 'triceps', 'forearms'},
    'bras': {'arms', 'biceps', 'triceps', 'forearms'},
    'braccia': {'arms', 'biceps', 'triceps', 'forearms'},
    'brazo': {'arms', 'biceps', 'triceps', 'forearms'},
    'brazos': {'arms', 'biceps', 'triceps', 'forearms'},
    'armar': {'arms', 'biceps', 'triceps', 'forearms'},
    'armen': {'arms', 'biceps', 'triceps', 'forearms'},

    // Abs / Core
    'bauch': {'abs'},
    'bauchmuskeln': {'abs'},
    'abs': {'abs'},
    'ab': {'abs'},
    'core': {'abs'},
    'rumpf': {'abs'},
    'abdos': {'abs'},
    'addome': {'abs'},
    'addominali': {'abs'},
    'abdomen': {'abs'},
    'abdominales': {'abs'},
    'mage': {'abs'},
    'buik': {'abs'},
    'buikspieren': {'abs'},
    'oblique': {'abs'},
    'obliques': {'abs'},
    'seitliche': {'abs'},
    '腹筋': {'abs'},

    // Legs
    'bein': {'legs', 'quads', 'hamstrings', 'glutes', 'calves'},
    'beine': {'legs', 'quads', 'hamstrings', 'glutes', 'calves'},
    'leg': {'legs', 'quads', 'hamstrings', 'glutes', 'calves'},
    'legs': {'legs', 'quads', 'hamstrings', 'glutes', 'calves'},
    'jambe': {'legs', 'quads', 'hamstrings', 'glutes', 'calves'},
    'jambes': {'legs', 'quads', 'hamstrings', 'glutes', 'calves'},
    'gamba': {'legs', 'quads', 'hamstrings', 'glutes', 'calves'},
    'gambe': {'legs', 'quads', 'hamstrings', 'glutes', 'calves'},
    'pierna': {'legs', 'quads', 'hamstrings', 'glutes', 'calves'},
    'piernas': {'legs', 'quads', 'hamstrings', 'glutes', 'calves'},
    'ben': {'legs', 'quads', 'hamstrings', 'glutes', 'calves'},
    'benen': {'legs', 'quads', 'hamstrings', 'glutes', 'calves'},
    '脚': {'legs', 'quads', 'hamstrings', 'glutes', 'calves'},

    // Quads
    'quad': {'quads', 'legs'},
    'quads': {'quads', 'legs'},
    'quadrizeps': {'quads', 'legs'},
    'quadriceps': {'quads', 'legs'},
    'quadricipiti': {'quads', 'legs'},
    'cuadriceps': {'quads', 'legs'},
    'oberschenkel': {'quads', 'legs'},
    'beinstrecker': {'quads', 'legs'},
    '大腿四頭筋': {'quads', 'legs'},

    // Hamstrings
    'hamstring': {'hamstrings', 'legs'},
    'hamstrings': {'hamstrings', 'legs'},
    'beinbeuger': {'hamstrings', 'legs'},
    'ischio': {'hamstrings', 'legs'},
    'ischios': {'hamstrings', 'legs'},
    'femorali': {'hamstrings', 'legs'},
    'isquiotibiales': {'hamstrings', 'legs'},
    'ハムストリングス': {'hamstrings', 'legs'},

    // Glutes
    'po': {'glutes', 'legs'},
    'popo': {'glutes', 'legs'},
    'gesaess': {'glutes', 'legs'},
    'glute': {'glutes', 'legs'},
    'glutes': {'glutes', 'legs'},
    'gluteus': {'glutes', 'legs'},
    'fessier': {'glutes', 'legs'},
    'fessiers': {'glutes', 'legs'},
    'glutei': {'glutes', 'legs'},
    'gluteo': {'glutes', 'legs'},
    'gluteos': {'glutes', 'legs'},
    'rumpa': {'glutes', 'legs'},
    'saete': {'glutes', 'legs'},
    'billen': {'glutes', 'legs'},
    '臀部': {'glutes', 'legs'},

    // Calves
    'wade': {'calves', 'legs'},
    'waden': {'calves', 'legs'},
    'calf': {'calves', 'legs'},
    'calves': {'calves', 'legs'},
    'mollet': {'calves', 'legs'},
    'mollets': {'calves', 'legs'},
    'polpacci': {'calves', 'legs'},
    'gemelos': {'calves', 'legs'},
    'vader': {'calves', 'legs'},
    'kuiten': {'calves', 'legs'},
    'ふくらはぎ': {'calves', 'legs'},

    // Traps / Neck
    'nacken': {'traps', 'neck', 'back'},
    'trap': {'traps', 'neck', 'back'},
    'traps': {'traps', 'neck', 'back'},
    'trapez': {'traps', 'neck', 'back'},
    'trapezius': {'traps', 'neck', 'back'},
    'neck': {'traps', 'neck', 'back'},
    'hals': {'traps', 'neck'},
    'trapeze': {'traps', 'neck', 'back'},
    'trapezio': {'traps', 'neck', 'back'},

    // Adductors / Abductors
    'adduktor': {'adductors', 'legs'},
    'adduktoren': {'adductors', 'legs'},
    'adductor': {'adductors', 'legs'},
    'adductors': {'adductors', 'legs'},
    'abduktor': {'abductors', 'glutes', 'legs'},
    'abduktoren': {'abductors', 'glutes', 'legs'},
    'abductor': {'abductors', 'glutes', 'legs'},
    'abductors': {'abductors', 'glutes', 'legs'},

    // Cardio
    'cardio': {'cardio'},
    'kardio': {'cardio'},
    'ausdauer': {'cardio'},
    'kondition': {'cardio'},
    'endurance': {'cardio'},
    'laufen': {'cardio'},
    'running': {'cardio'},
  };

  /// Force vector concepts (`push` | `pull` | `static`).
  static const Map<String, Set<String>> forceVectorsByTerm = {
    'pull': {'pull'},
    'pulling': {'pull'},
    'ziehen': {'pull'},
    'zug': {'pull'},
    'zuguebung': {'pull'},
    'zuguebungen': {'pull'},
    'tirage': {'pull'},
    'tirer': {'pull'},
    'tirata': {'pull'},
    'traccion': {'pull'},
    'drag': {'pull'},
    'trekken': {'pull'},
    'push': {'push'},
    'pushing': {'push'},
    'druecken': {'push'},
    'druck': {'push'},
    'druckuebung': {'push'},
    'druckuebungen': {'push'},
    'poussee': {'push'},
    'pousser': {'push'},
    'spinta': {'push'},
    'empuje': {'push'},
    'duwen': {'push'},
    'tryck': {'push'},
    'static': {'static'},
    'statisch': {'static'},
    'isometrisch': {'static'},
    'isometric': {'static'},
    'halten': {'static'},
    'hold': {'static'},
    'statique': {'static'},
    'statico': {'static'},
    'estatico': {'static'},
  };

  /// Movement pattern concepts.
  static const Map<String, Set<String>> movementPatternsByTerm = {
    'hinge': {'hinge', 'hip_extension'},
    'hueftbeuge': {'hinge', 'hip_extension'},
    'hiphinge': {'hinge', 'hip_extension'},
    'squat': {'squat'},
    'squats': {'squat'},
    'kniebeuge': {'squat'},
    'kniebeugen': {'squat'},
    'knaeboej': {'squat'},
    'lunge': {'lunge'},
    'lunges': {'lunge'},
    'ausfallschritt': {'lunge'},
    'ausfallschritte': {'lunge'},
    'utfall': {'lunge'},
    'carry': {'carry'},
    'tragen': {'carry'},
    'farmers': {'carry'},
    'rotation': {'rotation', 'anti_rotation'},
    'rotations': {'rotation', 'anti_rotation'},
    'drehen': {'rotation', 'anti_rotation'},
    'twist': {'rotation', 'anti_rotation'},
    'horizontal': {'horizontal_push', 'horizontal_pull'},
    'vertical': {'vertical_push', 'vertical_pull'},
    'vertikal': {'vertical_push', 'vertical_pull'},
  };

  /// Equipment concepts mapped to catalog `equipment.id` values.
  static const Map<String, Set<String>> equipmentByTerm = {
    'kurzhantel': {'dumbbell'},
    'kurzhanteln': {'dumbbell'},
    'kh': {'dumbbell'},
    'dumbbell': {'dumbbell'},
    'dumbbells': {'dumbbell'},
    'db': {'dumbbell'},
    'hantel': {'dumbbell'},
    'hantlar': {'dumbbell'},
    'haltere': {'dumbbell'},
    'halteres': {'dumbbell'},
    'manubrio': {'dumbbell'},
    'manubri': {'dumbbell'},
    'mancuerna': {'dumbbell'},
    'mancuernas': {'dumbbell'},
    'langhantel': {'barbell'},
    'langhanteln': {'barbell'},
    'lh': {'barbell'},
    'barbell': {'barbell'},
    'bb': {'barbell'},
    'skivstang': {'barbell'},
    'barre': {'barbell'},
    'bilanciere': {'barbell'},
    'barra': {'barbell'},
    'kabel': {'cable'},
    'kabelzug': {'cable'},
    'seilzug': {'cable'},
    'cable': {'cable'},
    'poulie': {'cable'},
    'cavo': {'cable'},
    'polea': {'cable'},
    'maschine': {'machine'},
    'maschinen': {'machine'},
    'geraet': {'machine'},
    'geraete': {'machine'},
    'machine': {'machine'},
    'macchina': {'machine'},
    'maquina': {'machine'},
    'maskin': {'machine'},
    'koerpergewicht': {'bodyweight'},
    'eigengewicht': {'bodyweight'},
    'bodyweight': {'bodyweight'},
    'bw': {'bodyweight'},
    'calisthenics': {'bodyweight'},
    'kroppsvikt': {'bodyweight'},
    'poidsducorps': {'bodyweight'},
    'corpolibero': {'bodyweight'},
    'pesocorporal': {'bodyweight'},
    'kettlebell': {'kettlebell'},
    'kettlebells': {'kettlebell'},
    'kb': {'kettlebell'},
    'kugelhantel': {'kettlebell'},
    'band': {'resistance_band', 'band'},
    'baender': {'resistance_band', 'band'},
    'widerstandsband': {'resistance_band', 'band'},
    'theraband': {'resistance_band', 'band'},
    'resistance': {'resistance_band', 'band'},
    'elastique': {'resistance_band', 'band'},
    'elastico': {'resistance_band', 'band'},
    'sz': {'ez_bar'},
    'szstange': {'ez_bar'},
    'ez': {'ez_bar'},
    'ezbar': {'ez_bar'},
    'smith': {'smith_machine'},
    'multipresse': {'smith_machine'},
    'klimmzugstange': {'pull_up_bar', 'pullup_bar'},
    'pullupbar': {'pull_up_bar', 'pullup_bar'},
    'trx': {'suspension_trainer', 'trx'},
    'schlingentrainer': {'suspension_trainer', 'trx'},
    'suspension': {'suspension_trainer', 'trx'},
    'medizinball': {'medicine_ball'},
    'medball': {'medicine_ball'},
    'medicineball': {'medicine_ball'},
  };

  /// Mechanic concepts (`compound` | `isolation`).
  static const Map<String, Set<String>> mechanicsByTerm = {
    'compound': {'compound'},
    'grunduebung': {'compound'},
    'grunduebungen': {'compound'},
    'mehrgelenk': {'compound'},
    'mehrgelenkig': {'compound'},
    'verbunduebung': {'compound'},
    'basoeving': {'compound'},
    'isolation': {'isolation'},
    'isolationsuebung': {'isolation'},
    'isolationsuebungen': {'isolation'},
    'eingelenk': {'isolation'},
    'isolering': {'isolation'},
  };

  /// Laterality concepts (`bilateral` | `unilateral` | `alternating`).
  static const Map<String, Set<String>> lateralitiesByTerm = {
    'unilateral': {'unilateral'},
    'einarmig': {'unilateral'},
    'einbeinig': {'unilateral'},
    'einseitig': {'unilateral'},
    'single': {'unilateral'},
    'onearm': {'unilateral'},
    'oneleg': {'unilateral'},
    'ensidig': {'unilateral'},
    'bilateral': {'bilateral'},
    'beidarmig': {'bilateral'},
    'beidbeinig': {'bilateral'},
    'beidseitig': {'bilateral'},
    'alternating': {'alternating'},
    'abwechselnd': {'alternating'},
    'alternierend': {'alternating'},
  };

  /// Difficulty concepts (`beginner` | `intermediate` | `advanced`).
  static const Map<String, Set<String>> difficultiesByTerm = {
    'beginner': {'beginner'},
    'anfaenger': {'beginner'},
    'leicht': {'beginner'},
    'einfach': {'beginner'},
    'debutant': {'beginner'},
    'principiante': {'beginner'},
    'nyboerjare': {'beginner'},
    'intermediate': {'intermediate'},
    'fortgeschritten': {'intermediate'},
    'mittel': {'intermediate'},
    'intermediaire': {'intermediate'},
    'intermedio': {'intermediate'},
    'advanced': {'advanced'},
    'profi': {'advanced'},
    'schwer': {'advanced'},
    'fortgeschrittene': {'advanced'},
    'avance': {'advanced'},
    'avanzato': {'advanced'},
    'avanzado': {'advanced'},
    'avancerad': {'advanced'},
  };

  /// Usage tag concepts.
  static const Map<String, Set<String>> usageTagsByTerm = {
    'warmup': {'warmup'},
    'aufwaermen': {'warmup'},
    'warm': {'warmup'},
    'cooldown': {'cooldown'},
    'abwaermen': {'cooldown'},
    'activation': {'activation'},
    'aktivierung': {'activation'},
    'mainlift': {'main_lift'},
    'hauptuebung': {'main_lift'},
    'accessory': {'accessory'},
    'assistenz': {'accessory'},
    'ergaenzung': {'accessory'},
    'conditioning': {'conditioning'},
    'kondition': {'conditioning'},
    'finisher': {'finisher'},
    'prehab': {'prehab'},
    'reha': {'prehab'},
    'rehab': {'prehab'},
  };

  /// Modality concepts (`strength` | `cardio` | `plyometric` | `mobility` | `stretch`).
  static const Map<String, Set<String>> modalitiesByTerm = {
    'stretch': {'stretch'},
    'stretching': {'stretch'},
    'dehnen': {'stretch'},
    'dehnung': {'stretch'},
    'etirement': {'stretch'},
    'mobility': {'mobility'},
    'mobilitaet': {'mobility'},
    'beweglichkeit': {'mobility'},
    'plyo': {'plyometric'},
    'plyometric': {'plyometric'},
    'plyometrisch': {'plyometric'},
    'sprung': {'plyometric'},
    'cardio': {'cardio'},
    'kardio': {'cardio'},
    'ausdauer': {'cardio'},
    'strength': {'strength'},
    'kraft': {'strength'},
  };

  /// Exercise name synonyms (all keys and values are already normalized).
  static const Map<String, List<String>> exerciseSynonyms = {
    // Squat variations
    'squat': ['squats', 'kniebeuge', 'kniebeugen'],
    'squats': ['squat', 'kniebeuge', 'kniebeugen'],
    'kniebeuge': ['kniebeugen', 'squat', 'squats'],
    'kniebeugen': ['kniebeuge', 'squat', 'squats'],

    // Deadlift variations
    'deadlift': ['deadlifts', 'kreuzheben'],
    'deadlifts': ['deadlift', 'kreuzheben'],
    'kreuzheben': ['deadlift', 'deadlifts'],
    'rdl': ['romanian deadlift', 'rumaenisches kreuzheben'],
    'romanian': ['rumaenisch', 'rumaenisches', 'rdl'],
    'rumaenisch': ['romanian', 'rdl'],
    'rumaenisches': ['romanian', 'rdl'],

    // Bench press variations
    'bankdruecken': ['bench press', 'benchpress'],
    'benchpress': ['bench press', 'bankdruecken'],

    // Overhead / Shoulder press
    'ohp': ['overhead press', 'military press', 'schulterdruecken'],
    'overheadpress': ['overhead press', 'ohp', 'schulterdruecken'],
    'schulterdruecken': ['overhead press', 'military press', 'ohp'],
    'ueberkopfdruecken': ['overhead press', 'schulterdruecken', 'ohp'],
    'schulterpresse': ['schulterdruecken', 'overhead press'],
    'brustpresse': ['chest press', 'bankdruecken'],

    // Pull-up / Chin-up variations
    'klimmzug': ['klimmzuege', 'pullup', 'pullups', 'pull up', 'chinup', 'chinups'],
    'klimmzuege': ['klimmzug', 'pullup', 'pullups', 'pull up', 'chinup', 'chinups'],
    'pullup': ['pullups', 'pull up', 'klimmzug', 'klimmzuege'],
    'pullups': ['pullup', 'pull up', 'klimmzug', 'klimmzuege'],
    'chinup': ['chinups', 'chin up', 'klimmzug', 'klimmzuege'],
    'chinups': ['chinup', 'chin up', 'klimmzug', 'klimmzuege'],

    // Push-up variations
    'pushup': ['pushups', 'push up', 'liegestuetz', 'liegestuetze'],
    'pushups': ['pushup', 'push up', 'liegestuetz', 'liegestuetze'],
    'liegestuetz': ['liegestuetze', 'pushup', 'pushups', 'push up'],
    'liegestuetze': ['liegestuetz', 'pushup', 'pushups', 'push up'],

    // Dips
    'dips': ['dip'],
    'dip': ['dips'],

    // Flyes
    'fliegende': ['fly', 'flyes', 'butterfly', 'cable fly'],
    'fly': ['fliegende', 'flyes', 'butterfly'],
    'flyes': ['fliegende', 'fly', 'butterfly'],
    'butterfly': ['fliegende', 'fly', 'flyes', 'pec deck'],

    // Lunges
    'lunge': ['lunges', 'ausfallschritt', 'ausfallschritte'],
    'lunges': ['lunge', 'ausfallschritt', 'ausfallschritte'],
    'ausfallschritt': ['ausfallschritte', 'lunge', 'lunges'],
    'ausfallschritte': ['ausfallschritt', 'lunge', 'lunges'],

    // Rows
    'rudern': ['row', 'rows', 'rowing'],
    'row': ['rows', 'rudern'],
    'rows': ['row', 'rudern'],
    'rowing': ['rudern', 'row'],

    // Curls
    'curl': ['curls', 'beugen'],
    'curls': ['curl'],
    'bizepscurl': ['bizeps curl', 'bicep curl', 'biceps curl', 'curl'],
    'bizepscurls': ['bizeps curls', 'bicep curls', 'biceps curls', 'curls'],
    'bicep': ['bizeps', 'biceps'],
    'biceps': ['bizeps', 'bicep'],
    'bizeps': ['bicep', 'biceps'],

    // Triceps
    'tricep': ['trizeps', 'triceps'],
    'triceps': ['trizeps', 'tricep'],
    'trizeps': ['tricep', 'triceps'],
    'trizepsdruecken': [
      'seildruecken',
      'triceps extension',
      'tricep extension',
      'pushdown',
      'triceps pushdown',
    ],
    'pushdown': ['trizepsdruecken', 'triceps pushdown', 'triceps extension'],

    // Legs / Glutes / Back extensions
    'beinstrecken': ['beinstrecker', 'leg extension', 'leg extensions'],
    'beinstrecker': ['beinstrecken', 'leg extension', 'leg extensions'],
    'legextension': ['leg extension', 'leg extensions', 'beinstrecker', 'beinstrecken'],
    'legextensions': ['leg extension', 'leg extensions', 'beinstrecker', 'beinstrecken'],
    'beinbeugen': ['beinbeuger', 'leg curl', 'leg curls'],
    'beinbeuger': ['beinbeugen', 'leg curl', 'leg curls'],
    'legcurl': ['leg curl', 'leg curls', 'beinbeuger', 'beinbeugen'],
    'legcurls': ['leg curl', 'leg curls', 'beinbeuger', 'beinbeugen'],
    'hipthrust': ['hip thrust', 'hueftheben', 'glute bridge'],
    'hueftheben': ['hip thrust', 'glute bridge'],
    'hyperextension': ['hyperextensions', 'rueckenstrecker', 'back extension'],
    'rueckenstrecker': ['hyperextension', 'back extension'],

    // Calves
    'wadenheben': ['wadendruecken', 'calf raise', 'calf raises'],
    'wadendruecken': ['wadenheben', 'calf raise', 'calf raises'],
    'calfraise': ['calf raise', 'calf raises', 'wadenheben', 'wadendruecken'],
    'calfraises': ['calf raise', 'calf raises', 'wadenheben', 'wadendruecken'],
    'calf': ['calves', 'waden'],
    'calves': ['calf', 'waden'],
    'waden': ['calf', 'calves'],

    // Lateral raise / Face pull / Shrugs
    'seitheben': ['seitenheben', 'lateral raise', 'lateral raises'],
    'seitenheben': ['seitheben', 'lateral raise', 'lateral raises'],
    'lateralraise': ['lateral raise', 'lateral raises', 'seitheben'],
    'lateralraises': ['lateral raise', 'lateral raises', 'seitheben'],
    'facepull': ['face pull', 'facepulls', 'face pulls'],
    'facepulls': ['face pull', 'facepull', 'face pulls'],
    'shrug': ['shrugs', 'nackenziehen', 'schulterheben'],
    'shrugs': ['shrug', 'nackenziehen', 'schulterheben'],
    'nackenziehen': ['shrugs', 'shrug', 'schulterheben'],
    'schulterheben': ['shrugs', 'shrug', 'nackenziehen'],

    // Core
    'plank': ['unterarmstuetz', 'planks'],
    'unterarmstuetz': ['plank'],
    'crunch': ['crunches', 'bauchpresse', 'situp', 'situps'],
    'crunches': ['crunch', 'bauchpresse', 'situp', 'situps'],
    'situp': ['situps', 'sit up', 'crunch', 'crunches'],
    'situps': ['situp', 'sit up', 'crunch', 'crunches'],

    // Lat pulldown
    'latzug': ['lat', 'pulldown', 'lat pulldown', 'latzugmaschine'],
    'pulldown': ['latzug', 'lat pulldown'],
    'latpulldown': ['lat pulldown', 'latzug'],

    // Equipment abbreviations
    'kurzhantel': ['kh', 'dumbbell'],
    'kh': ['kurzhantel', 'dumbbell'],
    'langhantel': ['lh', 'barbell'],
    'lh': ['langhantel', 'barbell'],
    'kabelzug': ['kabel', 'cable'],
    'kabel': ['kabelzug', 'cable'],

    // Hip abduction/adduction
    'abduktion': ['abduktoren', 'abductor', 'abductors'],
    'adduktion': ['adduktoren', 'adductor', 'adductors'],
    'hueftabduktion': ['abduktoren', 'abduktion', 'abductor'],
    'hueftadduktion': ['adduktoren', 'adduktion', 'adductor'],

    // Cardio
    'radfahren': ['fahrrad', 'cycling', 'bike'],
    'fahrrad': ['radfahren', 'cycling', 'bike'],

    // Swedish (sv) -> English / canonical synonyms
    'baenkpress': ['bench press', 'benchpress'],
    'knaeboej': ['squat', 'squats'],
    'marklyft': ['deadlift', 'deadlifts'],
    'axelpress': ['overhead press', 'shoulder press', 'military press', 'ohp'],
    'militaerpress': ['military press', 'overhead press', 'axelpress', 'ohp'],
    'chins': ['chinup', 'chinups', 'chin up', 'pullup', 'pullups'],
    'raeckhaev': ['pullup', 'pullups', 'pull up', 'chins'],
    'armhaevningar': ['armhaevning', 'pushup', 'pushups', 'push up'],
    'armhaevning': ['armhaevningar', 'pushup', 'pushups', 'push up'],
    'utfall': ['lunge', 'lunges'],
    'rodd': ['row', 'rows', 'rowing'],
    'bicepscurl': ['bicep curl', 'biceps curl', 'curl'],
    'benspark': ['leg extension', 'leg extensions'],
    'laarcurl': ['leg curl', 'leg curls'],
    'vadpress': ['vadhaev', 'vadhaevning', 'calf raise', 'calf raises'],
    'vadhaev': ['vadpress', 'calf raise', 'calf raises'],
    'vadhaevning': ['vadpress', 'calf raise', 'calf raises'],
    'sidolyft': ['lateral raise', 'lateral raises'],
    'latsdrag': ['lat pulldown', 'pulldown', 'lat'],
    'hantel': ['hantlar', 'dumbbell'],
    'hantlar': ['hantel', 'dumbbell'],
    'skivstaang': ['barbell'],
    'kroppsvikt': ['bodyweight'],
  };

  /// All normalized concept keywords used as a fuzzy-matching vocabulary for
  /// typo tolerance on semantic terms (e.g. `brsut` -> `brust`, `kuzhantel`).
  static final Set<String> allConceptKeys = <String>{
    ...muscleGroupsByTerm.keys,
    ...forceVectorsByTerm.keys,
    ...movementPatternsByTerm.keys,
    ...equipmentByTerm.keys,
    ...mechanicsByTerm.keys,
    ...lateralitiesByTerm.keys,
    ...difficultiesByTerm.keys,
    ...usageTagsByTerm.keys,
    ...modalitiesByTerm.keys,
  };
}
