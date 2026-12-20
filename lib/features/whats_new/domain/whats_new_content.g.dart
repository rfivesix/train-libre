// GENERATED FILE - DO NOT EDIT BY HAND.
//
// Source:    metadata/whats_new/<locale>.md
// Generator: script/build_whats_new.py
//
// Add a new release by editing the Markdown files, then run:
//   python3 script/build_whats_new.py --write --sync-store

import 'package:flutter_lucide/flutter_lucide.dart';

import 'whats_new_release.dart';

/// User-facing release notes per app language code.
///
/// Languages without their own translation fall back to [kWhatsNewFallbackLanguage].
const Map<String, List<WhatsNewRelease>> kWhatsNewContent = {
  'en': <WhatsNewRelease>[
    WhatsNewRelease(
      version: '1.8.0-beta.3',
      releasedOn: '',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.heart,
          title: 'Wellbeing in your diary',
          body: 'Log symptoms, digestion, hunger, energy and sleep quality. Mark when a symptom ends and look back at your history.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.circle_check,
          title: 'Supplement Tracker',
          body: 'Build your own list, choose days or intervals and log each intake in your diary.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Faster food and drink logging',
          body: 'Start with your last portion or pick a drink size. Check the calories before you save.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'More flexible workouts',
          body: 'Save a training template, organize routines in folders and swap exercises mid-workout without losing your sets. Train Libre now matches exercises automatically when you import workouts from Hevy, Strong or a spreadsheet. You only need to review unclear matches.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bell,
          title: 'Diary reminders',
          body: 'Choose reminders for water, missing food entries, weigh-ins and protein. Set quiet hours to pause them.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.7.1',
      releasedOn: '',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Statistics and progress analysis',
          body: 'The overview shows your key metrics and training days at a glance. Redesigned views help you track nutrition, progress and personal records in detail.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Live workouts and set management',
          body: 'See which sets are complete and which are still planned for each muscle group. Drag to reorder sets, display your estimated one-rep max if you like, and celebrate new records with animation and haptic feedback.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.moon,
          title: 'Sleep analysis and heart rate',
          body: 'The new sleep overview shows sleep duration, sleep stages and heart rate. Your resting heart rate from Apple Health or Health Connect appears in the Diary and Statistics. Apple Health also provides heart rate variability.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Customizable Liquid Glass appearance',
          body: 'Use the slider to adjust the glass appearance and see the result in the preview. Refined transitions make switching between views smoother.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.shield,
          title: 'Improved performance and reliability',
          body: 'The Statistics overview scrolls more smoothly, workout days display correctly around daylight saving time changes, and step counting and rest timers have been improved.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.7.0',
      releasedOn: '2026-11-03',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Meet the new AI chat',
          body: 'Ask about nutrition and training. It can create training plans, routines, and recipes as drafts. Personal data is shared only with your permission, and you review suggestions before applying them.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Hello, Spain! Hello, the Netherlands!',
          body: 'Train Libre and its exercise catalog are now available in Spanish and Dutch. The BLS and exercise catalogs also include translated names. Open Food Facts adds catalogs for the Netherlands, Spain, and Australia.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: 'Improved meal recognition',
          body: 'Meals are captured more reliably and much faster. AI can now recognize and log drinks and caffeine too.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Sync nutrition with Health',
          body: 'Import and export calories and macronutrients with Apple Health and Health Connect. Workouts are not synchronized.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'More personalization',
          body: 'Set a custom accent color and choose which cards appear in the Statistics hub.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.6.0',
      releasedOn: '2026-10-20',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: 'Better AI meal capture',
          body: 'Meal analysis is faster and food matching is more reliable. On supported iPhones, Apple Intelligence can analyse meals on the device; you can still use your own API key with another provider. Review and edit every suggestion before saving.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'More detailed food data',
          body: 'Download the BLS 4.0 catalog for translated generic food names and nutrient details, including micronutrients. Search it offline after download; branded products remain available through Open Food Facts.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Bring your training history',
          body: 'Import workouts from Hevy, Strong, or CSV with a preview that flags duplicates and invalid dates. Find exercises you have trained before, and keep notes for an exercise, a routine, or a single workout.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.rocket,
          title: 'Share and reuse your content',
          body: 'Share routines, plans, and recipes by link, text, or JSON; export completed workouts as text or JSON. Preview supported imports before adding them. Log saved recipes by serving or cooked weight.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Clearer insights and smoother everyday use',
          body: 'Customise your Statistics overview, explore nutrition and recovery insights, and find health import and export settings in one place. This update also improves backup restoration, accessibility, and small-screen layouts.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.5.0',
      releasedOn: '2026-10-07',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Goals that adapt with you',
          body: 'Set a long-term weight goal with a real starting measurement, follow your trajectory, and review your progress in calm weekly check-ins. New calorie and macro recommendations remain proposals until you choose to apply them.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Custom workout plans & flexible sequences',
          body: 'Arrange saved routines as a weekly schedule or a flexible 1–14 day sequence, include rest days, set optional reminders, and start due sessions directly from the Diary without any catch-up pressure.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Tailored training experience levels',
          body: 'Choose your experience level (Beginner, Advanced, Pro) in Settings or onboarding. Muscle group breakdowns, RIR (reps in reserve), and workout views adapt to match your training background.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.timer,
          title: 'Set timer & redesigned Workout home',
          body: 'Start and pause timed sets directly during your workout or from your Lock Screen Live Activity. The refreshed Workout tab brings your active plan, routines, and history together in one place.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Smoothed weight trends & new analytics',
          body: 'Metabolic trend smoothing with a subtle check-in ghost line reveals your true weight direction across the app and home widgets, complemented by macro analytics and Apple Health / Health Connect measurement imports.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.4.1',
      releasedOn: '2026-09-14',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Smarter Muscle Recovery',
          body: 'Recovery tracking now uses a time-decaying residual-load model for every single set. Muscle rows show readiness and remaining recovery hours at a glance, and tapping any card reveals detailed session dose and forecast insights.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.mic,
          title: 'Streamlined Voice Dictation',
          body: 'The transcript now sits at the top for natural reading while dictating, with the recording button moved to the bottom for comfortable thumb ergonomics. Smooth color transitions guide you from recording to processing.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Cleaner Meal Capture',
          body: 'Newly captured AI meals now open with compact ingredient cards and instant meal-type selection (breakfast, lunch, dinner, snack) right from the review screen.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bug,
          title: 'Visual Polish & Stability',
          body: 'Fixed a rendering glitch with the readiness scale background in muscle cards and improved overall app stability.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.4.0',
      releasedOn: '2026-09-11',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Browse your diary by date',
          body: 'A new, scrollable day strip lets you jump between nearby days in one tap. The calendar opens directly when you choose a date in the Diary.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Smarter next-set suggestions',
          body: 'When you enable training suggestions in Settings, Train Libre can prefill the next working set with a weight based on your recent performance. You can always change it before logging.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.heart,
          title: 'Recovery where you train',
          body: 'Muscle Recovery is now at the top of the Workout tab. Muscle Group Analytics also shows your movement patterns alongside muscle coverage and frequency.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Muscle groups at a glance',
          body: 'The analysis now offers a complete overview of every muscle group and movement pattern, a permanent distribution heatmap, and weekly or total working-set values.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'A clearer view of training and records',
          body: 'Training Rhythm presents your workouts, streak and calendar more clearly. New personal bests now appear in a progress feed with a record overview.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.3.0',
      releasedOn: '2026-09-07',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Supersets',
          body: 'Join exercises in your routines into supersets, trisets or larger groups. During a workout you alternate between them round by round, and the rest timer only starts after the last exercise of a round.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.timer,
          title: 'The right fields for every exercise',
          body: 'Log hold time for planks, reps and optional added weight for pull-ups, and assistance for assisted exercises. Previous workout values and charts adapt too.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'A reworked exercise catalog',
          body: 'The catalog now uses OpenExerciseDB, with more detailed information about muscles and movements and names in your app language. Filter by equipment, difficulty and other details, including while building your routines.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Log weight from your diary',
          body: 'Record your weight in the new card below Supplements, with a smooth ruler in kilograms or pounds. Your measurement history opens from the same place.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'A clearer picture of your progress',
          body: 'Training volume and strength records for bodyweight exercises now account for your logged body weight, added weight increases the load and assistance reduces it. Stretching and mobility exercises no longer count as strength sets.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.2.1',
      releasedOn: '2026-09-01',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Improved macronutrient recommendations',
          body: 'The adaptive nutrition calculation now distributes fats and carbohydrates in a more balanced way based on your body weight and goal.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bug,
          title: 'Bug fixes',
          body: 'Fixed minor issues with caffeine logging in the diary and resolved visual glitches during card transitions and animations.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.2.0',
      releasedOn: '2026-08-30',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: 'Log a meal from a photo',
          body: 'Point the camera at your plate and the AI turns it into individual foods with amounts, calories and macros - all correctable before you save. Packaged products are recognised by barcode in the very same view, iPhones with LiDAR capture depth scale to assist portion estimation, and the microphone button lets you add what a photo cannot show.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'A clearer diary',
          body: 'A scanned meal stays one entry with its photo and unfolds into its ingredients. Entries are sorted by calories, largest first.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'More from your training',
          body: 'Keep up to 4 photos per workout, and the bar above the tab bar always shows whether you are working or resting and which exercise comes next. Tapping it grows the workout out of the bar.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.cloud,
          title: 'Your photos in the iCloud backup',
          body: 'The automatic backup now carries the photos of your meals and workouts. Restoring no longer needs a restart and keeps the previous backup as a spare copy.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Smoother to use',
          body: 'Cards grow into full screen instead of switching abruptly, numbers count themselves up, and removed exercises fold away gently instead of popping out.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.1.1',
      releasedOn: '2026-08-12',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Home screen widgets on Android',
          body: 'The widget family has arrived on Android - your last workout with its muscle map, muscle recovery, your steps of the last 7 days, body measurements, today\'s nutrition and quick actions. Add them from your launcher\'s widget picker; nutrition, measurements and quick actions can be reconfigured at any time.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Your running workout in the notification shade',
          body: 'A workout in progress now sits in your notifications with its rest countdown, and on Android 16 it becomes a Live Update with a chip in the status bar. Tick off a set, add or drop 15 seconds and skip the rest right there, without opening the app.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.zap,
          title: 'Quick Settings tiles',
          body: 'All seven quick actions - barcode scanner, AI meal capture, start workout, add water, log a supplement, add a measurement and add food - are now available as tiles in your Quick Settings panel.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.1.0',
      releasedOn: '2026-08-12',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Live Activity & Dynamic Island',
          body: 'Follow your running workout straight from the Lock Screen and the Dynamic Island - current exercise, set, weight and rest countdown, without unlocking your phone. Skip or extend the rest timer right there.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Home & Lock Screen Widgets',
          body: 'New widgets for your last workout, muscle recovery, 7-day steps, body measurements and today\'s nutrition. Add them to the Home Screen or the Lock Screen and see your numbers at a glance.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.mic,
          title: 'Siri, Shortcuts & Action Button',
          body: 'Barcode scanner, AI meal capture, start workout, add water, log a supplement, add a measurement and add food are now available as Shortcuts, Control Center buttons and Action Button mappings.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.zap,
          title: 'Faster catalog updates',
          body: 'The database update screen no longer stalls near the end - the slow step behind it now takes milliseconds instead of about 20 seconds.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Straight to your next set',
          body: 'Opening a running workout now scrolls directly to the exercise with the next open set.',
        ),
      ],
    ),
  ],
  'de': <WhatsNewRelease>[
    WhatsNewRelease(
      version: '1.8.0-beta.3',
      releasedOn: '',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.heart,
          title: 'Befinden im Tagebuch',
          body: 'Halte Beschwerden, Verdauung, Hunger, Energie und Schlafqualität fest. Trag ein, wann eine Beschwerde endet, und sieh dir den Verlauf an.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.circle_check,
          title: 'Supplement-Tracker',
          body: 'Stell deine Liste zusammen, wähle Wochentage oder feste Intervalle und protokolliere jede Einnahme im Tagebuch.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Essen und Getränke schneller erfassen',
          body: 'Übernimm die letzte Portion oder wähle eine Getränkemenge. Die Kalorien siehst du schon vor dem Speichern.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Flexibler trainieren',
          body: 'Speichere Trainingsvorlagen, sortiere Routinen in Ordner und tausche im Training Übungen aus. Deine Sätze bleiben erhalten. Beim Import aus Hevy, Strong oder einer Tabelle ordnet Train Libre Übungen automatisch zu. Nur unklare Treffer musst du prüfen.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bell,
          title: 'Erinnerungen fürs Tagebuch',
          body: 'Wähle Erinnerungen für Wasser, fehlende Essenseinträge, Gewicht und Proteinziel. Lege selbst fest, wann du Ruhe haben möchtest.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.7.1',
      releasedOn: '',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Statistiken und Fortschrittsanalyse',
          body: 'Die Übersicht zeigt deine wichtigsten Kennzahlen und Trainingstage auf einen Blick. Überarbeitete Ansichten helfen dir, Ernährung, Fortschritt und persönliche Bestleistungen im Detail zu verfolgen.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Live-Workout und Satzverwaltung',
          body: 'Sieh, welche Sätze pro Muskelgruppe erledigt sind und welche noch anstehen. Sortiere Sätze per Ziehen, blende auf Wunsch dein geschätztes Maximalgewicht für eine Wiederholung ein und feiere neue Rekorde mit Animation und haptischem Feedback.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.moon,
          title: 'Schlafanalyse und Herzfrequenz',
          body: 'Die neue Schlafübersicht zeigt Schlafdauer, Schlafphasen und Herzfrequenz. Dein Ruhepuls aus Apple Health oder Health Connect erscheint im Tagebuch und in der Statistik. Mit Apple Health siehst du zusätzlich deine Herzfrequenzvariabilität.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Anpassbare Liquid-Glass-Darstellung',
          body: 'Passe die Glasdarstellung mit einem Regler an und sieh das Ergebnis direkt in der Vorschau. Überarbeitete Übergänge machen den Wechsel zwischen Ansichten flüssiger.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.shield,
          title: 'Verbesserte Leistung und Zuverlässigkeit',
          body: 'Die Statistikübersicht scrollt flüssiger, Trainingstage erscheinen auch rund um die Zeitumstellung korrekt, und Schrittzählung sowie Pausentimer wurden verbessert.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.7.0',
      releasedOn: '2026-11-03',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Ein neuer KI-Chat',
          body: 'Stelle Fragen zu Ernährung und Training. Der Chat kann direkt Trainingspläne, Routinen und Rezepte als Entwurf erstellen. Persönliche Daten werden erst nach deiner Zustimmung freigegeben; Vorschläge prüfst du, bevor du sie übernimmst.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Hallo, Spanien! Hallo, Niederlande!',
          body: 'Train Libre und der Trainingskatalog sind jetzt auf Spanisch und Niederländisch verfügbar. Auch Namen im BLS- und Trainingskatalog sind übersetzt. Open Food Facts bietet zusätzliche Kataloge für die Niederlande, Spanien und Australien.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: 'Verbesserte Mahlzeitenerkennung',
          body: 'Mahlzeiten werden zuverlässiger und deutlich schneller erfasst. Jetzt erkennt und speichert die KI auch Getränke und Koffein.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Ernährung mit Health synchronisieren',
          body: 'Kalorien und Makronährstoffe können mit Apple Health und Health Connect importiert und exportiert werden. Workouts werden dabei nicht synchronisiert.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Mehr Personalisierung',
          body: 'Lege eine eigene Akzentfarbe fest und wähle selbst, welche Karten im Statistik-Hub angezeigt werden.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.6.0',
      releasedOn: '2026-10-20',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: 'Verbesserte KI-Mahlzeitenerfassung',
          body: 'Die Analyse ist schneller und findet passende Lebensmittel zuverlässiger. Auf unterstützten iPhones kannst du Apple Intelligence direkt auf dem Gerät nutzen oder weiterhin einen Anbieter mit eigenem API-Schlüssel verbinden. Jeden Vorschlag kannst du vor dem Speichern prüfen und ändern.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Mehr Details zu Lebensmitteln',
          body: 'Lade den BLS-4.0-Katalog mit übersetzten Namen für generische Lebensmittel und Nährwerten einschließlich Mikronährstoffen herunter. Danach kannst du ihn offline durchsuchen; Markenprodukte findest du weiter über Open Food Facts.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Trainingsverlauf übernehmen',
          body: 'Importiere Workouts aus Hevy, Strong oder CSV. Die Vorschau zeigt mögliche Duplikate und ungültige Datumsangaben. Finde bereits trainierte Übungen leichter und hinterlege Notizen zu Übungen, Routinen oder einzelnen Workouts.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.rocket,
          title: 'Inhalte teilen und wiederverwenden',
          body: 'Teile Routinen, Pläne und Rezepte per Link, Text oder JSON; exportiere abgeschlossene Workouts als Text oder JSON. Prüfe unterstützte Importe vor dem Übernehmen. Gespeicherte Rezepte kannst du nach Portionen oder gekochtem Gewicht erfassen.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Mehr Überblick und Feinschliff',
          body: 'Gestalte deine Statistikübersicht selbst, entdecke Ernährungs- und Regenerationsanalysen und finde Gesundheitsimporte und -exporte an einem Ort. Dazu kommen Verbesserungen bei der Backup-Wiederherstellung, Bedienungshilfen und Darstellung auf kleinen Bildschirmen.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.5.0',
      releasedOn: '2026-10-07',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Ziele, die sich mit dir weiterentwickeln',
          body: 'Lege ein langfristiges Gewichtsziel mit echter Startmessung fest, verfolge deinen Zielpfad und ordne deinen Fortschritt in ruhigen wöchentlichen Rückblicken ein. Neue Kalorien- und Makroempfehlungen bleiben Vorschläge, bis du sie selbst anwendest.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Eigene Trainingspläne & flexible Sequenzen',
          body: 'Ordne gespeicherte Routinen als Wochenplan oder flexible Abfolge von 1–14 Tagen an, plane Ruhetage ein, erhalte optionale Erinnerungen und starte anstehende Einheiten direkt aus dem Tagebuch – ganz ohne Nachholdruck.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Dein Trainingslevel nach Maß',
          body: 'Wähle in den Einstellungen oder beim Start dein Erfahrungslevel (Einsteiger, Fortgeschritten, Profi). Die Detailtiefe bei Muskelgruppen, RIR (Wiederholungen in Reserve) und Trainingsansichten passt sich passend an dein Niveau an.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.timer,
          title: 'Satz-Timer & aufgeräumter Workout-Tab',
          body: 'Starte und stoppe Satz-Timer direkt im Live-Workout oder bequem über die Live-Aktivität auf dem Sperrbildschirm. Der neu gestaltete Workout-Tab bündelt deinen aktiven Plan, Routinen und Verlauf an einem zentralen Ort.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Geglättete Gewichtstrends & neue Analysen',
          body: 'Die metabolische Trendglättung mit dezenter Messpunkt-Linie zeigt deinen wahren Gewichtsverlauf in App und Widgets. Ergänzt durch neue Makro-Statistiken sowie nahtlosen Messungs-Import aus Apple Health und Health Connect.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.4.1',
      releasedOn: '2026-09-14',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Präzisere Muskelregeneration',
          body: 'Die Regenerationsanzeige nutzt jetzt ein zeitdynamisches Belastungsmodell für jeden einzelnen Satz. Die Muskelkarten zeigen Bereitschaft und verbleibende Erholungszeit noch übersichtlicher; ein Tipp öffnet detaillierte Einblicke zu Belastungsdosis und Prognose.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.mic,
          title: 'Komfortablere Spracheingabe',
          body: 'Das Diktatfeld sitzt nun ergonomisch oben, während der Aufnahme-Button bequem mit dem Daumen erreichbar ist. Ein flüssiger Farbwechsel von Aufnahme-Rot zu Verarbeitungs-Grün signalisiert den Status.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Aufgeräumte Mahlzeiten-Vorschau',
          body: 'Neu erkannte KI-Mahlzeiten präsentieren sich mit kompakten Zutatenkarten und direktem Zugriff auf die Mahlzeiten-Kategorie (Frühstück, Mittag, Abendessen, Snack), bevor du sie speicherst.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bug,
          title: 'Fehlerbehebungen & Feinschliff',
          body: 'Ein Darstellungsfehler der Farbskala in den Muskelkarten wurde behoben und die allgemeine Stabilität weiter optimiert.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.4.0',
      releasedOn: '2026-09-11',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Tagebuch nach Datum durchsuchen',
          body: 'Über eine neue, horizontal scrollbare Tagesleiste wechselst du mit einem Tipp zu nahegelegenen Tagen. Wenn du im Tagebuch ein Datum auswählst, öffnet sich direkt der Kalender.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Intelligentere Vorschläge für den nächsten Satz',
          body: 'Aktivierst du Trainingsvorschläge in den Einstellungen, kann Train Libre das Gewicht für den nächsten Arbeitssatz anhand deiner letzten Leistung vorausfüllen. Vor dem Speichern kannst du es jederzeit ändern.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.heart,
          title: 'Regeneration dort, wo du trainierst',
          body: 'Die Muskelregeneration steht jetzt ganz oben im Workout-Tab. Die Muskelgruppen-Analyse zeigt neben Muskelabdeckung und Häufigkeit auch deine Bewegungsmuster.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Muskelgruppen auf einen Blick',
          body: 'Die Analyse bietet jetzt eine vollständige Übersicht aller Muskelgruppen und Bewegungsmuster, eine permanente Verteilungs-Heatmap sowie Wochen- und Gesamtwerte für Arbeitssätze.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Training und Rekorde klarer verstehen',
          body: 'Trainingsrhythmus zeigt dir verständlich deine Einheiten, Serie und den Kalender. Deine neuen Bestleistungen erscheinen als Feed mit Fortschritt und Rekordübersicht.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.3.0',
      releasedOn: '2026-09-07',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Supersätze',
          body: 'Verbinde Übungen in deinen Trainingsplänen zu Supersätzen, Trisätzen oder größeren Gruppen. Im Training wechselst du rundenweise zwischen ihnen, und die Pause startet erst nach der letzten Übung einer Runde.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.timer,
          title: 'Für jede Übung die passenden Felder',
          body: 'Bei Planks erfasst du die Haltezeit, bei Klimmzügen Wiederholungen und optionales Zusatzgewicht, bei unterstützten Übungen die Unterstützung. Auch die Werte vom letzten Training und die Diagramme passen sich an.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Überarbeiteter Übungskatalog',
          body: 'Der Katalog basiert jetzt auf OpenExerciseDB, mit genaueren Angaben zu Muskeln und Bewegungen und Namen in deiner App-Sprache. Filtere nach Geräten, Schwierigkeitsgrad und weiteren Merkmalen, auch beim Zusammenstellen deiner Trainingspläne.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Gewicht direkt im Tagebuch erfassen',
          body: 'Trage dein Gewicht über die neue Karte unter den Supplementen ein, mit einem flüssigen Regler in Kilogramm oder Pfund. Von dort öffnest du auch deinen Messverlauf.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Fortschritte richtig einordnen',
          body: 'Bei Eigengewichtsübungen berücksichtigen Trainingsvolumen und Kraftrekorde jetzt dein erfasstes Körpergewicht, Zusatzgewicht zählt dazu und Unterstützung wird abgezogen. Dehnen und Mobilitätsübungen zählen nicht mehr als Kraftsätze.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.2.1',
      releasedOn: '2026-09-01',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Verbesserte Makronährstoff-Empfehlungen',
          body: 'Die adaptive Berechnung verteilt Fett und Kohlenhydrate jetzt noch ausgewogener basierend auf deinem Körpergewicht und Ziel.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bug,
          title: 'Fehlerbehebungen',
          body: 'Kleinere Fehler bei der Erfassung von Koffein im Tagebuch sowie Darstellungsfehler bei Animationen und Kartenübergängen behoben.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.2.0',
      releasedOn: '2026-08-30',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: 'Mahlzeiten per Foto erfassen',
          body: 'Richte die Kamera auf deinen Teller, und die KI macht daraus einzelne Lebensmittel mit Menge, Kalorien und Makros - vor dem Speichern alles korrigierbar. Verpackte Produkte erkennt dieselbe Ansicht am Barcode, iPhones mit LiDAR erfassen Tiefendaten, um die Portionsschätzung zu unterstützen, und per Mikrofontaste ergänzt du, was das Foto nicht zeigt.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Übersichtlicheres Tagebuch',
          body: 'Eine erfasste Mahlzeit bleibt ein Eintrag mit Foto und lässt sich zu ihren Zutaten aufklappen. Einträge sind nach Kalorien sortiert, die größten zuerst.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Mehr von deinem Training',
          body: 'Halte Workouts mit bis zu 4 Fotos fest, und die Leiste über der Navigation zeigt jederzeit, ob du trainierst oder pausierst und welche Übung als Nächstes ansteht. Ein Tipp lässt das Workout aus der Leiste herauswachsen.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.cloud,
          title: 'Deine Fotos im iCloud-Backup',
          body: 'Das automatische Backup nimmt jetzt auch die Fotos deiner Mahlzeiten und Workouts mit. Das Wiederherstellen braucht außerdem keinen Neustart mehr und behält das vorherige Backup als Reservekopie.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Flüssigere Bedienung',
          body: 'Karten wachsen zum Vollbild heran statt hart umzuschalten, Zahlen zählen sich hoch, und entfernte Übungen klappen sanft zusammen, statt wegzuspringen.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.1.1',
      releasedOn: '2026-08-12',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Homescreen-Widgets für Android',
          body: 'Die Widget-Familie gibt es jetzt auch auf Android - dein letztes Workout mit Muskelkarte, die Muskelregeneration, deine Schritte der letzten 7 Tage, Körpermaße, die heutige Ernährung und Schnellaktionen. Du fügst sie über die Widget-Auswahl deines Launchers hinzu; Ernährung, Körpermaße und Schnellaktionen kannst du jederzeit neu einstellen.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Laufendes Workout in der Benachrichtigung',
          body: 'Dein Workout liegt jetzt mit Pausen-Countdown in den Benachrichtigungen, auf Android 16 wird daraus ein Live Update mit Chip in der Statusleiste. Satz abhaken, 15 Sekunden drauflegen oder abziehen und Pause überspringen geht direkt dort, ohne die App zu öffnen.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.zap,
          title: 'Kacheln in den Schnelleinstellungen',
          body: 'Alle sieben Schnellaktionen - Barcode-Scanner, KI-Mahlzeitenerfassung, Workout starten, Wasser hinzufügen, Supplement eintragen, Körpermaß erfassen und Lebensmittel hinzufügen - gibt es jetzt als Kacheln in deinen Schnelleinstellungen.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.1.0',
      releasedOn: '2026-08-12',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Live-Aktivität & Dynamic Island',
          body: 'Verfolge dein laufendes Workout direkt auf dem Sperrbildschirm und in der Dynamic Island - aktuelle Übung, Satz, Gewicht und Pausen-Countdown, ohne das Handy zu entsperren. Pause verlängern oder überspringen geht gleich dort.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Widgets für Home- und Sperrbildschirm',
          body: 'Neue Widgets für dein letztes Workout, die Muskelregeneration, deine Schritte der letzten 7 Tage, Körpermaße und die heutige Ernährung. Einfach auf den Home- oder Sperrbildschirm legen und alle Werte auf einen Blick sehen.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.mic,
          title: 'Siri, Kurzbefehle & Action Button',
          body: 'Barcode-Scanner, KI-Mahlzeitenerfassung, Workout starten, Wasser hinzufügen, Supplement eintragen, Körpermaß erfassen und Lebensmittel hinzufügen gibt es jetzt als Kurzbefehle, Kontrollzentrum-Buttons und für den Action Button.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.zap,
          title: 'Schnellere Katalog-Updates',
          body: 'Der Ladebildschirm beim Datenbank-Update bleibt nicht mehr kurz vor Schluss hängen - der langsame Schritt dahinter dauert jetzt Millisekunden statt rund 20 Sekunden.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Direkt zum nächsten Satz',
          body: 'Wenn du ein laufendes Workout öffnest, springt die App jetzt direkt zur Übung mit dem nächsten offenen Satz.',
        ),
      ],
    ),
  ],
  'fr': <WhatsNewRelease>[
    WhatsNewRelease(
      version: '1.8.0-beta.3',
      releasedOn: '',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.heart,
          title: 'Bien-être au quotidien',
          body: 'Notez vos symptômes, votre digestion, votre faim, votre énergie et la qualité de votre sommeil. Indiquez la fin d’un symptôme et consultez son historique.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.circle_check,
          title: 'Suivi des suppléments',
          body: 'Créez votre liste, choisissez les jours ou les intervalles et consignez chaque prise dans le journal.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Repas et boissons',
          body: 'Reprenez votre dernière portion ou choisissez le volume de votre boisson. Vérifiez les calories avant d’enregistrer.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Entraînements plus flexibles',
          body: 'Enregistrez un modèle, classez vos routines par dossier et remplacez un exercice en cours de séance sans perdre vos séries. Lors de l’import depuis Hevy, Strong ou un tableur, Train Libre associe automatiquement les exercices. Vous ne vérifiez que les correspondances incertaines.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bell,
          title: 'Rappels du journal',
          body: 'Choisissez des rappels pour l’hydratation, les repas, la pesée et les protéines. Définissez vos heures de tranquillité.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.7.1',
      releasedOn: '',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Statistiques et analyse des progrès',
          body: 'Retrouve en un coup d’œil tes indicateurs clés et tes jours d’entraînement. Les vues repensées facilitent le suivi détaillé de ton alimentation, de tes progrès et de tes records personnels.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Entraînement en direct et gestion des séries',
          body: 'Vois les séries terminées et celles qui restent à faire pour chaque groupe musculaire. Réorganise les séries en les faisant glisser, affiche si tu le souhaites ta charge maximale estimée sur une répétition et célèbre tes nouveaux records avec une animation et un retour haptique.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.moon,
          title: 'Analyse du sommeil et fréquence cardiaque',
          body: 'Le nouvel aperçu du sommeil affiche la durée, les phases et la fréquence cardiaque. Ta fréquence cardiaque au repos issue d’Apple Santé ou de Health Connect apparaît dans le journal et les statistiques. Apple Santé te permet aussi de consulter la variabilité de ta fréquence cardiaque.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Apparence Liquid Glass personnalisable',
          body: 'Ajuste l’effet de verre à l’aide d’un curseur et vois le résultat dans l’aperçu. Les transitions retravaillées fluidifient le passage d’un écran à l’autre.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.shield,
          title: 'Performances et fiabilité améliorées',
          body: 'Le défilement de l’aperçu des statistiques est plus fluide, les jours d’entraînement s’affichent correctement lors des changements d’heure, et le comptage des pas ainsi que le minuteur de repos ont été améliorés.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.7.0',
      releasedOn: '2026-11-03',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Découvrez le nouveau chat IA',
          body: 'Posez vos questions sur la nutrition et l’entraînement. Il peut créer des programmes, des routines et des recettes sous forme de brouillons. Vos données personnelles ne sont partagées qu’avec votre accord, et vous vérifiez les propositions avant de les appliquer.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Bonjour l’Espagne ! Bonjour les Pays-Bas !',
          body: 'Train Libre et son catalogue d’exercices sont disponibles en espagnol et en néerlandais. Les catalogues BLS et d’exercices proposent aussi des noms traduits. Open Food Facts ajoute les catalogues des Pays-Bas, d’Espagne et d’Australie.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: 'Reconnaissance des repas améliorée',
          body: 'Les repas sont enregistrés plus rapidement et plus fiablement. L’IA reconnaît et enregistre aussi les boissons et la caféine.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Synchronisez la nutrition avec Health',
          body: 'Importez et exportez les calories et les macronutriments avec Apple Health et Health Connect. Les entraînements ne sont pas synchronisés.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Plus de personnalisation',
          body: 'Choisissez une couleur d’accent personnalisée et les cartes affichées dans le centre de statistiques.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.6.0',
      releasedOn: '2026-10-20',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: 'Capture de repas par IA améliorée',
          body: 'L’analyse est plus rapide et trouve plus sûrement les bons aliments. Sur les iPhone compatibles, Apple Intelligence peut analyser les repas sur l’appareil ; tu peux aussi continuer à utiliser ta propre clé API avec un autre fournisseur. Vérifie et modifie chaque suggestion avant de l’enregistrer.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Des données alimentaires plus détaillées',
          body: 'Télécharge le catalogue BLS 4.0 pour rechercher des aliments génériques aux noms traduits et consulter leurs nutriments, dont les micronutriments. Une fois téléchargé, il fonctionne hors ligne ; les produits de marque restent disponibles via Open Food Facts.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Importe ton historique d’entraînement',
          body: 'Importe des séances depuis Hevy, Strong ou un fichier CSV. L’aperçu signale les doublons possibles et les dates invalides. Retrouve plus facilement les exercices déjà pratiqués et ajoute des notes aux exercices, routines ou séances individuelles.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.rocket,
          title: 'Partage et réutilise tes contenus',
          body: 'Partage routines, programmes et recettes par lien, texte ou JSON ; exporte les séances terminées en texte ou JSON. Prévisualise les imports compatibles avant de les ajouter. Enregistre les recettes selon les portions ou le poids après cuisson.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Des statistiques plus claires et une utilisation plus fluide',
          body: 'Personnalise l’aperçu des statistiques, explore les analyses de nutrition et de récupération, et retrouve les réglages d’import et d’export de santé au même endroit. Cette version améliore aussi la restauration des sauvegardes, l’accessibilité et l’affichage sur les petits écrans.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.5.0',
      releasedOn: '2026-10-07',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Des objectifs qui évoluent avec toi',
          body: 'Définis un objectif de poids à long terme à partir d\'une mesure réelle, suis ta trajectoire et fais le point sereinement chaque semaine. Les nouvelles recommandations de calories et de macros restent des propositions tant que tu ne les appliques pas.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Programmes d\'entraînement personnalisés',
          body: 'Organise tes routines en semaine fixe ou en séquence flexible de 1 à 14 jours, ajoute des jours de repos, active des rappels et lance tes séances prévues depuis le journal sans pression de rattrapage.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Niveaux d\'expérience sur mesure',
          body: 'Choisis ton niveau (Débutant, Avancé, Pro) dans les réglages ou l\'onboarding. Le détail des groupes musculaires, le RIR et les écrans d\'entraînement s\'adaptent à ton niveau de pratique.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.timer,
          title: 'Minuteur de série & onglet Entraînement repensé',
          body: 'Lance et mets en pause le minuteur de série directement pendant l\'entraînement ou depuis l\'Activité en direct sur l\'écran verrouillé. L\'onglet Entraînement réunit programme actif, routines et historique.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Tendances de poids lissées & nouvelles analyses',
          body: 'Le lissage métabolique avec ligne d\'historique discrète révèle ta véritable évolution dans l\'app et les widgets, complété par les statistiques de macros et l\'import de mesures depuis Apple Santé et Health Connect.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.4.1',
      releasedOn: '2026-09-14',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Récupération musculaire plus précise',
          body: 'Le suivi de la récupération utilise désormais un modèle de charge résiduelle décroissante par série. Les cartes musculaires affichent la disponibilité et les heures restantes en un coup d’œil ; appuyez sur une carte pour voir les détails de dose et de prévision.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.mic,
          title: 'Dictée vocale optimisée',
          body: 'Le texte apparaît désormais en haut pour une lecture naturelle pendant la dictée, avec le bouton d’enregistrement placé en bas à portée de pouce. Des transitions de couleur fluides indiquent l’enregistrement et le traitement.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Aperçu des repas simplifié',
          body: 'Les repas reconnus par IA s\'ouvrent avec des fiches d\'ingrédients compactes et le choix direct du type de repas (petit-déjeuner, déjeuner, dîner, collation) avant d\'enregistrer.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bug,
          title: 'Corrections et stabilité',
          body: 'Correction d\'un problème d\'affichage de la jauge de récupération et amélioration de la stabilité générale.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.4.0',
      releasedOn: '2026-09-11',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Parcours ton journal par date',
          body: 'une nouvelle barre de jours défilante te permet d\'accéder aux jours proches en un geste. Lorsque tu choisis une date dans le journal, le calendrier s\'ouvre directement.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Des suggestions plus intelligentes pour la prochaine série',
          body: 'si tu actives les suggestions d\'entraînement dans les réglages, Train Libre peut préremplir le poids de ta prochaine série de travail selon tes dernières performances. Tu peux toujours le modifier avant de l\'enregistrer.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.heart,
          title: 'La récupération là où tu t\'entraînes',
          body: 'la récupération musculaire se trouve maintenant en haut de l\'onglet Entraînement. L\'analyse des groupes musculaires affiche aussi tes schémas de mouvement, en plus de la couverture et de la fréquence.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Groupes musculaires en un coup d\'œil',
          body: 'l\'analyse propose désormais une vue complète de chaque groupe musculaire et schéma de mouvement, une heatmap de répartition permanente et des séries de travail hebdomadaires ou totales.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Entraînement et records plus lisibles',
          body: 'le rythme d\'entraînement présente plus clairement tes séances, ta série et ton calendrier. Tes nouvelles meilleures performances apparaissent dans un fil de progression avec une vue des records.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.3.0',
      releasedOn: '2026-09-07',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Superséries',
          body: 'regroupe des exercices de tes programmes en superséries, trisets ou groupes plus larges. Pendant la séance, tu alternes entre eux tour après tour, et le temps de repos ne démarre qu\'après le dernier exercice d\'un tour.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.timer,
          title: 'Les bons champs pour chaque exercice',
          body: 'note la durée d\'une planche, les répétitions et le lest éventuel des tractions, ou l\'assistance des exercices assistés. Les valeurs de la dernière séance et les graphiques s\'adaptent aussi.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Un catalogue d\'exercices enrichi',
          body: 'le catalogue utilise désormais OpenExerciseDB, avec des informations plus précises sur les muscles et les mouvements et des noms dans la langue de ton app. Filtre par matériel, difficulté et autres caractéristiques, y compris pendant la création de tes programmes.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Enregistre ton poids depuis le journal',
          body: 'note ton poids dans la nouvelle carte sous les compléments, avec une règle fluide en kilogrammes ou en livres. Ton historique de mesures s\'ouvre au même endroit.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Une progression mieux représentée',
          body: 'pour les exercices au poids du corps, le volume d\'entraînement et les records de force tiennent compte de ton poids enregistré, le lest s\'ajoute à la charge et l\'assistance s\'en déduit. Les étirements et la mobilité ne comptent plus comme des séries de musculation.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.2.1',
      releasedOn: '2026-09-01',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Recommandations de macronutriments améliorées',
          body: 'le calcul adaptatif répartit désormais les lipides et les glucides de manière plus équilibrée selon ton poids corporel et ton objectif.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bug,
          title: 'Corrections d\'erreurs',
          body: 'correction de légers soucis liés au suivi de la caféine dans le journal et amélioration des transitions et animations de cartes.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.2.0',
      releasedOn: '2026-08-30',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: 'Enregistrer un repas à partir d\'une photo',
          body: 'vise ton assiette et l\'IA en fait des aliments distincts, avec quantités, calories et macros - tout reste corrigeable avant l\'enregistrement. Les produits emballés sont reconnus par leur code-barres dans la même vue, les iPhone équipés du LiDAR capturent les données de profondeur pour faciliter l\'estimation de la portion, et le bouton micro permet d\'ajouter ce qu\'une photo ne montre pas.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Un journal plus lisible',
          body: 'un repas scanné reste une seule entrée avec sa photo et se déplie sur ses ingrédients. Les entrées sont triées par calories, les plus élevées d\'abord.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Plus de tes entraînements',
          body: 'garde jusqu\'à 4 photos par séance, et la barre au-dessus de la navigation indique en permanence si tu travailles ou récupères et quel exercice arrive ensuite. Un appui fait grandir l\'entraînement depuis la barre.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.cloud,
          title: 'Tes photos dans la sauvegarde iCloud',
          body: 'la sauvegarde automatique emporte désormais les photos de tes repas et de tes entraînements. La restauration ne demande plus de redémarrage et conserve la sauvegarde précédente comme copie de secours.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Une utilisation plus fluide',
          body: 'les cartes s\'agrandissent en plein écran au lieu de basculer d\'un coup, les chiffres défilent jusqu\'à leur valeur, et les exercices supprimés se replient en douceur au lieu de disparaître brusquement.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.1.1',
      releasedOn: '2026-08-12',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Widgets d\'écran d\'accueil sur Android',
          body: 'la famille de widgets arrive sur Android - ta dernière séance avec sa carte musculaire, la récupération musculaire, tes pas des 7 derniers jours, tes mensurations, la nutrition du jour et les actions rapides. Ajoute-les depuis le sélecteur de widgets de ton lanceur ; nutrition, mensurations et actions rapides se reconfigurent à tout moment.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Ta séance en cours dans les notifications',
          body: 'une séance en cours s\'affiche désormais dans tes notifications avec le compte à rebours de repos, et sur Android 16 elle devient une Live Update avec une pastille dans la barre d\'état. Valider une série, ajouter ou retirer 15 secondes et passer le repos se font sur place, sans ouvrir l\'app.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.zap,
          title: 'Tuiles des réglages rapides',
          body: 'les sept actions rapides - scanner de code-barres, capture de repas par IA, démarrer une séance, ajouter de l\'eau, enregistrer un complément, ajouter une mensuration et ajouter un aliment - sont maintenant disponibles comme tuiles dans tes réglages rapides.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.1.0',
      releasedOn: '2026-08-12',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Activité en direct et Dynamic Island',
          body: 'suis ta séance en cours directement depuis l\'écran verrouillé et la Dynamic Island - exercice actuel, série, charge et compte à rebours de repos, sans déverrouiller ton téléphone. Tu peux prolonger ou passer le repos sur place.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Widgets pour l\'écran d\'accueil et l\'écran verrouillé',
          body: 'de nouveaux widgets pour ta dernière séance, la récupération musculaire, tes pas des 7 derniers jours, tes mensurations et la nutrition du jour. Ajoute-les et vois tout d\'un coup d\'œil.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.mic,
          title: 'Siri, Raccourcis et bouton Action',
          body: 'scanner de code-barres, capture de repas par IA, démarrer une séance, ajouter de l\'eau, enregistrer un complément, ajouter une mensuration et ajouter un aliment sont désormais disponibles comme raccourcis, boutons du centre de contrôle et pour le bouton Action.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.zap,
          title: 'Mises à jour de catalogue plus rapides',
          body: 'l\'écran de mise à jour de la base de données ne bloque plus juste avant la fin - l\'étape lente derrière prend maintenant quelques millisecondes au lieu d\'environ 20 secondes.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Directement à ta prochaine série',
          body: 'à l\'ouverture d\'une séance en cours, l\'app défile directement jusqu\'à l\'exercice contenant la prochaine série ouverte.',
        ),
      ],
    ),
  ],
  'it': <WhatsNewRelease>[
    WhatsNewRelease(
      version: '1.8.0-beta.3',
      releasedOn: '',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.heart,
          title: 'Benessere nel diario',
          body: 'Annota sintomi, digestione, fame, energia e qualità del sonno. Indica quando termina un sintomo e consultane la cronologia.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.circle_check,
          title: 'Monitoraggio degli integratori',
          body: 'Crea la tua lista, scegli i giorni o gli intervalli e registra ogni assunzione nel diario.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Pasti e bevande',
          body: 'Riparti dall’ultima porzione o scegli la quantità della bevanda. Controlla le calorie prima di salvare.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Allenamenti più flessibili',
          body: 'Salva i modelli, organizza le routine in cartelle e sostituisci gli esercizi durante l’allenamento senza perdere le serie registrate. Quando importi da Hevy, Strong o un foglio di calcolo, Train Libre abbina automaticamente gli esercizi. Devi verificare solo i casi dubbi.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bell,
          title: 'Promemoria del diario',
          body: 'Scegli i promemoria per acqua, pasti, peso e proteine. Imposta gli orari in cui non vuoi riceverli.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.7.1',
      releasedOn: '',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Statistiche e analisi dei progressi',
          body: 'La panoramica mostra a colpo d’occhio i dati principali e i giorni di allenamento. Le schermate rinnovate ti aiutano a seguire nel dettaglio alimentazione, progressi e record personali.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Allenamento in corso e gestione delle serie',
          body: 'Vedi quali serie hai completato e quali restano da fare per ogni gruppo muscolare. Trascina le serie per riordinarle, mostra il massimale stimato per una ripetizione se vuoi e festeggia i nuovi record con un’animazione e un feedback aptico.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.moon,
          title: 'Analisi del sonno e frequenza cardiaca',
          body: 'La nuova panoramica mostra durata e fasi del sonno e frequenza cardiaca. La frequenza cardiaca a riposo da Apple Salute o Health Connect compare nel diario e nelle statistiche. Con Apple Salute puoi vedere anche la variabilità della frequenza cardiaca.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Aspetto di Liquid Glass personalizzabile',
          body: 'Regola l’effetto vetro con il cursore e guarda subito il risultato nell’anteprima. Le transizioni rinnovate rendono più fluido il passaggio da una schermata all’altra.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.shield,
          title: 'Prestazioni e affidabilità migliorate',
          body: 'La panoramica delle statistiche scorre più fluidamente, i giorni di allenamento vengono mostrati correttamente durante i cambi d’ora e sono stati migliorati il conteggio dei passi e il timer di recupero.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.7.0',
      releasedOn: '2026-11-03',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Scopri la nuova chat IA',
          body: 'fai domande su alimentazione e allenamento. Può creare bozze di piani di allenamento, routine e ricette. I dati personali vengono condivisi solo con il tuo consenso e puoi controllare i suggerimenti prima di applicarli.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Ciao, Spagna! Ciao, Paesi Bassi!',
          body: 'Train Libre e il catalogo degli esercizi sono ora disponibili in spagnolo e olandese. Anche i cataloghi BLS e degli esercizi includono nomi tradotti. Open Food Facts aggiunge i cataloghi di Paesi Bassi, Spagna e Australia.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: 'Riconoscimento dei pasti migliorato',
          body: 'i pasti vengono registrati in modo più affidabile e molto più veloce. L’IA ora riconosce e registra anche bevande e caffeina.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Sincronizza la nutrizione con Health',
          body: 'importa ed esporta calorie e macronutrienti con Apple Health e Health Connect. Gli allenamenti non vengono sincronizzati.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Più personalizzazione',
          body: 'scegli un colore principale personalizzato e le schede da mostrare nel pannello statistiche.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.6.0',
      releasedOn: '2026-10-20',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: 'Acquisizione dei pasti con IA migliorata',
          body: 'L’analisi è più rapida e trova gli alimenti corrispondenti in modo più affidabile. Sugli iPhone compatibili, Apple Intelligence può analizzare i pasti sul dispositivo; puoi anche continuare a usare la tua chiave API con un altro provider. Controlla e modifica ogni suggerimento prima di salvarlo.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Dati alimentari più dettagliati',
          body: 'Scarica il catalogo BLS 4.0 per cercare alimenti generici con nomi tradotti e consultare i nutrienti, inclusi i micronutrienti. Dopo il download funziona offline; i prodotti di marca restano disponibili tramite Open Food Facts.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Importa la cronologia degli allenamenti',
          body: 'Importa le sessioni da Hevy, Strong o CSV. L’anteprima segnala possibili duplicati e date non valide. Ritrova più facilmente gli esercizi già svolti e aggiungi note a esercizi, routine o singoli allenamenti.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.rocket,
          title: 'Condividi e riutilizza i tuoi contenuti',
          body: 'Condividi routine, piani e ricette tramite link, testo o JSON; esporta gli allenamenti completati come testo o JSON. Controlla l’anteprima delle importazioni supportate. Registra le ricette in base alle porzioni o al peso dopo la cottura.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Statistiche più chiare e uso quotidiano più fluido',
          body: 'Personalizza la panoramica delle statistiche, esplora le analisi di nutrizione e recupero e trova le impostazioni di importazione ed esportazione dei dati sanitari in un unico posto. Questo aggiornamento migliora anche il ripristino dei backup, l’accessibilità e la visualizzazione sugli schermi piccoli.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.5.0',
      releasedOn: '2026-10-07',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Obiettivi che si adattano a te',
          body: 'Imposta un obiettivo di peso a lungo termine partendo da una misurazione reale, segui la traiettoria e verifica i progressi con tranquilli riepiloghi settimanali. Le nuove raccomandazioni su calorie e macro restano proposte finché non scegli di applicarle.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Piani di allenamento personalizzati',
          body: 'Organizza le routine come programma settimanale o sequenza flessibile da 1 a 14 giorni, includi i giorni di riposo, imposta promemoria e avvia le sessioni dal diario senza alcuna pressione di recupero.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Livelli di esperienza su misura',
          body: 'Scegli il tuo livello (Principiante, Avanzato, Pro) nelle impostazioni o nell\'onboarding. I dettagli dei gruppi muscolari, il RIR e le schermate di allenamento si adattano al tuo livello.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.timer,
          title: 'Timer per serie & scheda Allenamento rinnovata',
          body: 'Avvia e metti in pausa i timer delle serie durante l\'allenamento o dall\'Attività dal vivo sulla schermata di blocco. La scheda Allenamento riunisce piano attivo, routine e cronologia.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Trend del peso attenuati & nuove analisi',
          body: 'Il trend del peso attenuato con linea discreta dei punti mostra la tua reale evoluzione nell\'app e nei widget, affiancato da statistiche dei macro e importazione delle misurazioni da Apple Salute e Health Connect.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.4.1',
      releasedOn: '2026-09-14',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Recupero muscolare più preciso',
          body: 'Il monitoraggio del recupero utilizza ora un modello a carico residuo dinamico per ogni singola serie. Le schede muscolari mostrano prontezza e ore di recupero a colpo d\'occhio; toccando una scheda si aprono dettagli su dosaggio e previsioni.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.mic,
          title: 'Dettatura vocale migliorata',
          body: 'La trascrizione si trova ora in alto per una lettura naturale, con il pulsante di registrazione posizionato comodamente in basso. Transizioni cromatiche fluide guidano dalla registrazione all\'elaborazione.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Revisione pasti più chiara',
          body: 'I pasti acquisiti con l\'IA mostrano schede ingredienti compatte e selezione diretta del tipo di pasto (colazione, pranzo, cena, spuntino) prima del salvataggio.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bug,
          title: 'Correzioni e rifiniture',
          body: 'Risolto un problema di visualizzazione della scala di recupero e migliorata la stabilità complessiva.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.4.0',
      releasedOn: '2026-09-11',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Sfoglia il diario per data',
          body: 'una nuova barra dei giorni scorrevole ti permette di passare ai giorni vicini con un tocco. Quando scegli una data nel diario, il calendario si apre direttamente.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Suggerimenti più intelligenti per la prossima serie',
          body: 'se attivi i suggerimenti di allenamento nelle Impostazioni, Train Libre può precompilare il peso della prossima serie di lavoro in base alle tue prestazioni recenti. Puoi sempre modificarlo prima di registrarlo.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.heart,
          title: 'Recupero dove ti alleni',
          body: 'il recupero muscolare ora è in cima alla scheda Allenamento. L\'analisi dei gruppi muscolari mostra anche i tuoi schemi di movimento, oltre a copertura e frequenza.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Gruppi muscolari a colpo d\'occhio',
          body: 'l\'analisi ora offre una panoramica completa di ogni gruppo muscolare e schema di movimento, una heatmap di distribuzione sempre visibile e serie di lavoro settimanali o totali.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Allenamento e record più chiari',
          body: 'il ritmo di allenamento mostra in modo più leggibile allenamenti, serie e calendario. I nuovi record personali compaiono in un feed dei progressi con una panoramica dei record.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.3.0',
      releasedOn: '2026-09-07',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Superserie',
          body: 'unisci gli esercizi delle tue schede in superserie, triset o gruppi più ampi. Durante l\'allenamento li alterni giro dopo giro e il recupero parte solo dopo l\'ultimo esercizio del giro.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.timer,
          title: 'I campi giusti per ogni esercizio',
          body: 'registra il tempo di tenuta per i plank, le ripetizioni e l\'eventuale peso aggiuntivo per le trazioni, oppure l\'assistenza per gli esercizi assistiti. Anche i valori dell\'ultimo allenamento e i grafici si adattano.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Catalogo degli esercizi rinnovato',
          body: 'il catalogo ora utilizza OpenExerciseDB, con informazioni più precise su muscoli e movimenti e nomi nella lingua dell\'app. Filtra per attrezzatura, difficoltà e altre caratteristiche, anche mentre crei le tue schede.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Registra il peso dal diario',
          body: 'annota il peso nella nuova scheda sotto Integratori, con un righello fluido in chilogrammi o libbre. Da lì apri anche la cronologia delle misurazioni.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Progressi rappresentati meglio',
          body: 'per gli esercizi a corpo libero, il volume di allenamento e i record di forza tengono conto del peso corporeo registrato, il peso aggiuntivo aumenta il carico e l\'assistenza lo riduce. Stretching e mobilità non contano più come serie di forza.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.2.1',
      releasedOn: '2026-09-01',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Raccomandazioni dei macronutrienti migliorate',
          body: 'il calcolo adattivo distribuisce ora grassi e carboidrati in modo più bilanciato in base al peso corporeo e all\'obiettivo.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bug,
          title: 'Correzione di bug',
          body: 'risolti piccoli problemi con la registrazione della caffeina nel diario e migliorate le transizioni e le animazioni delle schede.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.2.0',
      releasedOn: '2026-08-30',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: 'Registra un pasto da una foto',
          body: 'inquadra il piatto e l\'IA lo trasforma in singoli alimenti con quantità, calorie e macro, tutto correggibile prima di salvare. I prodotti confezionati vengono riconosciuti dal codice a barre nella stessa schermata, gli iPhone con LiDAR acquisiscono dati di profondità per facilitare la stima della porzione e il pulsante del microfono ti fa aggiungere ciò che una foto non mostra.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Un diario più chiaro',
          body: 'un pasto scansionato resta una sola voce con la sua foto e si espande sui suoi ingredienti. Le voci sono ordinate per calorie, dalle più alte.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Di più dai tuoi allenamenti',
          body: 'conserva fino a 4 foto per sessione e la barra sopra la navigazione mostra sempre se stai lavorando o recuperando e quale esercizio viene dopo. Un tocco fa crescere l\'allenamento dalla barra.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.cloud,
          title: 'Le tue foto nel backup iCloud',
          body: 'il backup automatico porta con sé anche le foto dei tuoi pasti e dei tuoi allenamenti. Il ripristino non richiede più un riavvio e conserva il backup precedente come copia di riserva.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Uso più fluido',
          body: 'le schede si aprono a schermo intero invece di cambiare di scatto, i numeri si contano da soli e gli esercizi rimossi si richiudono con delicatezza invece di sparire di colpo.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.1.1',
      releasedOn: '2026-08-12',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Widget per la schermata Home su Android',
          body: 'la famiglia di widget arriva su Android - il tuo ultimo allenamento con la mappa muscolare, il recupero muscolare, i passi degli ultimi 7 giorni, le misure corporee, la nutrizione di oggi e le azioni rapide. Aggiungili dal selettore di widget del tuo launcher; nutrizione, misure e azioni rapide si possono riconfigurare in qualsiasi momento.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'L\'allenamento in corso nelle notifiche',
          body: 'un allenamento in corso compare ora nelle notifiche con il conto alla rovescia del recupero e, su Android 16, diventa una Live Update con un indicatore nella barra di stato. Completare una serie, aggiungere o togliere 15 secondi e saltare il recupero si fanno da lì, senza aprire l\'app.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.zap,
          title: 'Riquadri delle impostazioni rapide',
          body: 'tutte e sette le azioni rapide - scanner di codici a barre, riconoscimento pasti con IA, avvia allenamento, aggiungi acqua, registra un integratore, aggiungi una misura e aggiungi un alimento - sono ora disponibili come riquadri nelle tue impostazioni rapide.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.1.0',
      releasedOn: '2026-08-12',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Attività in tempo reale e Dynamic Island',
          body: 'segui l\'allenamento in corso direttamente dalla schermata di blocco e dalla Dynamic Island - esercizio attuale, serie, peso e conto alla rovescia del recupero, senza sbloccare il telefono. Puoi prolungare o saltare il recupero da lì.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Widget per schermata Home e di blocco',
          body: 'nuovi widget per l\'ultimo allenamento, il recupero muscolare, i passi degli ultimi 7 giorni, le misure corporee e la nutrizione di oggi. Aggiungili e vedi tutto a colpo d\'occhio.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.mic,
          title: 'Siri, Comandi rapidi e tasto Azione',
          body: 'scanner di codici a barre, riconoscimento pasti con IA, avvia allenamento, aggiungi acqua, registra un integratore, aggiungi una misura e aggiungi un alimento sono ora disponibili come comandi rapidi, pulsanti del Centro di Controllo e per il tasto Azione.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.zap,
          title: 'Aggiornamenti del catalogo più veloci',
          body: 'la schermata di aggiornamento del database non si blocca più poco prima della fine - il passaggio lento dietro le quinte ora richiede millisecondi invece di circa 20 secondi.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Subito alla prossima serie',
          body: 'aprendo un allenamento in corso l\'app scorre direttamente all\'esercizio con la prossima serie da completare.',
        ),
      ],
    ),
  ],
  'ja': <WhatsNewRelease>[
    WhatsNewRelease(
      version: '1.8.0-beta.3',
      releasedOn: '',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.heart,
          title: '日記で体調を記録',
          body: '症状やお通じ、空腹感、活力、睡眠の質を記録できます。症状が治まった時刻を入力し、経過を振り返れます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.circle_check,
          title: 'サプリメントトラッカー',
          body: '自分のリストを作成し、曜日や間隔を設定して、摂取するたびに日記に記録できます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: '食事や飲み物の入力が簡単に',
          body: '前回の分量を使ったり、飲み物の量を選んだりできます。保存前にカロリーも確認できます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: '柔軟なトレーニング',
          body: 'テンプレートを保存し、ルーティンをフォルダで整理できます。トレーニング中に種目を変更しても、記録したセットは残ります。Hevy、Strong、表計算ファイルからの読み込み時に種目を自動で照合します。確認が必要な種目だけを選んでください。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bell,
          title: '日記のリマインダー',
          body: '水分補給、食事、体重測定、たんぱく質の摂取量の確認を通知します。通知を受け取らない時間帯も設定できます。',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.7.1',
      releasedOn: '',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: '統計と進捗分析',
          body: '主な指標やトレーニング日をひと目で確認できます。刷新された画面で、栄養摂取、進捗、自己ベストを詳しく振り返れます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'ライブワークアウトとセット管理',
          body: '筋群ごとに完了したセットと残りのセットを確認できます。ドラッグでセットの順番を変えたり、推定1回最大重量を表示したりできます。自己ベストを更新すると、アニメーションと触覚フィードバックでお知らせします。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.moon,
          title: '睡眠分析と心拍数',
          body: '新しい睡眠概要で、睡眠時間、睡眠段階、心拍数を確認できます。Appleヘルスケアまたはヘルスコネクトの安静時心拍数は、日誌と統計に表示されます。Appleヘルスケアでは心拍変動も確認できます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Liquid Glassの外観設定',
          body: 'スライダーでガラスの外観を調整し、プレビューで結果を確認できます。画面の切り替えもより滑らかになりました。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.shield,
          title: 'パフォーマンスと信頼性の向上',
          body: '統計概要をより滑らかにスクロールでき、夏時間の切り替え前後もトレーニング日が正しく表示されます。歩数の集計と休憩タイマーも改善しました。',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.7.0',
      releasedOn: '2026-11-03',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: '新しいAIチャット',
          body: '栄養やトレーニングについて質問できます。トレーニングプラン、ルーティン、レシピの下書きも作成できます。個人データは許可した場合のみ共有され、提案は適用前に確認できます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'こんにちは、スペイン！こんにちは、オランダ！',
          body: 'アプリとエクササイズカタログがスペイン語とオランダ語に対応しました。BLSとエクササイズカタログにも翻訳名が追加されています。Open Food Factsではオランダ、スペイン、オーストラリアのカタログを利用できます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: '食事認識を改善',
          body: '食事をより確実に、より速く記録できます。AIが飲み物とカフェインも認識して記録します。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Healthと栄養データを同期',
          body: 'Apple HealthとHealth Connectでカロリーと主要栄養素をインポート・エクスポートできます。ワークアウトは同期されません。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'さらにパーソナライズ',
          body: 'アクセントカラーを設定し、統計ハブに表示するカードを選べます。',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.6.0',
      releasedOn: '2026-10-20',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: 'AI食事記録を改善',
          body: '食事の解析が速くなり、食品との照合もより確実になりました。対応するiPhoneではApple Intelligenceによる端末上の解析を利用でき、引き続き自分のAPIキーで別のプロバイダーも使えます。提案は保存前に確認・修正できます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'より詳しい食品データ',
          body: 'BLS 4.0カタログをダウンロードすると、翻訳された一般食品名と微量栄養素を含む栄養情報を確認できます。ダウンロード後はオフラインで検索でき、ブランド食品は引き続きOpen Food Factsで探せます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'トレーニング履歴を取り込む',
          body: 'Hevy、Strong、CSVからワークアウトをインポートできます。プレビューで重複の可能性や無効な日付を確認できます。過去に行った種目を見つけやすくなり、種目、ルーティン、個別のワークアウトにメモを残せます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.rocket,
          title: '保存した内容を共有・再利用',
          body: 'ルーティン、プラン、レシピをリンク、テキスト、JSONで共有し、完了したワークアウトをテキストやJSONで書き出せます。対応するデータは取り込み前に確認できます。保存したレシピは人数分や調理後の重量で記録できます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: '見やすい統計と日々の使いやすさ',
          body: '統計の概要をカスタマイズし、栄養や回復の分析を確認できます。ヘルスデータの取り込み・書き出し設定も一か所にまとまりました。バックアップ復元、アクセシビリティ、小さな画面での表示も改善しました。',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.5.0',
      releasedOn: '2026-10-07',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'あなたに合わせて進む目標管理',
          body: '実際の開始時の体重記録から長期目標を設定し、軌道と進捗を落ち着いた週次レビューで確認できます。新しいカロリー・PFCバランスの提案は、自分で適用するまで目標値を変更しません。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'カスタムトレーニングプランと柔軟なシーケンス',
          body: '保存済みルーティンを週間スケジュールまたは1〜14日の柔軟なシーケンスに配置し、休養日を含めて予定セッションを日記から直接開始できます。取り戻す負担は一切ありません。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'レベルに応じたトレーニング体験',
          body: '初級・中級・上級の3段階から経験レベルを選択できます。筋肉の内訳、RIR（予備反復回数）、ワークアウト画面の表示があなたのレベルに合わせて最適化されます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.timer,
          title: 'セットタイマーと新しくなったワークアウト画面',
          body: 'ワークアウト中やロック画面のライブアクティビティから直接セットタイマーを操作できます。進行中のプラン、ルーティン、履歴を1つの画面にまとめました。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: '平滑化された体重トレンドと新しい分析機能',
          body: '指数平滑化と薄い実測プロットにより、アプリやホーム画面ウィジェットで真の体重傾向を把握できます。新しいPFC統計やApple Health・Health Connectからの測定値インポートにも対応しました。',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.4.1',
      releasedOn: '2026-09-14',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'より正確な筋肉回復トラッキング',
          body: 'セットごとの時間減衰負荷モデルを導入しました。筋肉カードで準備状態と残り回復時間をひと目で確認でき、タップすると直近セッションの負荷や予測の詳細を表示します。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.mic,
          title: '音声入力の操作性を改善',
          body: 'ディクテーション中に読みやすいようテキスト欄を上部に配置し、録音ボタンを下部に配置して親指で操作しやすくしました。録音から処理への色アニメーションも滑らかになりました。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'AI食事レビューの効率化',
          body: 'AIが認識した食事はコンパクトな食材カードで表示され、保存前に食事タイプ（朝食・昼食・夕食・間食）をスムーズに切り替えられます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bug,
          title: '不具合修正と安定性の向上',
          body: '筋肉カードの回復スケール表示の不具合を修正し、全体の安定性を向上させました。',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.4.0',
      releasedOn: '2026-09-11',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: '日付から日記を確認',
          body: '新しい横スクロールの日付バーから、近い日へワンタップで移動できます。日記で日付を選ぶと、カレンダーがすぐに開きます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: '次のセットをより賢く提案',
          body: '設定でトレーニングの提案を有効にすると、最近の記録をもとに次のワーキングセットの重量をあらかじめ入力できます。記録する前にいつでも変更できます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.heart,
          title: 'トレーニング画面で回復を確認',
          body:
              '筋肉の回復状況がワークアウトタブの上部に移動しました。筋肉グループ分析では、カバー率や頻度に加えて動作パターンも確認できます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: '筋肉グループを一目で確認',
          body:
              'すべての筋肉グループと動作パターンの完全な概要、常時表示の分布ヒートマップ、週平均または合計のワーキングセットを確認できます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'トレーニングと記録をより分かりやすく',
          body: 'トレーニングリズムでワークアウト、ストリーク、カレンダーを見やすく確認できます。新しい自己ベストは進歩フィードと記録の概要に表示されます。',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.3.0',
      releasedOn: '2026-09-07',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'スーパーセット',
          body: 'メニューの種目をスーパーセット、トライセット、さらに大きなグループとしてまとめられます。ワークアウト中はラウンドごとに種目を交互に行い、休憩はラウンド最後の種目を終えてから始まります。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.timer,
          title: '種目に合った項目で記録',
          body: 'プランクは保持時間、懸垂は回数と必要に応じた追加重量、補助付きの種目は補助重量を記録できます。前回の記録やグラフも種目に合わせて表示されます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: '種目カタログを刷新',
          body: 'OpenExerciseDBを採用し、筋肉や動作の情報がより詳しくなり、種目名もアプリの言語で表示されます。器具や難易度などの条件で絞り込め、メニューを作成しているときも利用できます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: '日記から体重を記録',
          body: 'サプリメントの下にある新しいカードから、キログラムまたはポンドの滑らかな目盛りで体重を記録できます。同じ場所から測定履歴も開けます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: '進歩をより正確に確認',
          body: '自重種目のトレーニング総負荷量や自己記録に、記録済みの体重を反映します。追加重量は負荷に加え、補助重量は差し引きます。ストレッチやモビリティ種目は筋力トレーニングのセットに数えません。',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.2.1',
      releasedOn: '2026-09-01',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'PFCバランスの推奨値を改善',
          body: '体重と目標に基づき、脂質と炭水化物の適応計算をよりバランスの良い配分に改善しました。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bug,
          title: 'バグ修正',
          body: '日記でのカフェイン記録に関する軽微な不具合の修正と、カードの切り替えアニメーションの表示を改善しました。',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.2.0',
      releasedOn: '2026-08-30',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: '写真から食事を記録',
          body: 'カメラをお皿に向けるだけで、AIが個々の食品として量・カロリー・PFCに分解します。保存前にすべて修正でき、市販の包装食品は同じ画面のままバーコードで認識、LiDAR搭載のiPhoneでは深度データを取得して分量の推定をサポートし、マイクボタンで写真に写らない情報を補足できます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: '見やすくなった記録',
          body: 'スキャンした食事は写真付きの1つの項目としてまとまり、展開すると材料が表示されます。項目はカロリーの多い順に並びます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'トレーニングをもっと記録',
          body: 'ワークアウトに最大4枚の写真を残せます。ナビゲーションの上のバーには、トレーニング中か休憩中か、次の種目は何かが常に表示され、タップするとワークアウトがバーから広がって開きます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.cloud,
          title: 'iCloudバックアップに写真も保存',
          body: '自動バックアップが食事やワークアウトの写真も一緒に保存します。復元は再起動が不要になり、直前のバックアップは予備として残ります。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'より滑らかな操作感',
          body: 'カードが切り替わるのではなく全画面へと広がり、数値はカウントアップし、削除した種目は急に消えず静かに折りたたまれます。',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.1.1',
      releasedOn: '2026-08-12',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Androidのホーム画面ウィジェット',
          body: 'ウィジェットがAndroidにも登場しました。直近のワークアウト（筋肉マップ付き）、筋肉の回復状況、過去7日間の歩数、身体計測、今日の栄養、クイックアクションの6種類です。ランチャーのウィジェット一覧から追加でき、栄養・身体計測・クイックアクションは後からいつでも設定を変更できます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: '進行中のワークアウトを通知に表示',
          body: 'ワークアウト中は休憩のカウントダウンが通知に表示され、Android 16ではステータスバーにチップが出るライブアップデートになります。セットの完了、休憩の15秒延長・短縮、スキップは、アプリを開かずにその場で行えます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.zap,
          title: 'クイック設定のタイル',
          body: 'バーコードスキャナー、AI食事記録、ワークアウト開始、水分の追加、サプリの記録、身体計測の追加、食品の追加という7つのクイックアクションが、クイック設定のタイルとして使えるようになりました。',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.1.0',
      releasedOn: '2026-08-12',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'ライブアクティビティとダイナミックアイランド',
          body: '進行中のワークアウトをロック画面とダイナミックアイランドから確認できます。現在の種目、セット、重量、休憩のカウントダウンを、ロックを解除せずに表示。休憩の延長やスキップもその場で行えます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'ホーム画面・ロック画面ウィジェット',
          body: '直近のワークアウト、筋肉の回復状況、過去7日間の歩数、身体計測、今日の栄養のウィジェットを追加しました。ホーム画面やロック画面に置けば、数値をひと目で確認できます。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.mic,
          title: 'Siri・ショートカット・アクションボタン',
          body: 'バーコードスキャナー、AI食事記録、ワークアウト開始、水分の追加、サプリの記録、身体計測の追加、食品の追加が、ショートカット、コントロールセンターのボタン、アクションボタンから使えるようになりました。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.zap,
          title: 'カタログ更新が高速化',
          body: 'データベース更新画面が終了直前で止まらなくなりました。裏側の遅い処理が約20秒からミリ秒単位に短縮されています。',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: '次のセットへすぐ移動',
          body: '進行中のワークアウトを開くと、次の未完了セットがある種目まで自動でスクロールします。',
        ),
      ],
    ),
  ],
  'es': <WhatsNewRelease>[
    WhatsNewRelease(
      version: '1.8.0-beta.3',
      releasedOn: '',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.heart,
          title: 'Bienestar en el diario',
          body: 'Registra síntomas, digestión, hambre, energía y calidad del sueño. Indica cuándo termina un síntoma y consulta su evolución.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.circle_check,
          title: 'Seguimiento de suplementos',
          body: 'Crea tu lista, elige días o intervalos y anota cada toma en el diario.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Comidas y bebidas',
          body: 'Reutiliza la última porción o elige el volumen de tu bebida. Comprueba las calorías antes de guardar.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Entrenamientos más flexibles',
          body: 'Guarda plantillas, organiza tus rutinas en carpetas y cambia de ejercicio durante la sesión sin perder las series registradas. Al importar desde Hevy, Strong o una hoja de cálculo, Train Libre identifica los ejercicios automáticamente. Solo tienes que revisar las coincidencias dudosas.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bell,
          title: 'Recordatorios del diario',
          body: 'Elige avisos para el agua, las comidas, el peso y las proteínas. Decide a qué horas silenciarlos.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.7.1',
      releasedOn: '',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Estadísticas y análisis del progreso',
          body: 'Consulta de un vistazo tus métricas principales y tus días de entrenamiento. Las vistas renovadas te ayudan a seguir en detalle tu nutrición, tu progreso y tus récords personales.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Entrenamientos en directo y gestión de series',
          body: 'Consulta qué series has completado y cuáles quedan pendientes para cada grupo muscular. Arrastra las series para reordenarlas, muestra tu máximo estimado para una repetición si quieres y celebra tus nuevos récords con una animación y respuesta háptica.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.moon,
          title: 'Análisis del sueño y frecuencia cardíaca',
          body: 'El nuevo resumen del sueño muestra su duración, sus fases y tu frecuencia cardíaca. Tu frecuencia cardíaca en reposo de Apple Health o Health Connect aparece en el diario y en las estadísticas. Con Apple Health también puedes consultar la variabilidad de la frecuencia cardíaca.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Aspecto de Liquid Glass personalizable',
          body: 'Ajusta el efecto de cristal con un control deslizante y comprueba el resultado en la vista previa. Las transiciones renovadas hacen más fluido el cambio entre pantallas.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.shield,
          title: 'Mejor rendimiento y fiabilidad',
          body: 'El resumen de estadísticas se desplaza con más fluidez, los días de entrenamiento se muestran correctamente durante los cambios de hora y se han mejorado el recuento de pasos y el temporizador de descanso.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.7.0',
      releasedOn: '2026-11-03',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Conoce el nuevo chat de IA',
          body: 'pregunta sobre nutrición y entrenamiento. Puede crear borradores de planes de entrenamiento, rutinas y recetas. Tus datos personales solo se comparten con tu permiso y puedes revisar las propuestas antes de aplicarlas.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: '¡Hola, España! ¡Hola, Países Bajos!',
          body: 'Train Libre y su catálogo de ejercicios ya están disponibles en español y neerlandés. Los catálogos BLS y de ejercicios también incluyen nombres traducidos. Open Food Facts añade catálogos de Países Bajos, España y Australia.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: 'Reconocimiento de comidas mejorado',
          body: 'las comidas se registran con más fiabilidad y mucha más rapidez. La IA ahora también reconoce y registra bebidas y cafeína.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Sincroniza la nutrición con Health',
          body: 'importa y exporta calorías y macronutrientes con Apple Health y Health Connect. Los entrenamientos no se sincronizan.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Más personalización',
          body: 'elige un color de acento personalizado y qué tarjetas aparecen en el centro de estadísticas.',
        ),
      ],
    ),
  ],
  'nl': <WhatsNewRelease>[
    WhatsNewRelease(
      version: '1.8.0-beta.3',
      releasedOn: '',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.heart,
          title: 'Welzijn in je dagboek',
          body: 'Noteer klachten, spijsvertering, honger, energie en slaapkwaliteit. Geef aan wanneer een klacht over is en bekijk het verloop.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.circle_check,
          title: 'Supplementen bijhouden',
          body: 'Maak je eigen lijst, kies vaste dagen of intervallen en noteer elke inname in je dagboek.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Sneller eten en drinken invoeren',
          body: 'Gebruik je vorige portie of kies hoeveel je hebt gedronken. Je ziet de calorieën voordat je opslaat.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Flexibel trainen',
          body: 'Sla trainingssjablonen op, orden routines in mappen en wissel tijdens je training van oefening zonder je sets kwijt te raken. Bij het importeren uit Hevy, Strong of een spreadsheet koppelt Train Libre oefeningen automatisch. Je hoeft alleen twijfelgevallen te controleren.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bell,
          title: 'Herinneringen voor je dagboek',
          body: 'Kies herinneringen voor water, maaltijden, wegen en eiwitten. Stel zelf in wanneer je geen meldingen wilt.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.7.1',
      releasedOn: '',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Statistieken en voortgangsanalyse',
          body: 'Bekijk je belangrijkste cijfers en trainingsdagen in één oogopslag. Vernieuwde schermen helpen je om je voeding, voortgang en persoonlijke records in detail te volgen.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Liveworkouts en setbeheer',
          body: 'Bekijk per spiergroep welke sets klaar zijn en welke nog op het programma staan. Versleep sets om ze te ordenen, toon desgewenst je geschatte maximumgewicht voor één herhaling en vier nieuwe records met animaties en haptische feedback.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.moon,
          title: 'Slaapanalyse en hartslag',
          body: 'Het nieuwe slaapoverzicht toont je slaapduur, slaapfasen en hartslag. Je rusthartslag uit Apple Gezondheid of Health Connect staat in je dagboek en statistieken. Met Apple Gezondheid zie je ook je hartslagvariabiliteit.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Aanpasbare Liquid Glass-weergave',
          body: 'Pas het glaseffect aan met de schuifregelaar en bekijk het resultaat direct in het voorbeeld. Vernieuwde overgangen maken wisselen tussen schermen vloeiender.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.shield,
          title: 'Betere prestaties en betrouwbaarheid',
          body: 'Het statistiekenoverzicht scrolt vloeiender, trainingsdagen worden ook rond de overgang tussen zomer- en wintertijd correct weergegeven, en de stappentelling en rusttimer zijn verbeterd.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.7.0',
      releasedOn: '2026-11-03',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Maak kennis met de nieuwe AI-chat',
          body: 'stel vragen over voeding en training. De chat kan concepten maken voor trainingsschema’s, routines en recepten. Persoonlijke gegevens worden alleen met jouw toestemming gedeeld; voorstellen bekijk je voordat je ze toepast.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Hallo, Spanje! Hallo, Nederland!',
          body: 'Train Libre en de oefeningencatalogus zijn nu beschikbaar in het Spaans en Nederlands. Ook de BLS- en oefeningencatalogus bevatten vertaalde namen. Open Food Facts biedt catalogi voor Nederland, Spanje en Australië.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.camera,
          title: 'Verbeterde maaltijdherkenning',
          body: 'maaltijden worden betrouwbaarder en veel sneller vastgelegd. AI herkent en registreert nu ook drankjes en cafeïne.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.activity,
          title: 'Voeding synchroniseren met Health',
          body: 'importeer en exporteer calorieën en macronutriënten met Apple Health en Health Connect. Workouts worden niet gesynchroniseerd.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.layout_grid,
          title: 'Meer personalisatie',
          body: 'stel een eigen accentkleur in en kies welke kaarten in de Statistiekhub verschijnen.',
        ),
      ],
    ),
  ],
  'sv': <WhatsNewRelease>[
    WhatsNewRelease(
      version: '1.8.0-beta.3',
      releasedOn: '',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.heart,
          title: 'Välbefinnande i dagboken',
          body: 'Logga symtom, matsmältning, hunger, energi och sömnkvalitet. Ange när ett besvär går över och följ utvecklingen över tid.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.circle_check,
          title: 'Kosttillskott',
          body: 'Skapa en egen lista, välj veckodagar eller intervall och registrera varje intag i dagboken.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.utensils,
          title: 'Snabbare matloggning',
          body: 'Utgå från din senaste portion eller välj mängden dryck. Se kalorierna innan du sparar.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Flexiblare träning',
          body: 'Spara träningsmallar, ordna rutiner i mappar och byt övning under passet utan att förlora dina registrerade set. När du importerar från Hevy, Strong eller ett kalkylblad matchar Train Libre övningarna automatiskt. Du behöver bara kontrollera osäkra träffar.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.bell,
          title: 'Påminnelser i dagboken',
          body: 'Välj påminnelser om vatten, måltider, vägning och protein. Ställ in när du vill ha det tyst.',
        ),
      ],
    ),
    WhatsNewRelease(
      version: '1.7.1',
      releasedOn: '',
      entries: <WhatsNewEntry>[
        WhatsNewEntry(
          icon: LucideIcons.chart_line,
          title: 'Statistik och framsteg',
          body: 'Se dina viktigaste mått och träningsdagar i översikten och utforska kost, framsteg och personliga rekord.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.dumbbell,
          title: 'Livepass och set',
          body: 'Se genomförda och planerade set, ändra ordningen och visa uppskattat max för en repetition.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.moon,
          title: 'Sömn och puls',
          body: 'Följ sömnens längd och faser samt vilopuls. Med Apple Health kan du även se pulsvariation.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.sparkles,
          title: 'Anpassningsbart glasutseende',
          body: 'Ändra glasutseendet med reglaget och se resultatet direkt.',
        ),
        WhatsNewEntry(
          icon: LucideIcons.shield,
          title: 'Bättre prestanda och tillförlitlighet',
          body: 'Statistiköversikten rullar smidigare och träning, stegräkning och vilotimer har förbättrats.',
        ),
      ],
    ),
  ],
};

/// Language used when the device language has no notes of its own.
const String kWhatsNewFallbackLanguage = 'en';

/// The version this catalog was generated for, taken from pubspec.yaml.
const String kWhatsNewGeneratedForVersion = '1.8.0-beta.3';
