(() => {
  const APP_LINKS = {
    github: "https://github.com/rfivesix/train-libre",
    appstore: "https://apps.apple.com/de/app/train-libre/id6767055511",
    obtainium: "http://apps.obtainium.imranr.dev/redirect.html?r=obtainium://add/https://github.com/rfivesix/train-libre/releases",
    android_release: "https://github.com/rfivesix/train-libre/releases",
    fdroid: "https://trainlibre.com/fdroid/repo?fingerprint=759124FF05FDCFA070EB2475D86D79614AE4F58779E391C8AE44C4EDC7A2CFB8"
  };

  const TRANSLATIONS = {
    en: {
      nav_features: "Features",
      nav_guidance: "Guidance & models",
      nav_privacy: "Privacy",
      nav_showcase: "Showcase",
      nav_about: "About",
      comparison_nav: "Compare",
      comparison_kicker: "Compare fitness apps",
      comparison_heading: "See how the features compare.",
      comparison_intro: "Compare Train Libre with 19 training and nutrition apps. The table links to public sources and separates iOS from Android.",
      comparison_scroll_hint: "Swipe or scroll horizontally to compare the apps.",
      comparison_docs_link: "Methodology and sources in the documentation",
      comparison_feature_column: "Feature",
      "comparison_cat_pricing": "Pricing",
      "comparison_feature_price": "Price model",
      "comparison_feature_social_feed": "In-app social feed or community",
      "comparison_feature_data_export": "Export your data",
      "comparison_status_no": "Not included (confirmed)",
      "comparison_price_free": "Free",
      "comparison_price_freemium": "Free tier + paid plan",
      "comparison_price_subscription": "Subscription",
      comparison_platform_ios: "iOS",
      comparison_platform_android: "Android",
      comparison_cat_training: "Training",
      comparison_cat_nutrition: "Nutrition",
      comparison_cat_tracking: "Health and body data",
      comparison_cat_ownership: "Data and ownership",
      comparison_feature_workout_log: "Workout logging (sets, reps, load)",
      comparison_feature_workout_plans: "Routines and training plans",
      comparison_feature_workout_guidance: "Generated workouts or progression suggestions",
      comparison_feature_workout_analytics: "Workout history and strength analytics",
      comparison_feature_food_logging: "Food diary and calorie tracking",
      comparison_feature_macro_targets: "Macronutrient targets and tracking",
      comparison_feature_barcode: "Barcode food lookup",
      comparison_feature_photo_meals: "Photo or AI meal logging",
      comparison_feature_body_metrics: "Weight and body measurements",
      comparison_feature_adaptive_energy: "Adaptive energy or calorie targets",
      comparison_feature_health_sync: "Apple Health or Health Connect integration",
      comparison_feature_sleep_recovery: "Sleep, recovery, or readiness insights",
      comparison_feature_offline: "Local or offline use documented",
      comparison_feature_open_source: "Open-source code or self-hosting",
      comparison_status_yes: "Documented",
      comparison_status_partial: "Partial or platform-limited",
      comparison_status_unknown: "Not documented",
      comparison_status_na: "Not applicable or unavailable",
      comparison_legend: "Comparison legend",
      comparison_table_region_home: "App comparison table, scroll horizontally to compare all apps",
      comparison_table_region_docs: "Comparison table, scroll horizontally to compare all apps",
      comparison_review_note: "Sources: public product pages and official app listings, reviewed 21 October 2026. Price shows the plan model; amounts vary by country and store. Missing documentation does not prove a feature is absent.",
      hero_statement: "Own every rep, meal, calorie, and recovery signal.",
      hero_copy: "An open-source, offline-first app for workout logging, routines and training plans, nutrition, body metrics, recovery, and reviewable AI meal capture. No ads or mandatory account.",
      hero_cta_ios: "App Store",
      hero_cta_android: "Android (Obtainium)",
      hero_cta_android_download: "Android (F-Droid)",
      feat_kicker: "Feature Highlights",
      feat_heading: "Built for serious tracking without the noise.",
      feat_copy: "Train Libre keeps the daily surface calm and the underlying data rich, so you can log precisely, review honestly, and understand progress over time.",
      f1_title: "Plans and routines, tracked set by set.",
      f1_copy: "Build weekly plans from routines, schedule rest days, and track workout history. Log reps, load, RIR, supersets, and rest periods set by set. Optional progression suggestions are off by default.",
      f1_small: "Plans, routines, workout history",
      f2_title: "Nutrition, hydration, and supplements together.",
      f2_copy: "Track meals, macros, hydration, caffeine, and supplements, with a downloadable generic-food catalog for offline search.",
      f2_small: "Food, water, macros, doses",
      f3_title: "Training, nutrition, and body statistics.",
      f3_copy: "Log bodyweight and measurements, set a weight goal, and review progress alongside nutrition and training trends.",
      f3_small: "Measurements, trends, goals",
      f4_title: "Recovery, sleep, steps, and pulse insights.",
      f4_copy: "Review sleep, steps, heart-rate context, and training-load recovery estimates when available. Widgets and live workout updates keep selected information close at hand on supported devices.",
      f4_small: "Training guidance, not diagnosis",
      f5_title: "Import, back up, and share your data.",
      f5_copy: "Import workout history from Hevy, Strong, or CSV. Back up your data and share routines, plans, recipes, and workouts in portable formats.",
      f5_small: "Local-first control",
      f6_title: "AI meal recognition that stays reviewable.",
      f6_copy: "Capture meals from photos or text, then review portions, food matches, warnings, and locally computed nutrition before saving.",
      f6_small: "Photo, text, grams, review",
      intel_kicker: "AI, nutrition & training models",
      intel_heading: "Useful estimates, with clear limits.",
      intel_intro: "AI capture and training or nutrition estimates solve different problems. Each has its own inputs, limits, and review flow.",
      intel_c1_label: "AI meal recognition",
      intel_c1_title: "From plate to log, with a checkpoint.",
      intel_c1_copy: "Describe or photograph a meal. Your selected AI provider proposes foods and portions; Train Libre matches them to catalog foods so you can review and edit the result before saving.",
      intel_c1_p1: "Photo and text capture",
      intel_c1_p2: "Suggested portions",
      intel_c1_p3: "Catalog-based nutrition",
      intel_c1_p4: "Review before saving",
      intel_c2_label: "Nutrition estimates and goals",
      intel_c2_title: "A trend-informed estimate. Targets stay yours.",
      "intel_c2_copy": "The nutrition overview keeps daily intake in view. A separate weekly review shows goal progress and lets you decide whether to apply a suggested target change.",
      "nutrition_hub_caption": "Nutrition overview",
      "nutrition_review_caption": "Weekly goal review",
      "nutrition_hub_alt": "Train Libre nutrition overview showing daily intake, hydration, supplements, and meals.",
      "nutrition_review_alt": "Train Libre weekly nutrition goal review showing progress and suggested targets.",
      "showcase_scroll_label": "App screen previews. Scroll horizontally.",
      intel_c2_p1: "Maintenance estimate",
      intel_c2_p2: "Data sufficiency and uncertainty",
      intel_c2_p3: "Separate weekly goal review",
      intel_c2_p4: "You apply target changes",
      step1: "Estimate maintenance from logged intake and smoothed weight observations over a 14-day window.",
      step2: "A separate weekly review checks goal progress and data sufficiency before proposing a target change.",
      step3: "Macro targets follow fixed app rules; recommendations do not replace active targets until you apply them.",
      priv_kicker: "Privacy & Ownership",
      priv_heading: "Your data starts local.",
      priv_copy: "Train Libre is offline-first. Your tracking data is handled locally by default, and there is no mandatory Train Libre cloud account. Sharing, export, health integrations, catalog refreshes, AI meal recognition, and provider calls happen only through features you choose to use.",
      priv_c1_title: "Local by default",
      priv_c1_copy: "Workouts, meals, measurements, and app state are designed around device-local storage.",
      priv_c2_title: "Portable when needed",
      priv_c2_copy: "Backups, imports, exports, and share sheets make data movable without turning it into a hosted account.",
      priv_c3_title: "Clear boundaries",
      priv_c3_copy: "Optional AI and health features separate choices, with your API key and platform permissions in your control.",
      show_kicker: "Product Showcase",
      show_heading: "The actual app, framed with care.",
      show_note: "Dark surfaces, bold typography, glass controls, and restrained color accents carry the same visual language from logging to AI capture to training review.",
      show_c1_title: "Daily diary",
      show_c1_copy: "Nutrition, hydration, supplements, steps, and meals in one calm view.",
      show_c2_title: "Live workout",
      show_c2_copy: "Set-level logging with RIR, rest timing, and session progress.",
      show_c3_title: "AI meal capture",
      show_c3_copy: "Photo or text input becomes reviewable food entries, not a black-box save.",
      open_kicker: "Open & Transparent",
      open_heading: "Public code. Public catalogs. Private logs.",
      open_copy: "Train Libre is available on GitHub and built around understandable data flows rather than opaque tracking loops.",
      open_l1_title: "Developed in public",
      open_l1_copy: "The project source is available on GitHub, with app behavior, catalog tooling, backup logic, and privacy boundaries visible in the repository.",
      open_l2_title: "Open catalog integrations",
      open_l2_copy: "Food and exercise coverage is grounded in public sources, including Open Food Facts and wger-based catalog data.",
      open_l3_title: "Transparent analytics",
      open_l3_copy: "Progress, recovery, consistency, and nutrition insights are meant to be readable, practical, and grounded in the data you logged.",
      footer_medical: "Fitness, nutrition, recovery, and pulse features are non-clinical heuristics for healthy individuals tracking performance, not medical advice. They do not apply to medical conditions (such as eating or sleep disorders).",
      footer_privacy: "Privacy Policy",
      footer_imprint: "Imprint",
      footer_terms: "Terms of Service",
      footer_support: "Support",
      imp_title: "Legal Notice",
      support_hero_title: "Support & Contact for Train Libre",
      support_hero_copy: "If you have any questions, encounter issues, or want to report a bug in <strong>Train Libre</strong>, please reach out through one of our official developer support channels:",
      support_email_title: "Direct Email Support",
      support_email_copy: 'For personal or account-related inquiries, contact us directly at: <a href="mailto:support@schotte.me">support@schotte.me</a>',
      support_issues_title: "Issue Tracker & Community",
      support_issues_copy: 'Train Libre is Open Source. You can directly browse known bugs or submit technical issue reports on our GitHub Repository: <a href="https://github.com/rfivesix/train-libre/issues" target="_blank">Submit a Bug Report</a>',
      support_meta_title: "Expected Response Time",
      support_meta_copy: "We are fully committed to high software quality. All support requests via email are typically reviewed and answered within <strong>48 hours</strong>.",

      // Terms of Service (English)
      tos_hero_title: "Version 1.9 Terms of Service",
      tos_hero_copy: "Minimalist Terms of Service for Train Libre. Local-first, open source, and privacy-respecting.",
      tos_toc_title: "Pillars",
      tos_toc_1: "1. No Medical Advice",
      tos_toc_2: "2. As-Is Warranty Disclaimer",
      tos_toc_3: "3. Data Autonomy",
      tos_toc_4: "4. Open Source Governing",
      tos_p1_t: "1. No Medical Advice",
      tos_p2_t: "2. As-Is Warranty Disclaimer",
      tos_p3_t: "3. Data Autonomy",
      tos_p4_t: "4. Open Source Governing",

      // LEGAL & PRIVACY (Verbatim from assets/legal/privacy_policy.md)
      legal_version: "Version 1.10",
      legal_date: "4. Dezember 2026 / December 4, 2026",

      // Legal Notice (English)
      imp_angaben: "Information according to § 5 DDG:",
      imp_service_provider: "Service Provider / Responsible for the App “Train Libre”:",
      imp_name: "Richard Georg Schotte",
      imp_address: "Bundesallee 114<br>12161 Berlin<br>Germany",
      imp_email: "E-Mail: feedback@schotte.me",
      imp_phone: "Phone: (+49) 1520 6915571",
      imp_rep_label: "Authorized Representative:",
      imp_rep_val: "Richard Georg Schotte (Sole Developer)",
      imp_vat_label: "VAT-ID:",
      imp_vat_val: "Not available",

      // Privacy Policy (English)
      priv_hero_title: "Your data stays with you.",
      priv_hero_copy: "Train Libre is offline-first. All sensitive health data remains exclusively on your device. This policy explains how we handle your data locally and when optional features interact with third-party services.",
      p_1_t: "1. Controller",
      p_2_t: "2. Core Philosophy",
      p_3_t: "3. Locally Processed Data",
      p_3_a_t: "A. Categories of Processed Data",
      p_3_b_t: "B. Legal Basis for Processing",
      p_4_t: "4. Third-Party Integrations / BYOK",
      p_4_a_t: "A. AI Meal Capture (On-Device & BYOK)",
      p_4_b_t: "B. Offline Catalog Updates (Open Food Facts, BLS & Exercise Catalog)",
      p_5_t: "5. Health Data Interfaces",
      p_5_a_t: "A. Data Import (Reading)",
      p_5_b_t: "B. Data Export (Writing & Idempotency)",
      p_6_t: "6. Data Security, Backups & Telemetry",
      p_6_a_t: "A. Local Data Isolation",
      p_6_b_t: "B. Manual and Automatic Backups",
      p_6_c_t: "C. Optional Pseudonymised Usage Statistics",
      p_7_t: "7. Data Subject Rights",
      p_cont_t: "Contact",

      learn_more: "Learn more",
      nav_privacy_philosophy: "Philosophy",
      nav_privacy_local: "Local Data",
      nav_privacy_thirdparty: "BYOK & Services",
      nav_privacy_rights: "Your Rights",
      nav_imp_provider: "Provider",
      nav_imp_contact: "Contact",
      nav_imp_representative: "Representative",
      transparency_kicker: "How the models work",
      transparency_title: "Algorithmic transparency",
      "goal_review_link": "Goal review details",
      "macro_rules_link": "Macro target rules",
      "transparency_intro": "These summaries describe what each feature uses and returns. The linked articles document implementation details and limits.",
      "deep_ai_title": "AI meal capture",
      "deep_ai_copy": "AI proposes foods and portions; the app matches them to catalog foods for your review.",
      "deep_ai_b1": "Nutrition totals use matched food data.",
      "deep_ai_b2": "Review and edit suggestions before saving.",
      "deep_tdee_title": "Maintenance estimate",
      "deep_tdee_copy": "A recursive estimate combines logged intake with a smoothed weight trend and a profile-based starting prior.",
      "deep_tdee_b1": "Uses a 14-day input window.",
      "deep_tdee_b2": "Sparse data can prevent an observation update.",
      "deep_goals_title": "Weekly nutrition goal review",
      "deep_goals_copy": "A review compares logged progress with the active weight goal and may propose next steps.",
      "deep_goals_b1": "Data and compatibility checks gate adjustments.",
      "deep_goals_b2": "Applying a recommendation requires user action.",
      "deep_macros_title": "Macronutrient targets",
      "deep_macros_copy": "A deterministic allocator divides a calorie target into protein, fat, and carbohydrate targets.",
      "deep_macros_b1": "Uses body weight and the selected goal.",
      "deep_macros_b2": "Fixed app rules, not an individualized prescription.",
      "deep_progress_title": "Workout progression",
      "deep_progress_copy": "When enabled, the workout can suggest a starting target from the latest comparable session.",
      "deep_progress_b1": "Off by default; suggestions can be edited.",
      "deep_progress_b2": "Only eligible load-and-repetition sets receive targets.",
      "deep_1rm_title": "Estimated one-rep max",
      "deep_1rm_copy": "A logged load and repetition count produce a formula-based strength estimate.",
      "deep_1rm_b1": "Uses the Brzycki equation within its valid repetition range.",
      "deep_1rm_b2": "An estimate, not a measured maximum or safety assessment.",
      "deep_recovery_title": "Muscle recovery estimate",
      "deep_recovery_copy": "Eligible completed sets contribute to a time-decaying load estimate for mapped muscles.",
      "deep_recovery_b1": "Uses set details and exercise-to-muscle mappings.",
      "deep_recovery_b2": "A training-load heuristic, not a measure of whole-body recovery.",
      "deep_sleep_title": "Sleep Health Score (SHS v3)",
      "deep_sleep_copy": "A 0–100 heuristic combines available sleep duration, continuity, stages, timing, and regularity.",
      "deep_sleep_b1": "Missing inputs affect score completeness.",
      "deep_sleep_b2": "Not a validated clinical score or diagnosis.",
      "show_c4_title": "Weekly goal review",
      "show_c4_copy": "Review weight-goal progress and nutrition recommendations before applying a change.",
      "show_c4_alt": "Train Libre weekly nutrition goal review showing progress and a reviewable target recommendation.",
      "meal_example": "Example nutrition totals",
        },
    de: {
      nav_features: "Funktionen",
      nav_guidance: "Modelle & Einblicke",
      nav_privacy: "Datenschutz",
      nav_showcase: "Vorschau",
      nav_about: "Über das Projekt",
      comparison_nav: "Vergleich",
      comparison_kicker: "Fitness-Apps vergleichen",
      comparison_heading: "Funktionen auf einen Blick vergleichen.",
      comparison_intro: "Vergleiche Train Libre mit 19 Trainings- und Ernährungs-Apps. Die Tabelle verlinkt öffentliche Quellen und weist iOS und Android getrennt aus.",
      comparison_scroll_hint: "Wische oder scrolle horizontal, um die Apps zu vergleichen.",
      comparison_docs_link: "Methodik und Quellen in der Dokumentation",
      comparison_feature_column: "Funktion",
      "comparison_cat_pricing": "Preis",
      "comparison_feature_price": "Preismodell",
      "comparison_feature_social_feed": "Social Feed oder Community in der App",
      "comparison_feature_data_export": "Eigene Daten exportieren",
      "comparison_status_no": "Nachweislich nicht enthalten",
      "comparison_price_free": "Kostenlos",
      "comparison_price_freemium": "Kostenloser Tarif + Bezahloption",
      "comparison_price_subscription": "Abonnement",
      comparison_platform_ios: "iOS",
      comparison_platform_android: "Android",
      comparison_cat_training: "Training",
      comparison_cat_nutrition: "Ernährung",
      comparison_cat_tracking: "Gesundheits- und Körperdaten",
      comparison_cat_ownership: "Daten und Kontrolle",
      comparison_feature_workout_log: "Workouts protokollieren (Sätze, Wiederholungen, Gewicht)",
      comparison_feature_workout_plans: "Routinen und Trainingspläne",
      comparison_feature_workout_guidance: "Workout-Generierung oder Progressionsvorschläge",
      comparison_feature_workout_analytics: "Trainingsverlauf und Kraftanalysen",
      comparison_feature_food_logging: "Ernährungstagebuch und Kalorien",
      comparison_feature_macro_targets: "Makronährstoffziele und -tracking",
      comparison_feature_barcode: "Lebensmittel per Barcode suchen",
      comparison_feature_photo_meals: "Mahlzeiten per Foto oder KI erfassen",
      comparison_feature_body_metrics: "Gewicht und Körpermaße",
      comparison_feature_adaptive_energy: "Adaptive Energie- oder Kalorienziele",
      comparison_feature_health_sync: "Integration mit Apple Health oder Health Connect",
      comparison_feature_sleep_recovery: "Einblicke zu Schlaf, Erholung oder Bereitschaft",
      comparison_feature_offline: "Lokale oder Offline-Nutzung dokumentiert",
      comparison_feature_open_source: "Quelloffen oder selbst hostbar",
      comparison_status_yes: "Dokumentiert",
      comparison_status_partial: "Teilweise oder plattformabhängig",
      comparison_status_unknown: "Nicht dokumentiert",
      comparison_status_na: "Nicht anwendbar oder nicht verfügbar",
      comparison_legend: "Legende zum Vergleich",
      comparison_table_region_home: "App-Vergleichstabelle; horizontal scrollen, um alle Apps zu vergleichen",
      comparison_table_region_docs: "Vergleichstabelle; horizontal scrollen, um alle Apps zu vergleichen",
      comparison_review_note: "Quellen: öffentliche Produktseiten und offizielle App-Einträge, geprüft am 21. Oktober 2026. Der Preis zeigt das Tarifmodell; Beträge variieren nach Land und Store. Fehlende Angaben belegen nicht, dass eine Funktion fehlt.",
      hero_statement: "Keine Werbung. Kein Kontozwang. Fundierte Analysen.",
      hero_copy: "Eine Open-Source-App für Workouts, Trainingspläne, Ernährung und Erholung. Train Libre speichert deine Daten standardmäßig lokal und verzichtet auf Werbung und Kontozwang.",
      hero_cta_ios: "App Store",
      hero_cta_android: "Android (Obtainium)",
      hero_cta_android_download: "Android (F-Droid)",
      feat_kicker: "Highlights",
      feat_heading: "Fokus auf das Wesentliche.",
      feat_copy: "Train Libre konzentriert sich auf das Wesentliche: eine präzise Protokollierung, fundierte Analysen und sichtbaren Fortschritt.",
      f1_title: "Trainingspläne und Routinen, Satz für Satz.",
      f1_copy: "Erstelle Wochenpläne aus Routinen, plane Ruhetage und verfolge den Workout-Verlauf. Erfasse Wiederholungen, Gewicht, RIR, Supersätze und Pausen pro Satz. Optionale Progressionsvorschläge sind standardmäßig ausgeschaltet.",
      f1_small: "Pläne, Routinen, Workout-Verlauf",
      f2_title: "Ernährung, Makros und Hydration.",
      f2_copy: "Protokolliere Mahlzeiten, Makros, Flüssigkeit und Supplemente. Ein herunterladbarer Lebensmittelkatalog ermöglicht auch die Offline-Suche nach Grundnahrungsmitteln.",
      f2_small: "Kalorien, Wasser und Supplementierung",
      f3_title: "Statistiken zu Training, Ernährung und Körperdaten.",
      f3_copy: "Erfasse Gewicht und Körpermaße, setze ein Gewichtsziel und verfolge den Fortschritt neben Ernährungs- und Trainingstrends.",
      f3_small: "Gewichtstrends, Umfänge und Ziele",
      f4_title: "Vitalwerte und Schlafqualität.",
      f4_copy: "Sieh Schlaf, Schritte, Herzfrequenz-Kontext und trainingslastbasierte Recovery-Schätzungen ein, sofern die Daten verfügbar sind. Widgets und Live-Workout-Ansichten halten ausgewählte Informationen auf unterstützten Geräten griffbereit.",
      f4_small: "Gesundheitsdaten ohne medizinische Diagnose",
      f5_title: "Daten importieren, sichern und teilen.",
      f5_copy: "Importiere Trainingsverläufe aus Hevy, Strong oder CSV. Sichere deine Daten und teile Routinen, Pläne, Rezepte und Workouts in portablen Formaten.",
      f5_small: "Lokale Offline-First-Speicherung",
      f6_title: "Optionale KI-Mahlzeitenerkennung.",
      f6_copy: "Erfasse Mahlzeiten zeitsparend über Fotos oder Beschreibungen und überprüfe jeden Eintrag lokal, bevor er in dein Tagebuch einfließt.",
      f6_small: "Foto, Beschreibung, Kontrolle und Präzision",
      intel_kicker: "KI, Ernährung und Trainingsmodelle",
      intel_heading: "Nützliche Schätzungen, mit klaren Grenzen.",
      intel_intro: "KI-Erfassung sowie Ernährungs- und Trainingsschätzungen lösen unterschiedliche Aufgaben. Jede Funktion hat eigene Eingaben, Grenzen und Prüfschritte.",
      intel_c1_label: "Mahlzeitenerkennung",
      intel_c1_title: "Vom Teller direkt ins Tagebuch",
      intel_c1_copy: "Beschreibe oder fotografiere eine Mahlzeit. Dein gewählter KI-Anbieter schlägt Lebensmittel und Mengen vor. Train Libre ordnet sie Katalogeinträgen zu, die du vor dem Speichern prüfen und bearbeiten kannst.",
      intel_c1_p1: "Foto- und Texterfassung",
      intel_c1_p2: "Vorgeschlagene Mengen",
      intel_c1_p3: "Nährwerte aus dem Katalog",
      intel_c1_p4: "Vor dem Speichern prüfen",
      intel_c2_label: "Ernährungsschätzungen und Ziele",
      intel_c2_title: "Eine Schätzung nach deinem Trend. Die Ziele bleiben deine.",
      "intel_c2_copy": "Die Ernährungsübersicht zeigt deine tägliche Aufnahme. In einer separaten Wochenprüfung siehst du deinen Zielfortschritt und entscheidest selbst, ob du eine vorgeschlagene Änderung übernimmst.",
      "nutrition_hub_caption": "Ernährungsübersicht",
      "nutrition_review_caption": "Wöchentliche Zielprüfung",
      "nutrition_hub_alt": "Ernährungsübersicht von Train Libre mit Tageswerten, Flüssigkeit, Supplementen und Mahlzeiten.",
      "nutrition_review_alt": "Wöchentliche Ernährungszielprüfung von Train Libre mit Fortschritt und Zielvorschlägen.",
      "showcase_scroll_label": "App-Bildschirme. Horizontal scrollen.",
      intel_c2_p1: "Schätzung des Erhaltungsbedarfs",
      intel_c2_p2: "Datenlage und Unsicherheit",
      intel_c2_p3: "Getrennte Wochenprüfung des Ziels",
      intel_c2_p4: "Du wendest Änderungen selbst an",
      step1: "Die Schätzung nutzt protokollierte Energiezufuhr und geglättete Gewichtsbeobachtungen aus einem 14-Tage-Fenster.",
      step2: "Eine getrennte Wochenprüfung bewertet Zielverlauf und Datenlage, bevor sie eine Zieländerung vorschlägt.",
      step3: "Makroziele folgen festen App-Regeln. Empfehlungen ersetzen aktive Ziele erst, wenn du sie anwendest.",
      priv_kicker: "Datenschutz & Eigentum",
      priv_heading: "Deine Daten gehören dir.",
      priv_copy: "Train Libre ist konsequent offline-first aufgebaut. Alle Daten verbleiben standardmäßig auf deinem Gerät, ganz ohne Cloud-Zwang, Werbung oder kommerzielles Tracking.",
      priv_c1_title: "Lokaler Standard",
      priv_c1_copy: "Workouts, Mahlzeiten und Messungen verbleiben vollständig im lokalen Speicher deines Smartphones.",
      priv_c2_title: "Exportierbar und flexibel",
      priv_c2_copy: "Über die Backup- und Exportfunktionen kannst du deine Daten jederzeit sichern, übertragen oder in andere Formate überführen.",
      priv_c3_title: "Klare Grenzen",
      priv_c3_copy: "Optionale KI-Dienste und System-Health-Schnittstellen arbeiten streng getrennt und unterliegen deiner vollen Kontrolle.",
      show_kicker: "Vorschau",
      show_heading: "Fokus auf das Wesentliche im Training.",
      show_note: "Die Benutzeroberfläche kombiniert ein klares, dunkles Design mit strukturierter Typografie.",
      show_c1_title: "Tagebuch",
      show_c1_copy: "Eine strukturierte Übersicht über deine Ernährung, deine Trainingseinheiten und deine Vitalwerte.",
      show_c2_title: "Live-Workout",
      show_c2_copy: "Präzise Protokollierung während deines Trainings, ergänzt durch einen automatischen Pausentimer.",
      show_c3_title: "KI-Erfassung",
      show_c3_copy: "Mahlzeitenerfassung per Foto oder Beschreibung mit anschließender manueller Kontrolle.",
      open_kicker: "Transparenz",
      open_heading: "Offener Quellcode, private Daten.",
      open_copy: "Train Libre ist Open Source. Wir setzen auf vollständige Transparenz statt auf undurchsichtige Datenströme.",
      open_l1_title: "Öffentliche Entwicklung",
      open_l1_copy: "Die gesamte Entwicklung findet öffentlich auf GitHub statt, sodass das Verhalten der App für jeden überprüfbar ist.",
      open_l2_title: "Freie Datenbanken",
      open_l2_copy: "Unsere Offline-Kataloge basieren auf freien, gemeinschaftlich gepflegten Projekten wie Open Food Facts und wger.",
      open_l3_title: "Nachvollziehbare Modelle",
      open_l3_copy: "Alle Analysen und Berechnungen basieren auf transparenten, logischen Modellen, die du selbst nachvollziehen kannst.",
      footer_medical: "Fitness-, Ernährungs-, Erholungs- und Pulsfunktionen sind nicht-klinische Heuristiken für gesunde Personen zur Leistungsmessung, keine medizinische Beratung. Sie gelten nicht bei Erkrankungen (wie Ess- oder Schlafstörungen).",
      footer_privacy: "Datenschutzerklärung",
      footer_imprint: "Impressum",
      footer_terms: "Nutzungsbedingungen",
      footer_support: "Support",
      imp_title: "Impressum",
      support_hero_title: "Support & Kontakt für Train Libre",
      support_hero_copy: "Wenn Sie Fragen haben, auf Probleme stoßen oder einen Fehler in <strong>Train Libre</strong> melden möchten, wenden Sie sich bitte an einen unserer offiziellen Entwickler-Supportkanäle:",
      support_email_title: "Direkter E-Mail-Support",
      support_email_copy: 'Für persönliche oder kontobezogene Anfragen kontaktieren Sie uns direkt unter: <a href="mailto:support@schotte.me">support@schotte.me</a>',
      support_issues_title: "Fehlerverfolgung & Community",
      support_issues_copy: 'Train Libre ist Open Source. Sie können bekannte Fehler direkt durchsuchen oder technische Fehlerberichte in unserem GitHub-Repository einreichen: <a href="https://github.com/rfivesix/train-libre/issues" target="_blank">Fehlerbericht einreichen</a>',
      support_meta_title: "Erwartete Antwortzeit",
      support_meta_copy: "Wir setzen uns voll und ganz für eine hohe Softwarequalität ein. Alle Supportanfragen per E-Mail werden in der Regel innerhalb von <strong>48 Stunden</strong> geprüft und beantwortet.",

      // Terms of Service (German)
      tos_hero_title: "Nutzungsbedingungen Version 1.9",
      tos_hero_copy: "Minimalistische Nutzungsbedingungen für Train Libre. Local-first, Open Source und datenschutzfreundlich.",
      tos_toc_title: "Säulen",
      tos_toc_1: "1. Keine medizinische Beratung",
      tos_toc_2: "2. Haftungsausschluss / As-Is",
      tos_toc_3: "3. Datenautonomie",
      tos_toc_4: "4. Open-Source-Regelung",
      tos_p1_t: "1. Keine medizinische Beratung",
      tos_p2_t: "2. Haftungsausschluss / As-Is-Gewährleistung",
      tos_p3_t: "3. Datenautonomie",
      tos_p4_t: "4. Open-Source-Regelung",

      // LEGAL & PRIVACY (Verbatim from assets/legal/privacy_policy.md)
      legal_version: "Version 1.10",
      legal_date: "4. Dezember 2026 / December 4, 2026",

      // Impressum (Deutsch)
      imp_angaben: "Angaben gemäß § 5 DDG:",
      imp_service_provider: "Diensteanbieter / Verantwortlich für die App „Train Libre“:",
      imp_name: "Richard Georg Schotte",
      imp_address: "Bundesallee 114<br>12161 Berlin<br>Deutschland",
      imp_email: "E-Mail: feedback@schotte.me",
      imp_phone: "Telefon: (+49) 1520 6915571",
      imp_rep_label: "Vertretungsberechtigte Person:",
      imp_rep_val: "Richard Georg Schotte (Einzelentwickler)",
      imp_vat_label: "Umsatzsteuer-ID:",
      imp_vat_val: "Nicht vorhanden",

      // Datenschutzerklärung (Deutsch)
      priv_hero_title: "Deine Daten bleiben bei dir.",
      priv_hero_copy: "Train Libre ist eine Offline-First-App. Alle sensiblen Gesundheitsdaten verbleiben ausschließlich lokal auf deinem Gerät. Diese Erklärung informiert dich über die Verarbeitung deiner Daten.",
      p_1_t: "1. Verantwortlicher",
      p_2_t: "2. Grundphilosophie",
      p_3_t: "3. Lokal verarbeitete Daten",
      p_3_a_t: "A. Kategorien verarbeiteter Daten",
      p_3_b_t: "B. Rechtsgrundlagen der Verarbeitung",
      p_4_t: "4. Drittanbieter-Integrationen / BYOK",
      p_4_a_t: "A. KI-Mahlzeitenerkennung (On-Device & BYOK)",
      p_4_b_t: "B. Offline-Katalog-Updates (Open Food Facts, BLS & Exercise Catalog)",
      p_5_t: "5. Gesundheitsdaten-Schnittstellen",
      p_5_a_t: "A. Daten-Import (Lesen)",
      p_5_b_t: "B. Daten-Export (Schreiben & Idempotenz)",
      p_6_t: "6. Datensicherheit, Backups & Telemetrie",
      p_6_a_t: "A. Lokale Datenisolation",
      p_6_b_t: "B. Manuelle und automatische Backups",
      p_6_c_t: "C. Optionale pseudonymisierte Nutzungsstatistik",
      p_7_t: "7. Betroffenenrechte",
      p_cont_t: "Kontakt",

      learn_more: "Mehr erfahren",
      nav_privacy_philosophy: "Philosophie",
      nav_privacy_local: "Lokale Daten",
      nav_privacy_thirdparty: "BYOK und Dienste",
      nav_privacy_rights: "Ihre Rechte",
      nav_imp_provider: "Anbieter",
      nav_imp_contact: "Kontakt",
      nav_imp_representative: "Vertretung",
      transparency_kicker: "So funktionieren die Modelle",
      transparency_title: "Transparenz der Berechnungen",
      "goal_review_link": "So funktioniert die Zielprüfung",
      "macro_rules_link": "Regeln für Makroziele",
      "transparency_intro": "Die Kurzbeschreibungen zeigen Eingaben und Ergebnisse der Funktionen. Die verlinkten Artikel erläutern Umsetzung und Grenzen.",
      "deep_ai_title": "KI-Mahlzeitenerfassung",
      "deep_ai_copy": "Die KI schlägt Lebensmittel und Mengen vor. Die App ordnet sie Katalogeinträgen zu, die du prüfen kannst.",
      "deep_ai_b1": "Nährwerte werden aus den zugeordneten Lebensmitteln berechnet.",
      "deep_ai_b2": "Prüfe und bearbeite Vorschläge vor dem Speichern.",
      "deep_tdee_title": "Schätzung des Erhaltungsbedarfs",
      "deep_tdee_copy": "Eine rekursive Schätzung verbindet protokollierte Energiezufuhr mit einem geglätteten Gewichtsverlauf und einem profilbasierten Ausgangswert.",
      "deep_tdee_b1": "Nutzt ein 14-Tage-Eingabefenster.",
      "deep_tdee_b2": "Bei wenigen Daten kann eine Aktualisierung ausbleiben.",
      "deep_goals_title": "Wöchentliche Prüfung der Ernährungsziele",
      "deep_goals_copy": "Die Prüfung vergleicht den protokollierten Verlauf mit dem aktiven Gewichtsziel und kann nächste Schritte vorschlagen.",
      "deep_goals_b1": "Daten- und Kompatibilitätsprüfungen begrenzen Anpassungen.",
      "deep_goals_b2": "Eine Empfehlung wird erst durch deine Aktion angewendet.",
      "deep_macros_title": "Makronährstoffziele",
      "deep_macros_copy": "Ein deterministischer Verteiler teilt ein Kalorienziel auf Protein, Fett und Kohlenhydrate auf.",
      "deep_macros_b1": "Berücksichtigt Körpergewicht und ausgewähltes Ziel.",
      "deep_macros_b2": "Feste App-Regeln, keine individuelle Ernährungsberatung.",
      "deep_progress_title": "Trainingsprogression",
      "deep_progress_copy": "Wenn aktiviert, schlägt das Workout ausgehend von der letzten vergleichbaren Einheit einen Startwert vor.",
      "deep_progress_b1": "Standardmäßig ausgeschaltet; Vorschläge bleiben bearbeitbar.",
      "deep_progress_b2": "Nur geeignete Übungen mit Gewicht und Wiederholungen erhalten Vorschläge.",
      "deep_1rm_title": "Geschätztes Einwiederholungsmaximum",
      "deep_1rm_copy": "Aus protokolliertem Gewicht und Wiederholungen wird ein formelbasierter Kraftwert geschätzt.",
      "deep_1rm_b1": "Nutzt die Brzycki-Formel innerhalb ihres gültigen Wiederholungsbereichs.",
      "deep_1rm_b2": "Eine Schätzung, kein gemessener Maximalwert oder Sicherheitstest.",
      "deep_recovery_title": "Schätzung der Muskelregeneration",
      "deep_recovery_copy": "Geeignete abgeschlossene Sätze fließen zeitlich abklingend in die Belastungsschätzung zugeordneten Muskeln ein.",
      "deep_recovery_b1": "Nutzt Satzdetails und Muskelzuordnungen der Übungen.",
      "deep_recovery_b2": "Eine Trainingslast-Heuristik, keine Messung der Gesamterholung.",
      "deep_sleep_title": "Sleep Health Score (SHS v3)",
      "deep_sleep_copy": "Die Heuristik von 0 bis 100 verbindet verfügbare Angaben zu Schlafdauer, Kontinuität, Phasen, Timing und Regelmäßigkeit.",
      "deep_sleep_b1": "Fehlende Eingaben beeinflussen die Vollständigkeit des Scores.",
      "deep_sleep_b2": "Kein klinisch validierter Score und keine Diagnose.",
      "show_c4_title": "Wöchentliche Zielprüfung",
      "show_c4_copy": "Prüfe den Fortschritt deines Gewichtsziels und Ernährungsvorschläge, bevor du eine Änderung anwendest.",
      "show_c4_alt": "Wöchentliche Ernährungszielprüfung in Train Libre mit Fortschritt und einem prüfbaren Zielvorschlag.",
      "meal_example": "Beispielhafte Nährwerte",
        },
    fr: {
      "nav_features": "Fonctionnalités",
      "nav_guidance": "Modèles & analyses",
      "nav_privacy": "Confidentialité",
      "nav_showcase": "Présentation",
      "comparison_nav": "Comparer",
      "comparison_kicker": "Comparer les applis fitness",
      "comparison_heading": "Comparez les fonctionnalités d’un coup d’œil.",
      "comparison_intro": "Comparez Train Libre à 19 applis d’entraînement et de nutrition. Le tableau renvoie aux sources publiques et distingue iOS d’Android.",
      "comparison_scroll_hint": "Faites défiler horizontalement pour comparer les applis.",
      "comparison_docs_link": "Méthode et sources dans la documentation",
      "comparison_feature_column": "Fonctionnalité",
      "comparison_cat_pricing": "Prix",
      "comparison_feature_price": "Modèle tarifaire",
      "comparison_feature_social_feed": "Fil social ou communauté dans l’application",
      "comparison_feature_data_export": "Exporter ses données",
      "comparison_status_no": "Non inclus (confirmé)",
      "comparison_price_free": "Gratuit",
      "comparison_price_freemium": "Offre gratuite + offre payante",
      "comparison_price_subscription": "Abonnement",
      "comparison_platform_ios": "iOS",
      "comparison_platform_android": "Android",
      "comparison_cat_training": "Entraînement",
      "comparison_cat_nutrition": "Nutrition",
      "comparison_cat_tracking": "Santé et données corporelles",
      "comparison_cat_ownership": "Données et contrôle",
      "comparison_feature_workout_log": "Suivi des séances (séries, répétitions, charge)",
      "comparison_feature_workout_plans": "Routines et programmes d’entraînement",
      "comparison_feature_workout_guidance": "Séances générées ou conseils de progression",
      "comparison_feature_workout_analytics": "Historique et analyses de force",
      "comparison_feature_food_logging": "Journal alimentaire et suivi des calories",
      "comparison_feature_macro_targets": "Objectifs et suivi des macronutriments",
      "comparison_feature_barcode": "Recherche alimentaire par code-barres",
      "comparison_feature_photo_meals": "Journalisation des repas par photo ou IA",
      "comparison_feature_body_metrics": "Poids et mensurations",
      "comparison_feature_adaptive_energy": "Objectifs énergétiques ou caloriques adaptatifs",
      "comparison_feature_health_sync": "Intégration Apple Santé ou Health Connect",
      "comparison_feature_sleep_recovery": "Indicateurs de sommeil, récupération ou disponibilité",
      "comparison_feature_offline": "Utilisation locale ou hors ligne documentée",
      "comparison_feature_open_source": "Code open source ou auto-hébergement",
      "comparison_status_yes": "Documenté",
      "comparison_status_partial": "Partiel ou limité selon la plateforme",
      "comparison_status_unknown": "Non documenté",
      "comparison_status_na": "Sans objet ou indisponible",
      "comparison_legend": "Légende du comparatif",
      "comparison_table_region_home": "Tableau comparatif des applis ; faites défiler horizontalement pour toutes les comparer",
      "comparison_table_region_docs": "Tableau comparatif ; faites défiler horizontalement pour comparer toutes les applis",
      "comparison_review_note": "Sources : pages produit publiques et fiches d’app officielles, vérifiées le 21 octobre 2026. Le prix indique le modèle d’offre ; les montants varient selon le pays et la boutique. Une information absente ne prouve pas l’absence d’une fonctionnalité.",
      "hero_statement": "Prenez le contrôle de chaque répétition, repas, calorie et signal de récupération.",
      "hero_copy": "Une application open source et hors ligne pour suivre les entraînements, les routines et les plans, la nutrition, les données corporelles et la récupération, avec une capture des repas par IA que vous pouvez vérifier. Sans publicité ni compte obligatoire.",
      "hero_cta_ios": "App Store",
      "hero_cta_android": "Android (Obtainium)",
      "hero_cta_android_download": "Android (F-Droid)",
      "feat_kicker": "Points forts",
      "feat_heading": "Conçu pour un suivi sérieux, sans distraction.",
      "feat_copy": "Train Libre simplifie l'interface quotidienne tout en conservant des données riches, pour vous permettre de noter avec précision, d'analyser honnêtement et de comprendre vos progrès au fil du temps.",
      "f1_title": "Plans et routines, suivis série après série.",
      "f1_copy": "Créez des plans hebdomadaires à partir de routines, planifiez des jours de repos et consultez l’historique. Notez répétitions, charge, RIR, supersets et repos série après série. Les suggestions de progression sont désactivées par défaut.",
      "f1_small": "Plans, routines, historique des séances",
      "f2_title": "Nutrition, hydratation et suppléments réunis.",
      "f2_copy": "Suivez repas, macros, hydratation et suppléments. Un catalogue téléchargeable permet aussi de rechercher hors ligne des aliments génériques.",
      "f2_small": "Alimentation, eau, macros, doses",
      "f3_title": "Statistiques d’entraînement, de nutrition et de données corporelles.",
      "f3_copy": "Notez votre poids et vos mensurations, définissez un objectif de poids et suivez son évolution avec les tendances nutritionnelles et d’entraînement.",
      "f3_small": "Mesures, tendances, objectifs",
      "f4_title": "Récupération, sommeil, pas et pouls.",
      "f4_copy": "Consultez le sommeil, les pas, le contexte de fréquence cardiaque et les estimations de récupération liées à la charge lorsque les données sont disponibles. Widgets et activités en direct affichent certaines informations sur les appareils compatibles.",
      "f4_small": "Guidage d'entraînement, sans diagnostic",
      "f5_title": "Importez, sauvegardez et partagez vos données.",
      "f5_copy": "Importez l’historique d’entraînement depuis Hevy, Strong ou un fichier CSV. Sauvegardez vos données et partagez routines, plans, recettes et séances dans des formats portables.",
      "f5_small": "Contrôle local et souverain",
      "f6_title": "Reconnaissance des repas par IA transparente.",
      "f6_copy": "Capturez vos repas par photo ou texte, puis validez les portions, correspondances et macros calculées localement avant de sauvegarder.",
      "f6_small": "Photo, texte, grammes, contrôle",
      "intel_kicker": "IA, nutrition et modèles d’entraînement",
      "intel_heading": "Des estimations utiles, avec des limites claires.",
      "intel_intro": "La capture par IA et les estimations nutritionnelles ou d’entraînement répondent à des besoins différents. Chaque fonction a ses propres données, limites et étapes de vérification.",
      "intel_c1_label": "Reconnaissance de repas par IA",
      "intel_c1_title": "De l'assiette au journal, avec vérification",
      "intel_c1_copy": "Décrivez ou photographiez un repas. Le fournisseur d’IA choisi propose des aliments et des portions. Train Libre les associe au catalogue pour que vous puissiez vérifier et modifier le résultat avant l’enregistrement.",
      "intel_c1_p1": "Capture photo et texte",
      "intel_c1_p2": "Portions proposées",
      "intel_c1_p3": "Valeurs du catalogue",
      "intel_c1_p4": "Vérification avant enregistrement",
      "intel_c2_label": "Estimations et objectifs nutritionnels",
      "intel_c2_title": "Une estimation basée sur la tendance. Les objectifs restent les vôtres.",
      "intel_c2_copy": "La vue nutritionnelle rassemble vos apports quotidiens. Une revue hebdomadaire distincte présente la progression de vos objectifs et vous laisse décider si vous appliquez une proposition.",
      "nutrition_hub_caption": "Vue nutritionnelle",
      "nutrition_review_caption": "Revue hebdomadaire",
      "nutrition_hub_alt": "Vue nutritionnelle de Train Libre avec les apports du jour, l’hydratation, les compléments et les repas.",
      "nutrition_review_alt": "Revue hebdomadaire des objectifs nutritionnels de Train Libre avec la progression et les propositions.",
      "showcase_scroll_label": "Aperçu des écrans de l’application. Faites défiler horizontalement.",
      "intel_c2_p1": "Estimation du maintien",
      "intel_c2_p2": "Données suffisantes et incertitude",
      "intel_c2_p3": "Revue hebdomadaire distincte",
      "intel_c2_p4": "Vous appliquez les changements",
      "step1": "L’estimation utilise les apports enregistrés et les observations de poids lissées sur une fenêtre de 14 jours.",
      "step2": "Une revue hebdomadaire distincte vérifie la progression et les données avant de proposer un changement.",
      "step3": "Les objectifs de macros suivent des règles fixes de l’application. Une recommandation ne remplace pas vos objectifs actifs avant votre accord.",
      "priv_kicker": "Confidentialité & Propriété",
      "priv_heading": "Vos données restent locales.",
      "priv_copy": "Train Libre est conçu pour fonctionner hors-ligne. Vos données de suivi sont stockées localement par défaut, sans compte cloud obligatoire. Le partage, l'exportation et les requêtes IA n'ont lieu que si vous choisissez de les activer.",
      "priv_c1_title": "Local par défaut",
      "priv_c1_copy": "Vos entraînements, repas, mesures et l'état de l'application sont stockés exclusivement sur votre appareil.",
      "priv_c2_title": "Données portables",
      "priv_c2_copy": "Exportez et importez vos fichiers de sauvegarde ou utilisez les feuilles de partage sans hébergement distant.",
      "priv_c3_title": "Limites transparentes",
      "priv_c3_copy": "Les fonctions d'IA et de santé sont facultatives. Vos clés API et autorisations système restent sous votre contrôle unique.",
      "show_kicker": "Présentation du produit",
      "show_heading": "L'application en action.",
      "show_note": "L'interface utilise des surfaces sombres, une typographie soignée et des accents de couleur ciblés pour offrir la même clarté visuelle du journal à l'analyse.",
      "show_c1_title": "Journal quotidien",
      "show_c1_copy": "Vos repas, votre hydratation, vos suppléments et vos pas réunis dans une seule vue épurée.",
      "show_c2_title": "Séance en direct",
      "show_c2_copy": "Saisie des séries avec RIR, chronomètre de repos et historique de séance.",
      "show_c3_title": "Saisie par IA",
      "show_c3_copy": "La reconnaissance par photo ou texte génère des propositions modifiables, pas un enregistrement opaque.",
      "open_kicker": "Ouvert & Transparent",
      "open_heading": "Code public. Catalogues ouverts. Journal privé.",
      "open_copy": "Train Libre est open source sur GitHub et s'appuie sur des flux de données transparents plutôt que sur un suivi invisible.",
      "open_l1_title": "Développé en public",
      "open_l1_copy": "Le code source du projet est disponible sur GitHub. Les algorithmes et la gestion de la confidentialité y sont entièrement vérifiables.",
      "open_l2_title": "Catalogues ouverts",
      "open_l2_copy": "Les données alimentaires et d'exercices proviennent de sources publiques et collaboratives comme Open Food Facts, BLS et wger.",
      "open_l3_title": "Analyses transparentes",
      "open_l3_copy": "Les indicateurs de progression et de récupération sont calculés sur votre appareil à partir des données que vous choisissez de saisir.",
      "nav_about": "À propos",
      "footer_medical": "Les fonctions de fitness, nutrition, récupération et pouls sont des heuristiques non cliniques pour personnes en bonne santé, non des conseils médicaux. Elles ne s'appliquent pas aux troubles médicaux (troubles alimentaires/sommeil).",
      "footer_privacy": "Charte de confidentialité",
      "footer_imprint": "Mentions légales",
      "footer_terms": "Conditions d'utilisation",
      "footer_support": "Support",
      "imp_title": "Mentions légales",
      "support_hero_title": "Support & Contact pour Train Libre",
      "support_hero_copy": "Si vous avez des questions, rencontrez des problèmes ou souhaitez signaler un bug dans <strong>Train Libre</strong>, veuillez nous contacter via l'un de nos canaux de support officiels :",
      "support_email_title": "Support e-mail direct",
      "support_email_copy": 'Pour les demandes personnelles ou liées à votre compte, contactez-nous directement à l\'adresse : <a href="mailto:support@schotte.me">support@schotte.me</a>',
      "support_issues_title": "Suivi des bugs & Communauté",
      "support_issues_copy": 'Train Libre est Open Source. Vous pouvez directement consulter les bugs connus ou soumettre des rapports de bugs techniques sur notre dépôt GitHub : <a href="https://github.com/rfivesix/train-libre/issues" target="_blank">Soumettre un rapport de bug</a>',
      "support_meta_title": "Délai de réponse attendu",
      "support_meta_copy": "Nous sommes pleinement engagés à fournir des logiciels de haute qualité. Toutes les demandes d'assistance par e-mail sont généralement examinées et traitées sous <strong>48 heures</strong>.",
      "tos_hero_title": "Conditions d'utilisation (v1.9)",
      "tos_hero_copy": "Conditions simplifiées pour Train Libre. Hors-ligne, open source et respectueux de la vie privée.",
      "tos_toc_title": "Piliers",
      "tos_toc_1": "1. Pas de conseil médical",
      "tos_toc_2": "2. Exclusion de garantie / Garantie « en l'état »",
      "tos_toc_3": "3. Autonomie des données",
      "tos_toc_4": "4. Licence open source",
      "tos_p1_t": "1. Pas de conseil médical",
      "tos_p2_t": "2. Exclusion de garantie / Garantie « en l'état »",
      "tos_p3_t": "3. Autonomie des données",
      "tos_p4_t": "4. Licence open source",
      "legal_version": "Version 1.10",
      "legal_date": "4 décembre 2026",
      "imp_angaben": "Informations conformément à l'article 5 de la loi DDG Allemande :",
      "imp_service_provider": "Prestataire de services / Responsable de l'application Train Libre :",
      "imp_name": "Richard Georg Schotte",
      "imp_address": "Bundesallee 114<br>12161 Berlin<br>Allemagne",
      "imp_email": "E-Mail : feedback@schotte.me",
      "imp_phone": "Téléphone : (+49) 1520 6915571",
      "imp_rep_label": "Représentant légal :",
      "imp_rep_val": "Richard Georg Schotte (Développeur unique)",
      "imp_vat_label": "N° de TVA :",
      "imp_vat_val": "Non applicable",
      "priv_hero_title": "Vos données restent avec vous.",
      "priv_hero_copy": "Train Libre fonctionne hors-ligne. Toutes vos données sensibles de santé restent exclusivement sur votre appareil. Cette politique détaille comment vos données sont traitées localement et comment les fonctions facultatives interagissent avec des services tiers.",
      "p_1_t": "1. Responsable du traitement",
      "p_2_t": "2. Philosophie fondamentale",
      "p_3_t": "3. Données traitées localement",
      "p_3_a_t": "A. Catégories de données",
      "p_3_b_t": "B. Base légale du traitement",
      "p_4_t": "4. Services tiers & BYOK",
      "p_4_a_t": "A. Reconnaissance des repas par IA (Sur l'appareil & BYOK)",
      "p_4_b_t": "B. Mises à jour des catalogues",
      "p_5_t": "5. Données de santé du système",
      "p_5_a_t": "A. Import de données (Lecture)",
      "p_5_b_t": "B. Export de données (Écriture)",
      "p_6_t": "6. Sécurité des données, sauvegardes et télémétrie",
      "p_6_a_t": "A. Isolation applicative",
      "p_6_b_t": "B. Sauvegardes",
      "p_6_c_t": "C. Statistiques d'utilisation pseudonymisées optionnelles",
      "p_7_t": "7. Vos droits",
      "p_cont_t": "Contact",
      "learn_more": "En savoir plus",
      "nav_privacy_philosophy": "Philosophie",
      "nav_privacy_local": "Données locales",
      "nav_privacy_thirdparty": "Services & BYOK",
      "nav_privacy_rights": "Vos droits",
      "nav_imp_provider": "Prestataire",
      "nav_imp_contact": "Contact",
      "nav_imp_representative": "Représentant légal",
      "transparency_kicker": "Fonctionnement des modèles",
      "transparency_title": "Transparence des algorithmes",
      "goal_review_link": "Détails de la revue des objectifs",
      "macro_rules_link": "Règles des objectifs de macros",
      "transparency_intro": "Ces résumés présentent les données utilisées et les résultats. Les articles liés détaillent le fonctionnement et ses limites.",
      "deep_ai_title": "Capture de repas par IA",
      "deep_ai_copy": "L’IA propose des aliments et des portions. L’application les associe au catalogue pour vérification.",
      "deep_ai_b1": "Les totaux nutritionnels utilisent les aliments associés.",
      "deep_ai_b2": "Vérifiez et modifiez les propositions avant l’enregistrement.",
      "deep_tdee_title": "Estimation du maintien",
      "deep_tdee_copy": "Une estimation récursive combine les apports enregistrés, une tendance de poids lissée et une valeur initiale basée sur le profil.",
      "deep_tdee_b1": "Utilise une fenêtre de données de 14 jours.",
      "deep_tdee_b2": "Des données rares peuvent empêcher une mise à jour.",
      "deep_goals_title": "Revue hebdomadaire des objectifs nutritionnels",
      "deep_goals_copy": "La revue compare la progression enregistrée à l’objectif de poids actif et peut proposer la suite.",
      "deep_goals_b1": "Les vérifications des données et de compatibilité encadrent les ajustements.",
      "deep_goals_b2": "Une action de votre part est nécessaire pour appliquer une proposition.",
      "deep_macros_title": "Objectifs de macronutriments",
      "deep_macros_copy": "Un calcul déterministe répartit un objectif calorique entre protéines, lipides et glucides.",
      "deep_macros_b1": "Utilise le poids et l’objectif sélectionné.",
      "deep_macros_b2": "Règles fixes de l’application, pas une prescription individuelle.",
      "deep_progress_title": "Progression à l’entraînement",
      "deep_progress_copy": "Lorsqu’elle est activée, la séance peut proposer une cible de départ basée sur la dernière séance comparable.",
      "deep_progress_b1": "Désactivée par défaut ; les propositions restent modifiables.",
      "deep_progress_b2": "Seuls les exercices admissibles avec charge et répétitions reçoivent une cible.",
      "deep_1rm_title": "1RM estimé",
      "deep_1rm_copy": "La charge et les répétitions enregistrées produisent une estimation de force basée sur une formule.",
      "deep_1rm_b1": "Utilise l’équation de Brzycki dans sa plage de répétitions valide.",
      "deep_1rm_b2": "Une estimation, pas un maximum mesuré ni une évaluation de sécurité.",
      "deep_recovery_title": "Estimation de récupération musculaire",
      "deep_recovery_copy": "Les séries terminées admissibles contribuent à une estimation de charge décroissante dans le temps pour les muscles associés.",
      "deep_recovery_b1": "Utilise les détails des séries et les associations exercice-muscle.",
      "deep_recovery_b2": "Une heuristique de charge d’entraînement, pas une mesure de la récupération générale.",
      "deep_sleep_title": "Sleep Health Score (SHS v3)",
      "deep_sleep_copy": "Cette heuristique de 0 à 100 combine les données disponibles sur la durée, la continuité, les phases, l’horaire et la régularité du sommeil.",
      "deep_sleep_b1": "Les données manquantes réduisent la complétude du score.",
      "deep_sleep_b2": "Ce score n’est pas validé cliniquement et ne pose pas de diagnostic.",
      "show_c4_title": "Revue hebdomadaire des objectifs",
      "show_c4_copy": "Consultez la progression de votre objectif de poids et les propositions nutritionnelles avant d’appliquer un changement.",
      "show_c4_alt": "Revue hebdomadaire des objectifs nutritionnels dans Train Libre, avec progression et proposition à vérifier.",
      "meal_example": "Exemple de valeurs nutritionnelles",
        },
    it: {
      "nav_features": "Funzionalità",
      "nav_guidance": "Modelli e analisi",
      "nav_privacy": "Privacy",
      "nav_showcase": "Vetrina",
      "comparison_nav": "Confronta",
      "comparison_kicker": "Confronta le app fitness",
      "comparison_heading": "Confronta le funzioni a colpo d’occhio.",
      "comparison_intro": "Confronta Train Libre con 19 app per allenamento e nutrizione. La tabella rimanda alle fonti pubbliche e distingue iOS da Android.",
      "comparison_scroll_hint": "Scorri orizzontalmente per confrontare le app.",
      "comparison_docs_link": "Metodo e fonti nella documentazione",
      "comparison_feature_column": "Funzione",
      "comparison_cat_pricing": "Prezzo",
      "comparison_feature_price": "Modello di prezzo",
      "comparison_feature_social_feed": "Feed social o community nell’app",
      "comparison_feature_data_export": "Esportazione dei dati",
      "comparison_status_no": "Non incluso (confermato)",
      "comparison_price_free": "Gratis",
      "comparison_price_freemium": "Piano gratuito + piano a pagamento",
      "comparison_price_subscription": "Abbonamento",
      "comparison_platform_ios": "iOS",
      "comparison_platform_android": "Android",
      "comparison_cat_training": "Allenamento",
      "comparison_cat_nutrition": "Nutrizione",
      "comparison_cat_tracking": "Salute e dati corporei",
      "comparison_cat_ownership": "Dati e controllo",
      "comparison_feature_workout_log": "Registrazione allenamenti (serie, ripetizioni, carico)",
      "comparison_feature_workout_plans": "Routine e piani di allenamento",
      "comparison_feature_workout_guidance": "Allenamenti generati o suggerimenti di progressione",
      "comparison_feature_workout_analytics": "Storico e analisi della forza",
      "comparison_feature_food_logging": "Diario alimentare e calorie",
      "comparison_feature_macro_targets": "Obiettivi e monitoraggio dei macronutrienti",
      "comparison_feature_barcode": "Ricerca alimenti tramite codice a barre",
      "comparison_feature_photo_meals": "Registrazione pasti con foto o IA",
      "comparison_feature_body_metrics": "Peso e misure corporee",
      "comparison_feature_adaptive_energy": "Obiettivi energetici o calorici adattivi",
      "comparison_feature_health_sync": "Integrazione Apple Health o Health Connect",
      "comparison_feature_sleep_recovery": "Dati su sonno, recupero o prontezza",
      "comparison_feature_offline": "Uso locale o offline documentato",
      "comparison_feature_open_source": "Codice open source o self-hosting",
      "comparison_status_yes": "Documentato",
      "comparison_status_partial": "Parziale o limitato alla piattaforma",
      "comparison_status_unknown": "Non documentato",
      "comparison_status_na": "Non applicabile o non disponibile",
      "comparison_legend": "Legenda del confronto",
      "comparison_table_region_home": "Tabella comparativa delle app; scorri orizzontalmente per confrontarle tutte",
      "comparison_table_region_docs": "Tabella comparativa; scorri orizzontalmente per confrontare tutte le app",
      "comparison_review_note": "Fonti: pagine prodotto pubbliche e schede ufficiali delle app, verificate il 21 ottobre 2026. Il prezzo indica il modello tariffario; gli importi variano in base al paese e allo store. Un dato mancante non prova che una funzione sia assente.",
      "hero_statement": "Prendi il controllo di ogni ripetizione, pasto, caloria e segnale di recupero.",
      "hero_copy": "Un'app open source e offline-first per registrare allenamenti, routine e piani, alimentazione, dati corporei e recupero, con acquisizione dei pasti tramite IA sempre verificabile. Senza pubblicità né account obbligatorio.",
      "hero_cta_ios": "App Store",
      "hero_cta_android": "Android (Obtainium)",
      "hero_cta_android_download": "Android (F-Droid)",
      "feat_kicker": "Punti di forza",
      "feat_heading": "Costruito per il tracciamento serio, senza distrazioni.",
      "feat_copy": "Train Libre mantiene semplice l'interfaccia quotidiana preservando un database ricco, consentendo di registrare con precisione, analizzare onestamente e comprendere i progressi nel tempo.",
      "f1_title": "Piani e routine, registrati serie dopo serie.",
      "f1_copy": "Crea piani settimanali dalle routine, programma i giorni di riposo e consulta lo storico degli allenamenti. Registra ripetizioni, carico, RIR, superset e pause serie dopo serie. I suggerimenti di progressione sono disattivati di default.",
      "f1_small": "Piani, routine, cronologia allenamenti",
      "f2_title": "Nutrizione, idratazione e integratori insieme.",
      "f2_copy": "Traccia pasti, macro, idratazione e integratori. Un catalogo scaricabile permette anche di cercare alimenti generici offline.",
      "f2_small": "Cibo, acqua, macro, dosi",
      "f3_title": "Statistiche su allenamento, nutrizione e dati corporei.",
      "f3_copy": "Registra peso e misurazioni, imposta un obiettivo di peso e controlla i progressi insieme alle tendenze nutrizionali e di allenamento.",
      "f3_small": "Misurazioni, tendenze, obiettivi",
      "f4_title": "Recupero, sonno, passi e frequenza cardiaca.",
      "f4_copy": "Consulta sonno, passi, dati contestuali sulla frequenza cardiaca e stime di recupero basate sul carico quando i dati sono disponibili. Widget e attività in tempo reale mostrano alcune informazioni sui dispositivi supportati.",
      "f4_small": "Guida all'allenamento, non diagnosi medica",
      "f5_title": "Importa, salva e condividi i tuoi dati.",
      "f5_copy": "Importa la cronologia degli allenamenti da Hevy, Strong o CSV. Esegui backup e condividi routine, piani, ricette e allenamenti in formati portatili.",
      "f5_small": "Controllo locale e sovrano",
      "f6_title": "Riconoscimento pasti tramite IA trasparente.",
      "f6_copy": "Cattura i pasti tramite foto o testo, quindi verifica porzioni, corrispondenze alimentari e macro calcolati localmente prima di salvare.",
      "f6_small": "Foto, testo, grammi, verifica",
      "intel_kicker": "IA, nutrizione e modelli di allenamento",
      "intel_heading": "Stime utili, con limiti chiari.",
      "intel_intro": "L’acquisizione con IA e le stime nutrizionali o di allenamento risolvono problemi diversi. Ogni funzione ha input, limiti e verifiche specifici.",
      "intel_c1_label": "Riconoscimento pasti tramite IA",
      "intel_c1_title": "Dal piatto al diario, con verifica",
      "intel_c1_copy": "Descrivi o fotografa un pasto. Il provider IA scelto propone alimenti e porzioni. Train Libre li abbina agli alimenti del catalogo, così puoi controllare e modificare il risultato prima di salvarlo.",
      "intel_c1_p1": "Cattura foto e testo",
      "intel_c1_p2": "Porzioni suggerite",
      "intel_c1_p3": "Valori dal catalogo",
      "intel_c1_p4": "Controllo prima del salvataggio",
      "intel_c2_label": "Stime e obiettivi nutrizionali",
      "intel_c2_title": "Una stima basata sull’andamento. Gli obiettivi restano tuoi.",
      "intel_c2_copy": "La panoramica nutrizionale raccoglie i dati giornalieri. Una revisione settimanale separata mostra i progressi e ti lascia decidere se applicare una modifica suggerita.",
      "nutrition_hub_caption": "Panoramica nutrizionale",
      "nutrition_review_caption": "Revisione settimanale",
      "nutrition_hub_alt": "Panoramica nutrizionale di Train Libre con valori giornalieri, idratazione, integratori e pasti.",
      "nutrition_review_alt": "Revisione settimanale degli obiettivi nutrizionali di Train Libre con progressi e proposte.",
      "showcase_scroll_label": "Anteprima delle schermate dell’app. Scorri orizzontalmente.",
      "intel_c2_p1": "Stima del mantenimento",
      "intel_c2_p2": "Adeguatezza dei dati e incertezza",
      "intel_c2_p3": "Revisione settimanale separata",
      "intel_c2_p4": "Applichi tu le modifiche",
      "step1": "La stima usa gli apporti registrati e le osservazioni del peso smussate in una finestra di 14 giorni.",
      "step2": "Una revisione settimanale separata controlla i progressi e i dati prima di proporre una modifica.",
      "step3": "Gli obiettivi dei macronutrienti seguono regole fisse dell’app. Le raccomandazioni non sostituiscono gli obiettivi attivi finché non le applichi.",
      "priv_kicker": "Privacy & Proprietà",
      "priv_heading": "I tuoi dati rimangono locali.",
      "priv_copy": "Train Libre è offline-first. I tuoi dati di tracciamento sono gestiti localmente per impostazione predefinita, senza account cloud obbligatorio. Condivisione, esportazione e chiamate IA avvengono solo se decidi di attivarle.",
      "priv_c1_title": "Locale per impostazione predefinita",
      "priv_c1_copy": "I tuoi allenamenti, pasti, misurazioni e lo stato dell'app sono memorizzati esclusivamente sul tuo dispositivo.",
      "priv_c2_title": "Dati portabili",
      "priv_c2_copy": "Esporta e importa i tuoi backup in formato JSON o usa le schede di condivisione del sistema senza server remoti.",
      "priv_c3_title": "Limiti chiari",
      "priv_c3_copy": "Le funzioni IA e di salute sono opzionali. Le chiavi API e i permessi del sistema rimangono sotto il tuo controllo esclusivo.",
      "show_kicker": "Vetrina del prodotto",
      "show_heading": "L'applicazione in azione.",
      "show_note": "L'interfaccia utilizza sfondi scuri, tipografia curata e accenti di colore mirati per offrire la stessa chiarezza visiva dal diario all'analisi.",
      "show_c1_title": "Diario quotidiano",
      "show_c1_copy": "Pasti, idratazione, integratori e passi uniti in un'unica vista pulita.",
      "show_c2_title": "Sessione in corso",
      "show_c2_copy": "Registrazione delle serie con RIR, timer di recupero e cronologia delle sessioni.",
      "show_c3_title": "Revisione pasti IA",
      "show_c3_copy": "Il riconoscimento da foto o testo genera proposte modificabili, non un salvataggio automatico opaco.",
      "open_kicker": "Aperto & Trasparente",
      "open_heading": "Codice pubblico. Cataloghi aperti. Diario privato.",
      "open_copy": "Train Libre è open source su GitHub e si basa su flussi di dati chiari piuttosto che su tracciamenti invisibili.",
      "open_l1_title": "Sviluppato in pubblico",
      "open_l1_copy": "Il codice sorgente del progetto è disponibile su GitHub. Gli algoritmi e la gestione della privacy sono completamente verificabili.",
      "open_l2_title": "Cataloghi aperti",
      "open_l2_copy": "I dati alimentari e degli esercizi provengono da fonti pubbliche e collaborative come Open Food Facts e wger.",
      "open_l3_title": "Analisi trasparenti",
      "open_l3_copy": "Gli indicatori di progresso e recupero sono calcolati sul tuo dispositivo in base ai dati che scegli di inserire.",
      "nav_about": "Informazioni",
      "footer_medical": "Le funzioni per fitness, nutrizione, recupero e pulsazioni sono euristiche non cliniche per soggetti sani, non consigli medici. Non si applicano a condizioni mediche (come disturbi alimentari/sonno).",
      "footer_privacy": "Informativa sulla privacy",
      "footer_imprint": "Note legali",
      "footer_terms": "Termini di servizio",
      "footer_support": "Supporto",
      "imp_title": "Note legali",
      "support_hero_title": "Supporto & Contatti per Train Libre",
      "support_hero_copy": "Se hai domande, riscontri problemi o desideri segnalare un bug in <strong>Train Libre</strong>, ti preghiamo di contattarci tramite uno dei nostri canali di supporto ufficiali:",
      "support_email_title": "Supporto email diretto",
      "support_email_copy": 'Per richieste personali o relative all\'account, contattaci direttamente all\'indirizzo: <a href="mailto:support@schotte.me">support@schotte.me</a>',
      "support_issues_title": "Tracciamento dei problemi & Community",
      "support_issues_copy": 'Train Libre è Open Source. Puoi sfogliare direttamente i bug noti o inviare segnalazioni di problemi tecnici sulla nostra repository GitHub: <a href="https://github.com/rfivesix/train-libre/issues" target="_blank">Invia una segnalazione</a>',
      "support_meta_title": "Tempo di risposta previsto",
      "support_meta_copy": "Ci impegniamo al massimo per garantire un'elevata qualità del software. Tutte le richieste di supporto via email vengono solitamente esaminate e riscontrate entro <strong>48 ore</strong>.",
      "tos_hero_title": "Termini di servizio (v1.9)",
      "tos_hero_copy": "Termini di servizio semplificati per Train Libre. Offline-first, open source e rispettoso della privacy.",
      "tos_toc_title": "Pilastri",
      "tos_toc_1": "1. Nessun consiglio medico",
      "tos_toc_2": "2. Esclusione di garanzia / Garanzia «così com'è»",
      "tos_toc_3": "3. Autonomia dei dati",
      "tos_toc_4": "4. Licenza open source",
      "tos_p1_t": "1. Nessun consiglio medico",
      "tos_p2_t": "2. Esclusione di garanzia / Garanzia «così com'è»",
      "tos_p3_t": "3. Autonomia dei dati",
      "tos_p4_t": "4. Licenza open source",
      "legal_version": "Versione 1.10",
      "legal_date": "4 dicembre 2026",
      "imp_angaben": "Informazioni ai sensi dell'art. 5 della legge tedesca DDG:",
      "imp_service_provider": "Fornitore di servizi / Responsabile dell'applicazione Train Libre:",
      "imp_name": "Richard Georg Schotte",
      "imp_address": "Bundesallee 114<br>12161 Berlin<br>Germania",
      "imp_email": "E-Mail: feedback@schotte.me",
      "imp_phone": "Telefono: (+49) 1520 6915571",
      "imp_rep_label": "Rappresentante legale:",
      "imp_rep_val": "Richard Georg Schotte (Sviluppatore unico)",
      "imp_vat_label": "P. IVA:",
      "imp_vat_val": "Non disponibile",
      "priv_hero_title": "I tuoi dati restano con te.",
      "priv_hero_copy": "Train Libre funziona offline. Tutti i tuoi dati sanitari sensibili rimangono esclusivamente sul tuo dispositivo. Questa informativa spiega come gestiamo i tuoi dati localmente e come le funzioni opzionali interagiscono con servizi di terze parti.",
      "p_1_t": "1. Titolare del trattamento",
      "p_2_t": "2. Filosofia fondamentale",
      "p_3_t": "3. Dati elaborati localmente",
      "p_3_a_t": "A. Categorie di dati elaborati",
      "p_3_b_t": "B. Base giuridica del trattamento",
      "p_4_t": "4. Integrazioni di terze parti / BYOK",
      "p_4_a_t": "A. Riconoscimento pasti tramite IA (Sul dispositivo & BYOK)",
      "p_4_b_t": "B. Aggiornamento dei cataloghi offline (Open Food Facts, BLS e wger)",
      "p_5_t": "5. Interfacce dati sanitari del sistema",
      "p_5_a_t": "A. Importazione dei dati (Lettura)",
      "p_5_b_t": "B. Esportazione dei dati (Scrittura)",
      "p_6_t": "6. Sicurezza dei dati, backup e telemetria",
      "p_6_a_t": "A. Isolamento dei dati",
      "p_6_b_t": "B. Backup manuali e automatici",
      "p_6_c_t": "C. Statistiche d'uso pseudonimizzate opzionali",
      "p_7_t": "7. Diritti dell'interessato",
      "p_cont_t": "Contatto",
      "learn_more": "Scopri di più",
      "nav_privacy_philosophy": "Filosofia",
      "nav_privacy_local": "Dati locali",
      "nav_privacy_thirdparty": "Servizi & BYOK",
      "nav_privacy_rights": "I tuoi diritti",
      "nav_imp_provider": "Fornitore",
      "nav_imp_contact": "Contatto",
      "nav_imp_representative": "Rappresentante legale",
      "transparency_kicker": "Come funzionano i modelli",
      "transparency_title": "Trasparenza degli algoritmi",
      "goal_review_link": "Dettagli revisione obiettivi",
      "macro_rules_link": "Regole degli obiettivi macro",
      "transparency_intro": "Queste sintesi descrivono input e risultati di ogni funzione. Gli articoli collegati documentano implementazione e limiti.",
      "deep_ai_title": "Acquisizione pasti con IA",
      "deep_ai_copy": "L’IA propone alimenti e porzioni; l’app li abbina al catalogo perché tu possa verificarli.",
      "deep_ai_b1": "I totali nutrizionali usano gli alimenti abbinati.",
      "deep_ai_b2": "Controlla e modifica i suggerimenti prima di salvare.",
      "deep_tdee_title": "Stima del mantenimento",
      "deep_tdee_copy": "Una stima ricorsiva combina gli apporti registrati, una tendenza del peso smussata e un valore iniziale basato sul profilo.",
      "deep_tdee_b1": "Usa una finestra di input di 14 giorni.",
      "deep_tdee_b2": "Dati insufficienti possono impedire l’aggiornamento.",
      "deep_goals_title": "Revisione settimanale degli obiettivi nutrizionali",
      "deep_goals_copy": "La revisione confronta i progressi registrati con l’obiettivo di peso attivo e può proporre i prossimi passi.",
      "deep_goals_b1": "I controlli sui dati e sulla compatibilità limitano gli adeguamenti.",
      "deep_goals_b2": "Per applicare una proposta è necessaria un’azione dell’utente.",
      "deep_macros_title": "Obiettivi dei macronutrienti",
      "deep_macros_copy": "Un allocatore deterministico suddivide l’obiettivo calorico tra proteine, grassi e carboidrati.",
      "deep_macros_b1": "Usa il peso corporeo e l’obiettivo selezionato.",
      "deep_macros_b2": "Regole fisse dell’app, non una prescrizione individuale.",
      "deep_progress_title": "Progressione dell’allenamento",
      "deep_progress_copy": "Se attiva, la sessione può suggerire un obiettivo iniziale basato sull’ultima sessione comparabile.",
      "deep_progress_b1": "Disattivata di default; i suggerimenti sono modificabili.",
      "deep_progress_b2": "Ricevono obiettivi solo gli esercizi idonei con carico e ripetizioni.",
      "deep_1rm_title": "Massimale stimato a una ripetizione",
      "deep_1rm_copy": "Carico e ripetizioni registrati producono una stima della forza basata su una formula.",
      "deep_1rm_b1": "Usa l’equazione di Brzycki entro l’intervallo di ripetizioni valido.",
      "deep_1rm_b2": "È una stima, non un massimale misurato né una valutazione di sicurezza.",
      "deep_recovery_title": "Stima del recupero muscolare",
      "deep_recovery_copy": "Le serie completate idonee contribuiscono a una stima del carico che decade nel tempo per i muscoli associati.",
      "deep_recovery_b1": "Usa i dettagli delle serie e le associazioni esercizio-muscolo.",
      "deep_recovery_b2": "Un’euristica del carico di allenamento, non una misura del recupero generale.",
      "deep_sleep_title": "Sleep Health Score (SHS v3)",
      "deep_sleep_copy": "Un’euristica da 0 a 100 combina i dati disponibili su durata, continuità, fasi, orario e regolarità del sonno.",
      "deep_sleep_b1": "I dati mancanti influiscono sulla completezza del punteggio.",
      "deep_sleep_b2": "Non è un punteggio clinicamente validato né una diagnosi.",
      "show_c4_title": "Revisione settimanale degli obiettivi",
      "show_c4_copy": "Controlla i progressi dell’obiettivo di peso e le proposte nutrizionali prima di applicare una modifica.",
      "show_c4_alt": "Revisione settimanale degli obiettivi nutrizionali in Train Libre, con progressi e proposta da verificare.",
      "meal_example": "Esempio di valori nutrizionali",
        },
    ja: {
      "nav_features": "機能",
      "nav_privacy": "プライバシー",
      "nav_showcase": "ショーケース",
      "comparison_nav": "比較",
      "comparison_kicker": "フィットネスアプリを比較",
      "comparison_heading": "機能をひと目で比較できます。",
      "comparison_intro": "Train Libreを19種類のトレーニング・栄養アプリと比較できます。公開情報へのリンクを掲載し、iOSとAndroidを分けて表示します。",
      "comparison_scroll_hint": "左右にスクロールしてアプリを比較してください。",
      "comparison_docs_link": "比較方法と出典（ドキュメント）",
      "comparison_feature_column": "機能",
      "comparison_cat_pricing": "料金",
      "comparison_feature_price": "料金モデル",
      "comparison_feature_social_feed": "アプリ内ソーシャルフィードまたはコミュニティ",
      "comparison_feature_data_export": "データのエクスポート",
      "comparison_status_no": "非対応（確認済み）",
      "comparison_price_free": "無料",
      "comparison_price_freemium": "無料プラン＋有料プラン",
      "comparison_price_subscription": "サブスクリプション",
      "comparison_platform_ios": "iOS",
      "comparison_platform_android": "Android",
      "comparison_cat_training": "トレーニング",
      "comparison_cat_nutrition": "栄養",
      "comparison_cat_tracking": "健康・身体データ",
      "comparison_cat_ownership": "データと管理",
      "comparison_feature_workout_log": "ワークアウト記録（セット、回数、重量）",
      "comparison_feature_workout_plans": "ルーティンとトレーニングプラン",
      "comparison_feature_workout_guidance": "ワークアウト生成または進捗提案",
      "comparison_feature_workout_analytics": "履歴と筋力分析",
      "comparison_feature_food_logging": "食事日記とカロリー記録",
      "comparison_feature_macro_targets": "主要栄養素の目標と記録",
      "comparison_feature_barcode": "バーコードで食品検索",
      "comparison_feature_photo_meals": "写真またはAIによる食事記録",
      "comparison_feature_body_metrics": "体重と身体測定",
      "comparison_feature_adaptive_energy": "適応型エネルギー・カロリー目標",
      "comparison_feature_health_sync": "Apple HealthまたはHealth Connect連携",
      "comparison_feature_sleep_recovery": "睡眠、回復、コンディションの分析",
      "comparison_feature_offline": "ローカルまたはオフライン利用の記載",
      "comparison_feature_open_source": "オープンソースまたはセルフホスト",
      "comparison_status_yes": "公開情報で確認",
      "comparison_status_partial": "一部対応またはプラットフォーム限定",
      "comparison_status_unknown": "公開情報で未確認",
      "comparison_status_na": "対象外または利用不可",
      "comparison_legend": "比較表の凡例",
      "comparison_table_region_home": "アプリ比較表。左右にスクロールしてすべてのアプリを比較できます",
      "comparison_table_region_docs": "比較表。左右にスクロールしてすべてのアプリを比較できます",
      "comparison_review_note": "出典：各アプリの公開製品ページと公式ストア掲載情報。2026年10月21日に確認。価格欄は料金モデルを示します。金額は国やストアにより異なります。公開情報に記載がないことは、機能が存在しない証拠ではありません。",
      "hero_statement": "すべてのレップ、食事、カロリー、回復シグナルを管理する。",
      "hero_copy": "ワークアウト、ルーティンやトレーニングプラン、栄養、身体データ、回復を記録し、確認可能なAI食事記録も利用できるオープンソースのローカルファーストアプリ。広告や必須アカウントはありません。",
      "hero_cta_ios": "App Store",
      "hero_cta_android": "Android (Obtainium)",
      "hero_cta_android_download": "Android (F-Droid)",
      "feat_kicker": "主な特徴",
      "feat_heading": "雑音のない、本格的な追跡のために。",
      "feat_copy": "Train Libreは日常の操作面をシンプルに保ちつつ、詳細なデータベースを構築することで、正確に記録し、客観的に評価し、時間の経過とともに進歩を理解できるようにします。",
      "f1_title": "プランとルーティンをセットごとに記録。",
      "f1_small": "プラン、ルーティン、ワークアウト履歴",
      "f2_title": "栄養、水分補給、サプリメントを一元管理。",
      "f2_copy": "食事、マクロ、水分補給、サプリメントを記録できます。ダウンロード可能な食品カタログを使えば、一般食品をオフラインで検索できます。",
      "f2_small": "食事、水分、マクロ、摂取量",
      "f3_title": "トレーニング・栄養・身体データの統計。",
      "f3_small": "測定値、トレンド、目標",
      "f4_title": "回復、睡眠、歩数、脈拍のインサイト。",
      "f4_small": "医療診断ではなく、トレーニングガイダンス",
      "f5_title": "データを取り込み、保存し、共有。",
      "f5_copy": "Hevy、Strong、CSVからトレーニング履歴を取り込めます。バックアップを作成し、ルーティン、プラン、レシピ、ワークアウトを共有できます。",
      "f5_small": "ローカルファーストの制御",
      "f6_title": "確認可能なAI食事認識。",
      "f6_copy": "写真やテキストから食事をキャプチャし、保存する前にポーション、一致する食品、警告、ローカルで計算された栄養成分を確認します。",
      "f6_small": "写真、テキスト、グラム数、確認",
      "intel_c1_label": "AI食事認識",
      "intel_c1_title": "お皿からログへ、チェックポイント付き",
      "intel_c1_p1": "写真とテキストのキャプチャ",
      "priv_kicker": "プライバシーと所有権",
      "priv_heading": "データはまずローカルに。",
      "priv_copy": "Train Libreはオフラインファーストです。追跡データはデフォルトでデバイス内に保存され、アカウントの作成は不要です。エクスポート、ヘルスケア連携、AI meal機能はユーザーが選択した場合のみ実行されます。",
      "priv_c1_title": "デフォルトでローカル",
      "priv_c1_copy": "ワークアウト、食事、測定値、およびアプリの状態は、デバイス内のローカルストレージに保存されます。",
      "priv_c2_title": "必要な時に持ち運び可能",
      "priv_c2_copy": "JSON形式でのエクスポート、インポート、共有機能により、外部サーバーを介さずにデータを移動できます。",
      "priv_c3_title": "明確な境界線",
      "priv_c3_copy": "オプションのAIおよびヘルスケア機能は切り離されており、APIキーと権限はユーザー自身が制御します。",
      "show_kicker": "ショーケース",
      "show_heading": "実際のアプリ画面",
      "show_note": "ダークな表面、洗練されたタイポグラフィ、透明感のあるコントロールが、記録からAIキャプチャ、トレーニングレビューまで一貫したビジュアル言語を構成します。",
      "show_c1_title": "デイリーダイアリー",
      "show_c1_copy": "栄養、水分、サプリメント、歩数を1つの落ち着いたビューに統合。",
      "show_c2_title": "ライブワークアウト",
      "show_c2_copy": "RIR、レストタイマー、セッション進行状況を含むセットレベルの記録。",
      "show_c3_title": "AI食事認識",
      "show_c3_copy": "写真やテキスト入力から編集可能な食事エントリーを提案（ブラックボックスでの自動保存は行いません）。",
      "open_kicker": "オープン＆トランスペアレント",
      "open_heading": "公開コード。オープンなカタログ。プライベートな記録。",
      "open_copy": "Train LibreはGitHubで公開されており、不透明なトラッキングループではなく、透明なデータフローに基づいて構築されています。",
      "open_l1_title": "オープンに開発",
      "open_l1_copy": "プロジェクトのソースコードはGitHubで公開されており、アプリの挙動、プライバシー管理が完全に可視化されています。",
      "open_l2_title": "オープンなカタログ統合",
      "open_l2_copy": "食品およびエクササイズのデータは、Open Food Factsやwgerなどの公開コラボレーションソースに基づいています。",
      "open_l3_title": "透明性の高いアナリティクス",
      "open_l3_copy": "進捗、回復、一貫性、栄養のインサイトは、記録されたデータに基づいてデバイス内で計算されます。",
      "nav_about": "プロジェクトについて",
      "footer_medical": "フィットネス、栄養、回復、脈拍機能は健康な方向けの非臨床的なヒューリスティックであり、医療的助言ではありません。疾患（摂食障害や睡眠障害など）には適用されません。",
      "footer_privacy": "プライバシーポリシー",
      "footer_imprint": "免責事項",
      "footer_terms": "利用規約",
      "footer_support": "サポート",
      "imp_title": "免責事項",
      "support_hero_title": "Train Libre サポート＆連絡先",
      "support_hero_copy": "質問がある場合、問題が発生した場合、または <strong>Train Libre</strong> のバグを報告したい場合は、公式の開発者サポートチャネルのいずれかからご連絡ください。",
      "support_email_title": "直接メールサポート",
      "support_email_copy": '個人またはアカウント関連のお問い合わせは、以下まで直接ご連絡ください: <a href="mailto:support@schotte.me">support@schotte.me</a>',
      "support_issues_title": "課題トラッカー＆コミュニティ",
      "support_issues_copy": 'Train Libreはオープンソースです。既知のバグを直接閲覧するか、GitHubリポジトリで技術的な問題報告を送信できます: <a href="https://github.com/rfivesix/train-libre/issues" target="_blank">バグ報告を送信</a>',
      "support_meta_title": "予想される応答時間",
      "support_meta_copy": "私たちは高いソフトウェア品質に全力を尽くしています。メールによるすべてのサポートリクエストは、通常 <strong>48時間</strong> 以内に確認され、返信されます。",
      "tos_hero_title": "利用規約 (v1.9)",
      "tos_hero_copy": "Train Libreのシンプルな利用規約。ローカルファースト、オープンソース、プライバシー尊重。",
      "tos_toc_title": "柱",
      "tos_toc_1": "1. 医療アドバイスの排除",
      "tos_toc_2": "2. 免責事項／現状有姿（As-Is）の保証否認",
      "tos_toc_3": "3. データの自主性",
      "tos_toc_4": "4. オープンソースによる統治",
      "tos_p1_t": "1. 医療アドバイスの排除",
      "tos_p2_t": "2. 免責事項／現状有姿（As-Is）の保証否認",
      "tos_p3_t": "3. データの自主性",
      "tos_p4_t": "4. オープンソースによる統治",
      "legal_version": "バージョン 1.10",
      "legal_date": "2026年12月4日",
      "imp_angaben": "ドイツDDG法第5条に基づく情報：",
      "imp_service_provider": "サービスプロバイダー/Train Libreアプリ責任者：",
      "imp_name": "Richard Georg Schotte",
      "imp_address": "Bundesallee 114<br>12161 Berlin<br>ドイツ",
      "imp_email": "Eメール：feedback@schotte.me",
      "imp_phone": "電話番号：(+49) 1520 6915571",
      "imp_rep_label": "代表者：",
      "imp_rep_val": "Richard Georg Schotte (個人開発者)",
      "imp_vat_label": "VAT-ID（売上税ID）：",
      "imp_vat_val": "なし（免除）",
      "priv_hero_title": "データはあなたの手元に留まります。",
      "priv_hero_copy": "Train Libreはオフラインで動作します。機密性の高い健康データはデバイス内のみに保存されます。このポリシーでは、データがローカルでどのように処理されるか、またオプション機能がサードパーティサービスとどのように連携するかを説明します。",
      "p_1_t": "1. データ管理者",
      "p_2_t": "2. 基本理念",
      "p_3_t": "3. ローカルで処理されるデータ",
      "p_3_a_t": "A. 処理されるデータのカテゴリ",
      "p_3_b_t": "B. 処理の法的根拠",
      "p_4_t": "4. サードパーティ連携/BYOK",
      "p_4_a_t": "A. AIによる食事認識（オンデバイス＆BYOK）",
      "p_4_b_t": "B. オフラインカタログの更新（Open Food Facts、BLS、wger）",
      "p_5_t": "5. システムのヘルスデータ連携",
      "p_5_a_t": "A. データ読み込み",
      "p_5_b_t": "B. データ書き込み",
      "p_6_t": "6. データセキュリティ、バックアップおよびテレメトリ",
      "p_6_a_t": "A. データ隔離",
      "p_6_b_t": "B. バックアップ",
      "p_6_c_t": "C. 任意の仮名化利用統計",
      "p_7_t": "7. データ主体の権利",
      "p_cont_t": "連絡先",
      "learn_more": "詳細はこちら",
      "nav_privacy_philosophy": "理念",
      "nav_privacy_local": "ローカルデータ",
      "nav_privacy_thirdparty": "外部連携＆BYOK",
      "nav_privacy_rights": "ユーザーの権利",
      "nav_imp_provider": "プロバイダー",
      "nav_imp_contact": "連絡先",
      "nav_imp_representative": "代表者",
      "nav_guidance": "モデルと分析",
      "intel_kicker": "AI、栄養、トレーニングのモデル",
      "intel_heading": "役立つ推定と、その明確な限界。",
      "intel_intro": "AIによる食事記録と、栄養・トレーニングの推定は別の機能です。それぞれ入力データ、限界、確認手順が異なります。",
      "intel_c1_copy": "食事を文章または写真で入力します。選択したAIプロバイダーが食品と量を提案し、Train Libreがカタログの食品に照合します。保存前に内容を確認・編集できます。",
      "intel_c1_p2": "量の提案",
      "intel_c1_p3": "カタログに基づく栄養値",
      "intel_c1_p4": "保存前に確認",
      "intel_c2_label": "栄養の推定と目標",
      "intel_c2_title": "傾向に基づく推定。目標はあなたが決めます。",
      "intel_c2_copy": "栄養の概要画面で1日の摂取量を確認できます。週次レビューでは目標の進捗を確認し、提案された変更を適用するか自分で判断できます。",
      "nutrition_hub_caption": "栄養の概要",
      "nutrition_review_caption": "週次目標レビュー",
      "nutrition_hub_alt": "1日の摂取量、水分、サプリメント、食事を表示するTrain Libreの栄養概要画面。",
      "nutrition_review_alt": "進捗と目標の提案を表示するTrain Libreの週次栄養目標レビュー。",
      "showcase_scroll_label": "アプリ画面のプレビュー。横方向にスクロールできます。",
      "intel_c2_p1": "維持カロリーの推定",
      "intel_c2_p2": "データの十分性と不確実性",
      "intel_c2_p3": "独立した週次目標レビュー",
      "intel_c2_p4": "目標の変更は自分で適用",
      "step1": "14日間の記録を使い、摂取量と平滑化した体重の観測値から維持カロリーを推定します。",
      "step2": "別の週次レビューで目標の進捗とデータの十分性を確認してから、変更を提案します。",
      "step3": "マクロ目標はアプリの固定ルールに従います。提案を適用するまで現在の目標は置き換わりません。",
      "goal_review_link": "目標レビューの詳細",
      "macro_rules_link": "マクロ目標のルール",
      "transparency_kicker": "モデルの仕組み",
      "transparency_title": "アルゴリズムの透明性",
      "transparency_intro": "各機能が使うデータと返す結果を簡潔に紹介します。リンク先の記事で実装の詳細と制限を説明しています。",
      "f1_copy": "ルーティンから週間プランを作り、休養日を設定してワークアウト履歴を確認できます。回数、重量、RIR、スーパーセット、休憩時間をセットごとに記録します。進行提案は初期設定でオフです。",
      "f3_copy": "体重と身体測定値を記録し、体重目標を設定して、栄養やトレーニングの傾向と合わせて進捗を確認できます。",
      "f4_copy": "データが利用可能な場合、睡眠、歩数、心拍数のコンテキスト、トレーニング負荷に基づく回復推定を確認できます。対応デバイスでは、ウィジェットやワークアウトのライブ表示で一部の情報を確認できます。",
      "deep_ai_title": "AI食事記録",
      "deep_ai_copy": "AIが食品と量を提案し、アプリがカタログの食品に照合して確認できるようにします。",
      "deep_ai_b1": "栄養合計は照合された食品データを使います。",
      "deep_ai_b2": "保存前に提案を確認・編集できます。",
      "deep_tdee_title": "維持カロリーの推定",
      "deep_tdee_copy": "記録された摂取量、平滑化した体重傾向、プロフィールに基づく初期値を再帰的に組み合わせます。",
      "deep_tdee_b1": "14日間の入力期間を使います。",
      "deep_tdee_b2": "データが少ない場合、観測値による更新が行われないことがあります。",
      "deep_goals_title": "週次の栄養目標レビュー",
      "deep_goals_copy": "記録された進捗を現在の体重目標と比較し、次の対応を提案する場合があります。",
      "deep_goals_b1": "データと互換性の確認が調整条件になります。",
      "deep_goals_b2": "提案の適用にはユーザー操作が必要です。",
      "deep_macros_title": "マクロ栄養素の目標",
      "deep_macros_copy": "決定論的な配分処理でカロリー目標をタンパク質、脂質、炭水化物に分けます。",
      "deep_macros_b1": "体重と選択した目標を使います。",
      "deep_macros_b2": "アプリの固定ルールであり、個別の処方ではありません。",
      "deep_progress_title": "トレーニングの進行提案",
      "deep_progress_copy": "有効にすると、直近の比較可能なセッションを基に開始目標を提案します。",
      "deep_progress_b1": "初期設定ではオフ。提案は編集できます。",
      "deep_progress_b2": "重量と回数で記録する対象エクササイズのみが対象です。",
      "deep_1rm_title": "推定1回最大重量",
      "deep_1rm_copy": "記録された重量と回数から、数式に基づいて筋力を推定します。",
      "deep_1rm_b1": "有効な回数範囲でBrzycki式を使います。",
      "deep_1rm_b2": "推定値であり、実測最大重量や安全性評価ではありません。",
      "deep_recovery_title": "筋肉の回復推定",
      "deep_recovery_copy": "条件を満たす完了セットから、対象筋ごとに時間とともに減衰する負荷を推定します。",
      "deep_recovery_b1": "セットの詳細とエクササイズの筋肉マッピングを使います。",
      "deep_recovery_b2": "トレーニング負荷のヒューリスティックであり、全身の回復測定ではありません。",
      "deep_sleep_title": "Sleep Health Score (SHS v3)",
      "deep_sleep_copy": "0〜100のヒューリスティックで、利用可能な睡眠時間、連続性、睡眠段階、タイミング、規則性を組み合わせます。",
      "deep_sleep_b1": "入力の欠落はスコアの完全性に影響します。",
      "deep_sleep_b2": "臨床的に検証されたスコアや診断ではありません。",
      "show_c4_title": "週次目標レビュー",
      "show_c4_copy": "体重目標の進捗と栄養の提案を確認してから、変更を適用できます。",
      "show_c4_alt": "進捗と確認可能な目標提案を表示するTrain Libreの週次栄養目標レビュー。",
      "meal_example": "栄養値の表示例",
    }
  };


  const EXTRA_TRANSLATIONS = {
  "en": {
    "shot_running_workout_title": "Live workout",
    "shot_running_workout_copy": "Track warm-up, working, and failure sets with RPE, rest timers, notes, and live volume.",
    "shot_ai_title": "AI meal review",
    "shot_ai_copy": "Inspect matched foods, grams, and macro totals — and edit any item before it reaches your diary.",

    "nav_training": "Training",
    "nav_analytics": "Analytics",
    "nav_recovery": "Recovery",
    "nav_guidance": "AI & Models",
    "nav_menu_open": "Open navigation menu",
    "nav_menu_close": "Close navigation menu",
    "nav_menu_title": "Navigation",
    "hero_eyebrow": "Open Source · Offline-First · iOS & Android",
    "hero_trust_ads": "No ads",
    "hero_trust_account": "No mandatory account",
    "hero_trust_local": "Local database",
    "hero_trust_license": "GPL-3.0",
    "hero_explore": "Explore all 14 screens",
    "hero_stage_hint": "Tap any screen to inspect · Switches with light & dark theme",
    "training_kicker": "Training System",
    "training_heading": "Structured plans. Fast logging. Clear progression.",
    "training_intro": "From your weekly split to every warm-up, working, and failure set — plus an offline catalog of 400+ exercises with anatomical muscle views and personal records.",
    "training_docs_link": "Training plans guide",
    "training_1rm_link": "Estimated 1RM model",
    "intel_intro": "Capture meals in seconds, review every food match before saving, or chat with the local-history AI assistant — on-device with Apple Foundation Models or using your own API key.",
    "ai_step_1": "1 · Capture",
    "ai_step_2": "2 · Review",
    "ai_step_3": "3 · Ask & draft",
    "ai_chip_apple": "Apple Foundation Models (on-device, iOS 26+)",
    "ai_chip_byok": "BYOK: OpenAI · Gemini · Claude · Mistral · Grok · DeepSeek",
    "ai_chip_local": "Ollama & OpenAI-compatible endpoints",
    "ai_chip_review": "Review before saving",
    "ai_assistant_docs_link": "AI assistant guide",
    "analytics_kicker": "Nutrition & Analytics",
    "analytics_heading": "Trend-informed guidance. Targets stay yours.",
    "analytics_intro": "Connect daily intake with smoothed body weight trends, weekly goal reviews, and long-term training volume — all computed locally on your device.",
    "analytics_tdee_link": "How the maintenance estimate works",
    "recovery_kicker": "Recovery & Sleep",
    "recovery_heading": "Train hard. Read your readiness clearly.",
    "recovery_copy": "Pair per-set muscle recovery heatmaps with an algorithmic Sleep Health Score across duration, continuity, stages, timing, and regularity — synced optionally from Apple Health or Health Connect.",
    "recovery_b1": "Effort-aware residual load model mapped to front and back muscle groups.",
    "recovery_b2": "Sleep stage timeline (Awake, REM, Light, Deep) with sleep goal progress and overnight heart rate.",
    "recovery_b3": "Non-clinical training heuristics — never a medical diagnosis.",
    "recovery_model_link": "Muscle recovery model",
    "sleep_model_link": "Sleep score engine",
    "priv_c2_copy": "Backups, encrypted exports, JSON sharing, and CSV imports make data movable without turning it into a hosted account.",
    "show_kicker": "Full App Gallery",
    "show_heading": "Every screen, light or dark.",
    "show_note": "Filter by category, swipe through all 14 refreshed iOS screens, or click any phone to inspect it full-size. Toggle the site theme above to switch every screenshot between light and dark mode.",
    "show_c3_title": "AI meal review",
    "filter_group_label": "Filter screenshots by category",
    "filter_all": "All (14)",
    "filter_training": "Training (3)",
    "filter_ai": "AI & Nutrition (5)",
    "filter_health": "Health & Stats (4)",
    "filter_core": "Diary & Data (2)",
    "carousel_controls_label": "Carousel controls",
    "carousel_prev": "Previous screenshot",
    "carousel_next": "Next screenshot",
    "lightbox_close": "Close preview",
    "lightbox_theme_toggle": "Toggle light and dark screenshot",
    "cat_core": "Diary & Data",
    "cat_training": "Training",
    "cat_ai": "AI & Nutrition",
    "cat_health": "Health & Stats",
    "slide_of": "{current} of {total}",
    "filter_announced": "Showing {count} screenshots",
    "open_diary": "Inspect Daily Diary screenshot",
    "open_training_plan": "Inspect Training Plan screenshot",
    "open_running_workout": "Inspect Live Workout screenshot",
    "open_exercise_details": "Inspect Exercise Details screenshot",
    "open_ai_meal_capture": "Inspect AI Meal Scanner screenshot",
    "open_ai": "Inspect AI Meal Review screenshot",
    "open_ai_assistant": "Inspect AI Assistant screenshot",
    "open_nutrition": "Inspect Nutrition Overview screenshot",
    "open_weekly_goal_review": "Inspect Weekly Goal Review screenshot",
    "open_statistics_dashboard": "Inspect Statistics Dashboard screenshot",
    "open_recovery": "Inspect Muscle Recovery screenshot",
    "open_sleep_analysis": "Inspect Sleep Analysis screenshot",
    "open_measurements": "Inspect Body Measurements screenshot",
    "open_data": "Inspect Data Hub screenshot",
    "shot_diary_alt": "Train Libre diary dashboard with nutrition, hydration, supplements, steps, and meals.",
    "shot_training_plan_title": "Training plan",
    "shot_training_plan_copy": "Weekly splits and flexible sequences with rest days and one-tap workout launch.",
    "shot_training_plan_alt": "Train Libre weekly muscle building training plan with Push, Pull, Legs, and Rest days.",
    "shot_running_workout_alt": "Train Libre live workout screen showing Pull session sets, RPE, and rest timer.",
    "shot_exercise_details_title": "Exercise details",
    "shot_exercise_details_copy": "Primary and secondary muscle maps, equipment tags, estimated 1RM, and rep-range PRs.",
    "shot_exercise_details_alt": "Train Libre exercise details for Chest Press showing highlighted muscles and personal records.",
    "shot_ai_meal_capture_title": "AI meal scanner",
    "shot_ai_meal_capture_copy": "Snap one or more photos, dictate, type a description, or scan a barcode passively from the same camera.",
    "shot_ai_meal_capture_alt": "Train Libre AI meal scanner camera with barcode toggle, voice dictation, text input, and two meal photos queued for analysis.",
    "shot_ai_alt": "Train Libre AI meal review showing a meal photo, 784 kcal total, macro badges, and matched ingredients.",
    "shot_ai_assistant_title": "AI assistant",
    "shot_ai_assistant_copy": "Chat with local history, log described meals, or draft routines, plans, and recipes as reviewable proposals.",
    "shot_ai_assistant_alt": "Train Libre AI assistant conversation proposing a dumbbell home push workout and follow-up coaching advice.",
    "shot_nutrition_title": "Nutrition overview",
    "shot_nutrition_copy": "Track your active weight goal, baseline, and smoothed weight trend against the target line.",
    "shot_nutrition_alt": "Train Libre nutrition overview showing an active weight loss goal at 97 percent progress and weight trend line.",
    "shot_weekly_goal_review_title": "Weekly goal review",
    "shot_weekly_goal_review_copy": "See planned vs. trend pace and decide whether to apply a suggested calorie target.",
    "shot_weekly_goal_review_alt": "Train Libre weekly nutrition goal review showing progress and suggested targets.",
    "shot_statistics_dashboard_title": "Statistics dashboard",
    "shot_statistics_dashboard_copy": "Read total workouts, tonnage, 30-day calorie averages, and weight change side by side.",
    "shot_statistics_dashboard_alt": "Train Libre statistics dashboard showing total workouts, volume, calorie intake, and Body and Nutrition chart.",
    "shot_recovery_title": "Recovery tracker",
    "shot_recovery_copy": "Recovering, ready, and fresh muscles visualized on an anatomical heatmap.",
    "shot_recovery_alt": "Train Libre muscle recovery tracker displaying Recovering, Ready, and Fresh counts and front-back body heatmaps.",
    "shot_sleep_analysis_title": "Sleep analysis",
    "shot_sleep_analysis_copy": "SHS v3 score, stage timeline, sleep goal completion, and overnight heart rate.",
    "shot_sleep_analysis_alt": "Train Libre sleep analysis screen with a score of 82, sleep stage timeline, and overnight heart rate.",
    "shot_measurements_title": "Body measurements",
    "shot_measurements_copy": "Log weight and circumferences across 3M, 6M, and MAX windows with trend smoothing.",
    "shot_measurements_alt": "Train Libre body measurements screen showing a 6-month bodyweight trend chart and dated entries.",
    "shot_data_title": "Data Hub",
    "shot_data_copy": "Encrypted backups, JSON sharing, optional iCloud auto-backup, and full local deletion.",
    "shot_data_alt": "Train Libre Data Hub showing JSON import, encrypted backup export, optional iCloud auto-backup toggle, and local data deletion."
  },
  "de": {
    "shot_running_workout_title": "Live-Workout",
    "shot_running_workout_copy": "Aufwärm-, Arbeits- und Muskelversagen-Sätze mit RPE, Pausentimer, Notizen und Volumen erfassen.",
    "shot_ai_title": "KI-Mahlzeitenprüfung",
    "shot_ai_copy": "Zugeordnete Lebensmittel, Gramm-Angaben und Makros prüfen und vor dem Speichern anpassen.",

    "nav_training": "Training",
    "nav_analytics": "Analysen",
    "nav_recovery": "Erholung",
    "nav_guidance": "KI & Modelle",
    "nav_menu_open": "Navigationsmenü öffnen",
    "nav_menu_close": "Navigationsmenü schließen",
    "nav_menu_title": "Navigation",
    "hero_eyebrow": "Open Source · Offline-First · iOS & Android",
    "hero_trust_ads": "Keine Werbung",
    "hero_trust_account": "Kein Kontozwang",
    "hero_trust_local": "Lokale Datenbank",
    "hero_trust_license": "GPL-3.0",
    "hero_explore": "Alle 14 Bildschirme ansehen",
    "hero_stage_hint": "Zum Vergrößern antippen · Wechselt mit Hell- & Dunkelmodus",
    "training_kicker": "Trainingssystem",
    "training_heading": "Klare Pläne. Schnelles Logging. Messbarer Fortschritt.",
    "training_intro": "Vom Wochenplan über Aufwärm-, Arbeits- und Muskelversagen-Sätze bis zum Offline-Katalog mit über 400 Übungen, Muskelkarten und persönlichen Rekorden.",
    "training_docs_link": "Anleitung zu Trainingsplänen",
    "training_1rm_link": "Geschätztes 1RM-Modell",
    "intel_intro": "Erfasse Mahlzeiten in Sekunden, prüfe jede Zuordnung vor dem Speichern oder nutze den KI-Assistenten mit lokalem Verlauf – auf dem Gerät mit Apple Foundation Models oder per eigenem API-Key.",
    "ai_step_1": "1 · Erfassen",
    "ai_step_2": "2 · Prüfen",
    "ai_step_3": "3 · Fragen & entwerfen",
    "ai_chip_apple": "Apple Foundation Models (On-Device, iOS 26+)",
    "ai_chip_byok": "BYOK: OpenAI · Gemini · Claude · Mistral · Grok · DeepSeek",
    "ai_chip_local": "Ollama & OpenAI-kompatible Endpunkte",
    "ai_chip_review": "Vor dem Speichern prüfen",
    "ai_assistant_docs_link": "KI-Assistent-Anleitung",
    "analytics_kicker": "Ernährung & Analysen",
    "analytics_heading": "Trendbasierte Schätzungen. Die Ziele bleiben deine.",
    "analytics_intro": "Verbinde deine tägliche Aufnahme mit geglätteten Gewichtstrends, wöchentlichen Zielprüfungen und deinem Trainingsvolumen – vollständig lokal berechnet.",
    "analytics_tdee_link": "So funktioniert die Bedarfsschätzung",
    "recovery_kicker": "Erholung & Schlaf",
    "recovery_heading": "Hart trainieren. Bereitschaft klar erkennen.",
    "recovery_copy": "Kombiniere satzbasierte Muskel-Heatmaps mit dem algorithmischen Sleep Health Score über Dauer, Kontinuität, Phasen, Timing und Regelmäßigkeit – optional synchronisiert mit Apple Health oder Health Connect.",
    "recovery_b1": "Belastungs- und anstrengungsbewusstes Modell für vordere und hintere Muskelgruppen.",
    "recovery_b2": "Schlafphasen-Zeitverlauf (Wach, REM, Leicht, Tief) mit Schlafziel und nächtlicher Herzfrequenz.",
    "recovery_b3": "Nicht-klinische Trainingsheuristiken – keine medizinische Diagnose.",
    "recovery_model_link": "Muskel-Erholungsmodell",
    "sleep_model_link": "Schlafscore-Engine",
    "priv_c2_copy": "Backups, verschlüsselte Exporte, JSON-Sharing und CSV-Importe halten deine Daten portabel – ganz ohne Cloud-Konto.",
    "show_kicker": "Vollständige App-Galerie",
    "show_heading": "Jeder Bildschirm, hell oder dunkel.",
    "show_note": "Filtere nach Bereich, wische durch alle 14 neuen iOS-Ansichten oder klicke ein Gerät zum Vergrößern an. Über den Theme-Schalter wechseln alle Screenshots zwischen Hell- und Dunkelmodus.",
    "show_c3_title": "KI-Mahlzeitenprüfung",
    "filter_group_label": "Screenshots nach Kategorie filtern",
    "filter_all": "Alle (14)",
    "filter_training": "Training (3)",
    "filter_ai": "KI & Ernährung (5)",
    "filter_health": "Gesundheit & Statistik (4)",
    "filter_core": "Tagebuch & Daten (2)",
    "carousel_controls_label": "Karussell-Steuerung",
    "carousel_prev": "Vorheriger Screenshot",
    "carousel_next": "Nächster Screenshot",
    "lightbox_close": "Vorschau schließen",
    "lightbox_theme_toggle": "Hellen und dunklen Screenshot umschalten",
    "cat_core": "Tagebuch & Daten",
    "cat_training": "Training",
    "cat_ai": "KI & Ernährung",
    "cat_health": "Gesundheit & Statistik",
    "slide_of": "{current} von {total}",
    "filter_announced": "{count} Screenshots werden angezeigt",
    "open_diary": "Tagebuch-Screenshot vergrößern",
    "open_training_plan": "Trainingsplan-Screenshot vergrößern",
    "open_running_workout": "Live-Workout-Screenshot vergrößern",
    "open_exercise_details": "Übungsdetails-Screenshot vergrößern",
    "open_ai_meal_capture": "KI-Scanner-Screenshot vergrößern",
    "open_ai": "KI-Mahlzeitenprüfung-Screenshot vergrößern",
    "open_ai_assistant": "KI-Assistent-Screenshot vergrößern",
    "open_nutrition": "Ernährungsübersicht-Screenshot vergrößern",
    "open_weekly_goal_review": "Wöchentliche Zielprüfung vergrößern",
    "open_statistics_dashboard": "Statistik-Dashboard-Screenshot vergrößern",
    "open_recovery": "Erholungs-Screenshot vergrößern",
    "open_sleep_analysis": "Schlafanalyse-Screenshot vergrößern",
    "open_measurements": "Körpermaße-Screenshot vergrößern",
    "open_data": "Daten-Hub-Screenshot vergrößern",
    "shot_diary_alt": "Train Libre Tagebuch-Dashboard mit Kalorien, Makros, Wasser, Supplementen, Gewicht und Schritten.",
    "shot_training_plan_title": "Trainingsplan",
    "shot_training_plan_copy": "Wochenpläne und flexible Sequenzen mit Ruhetagen und direktem Workout-Start.",
    "shot_training_plan_alt": "Train Libre Wochenplan zum Muskelaufbau mit Push, Pull, Legs und Ruhetagen.",
    "shot_running_workout_alt": "Train Libre Live-Workout mit Sätzen, RPE, Pausentimer und Trainingsvolumen.",
    "shot_exercise_details_title": "Übungsdetails",
    "shot_exercise_details_copy": "Primäre und sekundäre Muskeln, Equipment-Tags, geschätztes 1RM und Wiederholungsrekorde.",
    "shot_exercise_details_alt": "Train Libre Übungsdetails mit markierten Zielmuskeln und persönlichen Rekorden.",
    "shot_ai_meal_capture_title": "KI-Scanner",
    "shot_ai_meal_capture_copy": "Ein oder mehrere Fotos aufnehmen, diktieren, Text eingeben oder Barcodes direkt aus derselben Kamera scannen.",
    "shot_ai_meal_capture_alt": "Train Libre KI-Scanner-Kamera mit Barcode-Taste, Spracheingabe, Texteingabe und zwei Fotos.",
    "shot_ai_alt": "Train Libre KI-Mahlzeitenprüfung mit Mahlzeitenfoto, Kalorien, Makro-Badges und erkannten Zutaten.",
    "shot_ai_assistant_title": "KI-Assistent",
    "shot_ai_assistant_copy": "Mit lokalem Verlauf chatten, Mahlzeiten eintragen oder Routinen, Pläne und Rezepte als prüfbare Entwürfe erstellen.",
    "shot_ai_assistant_alt": "Train Libre KI-Assistent mit einem Kurzhantel-Push-Workout-Vorschlag.",
    "shot_nutrition_title": "Ernährungsübersicht",
    "shot_nutrition_copy": "Aktives Gewichtsziel, Ausgangswert und geglätteten Trend im Vergleich zur Ziellinie verfolgen.",
    "shot_nutrition_alt": "Train Libre Ernährungsübersicht mit aktivem Abnehmziel und Gewichtstrendlinie.",
    "shot_weekly_goal_review_title": "Wöchentliche Zielprüfung",
    "shot_weekly_goal_review_copy": "Geplantes vs. tatsächliches Tempo vergleichen und entscheiden, ob du einen Vorschlag übernimmst.",
    "shot_weekly_goal_review_alt": "Train Libre wöchentliche Zielprüfung mit Fortschritt und Kalorienempfehlung.",
    "shot_statistics_dashboard_title": "Statistik-Dashboard",
    "shot_statistics_dashboard_copy": "Workouts, Gesamtvolumen, 30-Tage-Kalorienschnitt und Gewichtsänderung auf einen Blick.",
    "shot_statistics_dashboard_alt": "Train Libre Statistik-Dashboard mit Workouts, Volumen, Kalorien und Verlaufsdiagramm.",
    "shot_recovery_title": "Recovery-Tracker",
    "shot_recovery_copy": "Erholende, bereite und frische Muskelgruppen als anatomische Heatmap.",
    "shot_recovery_alt": "Train Libre Recovery-Tracker mit Muskel-Heatmaps und Statusübersicht.",
    "shot_sleep_analysis_title": "Schlafanalyse",
    "shot_sleep_analysis_copy": "SHS-v3-Score, Schlafphasen-Verlauf, Schlafziel und nächtliche Herzfrequenz.",
    "shot_sleep_analysis_alt": "Train Libre Schlafanalyse mit Score 82, Schlafphasen und Herzfrequenz.",
    "shot_measurements_title": "Körpermaße",
    "shot_measurements_copy": "Gewicht und Umfänge über 3M, 6M und MAX mit Trendglättung verfolgen.",
    "shot_measurements_alt": "Train Libre Körpermaße mit 6-Monats-Gewichtsverlauf und Einträgen.",
    "shot_data_title": "Daten-Hub",
    "shot_data_copy": "Verschlüsselte Backups, JSON-Sharing, optionales iCloud-Auto-Backup und vollständige lokale Löschung.",
    "shot_data_alt": "Train Libre Daten-Hub mit JSON-Import, verschlüsseltem Export, iCloud-Option und Löschfunktion."
  },
  "fr": {
    "shot_running_workout_title": "Séance en direct",
    "shot_running_workout_copy": "Séries d’échauffement, de travail et à l’échec avec RPE, minuteur de repos, notes et volume.",
    "shot_ai_title": "Vérification de repas IA",
    "shot_ai_copy": "Vérifiez les aliments associés, les grammes et les macros avant d’enregistrer dans le journal.",

    "nav_training": "Entraînement",
    "nav_analytics": "Analyses",
    "nav_recovery": "Récupération",
    "nav_guidance": "IA & modèles",
    "nav_menu_open": "Ouvrir le menu de navigation",
    "nav_menu_close": "Fermer le menu de navigation",
    "nav_menu_title": "Navigation",
    "hero_eyebrow": "Open source · Hors ligne · iOS & Android",
    "hero_trust_ads": "Sans publicité",
    "hero_trust_account": "Sans compte obligatoire",
    "hero_trust_local": "Base locale",
    "hero_trust_license": "GPL-3.0",
    "hero_explore": "Explorer les 14 écrans",
    "hero_stage_hint": "Touchez un écran pour l’agrandir · Suit le thème clair ou sombre",
    "training_kicker": "Système d’entraînement",
    "training_heading": "Plans structurés. Saisie rapide. Progression claire.",
    "training_intro": "Du programme hebdomadaire à chaque série d’échauffement, de travail ou à l’échec — avec un catalogue hors ligne de plus de 400 exercices, cartes musculaires et records personnels.",
    "training_docs_link": "Guide des plans d’entraînement",
    "training_1rm_link": "Modèle 1RM estimé",
    "intel_intro": "Capturez vos repas en quelques secondes, vérifiez chaque correspondance avant l’enregistrement ou discutez avec l’assistant IA local — sur l’appareil avec Apple Foundation Models ou avec votre propre clé API.",
    "ai_step_1": "1 · Capturer",
    "ai_step_2": "2 · Vérifier",
    "ai_step_3": "3 · Demander & ébaucher",
    "ai_chip_apple": "Apple Foundation Models (sur l’appareil, iOS 26+)",
    "ai_chip_byok": "BYOK : OpenAI · Gemini · Claude · Mistral · Grok · DeepSeek",
    "ai_chip_local": "Ollama & points de terminaison compatibles OpenAI",
    "ai_chip_review": "Vérification avant enregistrement",
    "ai_assistant_docs_link": "Guide de l’assistant IA",
    "analytics_kicker": "Nutrition & analyses",
    "analytics_heading": "Estimations guidées par les tendances. Vos objectifs restent les vôtres.",
    "analytics_intro": "Reliez vos apports quotidiens aux courbes de poids lissées, aux revues hebdomadaires et à votre volume d’entraînement — tout est calculé localement.",
    "analytics_tdee_link": "Fonctionnement de l’estimation",
    "recovery_kicker": "Récupération & sommeil",
    "recovery_heading": "Entraînez-vous dur. Lisez votre fraîcheur.",
    "recovery_copy": "Associez les cartes de récupération musculaire au score Sleep Health Score (durée, continuité, phases, horaire et régularité) — synchronisé en option avec Apple Santé ou Health Connect.",
    "recovery_b1": "Modèle de charge résiduelle par série appliqué aux muscles avant et arrière.",
    "recovery_b2": "Chronologie des phases (Éveil, REM, Léger, Profond), objectif et fréquence cardiaque nocturne.",
    "recovery_b3": "Heuristiques non cliniques — jamais un diagnostic médical.",
    "recovery_model_link": "Modèle de récupération",
    "sleep_model_link": "Moteur de score du sommeil",
    "priv_c2_copy": "Sauvegardes, exports chiffrés, partage JSON et imports CSV rendent vos données portables sans compte hébergé.",
    "show_kicker": "Galerie complète",
    "show_heading": "Chaque écran, clair ou sombre.",
    "show_note": "Filtrez par catégorie, parcourez les 14 écrans iOS ou touchez un téléphone pour l’afficher en plein écran. Changez le thème en haut pour basculer entre les modes clair et sombre.",
    "show_c3_title": "Vérification de repas IA",
    "filter_group_label": "Filtrer les captures par catégorie",
    "filter_all": "Tout (14)",
    "filter_training": "Entraînement (3)",
    "filter_ai": "IA & nutrition (5)",
    "filter_health": "Santé & stats (4)",
    "filter_core": "Journal & données (2)",
    "carousel_controls_label": "Contrôles du carrousel",
    "carousel_prev": "Capture précédente",
    "carousel_next": "Capture suivante",
    "lightbox_close": "Fermer l’aperçu",
    "lightbox_theme_toggle": "Basculer la capture claire/sombre",
    "cat_core": "Journal & données",
    "cat_training": "Entraînement",
    "cat_ai": "IA & nutrition",
    "cat_health": "Santé & stats",
    "slide_of": "{current} sur {total}",
    "filter_announced": "{count} captures affichées",
    "open_diary": "Agrandir le journal quotidien",
    "open_training_plan": "Agrandir le plan d’entraînement",
    "open_running_workout": "Agrandir la séance en direct",
    "open_exercise_details": "Agrandir la fiche d’exercice",
    "open_ai_meal_capture": "Agrandir le scanner IA",
    "open_ai": "Agrandir la vérification de repas IA",
    "open_ai_assistant": "Agrandir l’assistant IA",
    "open_nutrition": "Agrandir la vue nutritionnelle",
    "open_weekly_goal_review": "Agrandir la revue hebdomadaire",
    "open_statistics_dashboard": "Agrandir le tableau des statistiques",
    "open_recovery": "Agrandir le suivi de récupération",
    "open_sleep_analysis": "Agrandir l’analyse du sommeil",
    "open_measurements": "Agrandir les mensurations",
    "open_data": "Agrandir le centre de données",
    "shot_diary_alt": "Tableau de bord du journal quotidien Train Libre.",
    "shot_training_plan_title": "Plan d’entraînement",
    "shot_training_plan_copy": "Programmes hebdomadaires et séquences flexibles avec jours de repos et lancement rapide.",
    "shot_training_plan_alt": "Plan d’entraînement hebdomadaire Push/Pull/Legs dans Train Libre.",
    "shot_running_workout_alt": "Écran de séance en direct Train Libre avec séries, RPE et minuteur de repos.",
    "shot_exercise_details_title": "Détails de l’exercice",
    "shot_exercise_details_copy": "Muscles principaux et secondaires, tags d’équipement, 1RM estimé et records par plage de répétitions.",
    "shot_exercise_details_alt": "Fiche d’exercice Train Libre avec carte musculaire et records personnels.",
    "shot_ai_meal_capture_title": "Scanner de repas IA",
    "shot_ai_meal_capture_copy": "Prenez une ou plusieurs photos, dictez, décrivez par texte ou scannez un code-barres depuis la même caméra.",
    "shot_ai_meal_capture_alt": "Caméra du scanner de repas IA Train Libre avec code-barres, micro et texte.",
    "shot_ai_alt": "Vérification de repas IA Train Libre avec photo, calories, macros et ingrédients.",
    "shot_ai_assistant_title": "Assistant IA",
    "shot_ai_assistant_copy": "Historique local, journalisation de repas décrits et brouillons de routines, plans ou recettes à valider.",
    "shot_ai_assistant_alt": "Conversation avec l’assistant IA Train Libre proposant une séance aux haltères.",
    "shot_nutrition_title": "Vue nutritionnelle",
    "shot_nutrition_copy": "Suivez votre objectif de poids actif et votre tendance lissée par rapport à la cible.",
    "shot_nutrition_alt": "Vue nutritionnelle Train Libre avec progression d’objectif de poids.",
    "shot_weekly_goal_review_title": "Revue hebdomadaire",
    "shot_weekly_goal_review_copy": "Comparez le rythme prévu à la tendance et choisissez d’appliquer ou non la proposition.",
    "shot_weekly_goal_review_alt": "Revue hebdomadaire des objectifs nutritionnels dans Train Libre.",
    "shot_statistics_dashboard_title": "Tableau des statistiques",
    "shot_statistics_dashboard_copy": "Séances totales, tonnage, moyenne calorique sur 30 jours et évolution du poids.",
    "shot_statistics_dashboard_alt": "Tableau des statistiques Train Libre avec volume et graphique corps-nutrition.",
    "shot_recovery_title": "Suivi de récupération",
    "shot_recovery_copy": "Muscles en récupération, prêts et frais sur une carte anatomique.",
    "shot_recovery_alt": "Carte thermique de récupération musculaire dans Train Libre.",
    "shot_sleep_analysis_title": "Analyse du sommeil",
    "shot_sleep_analysis_copy": "Score SHS v3, phases de sommeil, objectif et fréquence cardiaque nocturne.",
    "shot_sleep_analysis_alt": "Analyse du sommeil Train Libre avec score de 82 et chronologie des phases.",
    "shot_measurements_title": "Mensurations",
    "shot_measurements_copy": "Suivez poids et mensurations sur 3M, 6M et MAX avec tendance lissée.",
    "shot_measurements_alt": "Suivi du poids sur 6 mois dans Train Libre.",
    "shot_data_title": "Centre de données",
    "shot_data_copy": "Sauvegardes chiffrées, partage JSON, sauvegarde iCloud optionnelle et suppression locale complète.",
    "shot_data_alt": "Centre de données Train Libre avec sauvegardes chiffrées et import JSON."
  },
  "it": {
    "shot_running_workout_title": "Allenamento live",
    "shot_running_workout_copy": "Serie di riscaldamento, lavoro e cedimento con RPE, timer di recupero, note e volume.",
    "shot_ai_title": "Revisione pasti IA",
    "shot_ai_copy": "Controlla alimenti abbinati, grammi e macro e modifica ogni voce prima di salvare.",

    "nav_training": "Allenamento",
    "nav_analytics": "Analisi",
    "nav_recovery": "Recupero",
    "nav_guidance": "IA e modelli",
    "nav_menu_open": "Apri menu di navigazione",
    "nav_menu_close": "Chiudi menu di navigazione",
    "nav_menu_title": "Navigazione",
    "hero_eyebrow": "Open source · Offline-first · iOS e Android",
    "hero_trust_ads": "Nessuna pubblicità",
    "hero_trust_account": "Nessun account obbligatorio",
    "hero_trust_local": "Database locale",
    "hero_trust_license": "GPL-3.0",
    "hero_explore": "Esplora tutte le 14 schermate",
    "hero_stage_hint": "Tocca una schermata per ingrandirla · Segue il tema chiaro o scuro",
    "training_kicker": "Sistema di allenamento",
    "training_heading": "Piani strutturati. Registrazione rapida. Progressione chiara.",
    "training_intro": "Dalla scheda settimanale a ogni serie di riscaldamento, lavoro o cedimento — con un catalogo offline di oltre 400 esercizi, mappe muscolari e record personali.",
    "training_docs_link": "Guida ai piani di allenamento",
    "training_1rm_link": "Modello 1RM stimato",
    "intel_intro": "Acquisisci i pasti in pochi secondi, verifica ogni corrispondenza prima di salvare o chatta con l’assistente IA locale — sul dispositivo con Apple Foundation Models o con la tua chiave API.",
    "ai_step_1": "1 · Acquisisci",
    "ai_step_2": "2 · Verifica",
    "ai_step_3": "3 · Chiedi e crea",
    "ai_chip_apple": "Apple Foundation Models (sul dispositivo, iOS 26+)",
    "ai_chip_byok": "BYOK: OpenAI · Gemini · Claude · Mistral · Grok · DeepSeek",
    "ai_chip_local": "Ollama ed endpoint compatibili OpenAI",
    "ai_chip_review": "Revisione prima del salvataggio",
    "ai_assistant_docs_link": "Guida all’assistente IA",
    "analytics_kicker": "Nutrizione e analisi",
    "analytics_heading": "Stime guidate dai trend. Gli obiettivi restano tuoi.",
    "analytics_intro": "Collega l’assunzione giornaliera al trend del peso smussato, alle revisioni settimanali e al volume di allenamento — tutto calcolato in locale.",
    "analytics_tdee_link": "Come funziona la stima",
    "recovery_kicker": "Recupero e sonno",
    "recovery_heading": "Allenati intensamente. Leggi chiaramente il recupero.",
    "recovery_copy": "Abbina le mappe muscolari basate sulle serie allo Sleep Health Score su durata, continuità, fasi, orario e regolarità — sincronizzato opzionalmente con Apple Salute o Health Connect.",
    "recovery_b1": "Modello di carico residuo per serie mappato su gruppi muscolari anteriori e posteriori.",
    "recovery_b2": "Cronologia delle fasi (Sveglio, REM, Leggero, Profondo) con obiettivo e frequenza cardiaca notturna.",
    "recovery_b3": "Euristiche non cliniche — mai una diagnosi medica.",
    "recovery_model_link": "Modello di recupero muscolare",
    "sleep_model_link": "Motore punteggio del sonno",
    "priv_c2_copy": "Backup, esportazioni cifrate, condivisione JSON e importazione CSV rendono i dati portatili senza account cloud.",
    "show_kicker": "Galleria completa",
    "show_heading": "Ogni schermata, chiara o scura.",
    "show_note": "Filtra per categoria, scorri tutte le 14 schermate iOS o tocca un telefono per ingrandirlo. Usa il selettore del tema in alto per passare tra modalità chiara e scura.",
    "show_c3_title": "Revisione pasti IA",
    "filter_group_label": "Filtra gli screenshot per categoria",
    "filter_all": "Tutti (14)",
    "filter_training": "Allenamento (3)",
    "filter_ai": "IA e nutrizione (5)",
    "filter_health": "Salute e statistiche (4)",
    "filter_core": "Diario e dati (2)",
    "carousel_controls_label": "Controlli carosello",
    "carousel_prev": "Screenshot precedente",
    "carousel_next": "Screenshot successivo",
    "lightbox_close": "Chiudi anteprima",
    "lightbox_theme_toggle": "Cambia screenshot chiaro/scuro",
    "cat_core": "Diario e dati",
    "cat_training": "Allenamento",
    "cat_ai": "IA e nutrizione",
    "cat_health": "Salute e statistiche",
    "slide_of": "{current} di {total}",
    "filter_announced": "{count} screenshot visualizzati",
    "open_diary": "Ingrandisci diario quotidiano",
    "open_training_plan": "Ingrandisci piano di allenamento",
    "open_running_workout": "Ingrandisci allenamento live",
    "open_exercise_details": "Ingrandisci dettagli esercizio",
    "open_ai_meal_capture": "Ingrandisci scanner pasti IA",
    "open_ai": "Ingrandisci revisione pasti IA",
    "open_ai_assistant": "Ingrandisci assistente IA",
    "open_nutrition": "Ingrandisci panoramica nutrizionale",
    "open_weekly_goal_review": "Ingrandisci revisione settimanale",
    "open_statistics_dashboard": "Ingrandisci dashboard statistiche",
    "open_recovery": "Ingrandisci recupero muscolare",
    "open_sleep_analysis": "Ingrandisci analisi del sonno",
    "open_measurements": "Ingrandisci misurazioni",
    "open_data": "Ingrandisci Centro dati",
    "shot_diary_alt": "Dashboard del diario quotidiano Train Libre.",
    "shot_training_plan_title": "Piano di allenamento",
    "shot_training_plan_copy": "Split settimanali e sequenze flessibili con giorni di riposo e avvio rapido.",
    "shot_training_plan_alt": "Piano settimanale Push/Pull/Legs in Train Libre.",
    "shot_running_workout_alt": "Schermata di allenamento live Train Libre con serie, RPE e timer di recupero.",
    "shot_exercise_details_title": "Dettagli esercizio",
    "shot_exercise_details_copy": "Muscoli primari e secondari, attrezzatura, 1RM stimato e record per fascia di ripetizioni.",
    "shot_exercise_details_alt": "Dettagli esercizio Train Libre con mappa muscolare e record personali.",
    "shot_ai_meal_capture_title": "Scanner pasti IA",
    "shot_ai_meal_capture_copy": "Scatta una o più foto, detta, scrivi o scansiona codici a barre dalla stessa fotocamera.",
    "shot_ai_meal_capture_alt": "Fotocamera dello scanner pasti IA di Train Libre.",
    "shot_ai_alt": "Revisione pasti IA di Train Libre con foto, calorie, macro e ingredienti.",
    "shot_ai_assistant_title": "Assistente IA",
    "shot_ai_assistant_copy": "Cronologia locale, registrazione pasti descritti e bozze di routine, piani e ricette da verificare.",
    "shot_ai_assistant_alt": "Conversazione con l’assistente IA di Train Libre.",
    "shot_nutrition_title": "Panoramica nutrizionale",
    "shot_nutrition_copy": "Segui l’obiettivo di peso attivo e il trend smussato rispetto alla linea obiettivo.",
    "shot_nutrition_alt": "Panoramica nutrizionale Train Libre con progresso obiettivo peso.",
    "shot_weekly_goal_review_title": "Revisione settimanale",
    "shot_weekly_goal_review_copy": "Confronta il ritmo previsto con il trend e decidi se applicare la modifica suggerita.",
    "shot_weekly_goal_review_alt": "Revisione settimanale degli obiettivi nutrizionali in Train Libre.",
    "shot_statistics_dashboard_title": "Dashboard statistiche",
    "shot_statistics_dashboard_copy": "Allenamenti totali, volume, media calorica su 30 giorni e variazione di peso.",
    "shot_statistics_dashboard_alt": "Dashboard statistiche di Train Libre con grafico corpo e nutrizione.",
    "shot_recovery_title": "Tracker recupero",
    "shot_recovery_copy": "Muscoli in recupero, pronti e freschi su una heatmap anatomica.",
    "shot_recovery_alt": "Heatmap di recupero muscolare in Train Libre.",
    "shot_sleep_analysis_title": "Analisi del sonno",
    "shot_sleep_analysis_copy": "Punteggio SHS v3, fasi del sonno, obiettivo e frequenza cardiaca notturna.",
    "shot_sleep_analysis_alt": "Analisi del sonno Train Libre con punteggio 82 e fasi del sonno.",
    "shot_measurements_title": "Misurazioni corporee",
    "shot_measurements_copy": "Registra peso e circonferenze su 3M, 6M e MAX con trend smussato.",
    "shot_measurements_alt": "Storico del peso su 6 mesi in Train Libre.",
    "shot_data_title": "Centro dati",
    "shot_data_copy": "Backup cifrati, condivisione JSON, backup iCloud opzionale e cancellazione locale completa.",
    "shot_data_alt": "Centro dati Train Libre con backup cifrati e importazione JSON."
  },
  "ja": {
    "shot_running_workout_title": "ライブワークアウト",
    "shot_running_workout_copy": "ウォームアップ・本番・限界セットをRPE、休憩タイマー、メモ、ボリューム付きで記録。",
    "shot_ai_title": "AI食事レビュー",
    "shot_ai_copy": "照合された食品・グラム数・マクロ合計を確認し、記録前に自由に編集できます。",

    "nav_training": "トレーニング",
    "nav_analytics": "分析",
    "nav_recovery": "回復",
    "nav_guidance": "AI・モデル",
    "nav_menu_open": "ナビゲーションメニューを開く",
    "nav_menu_close": "ナビゲーションメニューを閉じる",
    "nav_menu_title": "ナビゲーション",
    "hero_eyebrow": "オープンソース · オフラインファースト · iOS / Android",
    "hero_trust_ads": "広告なし",
    "hero_trust_account": "必須アカウントなし",
    "hero_trust_local": "ローカルDB",
    "hero_trust_license": "GPL-3.0",
    "hero_explore": "全14画面を見る",
    "hero_stage_hint": "画面をタップして拡大 · ライト／ダークテーマに連動",
    "training_kicker": "トレーニング機能",
    "training_heading": "計画されたプラン。素早い記録。明確な成長。",
    "training_intro": "週間分割プランからウォームアップ・本番・限界セットまで。解剖図と自己ベスト付きの400種類以上のオフライン種目カタログを搭載。",
    "training_docs_link": "トレーニングプランガイド",
    "training_1rm_link": "推定1RMモデル",
    "intel_intro": "食事を数秒でキャプチャし、保存前に照合結果を確認。Apple Foundation Modelsのオンデバイス実行や自身のAPIキーで、ローカル履歴付きAIアシスタントも利用できます。",
    "ai_step_1": "1 · キャプチャ",
    "ai_step_2": "2 · 確認・編集",
    "ai_step_3": "3 · 質問・下書き",
    "ai_chip_apple": "Apple Foundation Models（オンデバイス、iOS 26+）",
    "ai_chip_byok": "BYOK: OpenAI · Gemini · Claude · Mistral · Grok · DeepSeek",
    "ai_chip_local": "Ollama・OpenAI互換エンドポイント",
    "ai_chip_review": "保存前に確認",
    "ai_assistant_docs_link": "AIアシスタントガイド",
    "analytics_kicker": "栄養と分析",
    "analytics_heading": "傾向に基づく推定。目標はあなた次第。",
    "analytics_intro": "日々の摂取量と平滑化した体重推移、週次目標レビュー、トレーニング量をデバイス上でローカル計算して結びつけます。",
    "analytics_tdee_link": "維持カロリー推定の仕組み",
    "recovery_kicker": "回復と睡眠",
    "recovery_heading": "ハードに鍛え、コンディションを明確に把握。",
    "recovery_copy": "セットベースの筋回復ヒートマップと、時間・連続性・睡眠段階・タイミング・規則性を統合したSleep Health Scoreを組み合わせ。Apple Health / Health Connect連携にも対応。",
    "recovery_b1": "前後面の筋群にマッピングされた負荷・努力度考慮の残留負荷モデル。",
    "recovery_b2": "睡眠段階タイムライン（覚醒・REM・浅い・深い）、目標達成率、夜間心拍数。",
    "recovery_b3": "非臨床的なトレーニング指標であり、医学的診断ではありません。",
    "recovery_model_link": "筋回復モデル",
    "sleep_model_link": "睡眠スコアエンジン",
    "priv_c2_copy": "暗号化バックアップ、JSON共有、CSVインポートにより、クラウドアカウントなしでデータを持ち運べます。",
    "show_kicker": "全アプリギャラリー",
    "show_heading": "すべての画面を、ライトでもダークでも。",
    "show_note": "カテゴリで絞り込み、刷新された全14のiOS画面をスワイプまたはクリックして拡大表示できます。上部のテーマ切替で全スクリーンショットが切り替わります。",
    "show_c3_title": "AI食事レビュー",
    "filter_group_label": "カテゴリでスクリーンショットを絞り込む",
    "filter_all": "すべて (14)",
    "filter_training": "トレーニング (3)",
    "filter_ai": "AI・栄養 (5)",
    "filter_health": "健康・統計 (4)",
    "filter_core": "記録・データ (2)",
    "carousel_controls_label": "カルーセル操作",
    "carousel_prev": "前のスクリーンショット",
    "carousel_next": "次のスクリーンショット",
    "lightbox_close": "プレビューを閉じる",
    "lightbox_theme_toggle": "ライト／ダーク表示を切り替え",
    "cat_core": "記録・データ",
    "cat_training": "トレーニング",
    "cat_ai": "AI・栄養",
    "cat_health": "健康・統計",
    "slide_of": "{current} / {total}",
    "filter_announced": "{count}件のスクリーンショットを表示中",
    "open_diary": "デイリーダイアリーを拡大",
    "open_training_plan": "トレーニングプランを拡大",
    "open_running_workout": "ライブワークアウトを拡大",
    "open_exercise_details": "種目詳細を拡大",
    "open_ai_meal_capture": "AI食事スキャナーを拡大",
    "open_ai": "AI食事レビューを拡大",
    "open_ai_assistant": "AIアシスタントを拡大",
    "open_nutrition": "栄養概要を拡大",
    "open_weekly_goal_review": "週次目標レビューを拡大",
    "open_statistics_dashboard": "統計ダッシュボードを拡大",
    "open_recovery": "回復トラッカーを拡大",
    "open_sleep_analysis": "睡眠分析を拡大",
    "open_measurements": "身体測定を拡大",
    "open_data": "データハブを拡大",
    "shot_diary_alt": "Train Libreのデイリーダイアリー画面。",
    "shot_training_plan_title": "トレーニングプラン",
    "shot_training_plan_copy": "休養日とワンタップ開始を備えた週間分割プラン・柔軟なシーケンス。",
    "shot_training_plan_alt": "Train Libreの週間トレーニングプラン画面。",
    "shot_running_workout_alt": "Train Libreのライブワークアウト画面。",
    "shot_exercise_details_title": "種目詳細",
    "shot_exercise_details_copy": "主要・補助筋マップ、器具タグ、推定1RM、レップ帯別自己ベスト。",
    "shot_exercise_details_alt": "Train Libreの種目詳細画面。",
    "shot_ai_meal_capture_title": "AI食事スキャナー",
    "shot_ai_meal_capture_copy": "複数写真、音声入力、テキスト、バーコード読み取りを同じカメラ画面から。",
    "shot_ai_meal_capture_alt": "Train LibreのAI食事スキャナーカメラ画面。",
    "shot_ai_alt": "Train LibreのAI食事レビュー画面。",
    "shot_ai_assistant_title": "AIアシスタント",
    "shot_ai_assistant_copy": "ローカル履歴を参照し、食事記録やルーティン・プラン・レシピの確認可能な下書きを作成。",
    "shot_ai_assistant_alt": "Train LibreのAIアシスタント会話画面。",
    "shot_nutrition_title": "栄養概要",
    "shot_nutrition_copy": "目標体重・開始値・平滑化トレンドを目標ラインと並べて追跡。",
    "shot_nutrition_alt": "Train Libreの栄養概要画面。",
    "shot_weekly_goal_review_title": "週次目標レビュー",
    "shot_weekly_goal_review_copy": "計画ペースとトレンドを比較し、提案カロリーを適用するか自分で選択。",
    "shot_weekly_goal_review_alt": "Train Libreの週次目標レビュー画面。",
    "shot_statistics_dashboard_title": "統計ダッシュボード",
    "shot_statistics_dashboard_copy": "総ワークアウト数、総負荷量、30日平均カロリー、体重変化をまとめて表示。",
    "shot_statistics_dashboard_alt": "Train Libreの統計ダッシュボード画面。",
    "shot_recovery_title": "回復トラッカー",
    "shot_recovery_copy": "回復中・準備完了・フレッシュな筋群をヒートマップで可視化。",
    "shot_recovery_alt": "Train Libreの筋回復ヒートマップ画面。",
    "shot_sleep_analysis_title": "睡眠分析",
    "shot_sleep_analysis_copy": "SHS v3スコア、睡眠段階タイムライン、目標達成度、夜間心拍数。",
    "shot_sleep_analysis_alt": "Train Libreの睡眠分析画面。",
    "shot_measurements_title": "身体測定",
    "shot_measurements_copy": "3M・6M・MAX期間で体重や周囲径をトレンド平滑化付きで記録。",
    "shot_measurements_alt": "Train Libreの身体測定トレンド画面。",
    "shot_data_title": "データハブ",
    "shot_data_copy": "暗号化バックアップ、JSON共有、任意のiCloud自動バックアップ、完全ローカル削除。",
    "shot_data_alt": "Train Libreのデータハブ画面。"
  }
};
  Object.entries(EXTRA_TRANSLATIONS).forEach(([lang, dict]) => {
    if (TRANSLATIONS[lang]) Object.assign(TRANSLATIONS[lang], dict);
  });

  const SHOT_META = [
    { id: "diary", category: "core", titleKey: "show_c1_title", copyKey: "show_c1_copy", altKey: "shot_diary_alt", catKey: "cat_core" },
    { id: "training_plan", category: "training", titleKey: "shot_training_plan_title", copyKey: "shot_training_plan_copy", altKey: "shot_training_plan_alt", catKey: "cat_training" },
    { id: "running_workout", category: "training", titleKey: "show_c2_title", copyKey: "show_c2_copy", altKey: "shot_running_workout_alt", catKey: "cat_training" },
    { id: "exercise_details", category: "training", titleKey: "shot_exercise_details_title", copyKey: "shot_exercise_details_copy", altKey: "shot_exercise_details_alt", catKey: "cat_training" },
    { id: "ai_meal_capture", category: "ai", titleKey: "shot_ai_meal_capture_title", copyKey: "shot_ai_meal_capture_copy", altKey: "shot_ai_meal_capture_alt", catKey: "cat_ai" },
    { id: "ai", category: "ai", titleKey: "show_c3_title", copyKey: "show_c3_copy", altKey: "shot_ai_alt", catKey: "cat_ai" },
    { id: "ai_assistant", category: "ai", titleKey: "shot_ai_assistant_title", copyKey: "shot_ai_assistant_copy", altKey: "shot_ai_assistant_alt", catKey: "cat_ai" },
    { id: "nutrition", category: "ai", titleKey: "shot_nutrition_title", copyKey: "shot_nutrition_copy", altKey: "shot_nutrition_alt", catKey: "cat_ai" },
    { id: "weekly_goal_review", category: "ai", titleKey: "show_c4_title", copyKey: "show_c4_copy", altKey: "show_c4_alt", catKey: "cat_ai" },
    { id: "statistics_dashboard", category: "health", titleKey: "shot_statistics_dashboard_title", copyKey: "shot_statistics_dashboard_copy", altKey: "shot_statistics_dashboard_alt", catKey: "cat_health" },
    { id: "recovery", category: "health", titleKey: "shot_recovery_title", copyKey: "shot_recovery_copy", altKey: "shot_recovery_alt", catKey: "cat_health" },
    { id: "sleep_analysis", category: "health", titleKey: "shot_sleep_analysis_title", copyKey: "shot_sleep_analysis_copy", altKey: "shot_sleep_analysis_alt", catKey: "cat_health" },
    { id: "measurements", category: "health", titleKey: "shot_measurements_title", copyKey: "shot_measurements_copy", altKey: "shot_measurements_alt", catKey: "cat_health" },
    { id: "data", category: "core", titleKey: "shot_data_title", copyKey: "shot_data_copy", altKey: "shot_data_alt", catKey: "cat_core" },
  ];

  const getLang = () => {
    const stored = document.documentElement.getAttribute("lang") || localStorage.getItem("lang");
    if (stored && TRANSLATIONS[stored]) return stored;
    const nav = navigator.language || "en";
    if (nav.startsWith("de")) return "de";
    if (nav.startsWith("fr")) return "fr";
    if (nav.startsWith("it")) return "it";
    if (nav.startsWith("ja")) return "ja";
    return "en";
  };

  const t = (key, vars = {}) => {
    const lang = getLang();
    let str = (TRANSLATIONS[lang] && TRANSLATIONS[lang][key]) || (TRANSLATIONS.en && TRANSLATIONS.en[key]) || key;
    Object.entries(vars).forEach(([k, v]) => {
      str = str.replaceAll(`{${k}}`, String(v));
    });
    return str;
  };

  const screenshotPath = (shotId) => {
    const currentTheme = document.documentElement.getAttribute("data-theme") || "dark";
    const langFolder = getLang() === "de" ? "de-DE" : "en-US";
    return `assets/screenshots/iOS/${langFolder}/${currentTheme}/iOS_${currentTheme}_${shotId}.webp`;
  };

  let activeLightboxList = SHOT_META.map((s) => s.id);
  let activeLightboxIndex = 0;

  const renderLightbox = () => {
    const dialog = document.getElementById("screenshot-lightbox");
    if (!dialog) return;
    const shotId = activeLightboxList[activeLightboxIndex];
    const meta = SHOT_META.find((s) => s.id === shotId) || SHOT_META[0];
    const img = document.getElementById("lightbox-img");
    const title = document.getElementById("lightbox-title");
    const desc = document.getElementById("lightbox-desc");
    const counter = document.getElementById("lightbox-counter");
    const cat = document.getElementById("lightbox-category");
    if (img) {
      img.setAttribute("data-screenshot", meta.id);
      img.src = screenshotPath(meta.id);
      img.alt = t(meta.altKey);
    }
    if (title) title.textContent = t(meta.titleKey);
    if (desc) desc.textContent = t(meta.copyKey);
    if (counter) counter.textContent = `${activeLightboxIndex + 1} / ${activeLightboxList.length}`;
    if (cat) cat.textContent = t(meta.catKey);
  };

  // Theme logic
  const updateScreenshots = () => {
    document.querySelectorAll("img").forEach((img) => {
      const shotId = img.getAttribute("data-screenshot");
      if (shotId) {
        img.src = screenshotPath(shotId);
        return;
      }
      const rawSrc = img.getAttribute("src") || "";
      if (rawSrc.includes("assets/screenshots/iOS/")) {
        const match = rawSrc.match(/iOS_(?:dark|light)_(.+)\.webp$/);
        if (match) img.src = screenshotPath(match[1]);
      }
    });
    const lightbox = document.getElementById("screenshot-lightbox");
    if (lightbox && lightbox.open) renderLightbox();
  };

  const updateTheme = (theme) => {
    document.documentElement.setAttribute("data-theme", theme);
    localStorage.setItem("theme", theme);
    updateScreenshots();
  };

  const initTheme = () => {
    const themeToggle = document.getElementById("theme-toggle");
    const lightboxToggle = document.getElementById("lightbox-theme-toggle");
    const currentTheme = localStorage.getItem("theme") || (window.matchMedia("(prefers-color-scheme: light)").matches ? "light" : "dark");
    updateTheme(currentTheme);

    const handleToggle = () => {
      const next = document.documentElement.getAttribute("data-theme") === "dark" ? "light" : "dark";
      updateTheme(next);
    };

    if (themeToggle) {
      const fresh = themeToggle.cloneNode(true);
      themeToggle.parentNode.replaceChild(fresh, themeToggle);
      fresh.addEventListener("click", handleToggle);
    }
    if (lightboxToggle) {
      lightboxToggle.addEventListener("click", handleToggle);
    }
  };

  // Gallery / Carousel state
  let currentFilter = "all";
  let lastSettledSlideIndex = 0;

  const getVisibleSlides = () => {
    const track = document.getElementById("showcase-track");
    if (!track) return [];
    return Array.from(track.querySelectorAll(".showcase-phone")).filter((el) => !el.hidden);
  };

  const updateSlideLabels = () => {
    const slides = getVisibleSlides();
    const total = slides.length;
    slides.forEach((slide, idx) => {
      slide.setAttribute("aria-label", t("slide_of", { current: idx + 1, total }));
    });
  };

  const getNearestSlideIndex = (track, slides) => {
    if (!slides.length) return 0;
    const trackLeft = track.scrollLeft;
    let bestIdx = 0;
    let bestDist = Infinity;
    slides.forEach((slide, idx) => {
      const dist = Math.abs(slide.offsetLeft - track.offsetLeft - trackLeft);
      if (dist < bestDist) {
        bestDist = dist;
        bestIdx = idx;
      }
    });
    return bestIdx;
  };

  const updateCarouselButtons = (announce = false) => {
    const track = document.getElementById("showcase-track");
    const prevBtn = document.getElementById("carousel-prev");
    const nextBtn = document.getElementById("carousel-next");
    const status = document.getElementById("carousel-status");
    if (!track || !prevBtn || !nextBtn) return;

    const slides = getVisibleSlides();
    const atStart = track.scrollLeft <= 4;
    const atEnd = track.scrollLeft + track.clientWidth >= track.scrollWidth - 4;
    const idx = getNearestSlideIndex(track, slides);

    const prevWasFocused = document.activeElement === prevBtn;
    const nextWasFocused = document.activeElement === nextBtn;

    prevBtn.disabled = atStart;
    nextBtn.disabled = atEnd;

    if (prevBtn.disabled && prevWasFocused && !nextBtn.disabled) nextBtn.focus();
    if (nextBtn.disabled && nextWasFocused && !prevBtn.disabled) prevBtn.focus();

    if (announce && status && slides.length && idx !== lastSettledSlideIndex) {
      status.textContent = t("slide_of", { current: idx + 1, total: slides.length });
    }
    lastSettledSlideIndex = idx;
  };

  const initGallery = () => {
    const track = document.getElementById("showcase-track");
    const prevBtn = document.getElementById("carousel-prev");
    const nextBtn = document.getElementById("carousel-next");
    const filterButtons = document.querySelectorAll(".filter-pill");
    const status = document.getElementById("carousel-status");
    if (!track) return;

    const scrollBehavior = () => window.matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth";

    filterButtons.forEach((btn) => {
      btn.addEventListener("click", () => {
        const filter = btn.getAttribute("data-filter") || "all";
        currentFilter = filter;
        filterButtons.forEach((b) => b.setAttribute("aria-pressed", String(b === btn)));
        track.querySelectorAll(".showcase-phone").forEach((slide) => {
          const cat = slide.getAttribute("data-category");
          slide.hidden = !(filter === "all" || cat === filter);
        });
        updateSlideLabels();
        lastSettledSlideIndex = 0;
        track.scrollTo({ left: 0, behavior: scrollBehavior() });
        updateCarouselButtons(false);
        if (status) {
          status.textContent = t("filter_announced", { count: getVisibleSlides().length });
        }
      });
    });

    const step = (dir) => {
      const slides = getVisibleSlides();
      if (!slides.length) return;
      const cur = getNearestSlideIndex(track, slides);
      const targetIdx = Math.max(0, Math.min(slides.length - 1, cur + dir));
      const targetLeft = slides[targetIdx].offsetLeft - track.offsetLeft;
      track.scrollTo({ left: targetLeft, behavior: scrollBehavior() });
    };

    if (prevBtn) prevBtn.addEventListener("click", () => step(-1));
    if (nextBtn) nextBtn.addEventListener("click", () => step(1));

    if ("onscrollend" in window) {
      track.addEventListener("scrollend", () => updateCarouselButtons(true), { passive: true });
    } else {
      let timer;
      track.addEventListener("scroll", () => {
        clearTimeout(timer);
        timer = setTimeout(() => updateCarouselButtons(true), 120);
      }, { passive: true });
    }

    window.addEventListener("resize", () => updateCarouselButtons(false), { passive: true });
    updateSlideLabels();
    updateCarouselButtons(false);
  };

  // Native <dialog> closedby fallback for browsers without native support (e.g. Safari)
  const wireDialogClosedByFallback = (dialog) => {
    if (!dialog || "closedBy" in HTMLDialogElement.prototype) return;
    const isOutside = (e) => {
      const r = dialog.getBoundingClientRect();
      return e.clientX < r.left || e.clientX > r.right || e.clientY < r.top || e.clientY > r.bottom;
    };
    let pressedOutside = false;
    dialog.addEventListener("pointerdown", (e) => {
      pressedOutside = isOutside(e);
    });
    dialog.addEventListener("pointerup", (e) => {
      if (pressedOutside && isOutside(e)) dialog.close();
      pressedOutside = false;
    });
  };

  const initDialogs = () => {
    const mobileDialog = document.getElementById("mobile-nav-dialog");
    const mobileToggle = document.getElementById("mobile-nav-toggle");
    if (mobileDialog && mobileToggle) {
      wireDialogClosedByFallback(mobileDialog);
      mobileToggle.addEventListener("click", () => mobileDialog.showModal());
      mobileDialog.addEventListener("close", () => { mobileDialog.returnValue = ""; });
      mobileDialog.querySelectorAll("a").forEach((link) => {
        link.addEventListener("click", () => mobileDialog.close());
      });
    }

    const lightbox = document.getElementById("screenshot-lightbox");
    if (!lightbox) return;
    wireDialogClosedByFallback(lightbox);
    lightbox.addEventListener("close", () => { lightbox.returnValue = ""; });

    const prevBtn = document.getElementById("lightbox-prev");
    const nextBtn = document.getElementById("lightbox-next");
    const navigate = (delta) => {
      if (!activeLightboxList.length) return;
      activeLightboxIndex = (activeLightboxIndex + delta + activeLightboxList.length) % activeLightboxList.length;
      renderLightbox();
    };
    if (prevBtn) prevBtn.addEventListener("click", () => navigate(-1));
    if (nextBtn) nextBtn.addEventListener("click", () => navigate(1));

    lightbox.addEventListener("keydown", (e) => {
      if (e.key === "ArrowLeft") {
        e.preventDefault();
        navigate(-1);
      } else if (e.key === "ArrowRight") {
        e.preventDefault();
        navigate(1);
      }
    });

    document.querySelectorAll("[data-lightbox-open]").forEach((trigger) => {
      trigger.addEventListener("click", () => {
        const shotId = trigger.getAttribute("data-lightbox-open");
        const inGallery = Boolean(trigger.closest("#showcase-track"));
        if (inGallery && currentFilter !== "all") {
          activeLightboxList = getVisibleSlides().map((el) => el.getAttribute("data-shot")).filter(Boolean);
        } else {
          activeLightboxList = SHOT_META.map((s) => s.id);
        }
        const idx = activeLightboxList.indexOf(shotId);
        activeLightboxIndex = idx >= 0 ? idx : 0;
        renderLightbox();
        lightbox.showModal();
      });
    });
  };

  // Language logic
  const updateTranslations = (lang) => {
    document.querySelectorAll("[data-i18n]").forEach((el) => {
      const key = el.getAttribute("data-i18n");
      const val = TRANSLATIONS[lang] ? TRANSLATIONS[lang][key] : null;
      if (val) {
        if (val.includes("<")) {
          el.innerHTML = val;
        } else {
          el.textContent = val;
        }
      }
    });
    document.querySelectorAll("[data-i18n-alt]").forEach((el) => {
      const key = el.getAttribute("data-i18n-alt");
      const value = TRANSLATIONS[lang] ? TRANSLATIONS[lang][key] : null;
      if (value) el.setAttribute("alt", value);
    });
    document.querySelectorAll("[data-i18n-aria-label]").forEach((el) => {
      const key = el.getAttribute("data-i18n-aria-label");
      const value = TRANSLATIONS[lang] ? TRANSLATIONS[lang][key] : null;
      if (value) el.setAttribute("aria-label", value);
    });
    document.documentElement.setAttribute("lang", lang);
    updateScreenshots();
    updateSlideLabels();

    if (typeof renderMathInElement === "function") {
      renderMathInElement(document.body, {
        delimiters: [
          { left: "$$", right: "$$", display: true },
          { left: "$", right: "$", display: false }
        ],
        throwOnError: false
      });
    }

    document.dispatchEvent(new CustomEvent("langChanged", { detail: { lang } }));
  };

  const initLang = () => {
    const dropdown = document.getElementById("lang-dropdown");
    const toggleBtn = dropdown?.querySelector(".control-btn");
    const menu = dropdown?.querySelector(".dropdown-menu");
    const items = dropdown?.querySelectorAll(".dropdown-item");

    let currentLang = getLang();
    updateTranslations(currentLang);

    const updateActiveState = (lang) => {
      items?.forEach((item) => {
        item.classList.toggle("is-active", item.dataset.lang === lang);
      });
    };

    updateActiveState(currentLang);

    if (toggleBtn && menu) {
      toggleBtn.addEventListener("click", (e) => {
        e.stopPropagation();
        const isOpen = menu.classList.contains("is-open");
        menu.classList.toggle("is-open", !isOpen);
        toggleBtn.setAttribute("aria-expanded", String(!isOpen));
      });

      items?.forEach((item) => {
        item.addEventListener("click", () => {
          const lang = item.dataset.lang;
          if (lang && lang !== currentLang) {
            currentLang = lang;
            updateTranslations(currentLang);
            localStorage.setItem("lang", currentLang);
            updateActiveState(currentLang);
          }
          menu.classList.remove("is-open");
          toggleBtn.setAttribute("aria-expanded", "false");
        });
      });

      document.addEventListener("click", () => {
        menu.classList.remove("is-open");
        toggleBtn.setAttribute("aria-expanded", "false");
      });
    }
  };

  const initReveal = () => {
    document.querySelectorAll(".reveal").forEach((target) => target.classList.add("is-visible"));
  };

  const initLinks = () => {
    document.querySelectorAll("[data-link]").forEach((el) => {
      const key = el.getAttribute("data-link");
      const url = APP_LINKS[key];
      if (url) el.setAttribute("href", url);
    });
  };

  document.addEventListener("DOMContentLoaded", () => {
    initTheme();
    initLang();
    initGallery();
    initDialogs();
    initReveal();
    initLinks();
  });

  const savedTheme = localStorage.getItem("theme") || (window.matchMedia("(prefers-color-scheme: light)").matches ? "light" : "dark");
  document.documentElement.setAttribute("data-theme", savedTheme);
})();
