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
      nav_guidance: "AI",
      nav_privacy: "Privacy",
      nav_showcase: "Gallery",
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
      hero_statement: "Your workout and food diary",
      hero_copy: "Plan your week, log each set at the gym and keep track of what you eat. It all works offline.",
      hero_cta_ios: "App Store",
      hero_cta_android: "Android (Obtainium)",
      hero_cta_android_download: "Android (F-Droid)",
      feat_kicker: "Features",
      feat_heading: "Workouts, meals and measurements",
      feat_copy: "Look up the weight and reps from your last session, then see how your training, meals and body measurements have changed over time.",
      f1_title: "Training plans",
      f1_copy: "Build a week around your routines and rest days. Record the weight, reps and rest time for each set.",
      f1_small: "Supersets and optional weight suggestions",
      f2_title: "Food and drink",
      f2_copy: "Log a meal and see how much protein you’ve had today. Download the food catalog to look up ingredients offline.",
      f2_small: "Also tracks water, caffeine and supplements",
      f3_title: "Weight and measurements",
      f3_copy: "Set a weight goal and follow changes in your weight and measurements over weeks or months.",
      f3_small: "Includes waist and arm measurements",
      f4_title: "Sleep and recovery",
      f4_copy: "Check how long you slept and which muscles worked hardest in recent sessions.",
      f4_small: "Steps and heart rate from connected apps",
      f5_title: "Import and backup",
      f5_copy: "Bring your workout history over from Hevy, Strong or a CSV file. Share individual plans and recipes with friends.",
      f5_small: "Encrypted backups",
      f6_title: "Meal photos",
      f6_copy: "AI suggests ingredients and amounts from a photo. You can change both before you save the meal.",
      f6_small: "Also accepts text and voice input",
      intel_kicker: "Optional AI",
      intel_heading: "From photo to food diary",
      intel_intro: "Take a photo or describe your meal, then check the ingredients and portions before saving. In the chat, you can also ask for a workout using the equipment you have at home.",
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
      priv_kicker: "Privacy",
      priv_heading: "Your diary lives on your device",
      priv_copy: "Train Libre saves your entries on your device by default. You don’t need an account.",
      priv_c1_title: "Offline access",
      priv_c1_copy: "Log workouts and meals or look up past entries without a connection.",
      priv_c2_title: "Backups and exports",
      priv_c2_copy: "Make an encrypted backup and take your diary with you to a new device.",
      priv_c3_title: "Connected services",
      priv_c3_copy: "You choose whether to sync health data or send requests to an external AI service.",
      show_kicker: "Gallery",
      show_heading: "Train Libre on iOS",
      show_note: "Open a screenshot to switch between light and dark mode.",
      shot_diary_title: "Diary",
      shot_diary_copy: "Calories, protein, water and steps",
      open_kicker: "Open source",
      open_heading: "Inside Train Libre",
      open_copy: "The code on GitHub shows how Train Libre stores your entries and uses them to estimate things like your daily calorie needs.",
      open_l1_title: "Development on GitHub",
      open_l1_copy: "Follow changes, report a bug or contribute code.",
      open_l2_title: "Food and exercise catalogs",
      open_l2_copy: "The catalogs draw on public projects such as Open Food Facts and wger.",
      open_l3_title: "Documentation",
      open_l3_copy: "The documentation explains the calculations in plain language.",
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
      priv_hero_copy: "Train Libre is offline-first. This policy explains how we handle your data locally and when optional features interact with third-party services.",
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
      transparency_kicker: "Calculations",
      transparency_title: "How does the app get these numbers?",
      "goal_review_link": "How the weekly review works",
      "macro_rules_link": "Macro target rules",
      "transparency_intro": "See which entries each calculation uses. The documentation explains the formulas and where the estimates can fall short.",
      "deep_ai_title": "Meal recognition",
      "deep_ai_copy": "AI estimates what’s on your plate and how much. Train Libre looks for matching foods in the catalog.",
      "deep_ai_b1": "The catalog supplies the nutrition data.",
      "deep_ai_b2": "Review and edit suggestions before saving.",
      "deep_tdee_title": "Maintenance calories",
      "deep_tdee_copy": "Your profile gives the app a starting estimate. It then uses your food diary and weight trend to refine it.",
      "deep_tdee_b1": "The calculation uses the last 14 days.",
      "deep_tdee_b2": "With too few entries, the estimate stays the same.",
      "deep_goals_title": "Weekly review",
      "deep_goals_copy": "If your weight changes faster or slower than planned, the app may suggest a new calorie target.",
      "deep_goals_b1": "There must be enough recent entries to support a change.",
      "deep_goals_b2": "You decide whether to accept it.",
      "deep_macros_title": "Protein, fat and carbs",
      "deep_macros_copy": "Train Libre divides your daily calories among these three nutrients.",
      "deep_macros_b1": "The split depends on your weight and goal.",
      "deep_macros_b2": "The calculation follows fixed rules and can’t replace individual nutrition advice.",
      "deep_progress_title": "Targets for your next workout",
      "deep_progress_copy": "If you turn on suggestions, the app uses your last comparable session to suggest a starting point.",
      "deep_progress_b1": "Suggestions are off by default. You can edit each one.",
      "deep_progress_b2": "Available for selected exercises that track weight and reps.",
      "deep_1rm_title": "Estimated maximum for one rep",
      "deep_1rm_copy": "The app uses the weight and reps you logged to estimate how much you could lift once.",
      "deep_1rm_b1": "The Brzycki formula only applies within a limited rep range.",
      "deep_1rm_b2": "An estimate can’t tell you how much you can safely lift.",
      "deep_recovery_title": "Muscle recovery",
      "deep_recovery_copy": "The app estimates how much each set worked the muscles involved. Older sets count less.",
      "deep_recovery_b1": "The estimate uses the exercise and the set details you logged.",
      "deep_recovery_b2": "It can’t tell how rested you feel overall.",
      "deep_sleep_title": "Sleep score",
      "deep_sleep_copy": "The app scores sleep out of 100 using duration, interruptions, sleep stages, timing and regularity.",
      "deep_sleep_b1": "Missing data makes the score less informative.",
      "deep_sleep_b2": "The score hasn’t been clinically validated and can’t diagnose sleep disorders.",
      "meal_example": "Example nutrition totals",
        },
    de: {
      nav_features: "Funktionen",
      nav_guidance: "KI",
      nav_privacy: "Datenschutz",
      nav_showcase: "Galerie",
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
      hero_statement: "Dein Tagebuch für Training und Ernährung",
      hero_copy: "Plane deine Woche, trag beim Training deine Sätze ein und halte fest, was du isst. Das geht auch offline.",
      hero_cta_ios: "App Store",
      hero_cta_android: "Android (Obtainium)",
      hero_cta_android_download: "Android (F-Droid)",
      feat_kicker: "Funktionen",
      feat_heading: "Training, Mahlzeiten und Messwerte",
      feat_copy: "Vor dem ersten Satz kannst du nachsehen, wie viel Gewicht du beim letzten Mal aufgelegt hast. Im Tagebuch findest du auch deine Mahlzeiten, Messwerte und Schlafdaten.",
      f1_title: "Trainingsplan",
      f1_copy: "Stell dir aus deinen Routinen eine Trainingswoche zusammen und plane Ruhetage ein. Für jeden Satz kannst du Gewicht, Wiederholungen und Pausen festhalten.",
      f1_small: "Supersätze und optionale Gewichtsvorschläge",
      f2_title: "Essen und Trinken",
      f2_copy: "Trag deine Mahlzeiten ein und sieh nach, wie viel Eiweiß du heute schon gegessen hast. Wenn du den Lebensmittelkatalog herunterlädst, kannst du auch offline suchen.",
      f2_small: "Auch für Wasser, Koffein und Supplemente",
      f3_title: "Gewicht und Körpermaße",
      f3_copy: "Setz dir ein Gewichtsziel und verfolge, wie sich dein Gewicht und deine Körpermaße über Wochen und Monate verändern.",
      f3_small: "Zum Beispiel Taille und Oberarm",
      f4_title: "Schlaf und Erholung",
      f4_copy: "Sieh nach, wie lange du geschlafen hast und welche Muskeln du in den letzten Einheiten besonders beansprucht hast.",
      f4_small: "Schritte und Puls aus verknüpften Apps",
      f5_title: "Daten mitnehmen",
      f5_copy: "Importiere deine bisherigen Trainingseinheiten aus Hevy, Strong oder als CSV. Einzelne Pläne und Rezepte kannst du mit anderen teilen.",
      f5_small: "Verschlüsselte Backups",
      f6_title: "Mahlzeiten per Foto",
      f6_copy: "Die KI schlägt anhand eines Fotos Zutaten und Mengen vor. Du kannst beides korrigieren, bevor du die Mahlzeit speicherst.",
      f6_small: "Auch per Text oder Sprache",
      intel_kicker: "Optionale KI",
      intel_heading: "Vom Foto ins Tagebuch",
      intel_intro: "Fotografiere dein Essen oder beschreibe es kurz. Prüfe die Zutaten und Mengen, bevor du sie übernimmst. Im Chat kannst du dir auch ein Training für die Geräte zusammenstellen lassen, die du zu Hause hast.",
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
      priv_kicker: "Datenschutz",
      priv_heading: "Ohne Konto nutzbar",
      priv_copy: "Train Libre speichert deine Einträge standardmäßig auf deinem Gerät. Du entscheidest, wann du sie exportierst oder mit anderen teilst.",
      priv_c1_title: "Offline nutzbar",
      priv_c1_copy: "Auch ohne Empfang kannst du trainieren, Mahlzeiten eintragen und frühere Einträge nachschlagen.",
      priv_c2_title: "Backups und Export",
      priv_c2_copy: "Du kannst dein Tagebuch verschlüsselt sichern und auf ein neues Gerät übertragen.",
      priv_c3_title: "Verbundene Dienste",
      priv_c3_copy: "Du entscheidest, ob du Gesundheitsdaten synchronisierst oder Anfragen an einen externen KI-Dienst sendest.",
      show_kicker: "Galerie",
      show_heading: "Train Libre auf iOS",
      show_note: "In der Großansicht kannst du zwischen hellem und dunklem Design wechseln.",
      shot_diary_title: "Tagebuch",
      shot_diary_copy: "Kalorien, Eiweiß, Wasser und Schritte",
      open_kicker: "Open Source",
      open_heading: "Quellcode und Dokumentation",
      open_copy: "Auf GitHub kannst du nachlesen, wie Train Libre deine Einträge speichert und daraus zum Beispiel deinen Kalorienbedarf schätzt.",
      open_l1_title: "Entwicklung auf GitHub",
      open_l1_copy: "Dort kannst du Änderungen verfolgen, Fehler melden oder selbst etwas beitragen.",
      open_l2_title: "Lebensmittel und Übungen",
      open_l2_copy: "Die Einträge stammen unter anderem aus Open Food Facts und wger.",
      open_l3_title: "Dokumentation",
      open_l3_copy: "In der Dokumentation liest du zum Beispiel, welche Sätze bei der Schätzung der Muskelerholung zählen.",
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
      priv_hero_copy: "Train Libre ist eine Offline-First-App. Hier erfährst du, welche Daten die App auf deinem Gerät verarbeitet und wann optionale Funktionen Daten an externe Dienste senden.",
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
      transparency_kicker: "Berechnungen",
      transparency_title: "Wie kommt die App auf diese Werte?",
      "goal_review_link": "Zum Wochenrückblick",
      "macro_rules_link": "Regeln für Makroziele",
      "transparency_intro": "Hier siehst du, welche Einträge in die Berechnung einfließen. In der Dokumentation findest du die Formeln und erfährst, wo die Schätzungen an ihre Grenzen stoßen.",
      "deep_ai_title": "Mahlzeiten mit KI erfassen",
      "deep_ai_copy": "Die KI schätzt, was auf deinem Teller liegt und wie viel davon. Train Libre sucht dazu passende Lebensmittel im Katalog.",
      "deep_ai_b1": "Die Nährwerte stammen aus dem Katalog.",
      "deep_ai_b2": "Prüfe und bearbeite Vorschläge vor dem Speichern.",
      "deep_tdee_title": "Kalorienbedarf",
      "deep_tdee_copy": "Dein Profil liefert den ersten Schätzwert. Später berücksichtigt die App, wie viel du isst und wie sich dein Gewicht entwickelt.",
      "deep_tdee_b1": "Dafür zählen die letzten 14 Tage.",
      "deep_tdee_b2": "Bei zu wenigen Einträgen bleibt der bisherige Wert bestehen.",
      "deep_goals_title": "Wöchentlicher Rückblick",
      "deep_goals_copy": "Wenn sich dein Gewicht anders entwickelt als geplant, kann die App ein neues Kalorienziel vorschlagen.",
      "deep_goals_b1": "Dafür braucht die App genügend passende Einträge.",
      "deep_goals_b2": "Du entscheidest, ob du das Ziel übernimmst.",
      "deep_macros_title": "Eiweiß, Fett und Kohlenhydrate",
      "deep_macros_copy": "Train Libre teilt deine täglichen Kalorien auf die drei Nährstoffe auf.",
      "deep_macros_b1": "Die Aufteilung hängt von deinem Gewicht und deinem Ziel ab.",
      "deep_macros_b2": "Die Berechnung folgt festen Regeln und ersetzt keine Ernährungsberatung.",
      "deep_progress_title": "Vorschläge fürs nächste Training",
      "deep_progress_copy": "Auf Wunsch schlägt dir die App anhand der letzten vergleichbaren Einheit einen Startwert vor.",
      "deep_progress_b1": "Die Funktion ist anfangs ausgeschaltet. Du kannst jeden Vorschlag ändern.",
      "deep_progress_b2": "Das geht nur bei bestimmten Übungen mit Gewicht und Wiederholungen.",
      "deep_1rm_title": "Maximalgewicht für eine Wiederholung",
      "deep_1rm_copy": "Aus Gewicht und Wiederholungen schätzt die App, wie viel du bei einer einzelnen Wiederholung bewegen könntest.",
      "deep_1rm_b1": "Die Formel von Brzycki gilt nur für einen begrenzten Bereich von Wiederholungen.",
      "deep_1rm_b2": "Der Wert ist nur eine Schätzung und sagt nichts darüber aus, welches Gewicht du sicher bewegen kannst.",
      "deep_recovery_title": "Muskelerholung",
      "deep_recovery_copy": "Nach jedem erfassten Satz schätzt die App die Belastung der beteiligten Muskeln. Je länger der Satz zurückliegt, desto weniger zählt er.",
      "deep_recovery_b1": "Die Schätzung berücksichtigt die Übung und deine Angaben zum Satz.",
      "deep_recovery_b2": "Wie erholt du dich insgesamt fühlst, kann die App daraus nicht ableiten.",
      "deep_sleep_title": "Schlafbewertung",
      "deep_sleep_copy": "Die App vergibt bis zu 100 Punkte. Sie berücksichtigt Schlafdauer, Unterbrechungen, Schlafphasen, Schlafzeiten und deinen Schlafrhythmus.",
      "deep_sleep_b1": "Fehlen Messwerte, ist die Bewertung weniger aussagekräftig.",
      "deep_sleep_b2": "Der Wert ist klinisch nicht validiert und erlaubt keine Diagnose.",
      "meal_example": "Beispielhafte Nährwerte",
        },
    fr: {
      "nav_features": "Fonctionnalités",
      "nav_guidance": "IA",
      "nav_privacy": "Confidentialité",
      "nav_showcase": "Galerie",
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
      "hero_statement": "Votre carnet de sport et d’alimentation",
      "hero_copy": "Planifiez votre semaine, notez vos séries à la salle et enregistrez vos repas, même sans connexion.",
      "hero_cta_ios": "App Store",
      "hero_cta_android": "Android (Obtainium)",
      "hero_cta_android_download": "Android (F-Droid)",
      "feat_kicker": "Fonctionnalités",
      "feat_heading": "Quelle charge aviez-vous soulevée la dernière fois ?",
      "feat_copy": "Retrouvez les charges et les répétitions de votre dernière séance. Suivez aussi l’évolution de votre poids et de votre alimentation.",
      "f1_title": "Programme d’entraînement",
      "f1_copy": "Organisez vos séances et vos jours de repos. Notez la charge, les répétitions et le temps de repos de chaque série.",
      "f1_small": "Superséries et suggestions de charge en option",
      "f2_title": "Repas et boissons",
      "f2_copy": "Enregistrez vos repas et consultez votre apport en protéines du jour. Téléchargez le catalogue pour rechercher des aliments hors ligne.",
      "f2_small": "Eau, caféine et compléments alimentaires",
      "f3_title": "Poids et mensurations",
      "f3_copy": "Fixez un objectif de poids et suivez votre poids et vos mensurations au fil des semaines.",
      "f3_small": "Tour de taille et tour de bras",
      "f4_title": "Sommeil et récupération",
      "f4_copy": "Consultez votre durée de sommeil et repérez les muscles les plus sollicités lors de vos dernières séances.",
      "f4_small": "Pas et fréquence cardiaque des apps connectées",
      "f5_title": "Import et sauvegarde",
      "f5_copy": "Importez vos séances depuis Hevy, Strong ou un fichier CSV. Partagez un programme ou une recette avec vos proches.",
      "f5_small": "Sauvegardes chiffrées",
      "f6_title": "Repas en photo",
      "f6_copy": "L’IA propose des ingrédients et des quantités à partir d’une photo. Vous pouvez les corriger avant d’enregistrer le repas.",
      "f6_small": "Saisie au clavier ou à la voix",
      "intel_kicker": "IA en option",
      "intel_heading": "De la photo au journal",
      "intel_intro": "Photographiez ou décrivez votre repas, puis vérifiez les ingrédients et les quantités. Dans le chat, vous pouvez aussi demander une séance adaptée au matériel que vous avez chez vous.",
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
      "priv_kicker": "Confidentialité",
      "priv_heading": "Votre journal reste sur votre appareil",
      "priv_copy": "Par défaut, Train Libre enregistre vos données sur votre appareil. Aucun compte n’est nécessaire.",
      "priv_c1_title": "Hors ligne",
      "priv_c1_copy": "Même sans réseau, notez vos séances et vos repas ou consultez votre historique.",
      "priv_c2_title": "Sauvegardes et export",
      "priv_c2_copy": "Créez une sauvegarde chiffrée pour transférer votre journal sur un nouvel appareil.",
      "priv_c3_title": "Services connectés",
      "priv_c3_copy": "Vous choisissez de synchroniser ou non vos données de santé et d’envoyer ou non des requêtes à un service d’IA externe.",
      "show_kicker": "Galerie",
      "show_heading": "Train Libre sur iOS",
      "show_note": "Ouvrez une capture pour passer du mode clair au mode sombre.",
      "shot_diary_title": "Journal",
      "shot_diary_copy": "Calories, protéines, eau et pas",
      "open_kicker": "Open source",
      "open_heading": "Le code de Train Libre",
      "open_copy": "Le code sur GitHub montre comment Train Libre enregistre vos données et estime par exemple vos besoins caloriques.",
      "open_l1_title": "Développement sur GitHub",
      "open_l1_copy": "Suivez les modifications, signalez un problème ou proposez du code.",
      "open_l2_title": "Aliments et exercices",
      "open_l2_copy": "Les catalogues utilisent notamment les données d’Open Food Facts et de wger.",
      "open_l3_title": "Documentation",
      "open_l3_copy": "La documentation explique les calculs sans connaissances préalables en programmation.",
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
      "priv_hero_copy": "Train Libre fonctionne hors-ligne. Cette politique détaille comment vos données sont traitées localement et comment les fonctions facultatives interagissent avec des services tiers.",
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
      "transparency_kicker": "Calculs",
      "transparency_title": "Comment l’application obtient ces chiffres",
      "goal_review_link": "Détails de la revue des objectifs",
      "macro_rules_link": "Règles des objectifs de macros",
      "transparency_intro": "Découvrez les données utilisées pour chaque calcul. La documentation explique les formules et les limites des estimations.",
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
      "meal_example": "Exemple de valeurs nutritionnelles",
        },
    it: {
      "nav_features": "Funzionalità",
      "nav_guidance": "IA",
      "nav_privacy": "Privacy",
      "nav_showcase": "Galleria",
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
      "hero_statement": "Il tuo diario di allenamento e alimentazione",
      "hero_copy": "Organizza la settimana, annota le serie in palestra e registra i pasti anche senza connessione.",
      "hero_cta_ios": "App Store",
      "hero_cta_android": "Android (Obtainium)",
      "hero_cta_android_download": "Android (F-Droid)",
      "feat_kicker": "Funzioni",
      "feat_heading": "Quanto hai sollevato l’ultima volta?",
      "feat_copy": "Ritrova i pesi e le ripetizioni dell’ultima seduta e segui nel tempo i cambiamenti del peso corporeo e dell’alimentazione.",
      "f1_title": "Programma di allenamento",
      "f1_copy": "Pianifica le sedute e i giorni di riposo. Annota peso, ripetizioni e recupero per ogni serie.",
      "f1_small": "Superserie e suggerimenti di carico facoltativi",
      "f2_title": "Cibo e bevande",
      "f2_copy": "Registra i pasti e controlla quante proteine hai assunto oggi. Scarica il catalogo per cercare gli alimenti offline.",
      "f2_small": "Anche acqua, caffeina e integratori",
      "f3_title": "Peso e misure corporee",
      "f3_copy": "Imposta un obiettivo di peso e segui l’andamento del peso e delle misure nel tempo.",
      "f3_small": "Circonferenza della vita e delle braccia",
      "f4_title": "Sonno e recupero",
      "f4_copy": "Controlla quanto hai dormito e quali muscoli hai allenato di più nelle ultime sedute.",
      "f4_small": "Passi e frequenza cardiaca dalle app collegate",
      "f5_title": "Importazione e backup",
      "f5_copy": "Importa lo storico da Hevy, Strong o un file CSV. Condividi singoli programmi e ricette con gli amici.",
      "f5_small": "Backup cifrati",
      "f6_title": "Foto dei pasti",
      "f6_copy": "L’IA stima ingredienti e quantità da una foto. Puoi correggerli prima di salvare il pasto.",
      "f6_small": "Anche con testo o voce",
      "intel_kicker": "IA facoltativa",
      "intel_heading": "Dalla foto al diario",
      "intel_intro": "Fotografa o descrivi il pasto e controlla ingredienti e quantità prima di salvare. Nella chat puoi anche chiedere un allenamento con gli attrezzi che hai a casa.",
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
      "priv_kicker": "Privacy",
      "priv_heading": "Il diario resta sul tuo dispositivo",
      "priv_copy": "Train Libre salva i dati sul dispositivo per impostazione predefinita. Non serve un account.",
      "priv_c1_title": "Uso offline",
      "priv_c1_copy": "Anche senza rete puoi registrare allenamenti e pasti o consultare lo storico.",
      "priv_c2_title": "Backup ed esportazione",
      "priv_c2_copy": "Crea un backup cifrato per trasferire il diario su un nuovo dispositivo.",
      "priv_c3_title": "Servizi collegati",
      "priv_c3_copy": "Scegli tu se sincronizzare i dati sanitari o inviare richieste a un servizio di IA esterno.",
      "show_kicker": "Galleria",
      "show_heading": "Train Libre su iOS",
      "show_note": "Apri una schermata per passare dal tema chiaro a quello scuro.",
      "shot_diary_title": "Diario",
      "shot_diary_copy": "Calorie, proteine, acqua e passi",
      "open_kicker": "Open source",
      "open_heading": "Il codice di Train Libre",
      "open_copy": "Su GitHub puoi vedere come Train Libre salva i dati e li usa, per esempio, per stimare il fabbisogno calorico.",
      "open_l1_title": "Sviluppo su GitHub",
      "open_l1_copy": "Segui le modifiche, segnala un problema o contribuisci al codice.",
      "open_l2_title": "Alimenti ed esercizi",
      "open_l2_copy": "I cataloghi usano anche i dati di Open Food Facts e wger.",
      "open_l3_title": "Documentazione",
      "open_l3_copy": "La documentazione spiega i calcoli anche a chi non programma.",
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
      "priv_hero_copy": "Train Libre funziona offline. Questa informativa spiega come gestiamo i tuoi dati localmente e come le funzioni opzionali interagiscono con servizi di terze parti.",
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
      "transparency_kicker": "Calcoli",
      "transparency_title": "Come vengono calcolati i valori",
      "goal_review_link": "Dettagli revisione obiettivi",
      "macro_rules_link": "Regole degli obiettivi macro",
      "transparency_intro": "Scopri quali dati usa ciascun calcolo. La documentazione spiega le formule e i limiti delle stime.",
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
      "meal_example": "Esempio di valori nutrizionali",
        },
    ja: {
      "nav_features": "機能",
      "nav_privacy": "プライバシー",
      "nav_showcase": "ギャラリー",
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
      "hero_statement": "トレーニングと食事の記録",
      "hero_copy": "週の予定を立て、ジムでセットごとの記録をつけ、食事を日記に残せます。オフラインでも使えます。",
      "hero_cta_ios": "App Store",
      "hero_cta_android": "Android (Obtainium)",
      "hero_cta_android_download": "Android (F-Droid)",
      "feat_kicker": "機能",
      "feat_heading": "前回は何キロ挙げた？",
      "feat_copy": "前回の重量や回数を振り返りながら、体重や食事の変化も確認できます。",
      "f1_title": "トレーニングプラン",
      "f1_small": "スーパーセットと任意の重量提案",
      "f2_title": "食事と飲み物",
      "f2_copy": "食事を記録すると、その日のたんぱく質の摂取量がわかります。食品カタログをダウンロードすれば、オフラインでも検索できます。",
      "f2_small": "水分、カフェイン、サプリメントにも対応",
      "f3_title": "体重とサイズ",
      "f3_small": "ウエストや腕周りなど",
      "f4_title": "睡眠と回復",
      "f4_small": "連携アプリから歩数と心拍数を取得",
      "f5_title": "データの移行",
      "f5_copy": "Hevy、Strong、CSVファイルから過去の記録を取り込めます。プランやレシピは個別に共有できます。",
      "f5_small": "暗号化バックアップ",
      "f6_title": "食事の写真",
      "f6_copy": "写真をもとにAIが食材と分量を提案します。保存する前にどちらも修正できます。",
      "f6_small": "文字入力や音声入力にも対応",
      "intel_c1_label": "AI食事認識",
      "intel_c1_title": "お皿からログへ、チェックポイント付き",
      "intel_c1_p1": "写真とテキストのキャプチャ",
      "priv_kicker": "プライバシー",
      "priv_heading": "日記は端末に保存",
      "priv_copy": "記録は初期設定で端末に保存されます。アカウントの登録は不要です。",
      "priv_c1_title": "オフラインでも利用可能",
      "priv_c1_copy": "電波が届かない場所でも、トレーニングや食事の記録と履歴の確認ができます。",
      "priv_c2_title": "バックアップと書き出し",
      "priv_c2_copy": "暗号化したバックアップで、新しい端末に日記を移せます。",
      "priv_c3_title": "外部サービスとの連携",
      "priv_c3_copy": "健康データの同期や外部AIサービスへの送信は自分で選べます。",
      "show_kicker": "ギャラリー",
      "show_heading": "iOS版の画面",
      "show_note": "画像を拡大してライトモードとダークモードを切り替えられます。",
      "shot_diary_title": "日記",
      "shot_diary_copy": "カロリー、たんぱく質、水分、歩数",
      "open_kicker": "オープンソース",
      "open_heading": "Train Libreのソースコード",
      "open_copy": "記録の保存方法や必要カロリーの推定方法をGitHubで確認できます。",
      "open_l1_title": "GitHubでの開発",
      "open_l1_copy": "変更履歴の確認、不具合の報告、コードの提案ができます。",
      "open_l2_title": "食品と種目",
      "open_l2_copy": "カタログにはOpen Food Factsやwgerなどのデータを使用しています。",
      "open_l3_title": "ドキュメント",
      "open_l3_copy": "プログラミングの知識がなくても計算方法を読めるように解説しています。",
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
      "priv_hero_copy": "Train Libreはオフラインで動作します。このポリシーでは、データがローカルでどのように処理されるか、またオプション機能がサードパーティサービスとどのように連携するかを説明します。",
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
      "nav_guidance": "AI",
      "intel_kicker": "AI機能（任意）",
      "intel_heading": "写真から食事を記録",
      "intel_intro": "食事を撮影するか文章で説明し、食材と分量を確認してから保存します。チャットでは自宅にある器具でできるメニューも相談できます。",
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
      "transparency_kicker": "計算方法",
      "transparency_title": "数値の求め方",
      "transparency_intro": "各計算に使う記録をまとめました。計算式や推定の限界はドキュメントで解説しています。",
      "f1_copy": "トレーニングと休養日を週ごとに計画し、セットごとに重量、回数、休憩時間を記録できます。",
      "f3_copy": "目標体重を設定し、数週間から数か月の体重やサイズの変化を確認できます。",
      "f4_copy": "睡眠時間や、最近のトレーニングで負荷がかかった筋肉を確認できます。",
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
      "meal_example": "栄養値の表示例",
    }
  };


  const EXTRA_TRANSLATIONS = {
  "en": {
    "shot_running_workout_title": "Workout in progress",
    "shot_running_workout_copy": "Sets, reps and rest times",
    "shot_ai_title": "Ingredient review",
    "shot_ai_copy": "Suggested ingredients, portions and nutrients",

    "nav_training": "Training",
    "nav_analytics": "Analytics",
    "nav_recovery": "Recovery",
    "nav_menu_open": "Open navigation menu",
    "nav_menu_close": "Close navigation menu",
    "nav_menu_title": "Navigation",
    "hero_trust_ads": "No ads",
    "hero_trust_account": "No account needed",
    "hero_trust_local": "Stored on your device",
    "hero_trust_license": "GPL-3.0-or-later",
    "demo_open": "Try the live demo",
    "demo_reset": "Reset",
    "demo_close": "Close demo",
    "demo_notice": "30 days of sample data. Changes disappear when you close the demo.",
    "device_frame_label": "Device frame",
    "hero_explore": "View screenshots",
    "hero_stage_hint": "Select an image to enlarge it",
    "training_kicker": "Training",
    "training_heading": "What’s on the plan today?",
    "training_intro": "Start today’s workout from your plan. Look up any of the 1,000+ exercises to see which muscles it works and check your personal best, even offline.",
    "training_docs_link": "Training plans guide",
    "training_1rm_link": "How we estimate your one rep max",
    "ai_step_1": "1 · Capture",
    "ai_step_2": "2 · Review",
    "ai_step_3": "3 · Chat",
    "ai_chip_apple": "Apple Foundation Models on your device (iOS 26+)",
    "ai_chip_byok": "Use your own key for OpenAI, Gemini, Claude, Mistral, Grok or DeepSeek",
    "ai_chip_local": "Ollama and services that support the OpenAI API",
    "ai_chip_review": "Review before saving",
    "ai_assistant_docs_link": "How the chat works",
    "analytics_kicker": "Nutrition and statistics",
    "analytics_heading": "How is your weight changing?",
    "analytics_intro": "Weight varies from day to day. The chart shows the longer trend. Once a week, you can check whether your calorie target still fits your weight goal.",
    "analytics_tdee_link": "How the maintenance estimate works",
    "recovery_kicker": "Recovery",
    "recovery_heading": "Between workouts",
    "recovery_copy": "The body map shows which muscles you’ve worked recently. Connect Apple Health or Health Connect to see how you slept.",
    "recovery_b1": "The recovery estimate takes into account how hard each set was and how long ago you did it.",
    "recovery_b2": "The sleep chart shows your sleep stages and heart rate overnight.",
    "recovery_b3": "These estimates are for planning workouts and can’t diagnose medical conditions.",
    "recovery_model_link": "How recovery is estimated",
    "sleep_model_link": "How sleep is scored",
    "filter_group_label": "Filter screenshots by category",
    "filter_all": "All (14)",
    "filter_training": "Training (3)",
    "filter_ai": "AI & food (5)",
    "filter_health": "Health (4)",
    "filter_core": "Diary & data (2)",
    "carousel_controls_label": "Carousel controls",
    "carousel_prev": "Previous screenshot",
    "carousel_next": "Next screenshot",
    "lightbox_close": "Close preview",
    "lightbox_theme_toggle": "Toggle light and dark screenshot",
    "cat_core": "Diary & Data",
    "cat_training": "Training",
    "cat_ai": "AI & food",
    "cat_health": "Health",
    "slide_of": "{current} of {total}",
    "filter_announced": "Showing {count} screenshots",
    "open_diary": "Enlarge diary",
    "open_training_plan": "Enlarge training plan",
    "open_running_workout": "Enlarge workout in progress",
    "open_exercise_details": "Enlarge chest press details",
    "open_ai_meal_capture": "Enlarge meal photos",
    "open_ai": "Enlarge ingredient list",
    "open_ai_assistant": "Enlarge chat",
    "open_nutrition": "Enlarge weight goal",
    "open_weekly_goal_review": "Enlarge weekly review",
    "open_statistics_dashboard": "Enlarge statistics",
    "open_recovery": "Enlarge muscle recovery map",
    "open_sleep_analysis": "Enlarge sleep chart",
    "open_measurements": "Enlarge measurements",
    "open_data": "Enlarge backup settings",
    "shot_diary_alt": "Diary showing daily calories, protein, water and steps.",
    "shot_training_plan_title": "Training plan",
    "shot_training_plan_copy": "A week of push, pull and leg days",
    "shot_training_plan_alt": "Weekly muscle building plan with a rest day on Thursday.",
    "shot_running_workout_alt": "Pull workout showing completed sets, reps and a rest timer.",
    "shot_exercise_details_title": "Chest press",
    "shot_exercise_details_copy": "Muscles worked and personal bests",
    "shot_exercise_details_alt": "Chest press with highlighted muscles and personal records by rep range.",
    "shot_ai_meal_capture_title": "Meal photos",
    "shot_ai_meal_capture_copy": "One kebab from two angles",
    "shot_ai_meal_capture_alt": "Camera view with two kebab photos and options for barcode, text and voice input.",
    "shot_ai_alt": "Kebab photo with 13 suggested ingredients and an estimated 784 calories.",
    "shot_ai_assistant_title": "Workout chat",
    "shot_ai_assistant_copy": "40 minutes with a pair of dumbbells",
    "shot_ai_assistant_alt": "Chat suggesting a chest and triceps workout with two dumbbells.",
    "shot_nutrition_title": "Weight goal",
    "shot_nutrition_copy": "Starting, current and target weight",
    "shot_nutrition_alt": "Weight chart showing the starting weight and goal.",
    "shot_weekly_goal_review_title": "Weekly review",
    "shot_weekly_goal_review_copy": "Weight trend and suggested calorie target",
    "shot_weekly_goal_review_alt": "Weekly review comparing current and suggested calorie targets.",
    "shot_statistics_dashboard_title": "Statistics",
    "shot_statistics_dashboard_copy": "Weight and calories on one chart",
    "shot_statistics_dashboard_alt": "Training and nutrition statistics with a chart comparing weight and calories.",
    "shot_recovery_title": "Muscle recovery",
    "shot_recovery_copy": "Recovery estimates by muscle group",
    "shot_recovery_alt": "Front and back views showing recovery by muscle group in different colors.",
    "shot_sleep_analysis_title": "Sleep",
    "shot_sleep_analysis_copy": "Sleep stages and overnight heart rate",
    "shot_sleep_analysis_alt": "Sleep score of 82 with sleep stages and overnight heart rate.",
    "shot_measurements_title": "Measurements",
    "shot_measurements_copy": "Six months of weight data",
    "shot_measurements_alt": "Weight chart covering six months with individual measurements below.",
    "shot_data_title": "Backups",
    "shot_data_copy": "Encrypted export and optional iCloud backup",
    "shot_data_alt": "Settings for importing data, encrypted backups, iCloud and deleting local data."
  },
  "de": {
    "shot_running_workout_title": "Laufendes Training",
    "shot_running_workout_copy": "Sätze, Wiederholungen und Pausen",
    "shot_ai_title": "Zutaten prüfen",
    "shot_ai_copy": "Erkannte Zutaten, Mengen und Nährwerte",

    "nav_training": "Training",
    "nav_analytics": "Analysen",
    "nav_recovery": "Erholung",
    "nav_menu_open": "Navigationsmenü öffnen",
    "nav_menu_close": "Navigationsmenü schließen",
    "nav_menu_title": "Navigation",
    "hero_trust_ads": "Keine Werbung",
    "hero_trust_account": "Ohne Anmeldung",
    "hero_trust_local": "Lokal gespeichert",
    "hero_trust_license": "GPL-3.0-or-later",
    "demo_open": "Live-Demo starten",
    "demo_reset": "Zurücksetzen",
    "demo_close": "Demo schließen",
    "demo_notice": "30 Tage Beispieldaten. Beim Schließen der Demo gehen Änderungen verloren.",
    "device_frame_label": "Geräterahmen",
    "hero_explore": "Zur Galerie",
    "hero_stage_hint": "Zum Vergrößern antippen",
    "training_kicker": "Training",
    "training_heading": "Was steht heute an?",
    "training_intro": "Starte dein Training direkt aus dem Plan. Im Katalog findest du über 1.000 Übungen mit den beteiligten Muskeln und deinen persönlichen Rekorden. Der Katalog funktioniert auch offline.",
    "training_docs_link": "Anleitung zu Trainingsplänen",
    "training_1rm_link": "So schätzt die App dein Maximalgewicht",
    "ai_step_1": "1 · Erfassen",
    "ai_step_2": "2 · Prüfen",
    "ai_step_3": "3 · Chat",
    "ai_chip_apple": "Apple Foundation Models auf dem Gerät (ab iOS 26)",
    "ai_chip_byok": "Dein eigener Schlüssel für OpenAI, Gemini, Claude, Mistral, Grok oder DeepSeek",
    "ai_chip_local": "Ollama und Dienste, die das Format von OpenAI unterstützen",
    "ai_chip_review": "Vor dem Speichern prüfen",
    "ai_assistant_docs_link": "So funktioniert der Chat",
    "analytics_kicker": "Ernährung und Statistik",
    "analytics_heading": "Dein Gewichtsverlauf",
    "analytics_intro": "Dein Gewicht schwankt von Tag zu Tag. Die Kurve zeigt dir, in welche Richtung es auf Dauer geht. Einmal pro Woche kannst du prüfen, ob dein Kalorienziel noch zu deinem Gewichtsziel passt.",
    "analytics_tdee_link": "So funktioniert die Bedarfsschätzung",
    "recovery_kicker": "Erholung",
    "recovery_heading": "Zwischen zwei Trainingstagen",
    "recovery_copy": "Die Körperansicht zeigt, welche Muskeln du zuletzt belastet hast. Wenn du Apple Health oder Health Connect verbindest, kannst du auch deinen Schlaf auswerten.",
    "recovery_b1": "Für die Schätzung zählt, wie anstrengend jeder Satz war und wie lange er zurückliegt.",
    "recovery_b2": "Die Schlafansicht zeigt deine Schlafphasen und deinen Puls in der Nacht.",
    "recovery_b3": "Die Werte dienen zur Orientierung beim Training und ersetzen keine medizinische Diagnose.",
    "recovery_model_link": "So wird die Erholung geschätzt",
    "sleep_model_link": "So wird der Schlaf bewertet",
    "filter_group_label": "Screenshots nach Kategorie filtern",
    "filter_all": "Alle (14)",
    "filter_training": "Training (3)",
    "filter_ai": "KI & Essen (5)",
    "filter_health": "Gesundheit (4)",
    "filter_core": "Tagebuch & Daten (2)",
    "carousel_controls_label": "Karussell-Steuerung",
    "carousel_prev": "Vorheriger Screenshot",
    "carousel_next": "Nächster Screenshot",
    "lightbox_close": "Vorschau schließen",
    "lightbox_theme_toggle": "Hellen und dunklen Screenshot umschalten",
    "cat_core": "Tagebuch & Daten",
    "cat_training": "Training",
    "cat_ai": "KI & Essen",
    "cat_health": "Gesundheit",
    "slide_of": "{current} von {total}",
    "filter_announced": "{count} Screenshots werden angezeigt",
    "open_diary": "Tagebuch vergrößern",
    "open_training_plan": "Trainingsplan vergrößern",
    "open_running_workout": "Laufendes Training vergrößern",
    "open_exercise_details": "Übungsdetails zur Brustpresse vergrößern",
    "open_ai_meal_capture": "Aufnahme der Mahlzeit vergrößern",
    "open_ai": "Zutatenliste vergrößern",
    "open_ai_assistant": "Chat vergrößern",
    "open_nutrition": "Gewichtsziel vergrößern",
    "open_weekly_goal_review": "Wochenrückblick vergrößern",
    "open_statistics_dashboard": "Statistik vergrößern",
    "open_recovery": "Ansicht zur Muskelerholung vergrößern",
    "open_sleep_analysis": "Schlafansicht vergrößern",
    "open_measurements": "Messwerte vergrößern",
    "open_data": "Datensicherung vergrößern",
    "shot_diary_alt": "Tagebuch mit den Tageswerten für Kalorien, Eiweiß, Wasser und Schritte.",
    "shot_training_plan_title": "Trainingsplan",
    "shot_training_plan_copy": "Eine Woche mit Push, Pull und Beinen",
    "shot_training_plan_alt": "Wochenplan für den Muskelaufbau mit einem Ruhetag am Donnerstag.",
    "shot_running_workout_alt": "Training mit Klimmzügen, Wiederholungen und einem Pausentimer.",
    "shot_exercise_details_title": "Brustpresse",
    "shot_exercise_details_copy": "Beteiligte Muskeln und persönliche Rekorde",
    "shot_exercise_details_alt": "Brustpresse mit markierten Muskeln und persönlichen Rekorden nach Wiederholungszahl.",
    "shot_ai_meal_capture_title": "Mahlzeit erfassen",
    "shot_ai_meal_capture_copy": "Ein Döner aus zwei Blickwinkeln",
    "shot_ai_meal_capture_alt": "Kamera mit zwei Fotos eines Döners und Optionen für Barcode, Text und Sprache.",
    "shot_ai_alt": "Foto eines Döners mit 13 erkannten Zutaten und geschätzten 784 Kilokalorien.",
    "shot_ai_assistant_title": "KI im Chat",
    "shot_ai_assistant_copy": "40 Minuten mit zwei Kurzhanteln",
    "shot_ai_assistant_alt": "Der Chat schlägt ein Training für Brust und Trizeps mit zwei Kurzhanteln vor.",
    "shot_nutrition_title": "Gewichtsziel",
    "shot_nutrition_copy": "Startgewicht, aktuelles Gewicht und Ziel",
    "shot_nutrition_alt": "Verlauf des Körpergewichts mit Startwert und Zielgewicht.",
    "shot_weekly_goal_review_title": "Wochenrückblick",
    "shot_weekly_goal_review_copy": "Gewichtstrend und Vorschlag fürs Kalorienziel",
    "shot_weekly_goal_review_alt": "Wochenrückblick mit dem bisherigen und dem vorgeschlagenen Kalorienziel.",
    "shot_statistics_dashboard_title": "Statistik",
    "shot_statistics_dashboard_copy": "Gewicht und Kalorien im selben Diagramm",
    "shot_statistics_dashboard_alt": "Statistik zu Training und Ernährung mit einem Diagramm für Gewicht und Kalorien.",
    "shot_recovery_title": "Muskelerholung",
    "shot_recovery_copy": "Geschätzte Erholung je Muskelgruppe",
    "shot_recovery_alt": "Vorderansicht und Rückansicht des Körpers mit farblich markierten Muskelgruppen.",
    "shot_sleep_analysis_title": "Schlaf",
    "shot_sleep_analysis_copy": "Schlafphasen und nächtlicher Puls",
    "shot_sleep_analysis_alt": "Schlafbewertung mit 82 Punkten, Schlafphasen und nächtlichem Puls.",
    "shot_measurements_title": "Messwerte",
    "shot_measurements_copy": "Körpergewicht über sechs Monate",
    "shot_measurements_alt": "Gewichtskurve über sechs Monate mit den einzelnen Messwerten darunter.",
    "shot_data_title": "Datensicherung",
    "shot_data_copy": "Backups auf dem Gerät oder in iCloud",
    "shot_data_alt": "Einstellungen für Import, verschlüsselte Backups, iCloud und das Löschen lokaler Daten."
  },
  "fr": {
    "shot_running_workout_title": "Séance en cours",
    "shot_running_workout_copy": "Séries, répétitions et temps de repos",
    "shot_ai_title": "Vérification des ingrédients",
    "shot_ai_copy": "Ingrédients, quantités et valeurs nutritives",

    "nav_training": "Entraînement",
    "nav_analytics": "Analyses",
    "nav_recovery": "Récupération",
    "nav_menu_open": "Ouvrir le menu de navigation",
    "nav_menu_close": "Fermer le menu de navigation",
    "nav_menu_title": "Navigation",
    "hero_trust_ads": "Sans publicité",
    "hero_trust_account": "Sans inscription",
    "hero_trust_local": "Stockage local",
    "hero_trust_license": "GPL-3.0-or-later",
    "demo_open": "Essayer la démo",
    "demo_reset": "Réinitialiser",
    "demo_close": "Fermer la démo",
    "demo_notice": "30 jours de données fictives. Les modifications disparaissent à la fermeture.",
    "device_frame_label": "Cadre de téléphone",
    "hero_explore": "Voir les captures d’écran",
    "hero_stage_hint": "Touchez une image pour l’agrandir",
    "training_kicker": "Entraînement",
    "training_heading": "Quelle séance aujourd’hui ?",
    "training_intro": "Lancez la séance du jour depuis votre programme. Consultez les muscles sollicités et vos records pour plus de 1 000 exercices, même hors ligne.",
    "training_docs_link": "Guide des plans d’entraînement",
    "training_1rm_link": "Estimation de la charge maximale",
    "ai_step_1": "1 · Capturer",
    "ai_step_2": "2 · Vérifier",
    "ai_step_3": "3 · Discussion",
    "ai_chip_apple": "Apple Foundation Models sur l’appareil (iOS 26+)",
    "ai_chip_byok": "Votre clé pour OpenAI, Gemini, Claude, Mistral, Grok ou DeepSeek",
    "ai_chip_local": "Ollama et services compatibles avec l’API OpenAI",
    "ai_chip_review": "Vérification avant enregistrement",
    "ai_assistant_docs_link": "Utiliser le chat",
    "analytics_kicker": "Alimentation et statistiques",
    "analytics_heading": "Comment évolue votre poids ?",
    "analytics_intro": "Le poids varie d’un jour à l’autre. La courbe montre la tendance. Chaque semaine, vérifiez si votre objectif calorique correspond toujours à votre objectif de poids.",
    "analytics_tdee_link": "Fonctionnement de l’estimation",
    "recovery_kicker": "Récupération",
    "recovery_heading": "Entre deux séances",
    "recovery_copy": "Le schéma indique les muscles sollicités récemment. Connectez Apple Santé ou Health Connect pour consulter votre sommeil.",
    "recovery_b1": "L’estimation tient compte de l’effort fourni à chaque série et du temps écoulé depuis.",
    "recovery_b2": "Le graphique du sommeil indique les phases de sommeil et votre fréquence cardiaque nocturne.",
    "recovery_b3": "Ces estimations servent à organiser vos séances et ne remplacent pas un diagnostic médical.",
    "recovery_model_link": "Estimation de la récupération",
    "sleep_model_link": "Calcul du score de sommeil",
    "filter_group_label": "Filtrer les captures par catégorie",
    "filter_all": "Tout (14)",
    "filter_training": "Entraînement (3)",
    "filter_ai": "IA et repas (5)",
    "filter_health": "Santé (4)",
    "filter_core": "Journal et données (2)",
    "carousel_controls_label": "Contrôles du carrousel",
    "carousel_prev": "Capture précédente",
    "carousel_next": "Capture suivante",
    "lightbox_close": "Fermer l’aperçu",
    "lightbox_theme_toggle": "Basculer la capture claire/sombre",
    "cat_core": "Journal & données",
    "cat_training": "Entraînement",
    "cat_ai": "IA et repas",
    "cat_health": "Santé",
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
    "shot_training_plan_title": "Programme",
    "shot_training_plan_copy": "Une semaine en push, pull et jambes",
    "shot_training_plan_alt": "Plan d’entraînement hebdomadaire Push/Pull/Legs dans Train Libre.",
    "shot_running_workout_alt": "Écran de séance en direct Train Libre avec séries, RPE et minuteur de repos.",
    "shot_exercise_details_title": "Presse à pectoraux",
    "shot_exercise_details_copy": "Muscles sollicités et records personnels",
    "shot_exercise_details_alt": "Fiche d’exercice Train Libre avec carte musculaire et records personnels.",
    "shot_ai_meal_capture_title": "Photos du repas",
    "shot_ai_meal_capture_copy": "Un kebab sous deux angles",
    "shot_ai_meal_capture_alt": "Caméra du scanner de repas IA Train Libre avec code-barres, micro et texte.",
    "shot_ai_alt": "Vérification de repas IA Train Libre avec photo, calories, macros et ingrédients.",
    "shot_ai_assistant_title": "Discussion avec l’IA",
    "shot_ai_assistant_copy": "40 minutes avec deux haltères",
    "shot_ai_assistant_alt": "Conversation avec l’assistant IA Train Libre proposant une séance aux haltères.",
    "shot_nutrition_title": "Objectif de poids",
    "shot_nutrition_copy": "Poids initial, actuel et visé",
    "shot_nutrition_alt": "Vue nutritionnelle Train Libre avec progression d’objectif de poids.",
    "shot_weekly_goal_review_title": "Bilan de la semaine",
    "shot_weekly_goal_review_copy": "Évolution du poids et objectif calorique proposé",
    "shot_weekly_goal_review_alt": "Revue hebdomadaire des objectifs nutritionnels dans Train Libre.",
    "shot_statistics_dashboard_title": "Statistiques",
    "shot_statistics_dashboard_copy": "Poids et calories sur un même graphique",
    "shot_statistics_dashboard_alt": "Tableau des statistiques Train Libre avec volume et graphique corps-nutrition.",
    "shot_recovery_title": "Récupération musculaire",
    "shot_recovery_copy": "Estimation par groupe musculaire",
    "shot_recovery_alt": "Carte thermique de récupération musculaire dans Train Libre.",
    "shot_sleep_analysis_title": "Sommeil",
    "shot_sleep_analysis_copy": "Phases de sommeil et pouls nocturne",
    "shot_sleep_analysis_alt": "Analyse du sommeil Train Libre avec score de 82 et chronologie des phases.",
    "shot_measurements_title": "Mesures",
    "shot_measurements_copy": "Six mois de pesées",
    "shot_measurements_alt": "Suivi du poids sur 6 mois dans Train Libre.",
    "shot_data_title": "Sauvegardes",
    "shot_data_copy": "Export chiffré et sauvegarde iCloud en option",
    "shot_data_alt": "Centre de données Train Libre avec sauvegardes chiffrées et import JSON."
  },
  "it": {
    "shot_running_workout_title": "Allenamento in corso",
    "shot_running_workout_copy": "Serie, ripetizioni e pause",
    "shot_ai_title": "Verifica degli ingredienti",
    "shot_ai_copy": "Ingredienti, quantità e valori nutrizionali",

    "nav_training": "Allenamento",
    "nav_analytics": "Analisi",
    "nav_recovery": "Recupero",
    "nav_menu_open": "Apri menu di navigazione",
    "nav_menu_close": "Chiudi menu di navigazione",
    "nav_menu_title": "Navigazione",
    "hero_trust_ads": "Nessuna pubblicità",
    "hero_trust_account": "Senza registrazione",
    "hero_trust_local": "Dati sul dispositivo",
    "hero_trust_license": "GPL-3.0-or-later",
    "demo_open": "Prova la demo",
    "demo_reset": "Ripristina",
    "demo_close": "Chiudi la demo",
    "demo_notice": "30 giorni di dati di esempio. Le modifiche vengono eliminate alla chiusura.",
    "device_frame_label": "Cornice del dispositivo",
    "hero_explore": "Vedi le schermate",
    "hero_stage_hint": "Tocca una schermata per ingrandirla",
    "training_kicker": "Allenamento",
    "training_heading": "Che allenamento hai in programma oggi?",
    "training_intro": "Avvia la seduta di oggi dal programma. Per ciascuno degli oltre 1.000 esercizi puoi vedere i muscoli coinvolti e i tuoi record anche offline.",
    "training_docs_link": "Guida ai piani di allenamento",
    "training_1rm_link": "Stima del massimale",
    "ai_step_1": "1 · Acquisisci",
    "ai_step_2": "2 · Verifica",
    "ai_step_3": "3 · Chat",
    "ai_chip_apple": "Apple Foundation Models sul dispositivo (iOS 26+)",
    "ai_chip_byok": "La tua chiave per OpenAI, Gemini, Claude, Mistral, Grok o DeepSeek",
    "ai_chip_local": "Ollama e servizi compatibili con le API di OpenAI",
    "ai_chip_review": "Revisione prima del salvataggio",
    "ai_assistant_docs_link": "Come funziona la chat",
    "analytics_kicker": "Alimentazione e statistiche",
    "analytics_heading": "Come cambia il tuo peso?",
    "analytics_intro": "Il peso varia di giorno in giorno. Il grafico mostra la tendenza. Ogni settimana puoi controllare se le calorie previste sono ancora adatte al tuo obiettivo di peso.",
    "analytics_tdee_link": "Come funziona la stima",
    "recovery_kicker": "Recupero",
    "recovery_heading": "Tra un allenamento e l’altro",
    "recovery_copy": "La mappa mostra quali muscoli hai allenato di recente. Collega Apple Salute o Health Connect per analizzare il sonno.",
    "recovery_b1": "La stima tiene conto dello sforzo di ogni serie e del tempo trascorso.",
    "recovery_b2": "Il grafico mostra le fasi del sonno e la frequenza cardiaca notturna.",
    "recovery_b3": "Le stime aiutano a pianificare gli allenamenti e non sostituiscono una diagnosi medica.",
    "recovery_model_link": "Stima del recupero",
    "sleep_model_link": "Calcolo del punteggio del sonno",
    "filter_group_label": "Filtra gli screenshot per categoria",
    "filter_all": "Tutti (14)",
    "filter_training": "Allenamento (3)",
    "filter_ai": "IA e pasti (5)",
    "filter_health": "Salute (4)",
    "filter_core": "Diario e dati (2)",
    "carousel_controls_label": "Controlli carosello",
    "carousel_prev": "Screenshot precedente",
    "carousel_next": "Screenshot successivo",
    "lightbox_close": "Chiudi anteprima",
    "lightbox_theme_toggle": "Cambia screenshot chiaro/scuro",
    "cat_core": "Diario e dati",
    "cat_training": "Allenamento",
    "cat_ai": "IA e pasti",
    "cat_health": "Salute",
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
    "shot_training_plan_title": "Programma",
    "shot_training_plan_copy": "Una settimana di spinta, tirata e gambe",
    "shot_training_plan_alt": "Piano settimanale Push/Pull/Legs in Train Libre.",
    "shot_running_workout_alt": "Schermata di allenamento live Train Libre con serie, RPE e timer di recupero.",
    "shot_exercise_details_title": "Chest press",
    "shot_exercise_details_copy": "Muscoli coinvolti e record personali",
    "shot_exercise_details_alt": "Dettagli esercizio Train Libre con mappa muscolare e record personali.",
    "shot_ai_meal_capture_title": "Foto del pasto",
    "shot_ai_meal_capture_copy": "Un kebab da due angolazioni",
    "shot_ai_meal_capture_alt": "Fotocamera dello scanner pasti IA di Train Libre.",
    "shot_ai_alt": "Revisione pasti IA di Train Libre con foto, calorie, macro e ingredienti.",
    "shot_ai_assistant_title": "Chat con l’IA",
    "shot_ai_assistant_copy": "40 minuti con due manubri",
    "shot_ai_assistant_alt": "Conversazione con l’assistente IA di Train Libre.",
    "shot_nutrition_title": "Obiettivo di peso",
    "shot_nutrition_copy": "Peso iniziale, attuale e desiderato",
    "shot_nutrition_alt": "Panoramica nutrizionale Train Libre con progresso obiettivo peso.",
    "shot_weekly_goal_review_title": "Riepilogo settimanale",
    "shot_weekly_goal_review_copy": "Andamento del peso e obiettivo calorico proposto",
    "shot_weekly_goal_review_alt": "Revisione settimanale degli obiettivi nutrizionali in Train Libre.",
    "shot_statistics_dashboard_title": "Statistiche",
    "shot_statistics_dashboard_copy": "Peso e calorie nello stesso grafico",
    "shot_statistics_dashboard_alt": "Dashboard statistiche di Train Libre con grafico corpo e nutrizione.",
    "shot_recovery_title": "Recupero muscolare",
    "shot_recovery_copy": "Stima per gruppo muscolare",
    "shot_recovery_alt": "Heatmap di recupero muscolare in Train Libre.",
    "shot_sleep_analysis_title": "Sonno",
    "shot_sleep_analysis_copy": "Fasi del sonno e frequenza cardiaca notturna",
    "shot_sleep_analysis_alt": "Analisi del sonno Train Libre con punteggio 82 e fasi del sonno.",
    "shot_measurements_title": "Misurazioni",
    "shot_measurements_copy": "Sei mesi di pesate",
    "shot_measurements_alt": "Storico del peso su 6 mesi in Train Libre.",
    "shot_data_title": "Backup",
    "shot_data_copy": "Esportazione cifrata e backup iCloud facoltativo",
    "shot_data_alt": "Centro dati Train Libre con backup cifrati e importazione JSON."
  },
  "ja": {
    "shot_running_workout_title": "トレーニング中",
    "shot_running_workout_copy": "セット数、回数、休憩時間",
    "shot_ai_title": "食材の確認",
    "shot_ai_copy": "推定した食材、分量、栄養価",

    "nav_training": "トレーニング",
    "nav_analytics": "分析",
    "nav_recovery": "回復",
    "nav_menu_open": "ナビゲーションメニューを開く",
    "nav_menu_close": "ナビゲーションメニューを閉じる",
    "nav_menu_title": "ナビゲーション",
    "hero_trust_ads": "広告なし",
    "hero_trust_account": "登録不要",
    "hero_trust_local": "端末に保存",
    "hero_trust_license": "GPL-3.0-or-later",
    "demo_open": "デモを試す",
    "demo_reset": "リセット",
    "demo_close": "デモを閉じる",
    "demo_notice": "30日分のサンプルデータです。デモを閉じると変更は破棄されます。",
    "device_frame_label": "端末フレーム",
    "hero_explore": "アプリ画面を見る",
    "hero_stage_hint": "タップで拡大",
    "training_kicker": "トレーニング",
    "training_heading": "今日のメニューは？",
    "training_intro": "プランから今日のトレーニングを開始できます。1,000種目以上の対象筋と自己ベストをオフラインでも確認できます。",
    "training_docs_link": "トレーニングプランガイド",
    "training_1rm_link": "最大挙上重量の推定方法",
    "ai_step_1": "1 · キャプチャ",
    "ai_step_2": "2 · 確認・編集",
    "ai_step_3": "3 · チャット",
    "ai_chip_apple": "端末上のApple Foundation Models（iOS 26以降）",
    "ai_chip_byok": "OpenAI、Gemini、Claude、Mistral、Grok、DeepSeekのAPIキーに対応",
    "ai_chip_local": "OllamaとOpenAI互換API",
    "ai_chip_review": "保存前に確認",
    "ai_assistant_docs_link": "チャットの使い方",
    "analytics_kicker": "栄養と統計",
    "analytics_heading": "体重はどう変わった？",
    "analytics_intro": "日々の変動をならしたグラフで体重の傾向がわかります。週に一度、目標体重に合わせて摂取カロリーを見直せます。",
    "analytics_tdee_link": "維持カロリー推定の仕組み",
    "recovery_kicker": "回復",
    "recovery_heading": "トレーニングの合間に",
    "recovery_copy": "最近負荷がかかった筋肉を図で確認できます。AppleヘルスケアまたはHealth Connectと連携すると、睡眠も振り返れます。",
    "recovery_b1": "各セットのきつさと経過時間から回復の目安を計算します。",
    "recovery_b2": "睡眠のグラフには睡眠段階と夜間の心拍数が表示されます。",
    "recovery_b3": "数値はトレーニングの目安であり、医学的な診断には使えません。",
    "recovery_model_link": "回復の推定方法",
    "sleep_model_link": "睡眠スコアの計算方法",
    "filter_group_label": "カテゴリでスクリーンショットを絞り込む",
    "filter_all": "すべて (14)",
    "filter_training": "トレーニング (3)",
    "filter_ai": "AIと食事 (5)",
    "filter_health": "健康 (4)",
    "filter_core": "日記とデータ (2)",
    "carousel_controls_label": "カルーセル操作",
    "carousel_prev": "前のスクリーンショット",
    "carousel_next": "次のスクリーンショット",
    "lightbox_close": "プレビューを閉じる",
    "lightbox_theme_toggle": "ライト／ダーク表示を切り替え",
    "cat_core": "記録・データ",
    "cat_training": "トレーニング",
    "cat_ai": "AIと食事",
    "cat_health": "健康",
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
    "shot_training_plan_copy": "プッシュ、プル、脚に分けた1週間",
    "shot_training_plan_alt": "Train Libreの週間トレーニングプラン画面。",
    "shot_running_workout_alt": "Train Libreのライブワークアウト画面。",
    "shot_exercise_details_title": "チェストプレス",
    "shot_exercise_details_copy": "使う筋肉と自己ベスト",
    "shot_exercise_details_alt": "Train Libreの種目詳細画面。",
    "shot_ai_meal_capture_title": "食事の撮影",
    "shot_ai_meal_capture_copy": "2方向から撮影したケバブ",
    "shot_ai_meal_capture_alt": "Train LibreのAI食事スキャナーカメラ画面。",
    "shot_ai_alt": "Train LibreのAI食事レビュー画面。",
    "shot_ai_assistant_title": "AIとのチャット",
    "shot_ai_assistant_copy": "ダンベル2個で40分のメニュー",
    "shot_ai_assistant_alt": "Train LibreのAIアシスタント会話画面。",
    "shot_nutrition_title": "目標体重",
    "shot_nutrition_copy": "開始時、現在、目標の体重",
    "shot_nutrition_alt": "Train Libreの栄養概要画面。",
    "shot_weekly_goal_review_title": "週の振り返り",
    "shot_weekly_goal_review_copy": "体重の推移と摂取カロリーの提案",
    "shot_weekly_goal_review_alt": "Train Libreの週次目標レビュー画面。",
    "shot_statistics_dashboard_title": "統計",
    "shot_statistics_dashboard_copy": "体重と摂取カロリーの比較",
    "shot_statistics_dashboard_alt": "Train Libreの統計ダッシュボード画面。",
    "shot_recovery_title": "筋肉の回復",
    "shot_recovery_copy": "筋肉ごとの回復の目安",
    "shot_recovery_alt": "Train Libreの筋回復ヒートマップ画面。",
    "shot_sleep_analysis_title": "睡眠",
    "shot_sleep_analysis_copy": "睡眠段階と夜間の心拍数",
    "shot_sleep_analysis_alt": "Train Libreの睡眠分析画面。",
    "shot_measurements_title": "測定記録",
    "shot_measurements_copy": "6か月間の体重の推移",
    "shot_measurements_alt": "Train Libreの身体測定トレンド画面。",
    "shot_data_title": "バックアップ",
    "shot_data_copy": "暗号化した書き出しと任意のiCloudバックアップ",
    "shot_data_alt": "Train Libreのデータハブ画面。"
  }
};
  Object.entries(EXTRA_TRANSLATIONS).forEach(([lang, dict]) => {
    if (TRANSLATIONS[lang]) Object.assign(TRANSLATIONS[lang], dict);
  });

  const SHOT_META = [
    { id: "diary", category: "core", titleKey: "shot_diary_title", copyKey: "shot_diary_copy", altKey: "shot_diary_alt", catKey: "cat_core" },
    { id: "training_plan", category: "training", titleKey: "shot_training_plan_title", copyKey: "shot_training_plan_copy", altKey: "shot_training_plan_alt", catKey: "cat_training" },
    { id: "running_workout", category: "training", titleKey: "shot_running_workout_title", copyKey: "shot_running_workout_copy", altKey: "shot_running_workout_alt", catKey: "cat_training" },
    { id: "exercise_details", category: "training", titleKey: "shot_exercise_details_title", copyKey: "shot_exercise_details_copy", altKey: "shot_exercise_details_alt", catKey: "cat_training" },
    { id: "ai_meal_capture", category: "ai", titleKey: "shot_ai_meal_capture_title", copyKey: "shot_ai_meal_capture_copy", altKey: "shot_ai_meal_capture_alt", catKey: "cat_ai" },
    { id: "ai", category: "ai", titleKey: "shot_ai_title", copyKey: "shot_ai_copy", altKey: "shot_ai_alt", catKey: "cat_ai" },
    { id: "ai_assistant", category: "ai", titleKey: "shot_ai_assistant_title", copyKey: "shot_ai_assistant_copy", altKey: "shot_ai_assistant_alt", catKey: "cat_ai" },
    { id: "nutrition", category: "ai", titleKey: "shot_nutrition_title", copyKey: "shot_nutrition_copy", altKey: "shot_nutrition_alt", catKey: "cat_ai" },
    { id: "weekly_goal_review", category: "ai", titleKey: "shot_weekly_goal_review_title", copyKey: "shot_weekly_goal_review_copy", altKey: "shot_weekly_goal_review_alt", catKey: "cat_ai" },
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
    const themeColor = theme === "light" ? "#ffffff" : "#000000";
    document.querySelectorAll('meta[name="theme-color"]').forEach((meta) => {
      meta.setAttribute("content", themeColor);
    });
    updateScreenshots();
  };

  const initTheme = () => {
    const themeToggle = document.getElementById("theme-toggle");
    const lightboxToggle = document.getElementById("lightbox-theme-toggle");
    const demoToggle = document.getElementById("demo-theme-toggle");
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
    if (demoToggle) {
      demoToggle.addEventListener("click", handleToggle);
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
    lightbox.addEventListener("click", (e) => {
      if (
        e.target === lightbox ||
        e.target.classList.contains("lightbox-surface") ||
        e.target.classList.contains("lightbox-stage")
      ) {
        lightbox.close();
      }
    });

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

  const initDeviceFrame = () => {
    const buttons = document.querySelectorAll("[data-device]");
    const setDevice = (device, remember = false) => {
      document.documentElement.classList.toggle("android-device", device === "android");
      buttons.forEach((button) => {
        button.setAttribute("aria-pressed", String(button.dataset.device === device));
      });
      if (remember) localStorage.setItem("screenshot-device", device);
    };
    const saved = localStorage.getItem("screenshot-device");
    setDevice(saved === "android" || saved === "iphone" ? saved :
      (/Android/i.test(navigator.userAgent) ? "android" : "iphone"));
    buttons.forEach((button) => button.addEventListener("click", () => {
      setDevice(button.dataset.device, true);
    }));
  };

  document.addEventListener("DOMContentLoaded", () => {
    initDeviceFrame();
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
