// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String goalDistanceToTarget(String distance, String target) {
    return 'Noch $distance bis $target';
  }

  @override
  String get goalTrendLegend => 'Gewichtstrend';

  @override
  String get goalTargetLegend => 'Ziellinie';

  @override
  String get goalNewAction => 'Neues Ziel';

  @override
  String get goalPrevious => 'Frühere Ziele';

  @override
  String get suppRemovedItems => 'Entfernte Supplements';

  @override
  String get suppRemove => 'Aus meinen Supplements entfernen';

  @override
  String get suppRemoved => 'Aus meinen Supplements entfernt';

  @override
  String get suppRestore => 'Wieder hinzufügen';

  @override
  String get suppNotListedNote =>
      'Nicht gelistet bedeutet nicht automatisch erlaubt.';

  @override
  String get suppInformation => 'Informationen';

  @override
  String get suppFuture => 'Zukünftig';

  @override
  String get suppExpired => 'Abgelaufen';

  @override
  String get suppCurrent => 'Aktuell';

  @override
  String get suppExplorerTitle => 'Supplement hinzufügen';

  @override
  String get suppSearch => 'Supplements suchen';

  @override
  String get suppFilters => 'Filter';

  @override
  String get suppCategory => 'Kategorie';

  @override
  String get suppAll => 'Alle';

  @override
  String get suppMyFilter => 'Meine Supplements';

  @override
  String get suppAdded => 'Hinzugefügt';

  @override
  String get suppNotAdded => 'Nicht hinzugefügt';

  @override
  String get suppAuthority => 'Sportorganisation';

  @override
  String get suppSportStatus => 'Sportstatus';

  @override
  String get suppUnknown => 'Unbekannt';

  @override
  String get suppApply => 'Anwenden';

  @override
  String get suppReset => 'Zurücksetzen';

  @override
  String get suppCreateCustom => 'Eigenes Supplement erstellen';

  @override
  String get suppMySupplement => 'Mein Supplement';

  @override
  String get suppAddMine => 'Hinzufügen';

  @override
  String get suppAbout => 'Überblick';

  @override
  String get suppEffects => 'Wirkung & Studienlage';

  @override
  String get suppMedicalUse => 'Medizinische Anwendung';

  @override
  String get suppAmounts => 'Untersuchte Mengen';

  @override
  String get suppSafety => 'Sicherheit';

  @override
  String get suppEvidence => 'Studienqualität & Quellen';

  @override
  String get suppLegal => 'Sportregeln & rechtlicher Status';

  @override
  String get suppRelated => 'Verwandte Wirkstoffe';

  @override
  String get suppEvidenceCertainty => 'Evidenzsicherheit';

  @override
  String get suppPopulation => 'Untersuchte Population';

  @override
  String get suppLastReviewed => 'Zuletzt geprüft';

  @override
  String get suppSourceList => 'Quellen';

  @override
  String get suppOpenSource => 'Quelle öffnen';

  @override
  String get suppReviewAi => 'KI-generiert · Nicht menschlich geprüft';

  @override
  String get suppNoMedicalAdvice =>
      'Nur zur Information; keine medizinische Beratung.';

  @override
  String get suppLinkExisting => 'Vorhandenes Supplement verknüpfen';

  @override
  String get suppAlreadyLinked =>
      'Dieser Katalogeintrag ist bereits verknüpft.';

  @override
  String get suppNoCandidates => 'Keine unverknüpften Supplements verfügbar.';

  @override
  String get suppLinked => 'Supplement verknüpft.';

  @override
  String get suppLinkError => 'Supplement konnte nicht verknüpft werden.';

  @override
  String get suppNoResults => 'Keine Ergebnisse';

  @override
  String get suppCatalogError => 'Der Katalog konnte nicht geöffnet werden.';

  @override
  String get suppNoValue => 'Nicht festgelegt';

  @override
  String get suppOn => 'An';

  @override
  String get suppOff => 'Aus';

  @override
  String get suppLastChecked => 'Zuletzt geprüft';

  @override
  String get suppEffective => 'Gültig';

  @override
  String get suppConditions => 'Bedingungen';

  @override
  String get suppContentLanguage => 'Sprache des Inhalts';

  @override
  String get suppAllSources => 'Alle Quellen';

  @override
  String get suppSourceUnavailable => 'Quellendetails nicht verfügbar';

  @override
  String get suppOther => 'Weitere Informationen';

  @override
  String get suppFormulations => 'Verwandte Wirkstoffe';

  @override
  String get suppAddedAction => 'Supplement hinzugefügt';

  @override
  String get settingsWorkoutDisplay => 'Workout-Anzeige';

  @override
  String get settingsShowWorkoutE1rm =>
      'Geschätztes Einwiederholungsmaximum anzeigen';

  @override
  String get settingsShowWorkoutE1rmSubtitle =>
      'Zeigt das geschätzte Einwiederholungsmaximum bei Sätzen und im Sitzungsvergleich.';

  @override
  String get selectDateTitle => 'Datum auswählen';

  @override
  String get selectTimeTitle => 'Uhrzeit auswählen';

  @override
  String get selectDateTimeTitle => 'Datum & Uhrzeit wählen';

  @override
  String get mealDetailChangeDateTime => 'Datum und Uhrzeit ändern';

  @override
  String mealMovedToDate(String date) {
    return 'Mahlzeit verschoben auf $date';
  }

  @override
  String get removeTimer => 'Timer entfernen';

  @override
  String get connectSuperset => 'Als Supersatz verbinden';

  @override
  String get disconnectSuperset => 'Supersatz auflösen';

  @override
  String get connectSupersetShort => 'Supersatz';

  @override
  String get disconnectSupersetShort => 'Supersatz lösen';

  @override
  String get noTimerLabel => 'Kein Timer';

  @override
  String get appTitle => 'Train Libre';

  @override
  String get bannerText => 'Empfehlung / Aktuelles Workout';

  @override
  String get calories => 'Kalorien';

  @override
  String get water => 'Wasser';

  @override
  String get protein => 'Protein';

  @override
  String get carbs => 'Kohlenhydrate';

  @override
  String get fat => 'Fett';

  @override
  String get steps => 'Schritte';

  @override
  String get daily => 'Täglich';

  @override
  String get nowLabel => 'Jetzt';

  @override
  String get today => 'Heute';

  @override
  String get workoutSection => 'Workout-Bereich - noch nicht implementiert';

  @override
  String get addMenuTitle => 'Was möchtest du hinzufügen?';

  @override
  String get addFoodOption => 'Lebensmittel hinzufügen';

  @override
  String get addLiquidOption => 'Flüssigkeit hinzufügen';

  @override
  String get searchHintText => 'Suchen...';

  @override
  String get mealtypeBreakfast => 'Frühstück';

  @override
  String get mealtypeLunch => 'Mittagessen';

  @override
  String get mealtypeDinner => 'Abendessen';

  @override
  String get mealtypeSnack => 'Snack';

  @override
  String get waterHeader => 'Wasser & Getränke';

  @override
  String get openFoodFactsSource => 'Daten von Open Food Facts';

  @override
  String get tabRecent => 'Relevanz';

  @override
  String get tabSearch => 'Suchen';

  @override
  String get tabFavorites => 'Favoriten';

  @override
  String get fabCreateOwnFood => 'Eigenes Lebensmittel';

  @override
  String get recentEmptyState =>
      'Hier erscheinen passende Lebensmittel aus deinem Tagebuch.';

  @override
  String get favoritesEmptyState =>
      'Du hast noch keine Favoriten.\nMarkiere ein Lebensmittel mit dem Herz-Icon, um es hier zu sehen.';

  @override
  String get searchInitialHint => 'Bitte gib einen Suchbegriff ein.';

  @override
  String get searchNoResults => 'Keine Ergebnisse gefunden.';

  @override
  String get createFoodScreenTitle => 'Eigenes Lebensmittel erstellen';

  @override
  String get formFieldName => 'Name des Lebensmittels';

  @override
  String get formFieldBrand => 'Marke (optional)';

  @override
  String get formSectionMainNutrients => 'Haupt-Nährwerte (pro 100g)';

  @override
  String get formFieldCalories => 'Kalorien (kcal)';

  @override
  String get formFieldProtein => 'Protein (g)';

  @override
  String get formFieldCarbs => 'Kohlenhydrate (g)';

  @override
  String get formFieldFat => 'Fett (g)';

  @override
  String get formSectionOptionalNutrients =>
      'Weitere Nährwerte (optional, pro 100g)';

  @override
  String get formFieldSugar => 'Davon Zucker (g)';

  @override
  String get formFieldFiber => 'Ballaststoffe (g)';

  @override
  String get formFieldKj => 'Kilojoule (kJ)';

  @override
  String get formFieldSalt => 'Salz (g)';

  @override
  String get formFieldSodium => 'Natrium (mg)';

  @override
  String get formFieldCalcium => 'Kalzium (mg)';

  @override
  String get buttonSave => 'Speichern';

  @override
  String get validatorPleaseEnterName => 'Bitte gib einen Namen ein.';

  @override
  String get validatorPleaseEnterNumber => 'Bitte gib eine gültige Zahl ein.';

  @override
  String snackbarSaveSuccess(String foodName) {
    return '$foodName wurde erfolgreich gespeichert.';
  }

  @override
  String get foodDetailSegmentPortion => 'Portion';

  @override
  String get foodDetailSegment100g => '100g';

  @override
  String get foodDetailEnergyGroup => 'Energie';

  @override
  String get foodDetailMacronutrientsGroup => 'Makronährstoffe';

  @override
  String get foodDetailOtherNutrientsGroup => 'Weitere Nährwerte';

  @override
  String get sugar => 'Zucker';

  @override
  String get fiber => 'Ballaststoffe';

  @override
  String get salt => 'Salz';

  @override
  String get caffeine => 'Koffein';

  @override
  String get nutritionScreenTitle => 'Ernährungsanalyse';

  @override
  String get entriesForDateRangeLabel => 'Einträge für';

  @override
  String get noEntriesForPeriod => 'Noch keine Einträge für diesen Zeitraum.';

  @override
  String get waterEntryTitle => 'Wasser';

  @override
  String get profileScreenTitle => 'Profil';

  @override
  String get profileDailyGoals => 'Tägliche Ziele';

  @override
  String get profileDailyGoalsCL => 'TÄGLICHE ZIELE';

  @override
  String get snackbarGoalsSaved => 'Ziele erfolgreich gespeichert!';

  @override
  String get measurementsScreenTitle => 'Messwerte';

  @override
  String get measurementsEmptyState =>
      'Noch keine Messwerte erfasst.\nBeginne mit dem \'+\' Button.';

  @override
  String get addMeasurementDialogTitle => 'Neuer Messwert';

  @override
  String get formFieldMeasurementType => 'Art der Messung';

  @override
  String formFieldMeasurementValue(Object unit) {
    return 'Wert ($unit)';
  }

  @override
  String get validatorPleaseEnterValue => 'Bitte Wert eingeben';

  @override
  String get measurementWeight => 'Körpergewicht';

  @override
  String get measurementFatPercent => 'Körperfett';

  @override
  String get measurementNeck => 'Nacken';

  @override
  String get measurementShoulder => 'Schulter';

  @override
  String get measurementChest => 'Brust';

  @override
  String get measurementLeftBicep => 'Linker Bizeps';

  @override
  String get measurementRightBicep => 'Rechter Bizeps';

  @override
  String get measurementLeftForearm => 'Linker Unterarm';

  @override
  String get measurementRightForearm => 'Rechter Unterarm';

  @override
  String get measurementAbdomen => 'Bauch';

  @override
  String get measurementWaist => 'Taille';

  @override
  String get measurementHips => 'Hüfte';

  @override
  String get measurementLeftThigh => 'Linker Oberschenkel';

  @override
  String get measurementRightThigh => 'Rechter Oberschenkel';

  @override
  String get measurementLeftCalf => 'Linke Wade';

  @override
  String get measurementRightCalf => 'Rechte Wade';

  @override
  String get drawerMenuTitle => 'Train Libre Menü';

  @override
  String get drawerDashboard => 'Dashboard';

  @override
  String get drawerDataManagement => 'Datensicherung';

  @override
  String get drawerMeasurements => 'Messwerte';

  @override
  String get dataManagementTitle => 'Datensicherung';

  @override
  String get exportCardTitle => 'Daten exportieren';

  @override
  String get exportCardDescription =>
      'Sichert alle deine Tagebucheinträge, Favoriten und eigenen Lebensmittel in einer einzigen Backup-Datei.';

  @override
  String get exportCardButton => 'Backup erstellen';

  @override
  String get importCardTitle => 'Daten importieren';

  @override
  String get importCardDescription =>
      'Stellt deine Daten aus einer zuvor erstellten Backup-Datei wieder her. ACHTUNG: Alle aktuell in der App gespeicherten Daten werden dabei überschrieben!';

  @override
  String get importCardButton => 'Backup wiederherstellen';

  @override
  String get recommendationDefault => 'Tracke deine erste Mahlzeit!';

  @override
  String recommendationOverTarget(Object count, Object difference) {
    return 'Letzte $count Tage: +$difference kcal über dem Ziel';
  }

  @override
  String recommendationUnderTarget(Object count, Object difference) {
    return 'Letzte $count Tage: $difference kcal unter dem Ziel';
  }

  @override
  String recommendationOnTarget(Object count) {
    return 'Letzte $count Tage: Ziel erreicht ✅';
  }

  @override
  String get recommendationFirstEntry =>
      'Super, dein erster Eintrag ist gemacht!';

  @override
  String get dialogConfirmTitle => 'Bestätigung erforderlich';

  @override
  String get dialogConfirmImportContent =>
      'Möchtest du wirklich die Daten aus diesem Backup wiederherstellen?\n\nACHTUNG: Alle deine aktuellen Einträge, Favoriten und eigenen Lebensmittel werden unwiderruflich gelöscht und ersetzt.';

  @override
  String get dialogButtonCancel => 'Abbrechen';

  @override
  String get dialogButtonOverwrite => 'Ja, alles überschreiben';

  @override
  String get snackbarNoFileSelected => 'Keine Datei ausgewählt.';

  @override
  String get snackbarImportSuccessTitle => 'Import erfolgreich!';

  @override
  String get snackbarImportSuccessContent =>
      'Deine Daten wurden wiederhergestellt. Für eine korrekte Anzeige wird empfohlen, die App jetzt neu zu starten.';

  @override
  String get snackbarButtonOK => 'OK';

  @override
  String get snackbarImportError => 'Fehler beim Importieren der Daten.';

  @override
  String get snackbarExportSuccess =>
      'Backup-Datei wurde an das System übergeben. Bitte wähle einen Speicherort.';

  @override
  String get snackbarExportFailed => 'Export abgebrochen oder fehlgeschlagen.';

  @override
  String get profileUserHeight => 'Körpergröße (cm)';

  @override
  String get workoutRoutinesTitle => 'Trainingspläne';

  @override
  String get workoutHistoryTitle => 'Workout-Verlauf';

  @override
  String get workoutHistoryButton => 'Verlauf';

  @override
  String get emptyRoutinesTitle => 'Keine Trainingspläne gefunden';

  @override
  String get emptyRoutinesSubtitle =>
      'Erstelle deinen ersten Trainingsplan oder starte ein freies Training.';

  @override
  String get createFirstRoutineButton => 'Ersten Plan erstellen';

  @override
  String get startEmptyWorkoutButton => 'Freies Training';

  @override
  String get editRoutineSubtitle =>
      'Tippen zum Bearbeiten, oder starte das Training.';

  @override
  String get startButton => 'Start';

  @override
  String get addRoutineButton => 'Neue Routine';

  @override
  String get freeWorkoutTitle => 'Freies Training';

  @override
  String get finishWorkoutButton => 'Beenden';

  @override
  String get addSetButton => 'Satz hinzufügen';

  @override
  String get addExerciseToWorkoutButton => 'Übung zum Workout hinzufügen';

  @override
  String get lastTimeLabel => 'Letztes Mal';

  @override
  String get setLabel => 'Satz';

  @override
  String kgLabel(String unit) {
    return 'Weight ($unit)';
  }

  @override
  String get repsLabel => 'Wdh';

  @override
  String cardioDistanceLabel(String unit) {
    return 'Distanz ($unit)';
  }

  @override
  String get cardioTimeLabel => 'Zeit';

  @override
  String get cardioIntensityLabel => 'Intens.';

  @override
  String get cardioIntensityShortLabel => 'Int.';

  @override
  String get restTimerLabel => 'Pause';

  @override
  String get pauseTimerLabel => 'Pausentimer';

  @override
  String get timerOffLabel => 'Aus';

  @override
  String get skipButton => 'Überspringen';

  @override
  String get appInitStarting => 'App wird gestartet...';

  @override
  String get appInitFailed =>
      'Train Libre konnte nicht gestartet werden. Deine gespeicherten Daten wurden nicht gelöscht. Bitte versuche es erneut.';

  @override
  String get appInitInitializing => 'Initialisierung läuft...';

  @override
  String get appInitFinalizing => 'Abschluss';

  @override
  String get appInitCheckingBackups => 'Backups werden geprüft...';

  @override
  String get appInitSkipDownload => 'Download überspringen';

  @override
  String get appInitSkippingRemoteDownload =>
      'Remote-Download wird übersprungen...';

  @override
  String get emptyHistory => 'Noch keine Workouts abgeschlossen.';

  @override
  String get workoutDetailsTitle => 'Workout-Details';

  @override
  String get workoutHeartRateSectionTitle => 'Herzfrequenz';

  @override
  String get workoutHeartRateAverageLabel => 'Ø';

  @override
  String get workoutHeartRateMaxLabel => 'Max';

  @override
  String get workoutHeartRateMinLabel => 'Min';

  @override
  String get workoutHeartRateQualityReady => 'Gute Abdeckung';

  @override
  String get workoutHeartRateQualityLimited => 'Begrenzte Daten';

  @override
  String get workoutHeartRateQualityInsufficient => 'Sehr spärlich';

  @override
  String get workoutHeartRateQualityNoData => 'Keine Daten';

  @override
  String get workoutHeartRateNoDataGeneral =>
      'Für dieses Workout-Fenster wurden keine Herzfrequenzdaten gefunden.';

  @override
  String get workoutHeartRateNoDataPermission =>
      'Für Workout-Herzfrequenz wird eine Herzfrequenz-Berechtigung benötigt.';

  @override
  String get workoutHeartRateNoDataUnavailable =>
      'Herzfrequenzdaten sind auf diesem Gerät aktuell nicht verfügbar.';

  @override
  String get workoutHeartRateNoDataWorkoutNotFinished =>
      'Die Herzfrequenz-Zusammenfassung erscheint nach einem abgeschlossenen Workout.';

  @override
  String get workoutHeartRateNoDataInvalidWindow =>
      'Das Workout-Zeitfenster ist ungültig, daher kann die Herzfrequenz nicht ausgewertet werden.';

  @override
  String get workoutHeartRateNoDataQueryFailed =>
      'Herzfrequenzdaten für dieses Workout konnten nicht gelesen werden.';

  @override
  String get workoutHeartRateLimitedChartHint =>
      'Zu wenige konsistente Messpunkte für einen verlässlichen Chart.';

  @override
  String workoutHeartRateSampleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Samples',
      one: '1 Sample',
      zero: 'Keine Samples',
    );
    return '$_temp0';
  }

  @override
  String get workoutNotFound => 'Workout nicht gefunden.';

  @override
  String get totalVolumeLabel => 'Gesamtvolumen';

  @override
  String get notesLabel => 'Notizen';

  @override
  String get workoutImportTitle => 'Externer Workout-Import';

  @override
  String get workoutImportDescription =>
      'Importiere deinen Trainingsverlauf aus einer CSV- oder Excel-Exportdatei.';

  @override
  String workoutImportPreviewSummary(int workouts, int sets, int duplicates) {
    return '$workouts Workouts und $sets Sätze sind bereit. $duplicates bereits vorhandene Workouts werden übersprungen.';
  }

  @override
  String get workoutImportHevyInstructions =>
      'Hevy-Export erkannt. Exportiere ihn über Profil > Einstellungen > Export & Import Data > Export Data > Export Workouts.';

  @override
  String get workoutImportStrongInstructions =>
      'Strong-Export erkannt. Wähle in den Einstellungen „Export Strong Data“ unter iOS oder „Export Data“ unter Android.';

  @override
  String get workoutImportGenericInstructions =>
      'CSV- oder Excel-Datei erkannt. Prüfe vor dem Import die Gewichtseinheit.';

  @override
  String workoutImportPreviewInvalidRows(int count) {
    return '$count Zeilen ohne gültiges Datum werden übersprungen.';
  }

  @override
  String get onboardingWorkoutImportHint =>
      'Du trackst dein Training bereits woanders? Importiere deinen Verlauf gleich im nächsten Schritt oder später unter Einstellungen > Daten & Backup.';

  @override
  String get onboardingWorkoutImportTitle =>
      'Möchtest du dein Training mitnehmen?';

  @override
  String get onboardingWorkoutImportDescription =>
      'Importiere deinen Trainingsverlauf aus Hevy, Strong oder einer CSV-Datei. Vor dem Import kannst du eine Vorschau prüfen.';

  @override
  String get onboardingWorkoutImportButton => 'Exportdatei auswählen';

  @override
  String get onboardingWorkoutImportLater => 'Später erledigen';

  @override
  String get onboardingWorkoutImportPrivacy =>
      'Dein Export wird lokal verarbeitet. Falls pseudonymisierte Nutzungsstatistiken aktiviert sind, kann der Importstatus erfasst werden; dabei werden keine Trainingsdetails dieses Imports übermittelt.';

  @override
  String get workoutImportButton => 'Workout-Daten importieren';

  @override
  String workoutImportSuccess(Object count) {
    return '$count Workouts erfolgreich importiert!';
  }

  @override
  String get workoutImportFailed =>
      'Import fehlgeschlagen. Bitte überprüfe die Datei.';

  @override
  String get importUnitSelectionTitle => 'Einheit beim Import';

  @override
  String get importUnitSelectionDescription =>
      'In welcher Einheit liegen die Daten der Datei vor?';

  @override
  String get unitMetricLabel => 'Metrisch (kg)';

  @override
  String get unitImperialLabel => 'Imperial (lbs)';

  @override
  String get excelExportButton => 'Vollständiger Datenexport (.xlsx)';

  @override
  String get exportWorkoutHistory => 'Workout-Verlauf';

  @override
  String get exportNutritionDiary => 'Ernährungstagebuch';

  @override
  String get exportMeasurements => 'Messwerte';

  @override
  String get startWorkout => 'Workout starten';

  @override
  String get addMeasurement => 'Messwert hinzufügen';

  @override
  String get filterToday => 'Heute';

  @override
  String get filter7Days => '7 Tage';

  @override
  String get filter30Days => '30 Tage';

  @override
  String get filter30DaysShort => '30T';

  @override
  String get filter90DaysShort => '90T';

  @override
  String get filter180DaysShort => '180T';

  @override
  String get filter1DayShort => '1T';

  @override
  String get filter7DaysShort => '7T';

  @override
  String get filter1MonthShort => '1M';

  @override
  String get filter3MonthsShort => '3M';

  @override
  String get filter6MonthsShort => '6M';

  @override
  String get filter1YearShort => '1J';

  @override
  String get filterMax => 'MAX';

  @override
  String get filterAll => 'Alle';

  @override
  String get showLess => 'Weniger anzeigen';

  @override
  String get showMoreDetails => 'Mehr Details anzeigen';

  @override
  String get deleteConfirmTitle => 'Löschen bestätigen';

  @override
  String get deleteConfirmContent =>
      'Möchtest du diesen Eintrag wirklich löschen?';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get save => 'Speichern';

  @override
  String get unsavedChangesTitle => 'Ungespeicherte Änderungen';

  @override
  String get unsavedChangesContent =>
      'Du hast ungespeicherte Änderungen. Möchtest du diese vor dem Verlassen speichern?';

  @override
  String get share => 'Teilen';

  @override
  String get shareWorkout => 'Workout teilen';

  @override
  String get shareRoutine => 'Routine teilen';

  @override
  String get shareAsImage => 'Als Bild teilen';

  @override
  String get shareAsText => 'Als Text teilen';

  @override
  String get shareWebLink => 'Weblink teilen';

  @override
  String get shareFormattedText => 'Als formatierten Text teilen';

  @override
  String get sharePortableJson => 'Als JSON / Daten exportieren';

  @override
  String get shareCopyJson => 'JSON kopieren';

  @override
  String get shareJsonCopied => 'JSON in die Zwischenablage kopiert';

  @override
  String get shareJsonFile => 'JSON-Datei teilen';

  @override
  String get shareImportFile => 'Geteilte JSON-Datei importieren';

  @override
  String get shareImportSectionTitle => 'Geteilte Inhalte importieren';

  @override
  String get shareImportSectionDescription =>
      'Importiere Routinen, Trainingspläne, Rezepte oder Workouts aus einer JSON-Datei oder füge JSON-Text ein, zum Beispiel aus einer KI-Antwort. Prüfe den Inhalt vor dem Import.';

  @override
  String get shareImportPasteButton => 'JSON-Text einfügen';

  @override
  String get shareImportPasteTitle => 'JSON-Text importieren';

  @override
  String get shareImportPasteDescription =>
      'Füge hier den vollständigen Train-Libre-JSON-Inhalt ein. Du kannst den Inhalt vor dem Speichern prüfen.';

  @override
  String get shareImportPasteHint => 'JSON hier einfügen';

  @override
  String get shareImportReplaceWarning =>
      'Der aktuell geöffnete Inhalt wird vollständig ersetzt. Bereits absolvierte Workouts und ältere Planversionen bleiben erhalten.';

  @override
  String get shareImportAddWarning =>
      'Der Inhalt wird als neuer Eintrag importiert. Vorhandene Routinen, Trainingspläne, Rezepte und Workouts bleiben unverändert.';

  @override
  String get shareImportPreview => 'Geteilten Inhalt importieren';

  @override
  String get shareImportConfirm => 'In Train Libre importieren';

  @override
  String get shareImportSuccess => 'Erfolgreich importiert';

  @override
  String get shareImportInvalid =>
      'Dieser geteilte Inhalt konnte nicht importiert werden.';

  @override
  String get shareImportRetry => 'Erneut versuchen';

  @override
  String get sharePlanWeekly => 'Wochenplan';

  @override
  String get sharePlanSequence => 'Trainingsfolge';

  @override
  String get shareRestDay => 'Ruhetag';

  @override
  String get shareDay => 'Tag';

  @override
  String get shareDays => 'Tage';

  @override
  String get sharePortions => 'Portionen';

  @override
  String get shareIngredients => 'Zutaten';

  @override
  String get shareRestSeconds => 'Pause (Sekunden)';

  @override
  String get shareTargetMuscles => 'Zielmuskeln';

  @override
  String get shareTotal => 'Gesamt';

  @override
  String get sharedFromTrainLibre => 'Geteilt mit Train Libre';

  @override
  String get sharedWithTrainLibre => 'Geteilt mit Train Libre';

  @override
  String get shareImageSummary => 'Zusammenfassung';

  @override
  String get shareImageExercises => 'Übungen';

  @override
  String get shareImageMuscleFocus => 'Muskel-Fokus';

  @override
  String get shareImageMinimal => 'Minimal';

  @override
  String get volume => 'Volumen';

  @override
  String moreExercises(int count) {
    return '+ $count weitere Übungen';
  }

  @override
  String shareSetNumber(int number) {
    return 'Set $number';
  }

  @override
  String get repsShort => 'Wdh';

  @override
  String get shareFailed => 'Teilen fehlgeschlagen';

  @override
  String get workoutShareTitle => 'Workout';

  @override
  String get routineShareTitle => 'Routine';

  @override
  String get setTypeWarmup => 'Aufwärmsatz';

  @override
  String get setTypeWork => 'Arbeitssätze';

  @override
  String get setTypeFailure => 'Satz bis zum Muskelversagen';

  @override
  String get setTypeDropset => 'Dropsatz';

  @override
  String get setTypeSuperset => 'Supersatz';

  @override
  String get setTypeOther => 'Sonstige Sätze';

  @override
  String get setTypeWarmupSuffix => 'Aufwärmen';

  @override
  String get setTypeFailureSuffix => 'Muskelversagen';

  @override
  String get setTypeDropsetSuffix => 'Dropsatz';

  @override
  String get setTypeSupersetSuffix => 'Supersatz';

  @override
  String get setTypeOtherSuffix => 'Spezial';

  @override
  String warmupSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufwärmsätze',
      one: '1 Aufwärmsatz',
    );
    return '$_temp0';
  }

  @override
  String workSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Arbeitssätze',
      one: '1 Arbeitssatz',
    );
    return '$_temp0';
  }

  @override
  String failureSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sätze bis zum Muskelversagen',
      one: '1 Satz bis zum Muskelversagen',
    );
    return '$_temp0';
  }

  @override
  String dropsetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dropsätze',
      one: '1 Dropsatz',
    );
    return '$_temp0';
  }

  @override
  String supersetSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Supersätze',
      one: '1 Supersatz',
    );
    return '$_temp0';
  }

  @override
  String otherSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spezial-Sätze',
      one: '1 Spezial-Satz',
    );
    return '$_temp0';
  }

  @override
  String warmupCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufwärmen',
      one: '1 Aufwärmen',
    );
    return '$_temp0';
  }

  @override
  String workCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Arbeit',
      one: '1 Arbeit',
    );
    return '$_temp0';
  }

  @override
  String failureCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Muskelversagen',
      one: '1 Muskelversagen',
    );
    return '$_temp0';
  }

  @override
  String dropsetCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dropsätze',
      one: '1 Dropsatz',
    );
    return '$_temp0';
  }

  @override
  String supersetCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Supersätze',
      one: '1 Supersatz',
    );
    return '$_temp0';
  }

  @override
  String otherCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spezial',
      one: '1 Spezial',
    );
    return '$_temp0';
  }

  @override
  String get shareExercisesLabel => 'Übungen';

  @override
  String get shareSetsLabel => 'Sätze';

  @override
  String get shareSetLabel => 'Satz';

  @override
  String get tabBaseFoods => 'Grundnahrungsmittel';

  @override
  String get baseFoodsEmptyState =>
      'Dieser Bereich wird bald mit einer kuratierten Liste von Grundnahrungsmitteln wie Obst, Gemüse und mehr gefüllt sein.';

  @override
  String get noBrand => 'Keine Marke';

  @override
  String get unknown => 'Unbekannt';

  @override
  String backupFileSubject(String timestamp) {
    return 'Train Libre App Backup - $timestamp';
  }

  @override
  String foodItemSubtitle(String brand, int calories) {
    return '$brand - $calories kcal / 100g';
  }

  @override
  String foodListSubtitle(int grams, String time) {
    return '${grams}g - $time';
  }

  @override
  String foodListTrailingKcal(int calories) {
    return '$calories kcal';
  }

  @override
  String waterListTrailingMl(int milliliters) {
    return '$milliliters ml';
  }

  @override
  String get exerciseCatalogTitle => 'Übungskatalog';

  @override
  String get filterByMuscle => 'Nach Muskelgruppe filtern';

  @override
  String get noExercisesFound => 'Keine Übungen gefunden.';

  @override
  String get noDescriptionAvailable => 'Keine Beschreibung verfügbar.';

  @override
  String get filterByCategory => 'Nach Kategorie filtern';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get repsLabelShort => 'Wdh';

  @override
  String get titleNewRoutine => 'Neue Routine';

  @override
  String get titleEditRoutine => 'Routine bearbeiten';

  @override
  String get editRoutine => 'Routine bearbeiten';

  @override
  String get validatorPleaseEnterRoutineName =>
      'Bitte gib der Routine einen Namen.';

  @override
  String get snackbarRoutineCreated =>
      'Routine erstellt. Füge nun Übungen hinzu.';

  @override
  String get snackbarRoutineSaved => 'Routine gespeichert.';

  @override
  String get saveAsRoutineButton => 'Als Routine speichern';

  @override
  String get saveAsRoutineTitle => 'Als Routine speichern';

  @override
  String get saveAsRoutinePrompt =>
      'Bitte gib einen Namen für die neue Routine ein:';

  @override
  String get saveAsRoutineSuccess => 'Routine erstellt!';

  @override
  String get snackbarRoutineSavedAction => 'Ansehen';

  @override
  String get formFieldRoutineName => 'Name der Routine';

  @override
  String get emptyStateAddFirstExercise => 'Füge deine erste Übung hinzu.';

  @override
  String setCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sätze',
      one: '1 Satz',
    );
    return '$_temp0';
  }

  @override
  String get fabAddExercise => 'Übung hinzufügen';

  @override
  String get drawerExerciseCatalog => 'Übungskatalog';

  @override
  String get lastWorkoutTitle => 'Letztes Workout';

  @override
  String get repeatButton => 'Wiederholen';

  @override
  String get weightHistoryTitle => 'Gewichtsverlauf';

  @override
  String get hideSummary => 'Übersicht ausblenden';

  @override
  String get showSummary => 'Übersicht einblenden';

  @override
  String get exerciseDataAttribution => 'Übungsdaten von OpenExerciseDB';

  @override
  String get exerciseDataLicense => 'Lizenz der Übungsdaten';

  @override
  String get exerciseDataUpstream => 'Teilweise abgeleitet von wger';

  @override
  String get duplicate => 'Duplizieren';

  @override
  String deleteRoutineConfirmContent(String routineName) {
    return 'Möchtest du den Trainingsplan \'$routineName\' wirklich unwiderruflich löschen?';
  }

  @override
  String get editPauseTimeTitle => 'Pausendauer bearbeiten';

  @override
  String get pauseInSeconds => 'Pause in Sekunden';

  @override
  String get editPauseTime => 'Pause bearbeiten';

  @override
  String pauseDuration(int seconds) {
    return '$seconds Sekunden Pause';
  }

  @override
  String maxPauseDuration(int seconds) {
    return 'Pausen bis zu ${seconds}s';
  }

  @override
  String get deleteWorkoutConfirmContent =>
      'Möchtest du dieses protokollierte Workout wirklich unwiderruflich löschen?';

  @override
  String get removeExercise => 'Übung entfernen';

  @override
  String get deleteExerciseConfirmTitle => 'Übung entfernen?';

  @override
  String deleteExerciseConfirmContent(String exerciseName) {
    return 'Möchtest du \'$exerciseName\' wirklich aus diesem Trainingsplan entfernen?';
  }

  @override
  String get doneButtonLabel => 'Fertig';

  @override
  String get setRestTimeButton => 'Pause einstellen';

  @override
  String get deleteExerciseButton => 'Übung löschen';

  @override
  String get deleteCustomExerciseTitle => 'Eigene Übung löschen';

  @override
  String deleteCustomExerciseBody(String name) {
    return '\'$name\' wird dauerhaft gelöscht. Dies kann nicht rückgängig gemacht werden.';
  }

  @override
  String get deleteCustomExerciseWithLogsWarning =>
      'Diese Übung erscheint in deiner Workout-History. Deine Log-Einträge bleiben erhalten, aber der Übungs-Link wird entfernt.';

  @override
  String get deleteCustomExerciseWithRoutinesWarning =>
      'Diese Übung wird in einer oder mehreren Routinen verwendet. Sie wird dort entfernt.';

  @override
  String get deleteCustomExerciseSuccess => 'Übung gelöscht.';

  @override
  String get restOverLabel => 'Pause vorbei';

  @override
  String get workoutRunningLabel => 'Workout läuft …';

  @override
  String get continueButton => 'Weiter';

  @override
  String get discardButton => 'Verwerfen';

  @override
  String get workoutStatsTitle => 'Training (7 Tage)';

  @override
  String get workoutsLabel => 'Workouts';

  @override
  String get durationLabel => 'Dauer';

  @override
  String get clearDuration => 'Dauer löschen';

  @override
  String get volumeLabel => 'Volumen';

  @override
  String get setsLabel => 'Sätze';

  @override
  String get muscleSplitLabel => 'Muskel-Split';

  @override
  String get snackbar_could_not_open_open_link => 'Konnte Link nicht öffnen';

  @override
  String get chart_no_data_for_period => 'Keine Daten für diesen Zeitraum.';

  @override
  String get amount_in_milliliters => 'Menge';

  @override
  String get amount_in_grams => 'Menge in Gramm';

  @override
  String get meal_label => 'Mahlzeit';

  @override
  String get add_to_water_intake => 'Zur Trinkmenge hinzufügen';

  @override
  String get create_exercise_screen_title => 'Eigene Übung erstellen';

  @override
  String get exercise_name_label => 'Name der Übung';

  @override
  String get category_label => 'Kategorie';

  @override
  String get description_optional_label => 'Beschreibung (optional)';

  @override
  String get primary_muscles_label => 'Primäre Muskeln';

  @override
  String get primary_muscles_hint => 'z.B. Brust, Trizeps';

  @override
  String get secondary_muscles_label => 'Sekundäre Muskeln (optional)';

  @override
  String get secondary_muscles_hint => 'z.B. Schultern';

  @override
  String get fluidNameLabel => 'Name';

  @override
  String get sugarPer100mlLabel => 'Zucker (g / 100ml)';

  @override
  String get set_type_normal => 'Normal';

  @override
  String get set_type_warmup => 'Warmup';

  @override
  String get set_type_failure => 'Failure';

  @override
  String get set_type_dropset => 'Dropset';

  @override
  String get set_type_info => 'Info & Erklärungen';

  @override
  String get set_type_normal_help =>
      'Regulärer Arbeitssatz. Nach dem Warm-up ist der erste meist dein schwerer Fokus-Satz; zählt für die Progression.';

  @override
  String get set_type_warmup_help =>
      'Zum Aufwärmen: Gewicht schrittweise steigern. Zählt nicht für die Progression.';

  @override
  String get set_type_failure_help =>
      'Arbeitssatz bis keine weitere saubere Wiederholung möglich ist. Zählt für die Progression.';

  @override
  String get set_type_dropset_help =>
      'Direkt nach einem Arbeitssatz Gewicht reduzieren und weitermachen. Zählt nicht für die Progression.';

  @override
  String get set_reps_hint => '8-12';

  @override
  String get data_export_button => 'Exportieren';

  @override
  String get data_import_button => 'Importieren';

  @override
  String get snackbar_button_ok => 'OK';

  @override
  String get measurement_session_detail_view =>
      'Detailansicht der Messsession.';

  @override
  String get unit_grams => 'g';

  @override
  String get unit_kcal => 'kcal';

  @override
  String get delete_profile_picture_button => 'Profilbild löschen';

  @override
  String get attribution_title => 'Attribution';

  @override
  String get add_liquid_title => 'Getränk eintragen';

  @override
  String get add_button => 'Hinzufügen';

  @override
  String get discard_button => 'Verwerfen';

  @override
  String get continue_workout_button => 'Fortsetzen';

  @override
  String get minimizeWorkoutButton => 'Minimieren';

  @override
  String get soon_available_snackbar =>
      'Dieser Screen wird bald verfügbar sein!';

  @override
  String get start_button => 'Start';

  @override
  String get today_overview_text => 'AUF EINEN BLICK';

  @override
  String get quick_add_text => 'SCHNELLES HINZUFÜGEN';

  @override
  String get scann_barcode_capslock => 'Barcode scannen';

  @override
  String get protocol_today_capslock => 'PROTOKOLL';

  @override
  String get my_plans_capslock => 'MEINE PLÄNE';

  @override
  String get overview_capslock => 'ÜBERBLICK';

  @override
  String get manage_all_plans => 'Alle Pläne verwalten';

  @override
  String get workoutSectionStart => 'Start';

  @override
  String get workoutSectionMyPlans => 'Meine Pläne';

  @override
  String get emptyStateWorkoutRoutinesCallout =>
      'Erstelle deine erste Routine, um deine Workouts im Gym strukturiert zu tracken.';

  @override
  String get workoutSectionHistoryLibrary => 'Verlauf & Bibliothek';

  @override
  String get workoutAllRoutines => 'Alle Routinen';

  @override
  String get workoutEntryWorkouts => 'Workouts';

  @override
  String get free_training => 'Freies Training';

  @override
  String get my_consistency => 'MEINE KONSISTENZ';

  @override
  String get calendar_currently_not_available =>
      'Die Kalender-Ansicht ist in Kürze verfügbar.';

  @override
  String get datePickerCalendar => 'Kalenderansicht';

  @override
  String get datePickerWheel => 'Schieberadansicht';

  @override
  String get in_depth_analysis => 'TIEFEN-ANALYSE';

  @override
  String get body_measurements => 'Körpermaße';

  @override
  String get measurements_description =>
      'Gewicht, KFA und Umfänge analysieren.';

  @override
  String get nutrition_description => 'Makros, Kalorien und Trends auswerten.';

  @override
  String get training_analysis => 'Trainings-Analyse';

  @override
  String get training_analysis_description =>
      'Volumen, Kraft und Progression verfolgen.';

  @override
  String get load_dots => 'lade...';

  @override
  String get profile_capslock => 'PROFIL';

  @override
  String get settings_capslock => 'EINSTELLUNGEN';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsUpdateFoodDatabase => 'Datenbanken aktualisieren';

  @override
  String get settingsUpdateFoodDatabaseSubtitle =>
      'Prüfe manuell auf Aktualisierungen für die Lebensmittel- und Übungsdatenbanken.';

  @override
  String get settingsUpdateFoodDatabaseSuccess =>
      'Datenbanken erfolgreich aktualisiert.';

  @override
  String settingsUpdateFoodDatabaseError(String error) {
    return 'Fehler beim Aktualisieren der Datenbanken: $error';
  }

  @override
  String get settingsGuidedTourSectionTitle => 'Geführte Tour';

  @override
  String get settingsRestartAppTourTitle => 'App-Tour neu starten';

  @override
  String get settingsRestartAppTourSubtitle =>
      'Starte die kurze Orientierung durch die App erneut.';

  @override
  String get my_goals => 'Meine Ziele';

  @override
  String get my_goals_description => 'Kalorien, Makros und Wasser anpassen.';

  @override
  String get backup_and_import => 'Datensicherung & Import';

  @override
  String get backup_and_import_description =>
      'Backups erstellen, wiederherstellen und Daten importieren.';

  @override
  String get feedbackReportSettingsSectionTitle => 'Support';

  @override
  String get feedbackReportSettingsEntryTitle => 'Feedback senden';

  @override
  String get feedbackReportSettingsEntrySubtitle =>
      'Erstelle einen lokalen Diagnosebericht und wähle anschließend, wie du ihn teilen möchtest.';

  @override
  String get about_and_legal_capslock => 'ÜBER & RECHTLICHES';

  @override
  String get feedbackReportScreenTitle => 'Feedback-Bericht';

  @override
  String get feedbackReportPrivacyTitle => 'Privacy First';

  @override
  String get feedbackReportPrivacyBody =>
      'Dieser Bericht wird lokal auf deinem Gerät erzeugt. Es wird nichts automatisch gesendet. Nur die Informationen aus der Vorschau werden übernommen, wenn du kopierst, speicherst, teilst oder per E-Mail versendest. Beim E-Mail-Versand wird ein Entwurf an feedback@schotte.me geöffnet, den du vor dem Senden prüfen, bearbeiten oder abbrechen kannst.';

  @override
  String get feedbackReportOptionalNoteTitle => 'Optionale Notiz';

  @override
  String get feedbackReportOptionalNoteLabel => 'Deine Notiz (optional)';

  @override
  String get feedbackReportOptionalNoteHint =>
      'Beschreibe, was passiert ist, was du erwartet hast und wie man es reproduzieren kann.';

  @override
  String get feedbackReportIncludeSectionTitle => 'Im Bericht enthalten';

  @override
  String get feedbackReportIncludeAdaptiveNutrition =>
      'Adaptive-Ernährungsdiagnose';

  @override
  String get feedbackReportIncludeBackupRestore => 'Backup-/Restore-Diagnose';

  @override
  String get feedbackReportIncludePerformance =>
      'Performance Log (Frame-Timings)';

  @override
  String get settingsPerformanceLogTitle => 'Performance Log';

  @override
  String get settingsPerformanceLogSubtitle =>
      'Zeigt, auf welchen Screens Frames verloren gehen';

  @override
  String get performanceLogIntro =>
      'Erfasst Bildwiederholrate und Ruckler direkt auf diesem Gerät. Läuft im Hintergrund mit und verlässt das Gerät nur, wenn du das Log teilst.';

  @override
  String get performanceLogDeviceLabel => 'Gerät';

  @override
  String get performanceLogDisplayLabel => 'Display';

  @override
  String get performanceLogFramesLabel => 'Frames';

  @override
  String get performanceLogJankLabel => 'Ruckler';

  @override
  String get performanceLogStallsLabel => 'Hänger';

  @override
  String get performanceLogCopyButton => 'Kopieren';

  @override
  String get performanceLogShareButton => 'Teilen';

  @override
  String get performanceLogCopiedSnack => 'Performance Log kopiert.';

  @override
  String get performanceLogScreensSection => 'Screens';

  @override
  String get performanceLogEmpty => 'Noch keine Frames erfasst.';

  @override
  String get performanceLogStallsSection => 'Hänger (UI-Thread blockiert)';

  @override
  String get performanceLogStartupSection => 'Start & Rückkehr';

  @override
  String get performanceLogStartupEmpty => 'Noch kein Start gemessen.';

  @override
  String get performanceLogStartupCold => 'Kaltstart';

  @override
  String get performanceLogStartupResume => 'Rückkehr aus dem Hintergrund';

  @override
  String get performanceLogStartupUnattributed => 'Framework & erstes Rendern';

  @override
  String get performanceLogSevereLabel => 'schwer';

  @override
  String get performanceLogPauseTitle => 'Messung pausieren';

  @override
  String get performanceLogResetTitle => 'Messwerte zurücksetzen';

  @override
  String get performanceLogResetDialogBody =>
      'Alle erfassten Frame-Statistiken und Hänger werden gelöscht. Die Messung startet danach wieder bei null.';

  @override
  String get performanceLogResetConfirm => 'Zurücksetzen';

  @override
  String get performanceLogResetDoneSnack => 'Messwerte zurückgesetzt.';

  @override
  String get feedbackReportIncludeUserNote => 'Benutzernotiz';

  @override
  String get feedbackReportGeneratePreview => 'Vorschau anzeigen';

  @override
  String get feedbackReportHidePreview => 'Vorschau ausblenden';

  @override
  String get feedbackReportPreviewTitle => 'Vorschau';

  @override
  String get feedbackReportActionCopy => 'Kopieren';

  @override
  String get feedbackReportActionSave => 'Speichern';

  @override
  String get feedbackReportActionShare => 'Teilen';

  @override
  String get feedbackReportActionEmail => 'E-Mail';

  @override
  String get feedbackReportCopied => 'Bericht in die Zwischenablage kopiert.';

  @override
  String get feedbackReportSavedToTemporaryFile =>
      'In eine temporäre Berichtsdatei gespeichert.';

  @override
  String get feedbackReportShareCompleted => 'Teilen-Dialog geöffnet.';

  @override
  String get feedbackReportShareCanceled => 'Teilen abgebrochen.';

  @override
  String get feedbackReportEmailOpenFailed =>
      'E-Mail-App konnte nicht geöffnet werden.';

  @override
  String get feedbackReportEmailSubject => 'Train Libre Feedback-Bericht';

  @override
  String get feedbackReportReportTitle => 'Train Libre Feedback-Bericht';

  @override
  String get feedbackReportReportGeneratedAt => 'Erstellt';

  @override
  String get feedbackReportReportAppVersion => 'App-Version';

  @override
  String get feedbackReportReportBuildNumber => 'Build-Nummer';

  @override
  String get feedbackReportReportPlatform => 'Plattform';

  @override
  String get feedbackReportReportOsVersion => 'OS-Version';

  @override
  String get feedbackReportUnavailable => 'nicht verfügbar';

  @override
  String get feedbackReportSectionUserNote => 'Benutzernotiz';

  @override
  String get feedbackReportSectionAdaptiveNutrition =>
      'Adaptive-Ernährungsdiagnose';

  @override
  String get feedbackReportSectionBackupRestore => 'Backup-/Restore-Diagnose';

  @override
  String get attribution_and_license => 'Attribution & Lizenzen';

  @override
  String get data_from_off_and_wger => 'Daten von Open Food Facts und wger.';

  @override
  String get app_version => 'App Version';

  @override
  String get all_measurements => 'ALLE MESSWERTE';

  @override
  String get all_measurements_no_cap => 'Alle Messwerte';

  @override
  String get date_and_time_of_measurement => 'Datum & Uhrzeit der Messung';

  @override
  String get onbWelcomeTitle => 'Willkommen bei Train Libre';

  @override
  String get onbWelcomeBody =>
      'Starte mit deinen persönlichen Zielen für Training und Ernährung.';

  @override
  String get onbTrackTitle => 'Alles tracken';

  @override
  String get onbTrackBody =>
      'Erfasse Ernährung, Workouts und Messwerte — alles an einem Ort.';

  @override
  String get onbPrivacyTitle => 'Offline-first & Privatsphäre';

  @override
  String get onbPrivacyBody =>
      'Train Libre speichert Daten überwiegend auf dem Gerät. Optionale Funktionen können Daten außerhalb des Geräts senden oder kopieren.';

  @override
  String get onbFinishTitle => 'Alles bereit';

  @override
  String get onbFinishBody =>
      'Du kannst loslegen. Einstellungen lassen sich jederzeit anpassen.';

  @override
  String get onbFinishCta => 'Los geht’s!';

  @override
  String get onbShowTutorialAgain => 'Onboarding wiederholen';

  @override
  String get appTourOfferTitle => 'Kurze App-Tour starten?';

  @override
  String get appTourOfferBody =>
      'Du bekommst eine kurze Orientierung zu den wichtigsten Bereichen. Du kannst jetzt überspringen und später in den Einstellungen neu starten.';

  @override
  String get appTourOfferStart => 'Tour starten';

  @override
  String get appTourOfferSkip => 'Vielleicht später';

  @override
  String get appTourSkip => 'Überspringen';

  @override
  String get appTourNext => 'Weiter';

  @override
  String get appTourDone => 'Fertig';

  @override
  String get appTourStepNavigationTitle => 'Hauptnavigation';

  @override
  String get appTourStepNavigationBody =>
      'Über die unteren Tabs wechselst du zwischen Tagebuch, Workout, Statistiken und Ernährung.';

  @override
  String get appTourStepQuickActionsTitle => 'Schnellaktionen';

  @override
  String get appTourStepQuickActionsBody =>
      'Mit dem Plus-Button fügst du schnell Essen, Getränke, Messwerte, Workouts und mehr hinzu.';

  @override
  String get appTourStepDiaryTitle => 'Tagebuch';

  @override
  String get appTourStepDiaryBody =>
      'Im Tagebuch siehst du deinen Tag auf einen Blick und erfasst Mahlzeiten, Hydration und Supplements.';

  @override
  String get appTourStepWorkoutTitle => 'Workout';

  @override
  String get appTourStepWorkoutBody =>
      'Im Workout-Bereich startest du Einheiten, verwaltest Routinen und prüfst deinen Trainingsverlauf.';

  @override
  String get appTourStepNutritionTitle => 'Ernährung';

  @override
  String get appTourStepNutritionBody =>
      'Im Ernährungsbereich planst du Mahlzeiten, prüfst Ziele und nutzt Tools wie Meal-Vorlagen.';

  @override
  String get appTourStepStatisticsTitle => 'Statistiken';

  @override
  String get appTourStepStatisticsBody =>
      'Die Statistiken zeigen Trends und Fortschritt, damit du Veränderungen besser verstehst.';

  @override
  String get appTourRestartTitle => 'App-Tour ansehen';

  @override
  String get appTourRestartSubtitle =>
      'Einführung und wichtige Bereiche erneut durchgehen';

  @override
  String get onbSetGoalsCta => 'Ziele festlegen';

  @override
  String get onbHeaderTitle => 'Tutorial';

  @override
  String get onbHeaderSkip => 'Überspringen';

  @override
  String get onbBack => 'Zurück';

  @override
  String get onbNext => 'Weiter';

  @override
  String get onbGuideTitle => 'So funktioniert das Tutorial';

  @override
  String get onbGuideBody =>
      'Wische zwischen den Folien oder nutze Weiter. Tippe die Buttons auf jeder Folie, um Funktionen auszuprobieren. Du kannst jederzeit über Überspringen beenden.';

  @override
  String get onbCtaOpenNutrition => 'Ernährung öffnen';

  @override
  String get onbCtaLearnMore => 'Mehr erfahren';

  @override
  String get onbBadgeDone => 'Erledigt';

  @override
  String get onbTipSetGoals => 'Tipp: Lege zuerst deine Ziele fest';

  @override
  String get onbTipAddEntry => 'Tipp: Füge heute einen Eintrag hinzu';

  @override
  String get onbTipLocalControl => 'Du kontrollierst alle Daten lokal';

  @override
  String get onbTrackHowBody =>
      'So erfasst du Ernährung:\n• Öffne den Tab „Food“.\n• Tippe auf das + Symbol.\n• Suche Produkte oder scanne einen Barcode.\n• Passe Portion und Uhrzeit an.\n• Speichere in deinem Tagebuch.';

  @override
  String get onbMeasureTitle => 'Messwerte erfassen';

  @override
  String get onbMeasureBody =>
      'So fügst du Messungen hinzu:\n• Öffne den Tab „Stats“.\n• Tippe auf das + Symbol.\n• Wähle eine Messgröße (z. B. Gewicht, Taille, KFA).\n• Gib Wert und Uhrzeit ein.\n• Speichere deinen Eintrag.';

  @override
  String get onbTipMeasureToday =>
      'Tipp: Trage dein heutiges Gewicht ein, um den Graphen zu starten';

  @override
  String get onbTrainTitle => 'Trainieren mit Routinen';

  @override
  String get onbTrainBody =>
      'Routine erstellen und Workout starten:\n• Öffne den Tab „Train“.\n• Tippe auf Routine erstellen und füge Übungen und Sätze hinzu.\n• Speichere die Routine.\n• Tippe auf Start, um zu beginnen – oder nutze „Freies Training starten“.';

  @override
  String get onbTipStartWorkout =>
      'Tipp: Starte ein freies Training für eine schnelle Einheit';

  @override
  String get unitsSection => 'Einheiten';

  @override
  String get weightUnit => 'Gewichtseinheit';

  @override
  String get lengthUnit => 'Längeneinheit';

  @override
  String get comingSoon => 'In Kürze verfügbar';

  @override
  String get noFavorites => 'Keine Favoriten';

  @override
  String get nothingTrackedYet => 'Noch nichts erfasst';

  @override
  String snackbarBarcodeNotFound(String barcode) {
    return 'Kein Produkt für Barcode \"$barcode\" gefunden.';
  }

  @override
  String get categoryHint => 'z.B. Brust, Rücken, Beine...';

  @override
  String get validatorPleaseEnterCategory => 'Bitte eine Kategorie angeben.';

  @override
  String get dialogEnterPasswordImport => 'Passwort für den Import eingeben';

  @override
  String get dataManagementBackupTitle => 'Train Libre Datensicherung';

  @override
  String get dataManagementBackupDescription =>
      'Sichere oder stelle deine Train-Libre-Datensätze und Vorschaubilder wieder her. Originalfotos bleiben auf diesem Gerät.';

  @override
  String get exportEncrypted => 'Verschlüsselt exportieren';

  @override
  String get dialogPasswordForExport => 'Passwort für verschlüsselten Export';

  @override
  String get snackbarEncryptedBackupShared => 'Verschlüsseltes Backup geteilt.';

  @override
  String get exportFailed => 'Export fehlgeschlagen.';

  @override
  String get csvExportTitle => 'Datenexport';

  @override
  String get csvExportDescription =>
      'Exportiere einzelne Bereiche als CSV-Dateien oder alle persönlichen Tabellendaten in einer Excel-Arbeitsmappe. Zum Wiederherstellen verwende ein Backup.';

  @override
  String get snackbarSharingNutrition => 'Ernährungstagebuch wird geteilt...';

  @override
  String get snackbarExportFailedNoEntries =>
      'Export fehlgeschlagen. Eventuell existieren noch keine Einträge.';

  @override
  String get snackbarSharingMeasurements => 'Messwerte werden geteilt...';

  @override
  String get snackbarSharingWorkouts => 'Trainingsverlauf wird geteilt...';

  @override
  String get mapExercisesTitle => 'Übungen zuordnen';

  @override
  String get mapExercisesDescription =>
      'Unbekannte Namen aus Logs auf wger-Übungen mappen.';

  @override
  String get mapExercisesButton => 'Mapping starten';

  @override
  String get autoBackupTitle => 'Automatische Backups';

  @override
  String get autoBackupDescription =>
      'Legt periodisch eine Sicherung im Ordner ab. Derzeitiger Ordner:';

  @override
  String get autoBackupDefaultFolder => 'App-Dokumente/Backups (Standard)';

  @override
  String get autoBackupChooseFolder => 'Ordner wählen';

  @override
  String get autoBackupCopyPath => 'Pfad kopieren';

  @override
  String get autoBackupRunNow => 'Jetzt prüfen & Auto-Backup ausführen';

  @override
  String get icloudAutoBackupTitle => 'iCloud Auto-Backup';

  @override
  String get icloudAutoBackupDescription =>
      'Sichert deine Datenbank automatisch in iCloud Drive, wenn die App in den Hintergrund geht. Deine Daten können bei einer Neuinstallation oder auf einem neuen Gerät wiederhergestellt werden.';

  @override
  String get icloudBackupNow => 'Jetzt in iCloud sichern';

  @override
  String get icloudBackupUploading => 'Wird hochgeladen…';

  @override
  String get icloudBackupSuccess => 'Backup erfolgreich hochgeladen.';

  @override
  String get icloudBackupFailed =>
      'Backup fehlgeschlagen. Bitte iCloud-Verbindung prüfen.';

  @override
  String get autoBackupRequestAccessSubtitle =>
      'Um deine Daten automatisch zu sichern, benötigt Train Libre Zugriff auf einen von dir gewählten Ordner. Deine Backups werden dort gespeichert.';

  @override
  String get snackbarAutoBackupSuccess => 'Auto-Backup durchgeführt.';

  @override
  String get snackbarAutoBackupFailed =>
      'Auto-Backup fehlgeschlagen oder abgebrochen.';

  @override
  String get localDataDeletionCardTitle => 'Lokale App-Daten';

  @override
  String get localDataDeletionCardDescription =>
      'Einträge, Anhänge, Einstellungen und Erinnerungen auf diesem Gerät löschen.';

  @override
  String get deleteAllLocalAppData => 'Alle lokalen App-Daten löschen';

  @override
  String get localDataDeletionConfirmTitle => 'Alle lokalen App-Daten löschen?';

  @override
  String get localDataDeletionConfirmBody =>
      'Deine lokalen Einträge, Fotos, Anhänge, Einstellungen und gespeicherten API-Schlüssel werden endgültig gelöscht. Erinnerungen werden abgebrochen. Gespeicherte Backups, exportierte Dateien und Daten bei Gesundheitsplattformen oder anderen Anbietern bleiben erhalten.';

  @override
  String get localDataDeletionTypeDeleteLabel =>
      'Zum Bestätigen DELETE eingeben';

  @override
  String get localDataDeletionSuccessTitle => 'Lokale Daten gelöscht';

  @override
  String get localDataDeletionSuccessBody =>
      'Train Libre kehrt nun zum initialen Einrichtungszustand zurück.';

  @override
  String get localDataDeletionFailed =>
      'Lokale Daten konnten nicht gelöscht werden. Bitte versuche es erneut.';

  @override
  String get noUnknownExercisesFound => 'Keine unbekannten Übungen gefunden';

  @override
  String snackbarAutoBackupFolderSet(String path) {
    return 'Auto-Backup-Ordner gesetzt:\n$path';
  }

  @override
  String get snackbarPathCopied => 'Pfad kopiert';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get descriptionLabel => 'Beschreibung';

  @override
  String get involvedMuscles => 'Involvierte Muskeln';

  @override
  String get primaryLabel => 'Primär:';

  @override
  String get secondaryLabel => 'Sekundär:';

  @override
  String get noMusclesSpecified => 'Keine Muskeln angegeben.';

  @override
  String get frontLabel => 'Vorne';

  @override
  String get backLabel => 'Hinten';

  @override
  String get noSelection => 'Keine Auswahl';

  @override
  String get selectButton => 'Auswählen';

  @override
  String get applyingChanges => 'Wird angewendet...';

  @override
  String get applyMapping => 'Zuordnung anwenden';

  @override
  String get mappingSuggestions => 'Vorschläge';

  @override
  String get mappingSuggestionsEmpty => 'Keine passenden Übungen gefunden';

  @override
  String get personalData => 'Persönliche Daten';

  @override
  String get personalDataCL => 'PERSÖNLICHE DATEN';

  @override
  String get macroDistribution => 'Makronährstoff-Verteilung';

  @override
  String get dialogFinishWorkoutBody =>
      'Möchtest du dieses Workout wirklich abschließen?';

  @override
  String get attributionText =>
      'Diese App verwendet Daten von externen Quellen:\n\n● Übungsdaten von OpenExerciseDB (github.com/rfivesix/OpenExerciseDB), lizenziert unter CC BY-SA 4.0, teilweise abgeleitet vom wger-Projekt (wger.de).\n\n● Lebensmittel-Datenbank von Open Food Facts (openfoodfacts.org), verfügbar unter der Open Database License (ODbL).\n\n● Nährstoffdaten für Basis-Lebensmittel aus dem Bundeslebensmittelschlüssel (BLS) 4.0 des Max Rubner-Instituts, DOI 10.25826/Data20251217-134202-0, lizenziert unter CC BY 4.0. Train Libre ergänzt Übersetzungen, Suchaliasnamen und Kategorien.';

  @override
  String get errorRoutineNotFound => 'Routine nicht gefunden';

  @override
  String get workoutHistoryEmptyTitle => 'Dein Verlauf ist leer';

  @override
  String get workoutSummaryTitle => 'Workout Abgeschlossen';

  @override
  String get workoutSummaryExerciseOverview => 'Übersicht der Übungen';

  @override
  String get nutritionDiary => 'Ernährungstagebuch';

  @override
  String get detailedNutrientGoals => 'Detail-Nährwerte';

  @override
  String get detailedNutrientGoalsCL => 'DETAIL-NÄHRWERTE';

  @override
  String get supplementTrackerTitle => 'Supplement-Tracker';

  @override
  String get supplementTrackerDescription =>
      'Ziele, Limits und Einnahmen verfolgen.';

  @override
  String get createSupplementTitle => 'Supplement erstellen';

  @override
  String get supplementNameLabel => 'Name des Supplements';

  @override
  String get defaultDoseLabel => 'Standard-Dosis';

  @override
  String get unitLabel => 'Einheit';

  @override
  String get dailyGoalLabel => 'Tagesziel (optional)';

  @override
  String get dailyLimitLabel => 'Tageslimit (optional)';

  @override
  String get dailyProgressTitle => 'Tagesfortschritt';

  @override
  String get todaysLogTitle => 'Heutiges Protokoll';

  @override
  String get logIntakeTitle => 'Einnahme protokollieren';

  @override
  String get emptySupplementGoals =>
      'Lege Ziele oder Limits für Supplements fest, um deinen Fortschritt hier zu sehen.';

  @override
  String get emptySupplementLogs =>
      'Noch keine Einnahmen für heute protokolliert.';

  @override
  String get doseLabel => 'Dosis';

  @override
  String get settingsDescription => 'Thema, Einheiten, Daten und mehr';

  @override
  String get settingsAppearance => 'Erscheinungsbild';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get caffeinePrompt => 'Koffein (optional)';

  @override
  String get caffeineUnit => 'mg pro 100ml';

  @override
  String get profile => 'Profil';

  @override
  String get measurementWeightCapslock => 'KÖRPERGEWICHT';

  @override
  String get diary => 'Tagebuch';

  @override
  String get analysis => 'Analyse';

  @override
  String get yesterday => 'Gestern';

  @override
  String get dayBeforeYesterday => 'Vorgestern';

  @override
  String get statistics => 'Statistiken';

  @override
  String get workout => 'Workout';

  @override
  String get addFoodTitle => 'Lebensmittel hinzufügen';

  @override
  String get nutritionExplorerTitle => 'Lebensmittel Explorer';

  @override
  String get myMeals => 'Meine Rezepte';

  @override
  String get myMealsCL => 'MEINE REZEPTE';

  @override
  String get nutritionSectionTodayInFocus => 'Heute im Blick';

  @override
  String get nutritionSectionMyMeals => 'Meine Rezepte';

  @override
  String get emptyStateNutritionRecipesCallout =>
      'Erstelle dein erstes Rezept, um deine häufigen Mahlzeiten schnell zu protokollieren.';

  @override
  String get nutritionSectionToolsAndLibrary => 'Tools und Bibliothek';

  @override
  String get supplement_caffeine => 'Koffein';

  @override
  String get supplement_creatine_monohydrate => 'Kreatin Monohydrat';

  @override
  String get manageSupplementsTitle => 'Supplements verwalten';

  @override
  String get deleted => 'Gelöscht';

  @override
  String get operationNotAllowed => 'Diese Aktion nicht erlaubt.';

  @override
  String get emptySupplements => 'Noch keine Supplements vorhanden';

  @override
  String get undo => 'Rückgängig';

  @override
  String get deleteSupplementConfirm =>
      'Möchtest du dieses Supplement wirklich löschen? Alle historischen Daten gehen verloren.\n\nTipp: Du kannst stattdessen auch einfach das Tracking beenden, indem du das Supplement bearbeitest.';

  @override
  String get editSupplementLogTitle => 'Eintrag bearbeiten';

  @override
  String get deleteSupplementLogConfirm =>
      'Möchtest du diesen Eintrag wirklich löschen?';

  @override
  String get fieldRequired => 'Pflichtfeld';

  @override
  String get unitNotSupported => 'Einheit wird nicht unterstützt.';

  @override
  String get caffeineUnitLocked => 'Bei Koffein ist die Einheit fest: mg.';

  @override
  String get caffeineMustBeMg => 'Koffein muss in mg erfasst werden.';

  @override
  String get tabCatalogSearch => 'Katalog';

  @override
  String get tabMeals => 'Rezepte';

  @override
  String get emptyCategory => 'Keine Einträge';

  @override
  String get searchSectionBase => 'Grundnahrungsmittel';

  @override
  String get searchSectionOther => 'Weitere Treffer';

  @override
  String get mealsComingSoonTitle => 'Rezepte (in Vorbereitung)';

  @override
  String get mealsComingSoonBody =>
      'Bald kannst du eigene Rezepte aus mehreren Lebensmitteln zusammenstellen.';

  @override
  String get mealsEmptyTitle => 'Keine Rezepte gespeichert';

  @override
  String get mealsEmptyBody =>
      'Lege Rezepte an, um mehrere Lebensmittel mit einem Klick einzutragen.';

  @override
  String get mealsEmptyBodyWithShortcut =>
      'Nutze im Tagebuch die Option „Als Rezept sichern“ unter deinem Frühstück oder Abendessen, um häufige Lebensmittel-Kombinationen als schnelle Vorlage zu speichern.';

  @override
  String get mealsCreateManually => 'Rezept manuell erstellen';

  @override
  String get saveMealTemplateShortcut => 'Als Rezept sichern';

  @override
  String get mealsCreate => 'Rezept erstellen';

  @override
  String get mealsEdit => 'Rezept bearbeiten';

  @override
  String get mealsDelete => 'Rezept löschen';

  @override
  String get mealsAddToDiary => 'Lebensmittel hinzufügen';

  @override
  String get mealNameLabel => 'Name des Rezepts';

  @override
  String get mealNotesLabel => 'Notizen';

  @override
  String get mealIngredientsTitle => 'Zutaten';

  @override
  String get mealAddIngredient => 'Zutat hinzufügen';

  @override
  String get mealIngredientAmountLabel => 'Menge';

  @override
  String get mealTotalAmountLabel => 'Gesamtmenge des Rezepts';

  @override
  String get aiMealRawEquivalent => 'Rohäquivalent';

  @override
  String get aiMealServed => 'Serviert';

  @override
  String get mealWeightBasisLabel => 'Zustand';

  @override
  String get mealWeightBasisRaw => 'Roh';

  @override
  String get mealWeightBasisCooked => 'Gekocht';

  @override
  String get mealPreviewBasisLabel => 'Vorschau anpassen über';

  @override
  String get mealTotalNutrientsLabel => 'Nährwerte insgesamt';

  @override
  String mealTotalAmountHint(int grams) {
    return 'Gesamtrezept: $grams g. Die Zutaten werden proportional angepasst.';
  }

  @override
  String get mealServingCountLabel => 'Portionen im Rezept';

  @override
  String get mealServingCountHint =>
      'Anzahl der Portionen, die das ganze Rezept ergibt.';

  @override
  String get mealCookedWeightLabel => 'Endgewicht nach dem Kochen';

  @override
  String get mealCookedWeightHint =>
      'Optional: wiege das fertige Rezept, damit Gramm-Portionen genau skaliert werden.';

  @override
  String mealServingsSummary(String count) {
    return '$count Portionen';
  }

  @override
  String mealCookedWeightSummary(String weight) {
    return '$weight g gekocht';
  }

  @override
  String get mealPortionAmountLabel => 'Gegessene Portionen';

  @override
  String get mealDecreasePortion => 'Portion um 0,5 verringern';

  @override
  String get mealIncreasePortion => 'Portion um 0,5 erhöhen';

  @override
  String mealPortionAmountHint(int count) {
    return 'Gespeichertes Rezept: $count Portionen';
  }

  @override
  String get mealDuplicate => 'Rezept duplizieren';

  @override
  String get mealCopySuffix => '(Kopie)';

  @override
  String get mealDeleteConfirmTitle => 'Rezept löschen';

  @override
  String mealDeleteConfirmBody(Object name) {
    return 'Möchtest du das Rezept \'$name\' wirklich löschen? Alle Zutaten werden ebenfalls entfernt.';
  }

  @override
  String mealAddedToDiary(Object name) {
    return 'Rezept \'$name\' wurde ins Tagebuch übernommen.';
  }

  @override
  String get mealSaved => 'Rezept gespeichert.';

  @override
  String get mealDeleted => 'Rezept gelöscht.';

  @override
  String get confirm => 'bestätigen';

  @override
  String get addMealToDiaryTitle => 'Zum Tagebuch hinzufügen';

  @override
  String get mealTypeLabel => 'Rezept';

  @override
  String get amountLabel => 'Menge';

  @override
  String get mealAddedToDiarySuccess => 'Rezept zum Tagebuch hinzugefügt';

  @override
  String get error => 'Fehler';

  @override
  String get mealsViewTitle => 'Rezepte';

  @override
  String get noNotes => 'Keine Notizen';

  @override
  String get ingredientsCapsLock => 'ZUTATEN';

  @override
  String get nutritionSectionLabel => 'NÄHRWERTE';

  @override
  String get nutritionCalculatedForCurrentAmounts => 'für aktuelle Mengen';

  @override
  String get startCapsLock => 'START';

  @override
  String get nutritionHubSubtitle =>
      'Entdecke Einblicke, verfolge Mahlzeiten und erstelle hier bald deinen Ernährungsplan.';

  @override
  String get nutritionHubTitle => 'Ernährung';

  @override
  String get nutrition => 'Ernährung';

  @override
  String get changeSetTypTitle => 'Satztyp ändern';

  @override
  String get settingsVisualStyleTitle => 'Visueller Stil';

  @override
  String get settingsVisualStyleStandard => 'Standard (Glas)';

  @override
  String get settingsVisualStyleLiquid => 'Flüssig (Liquid Glass)';

  @override
  String get settingsVisualStyleLiquidDesc => 'Runde, schwebende UI-Elemente';

  @override
  String get settingsMaterialColorsTitle => 'Material-Farben';

  @override
  String get settingsMaterialColorsSubtitle =>
      'Verwende dynamische System-Farben (Material You) statt des Train Libre-Markenakzents';

  @override
  String get settingsAppColorTitle => 'App-Farbe';

  @override
  String get settingsAppColorSubtitle =>
      'Wähle eine Akzentfarbe, die sich an den hellen und dunklen Modus anpasst.';

  @override
  String get appColorPresetTrainLibre => 'Train Libre';

  @override
  String get appColorPresetMonochrome => 'Schwarz-Weiß';

  @override
  String get appColorPresetBlue => 'Blau';

  @override
  String get appColorPresetTeal => 'Türkis';

  @override
  String get appColorPresetPurple => 'Violett';

  @override
  String get appColorPresetOrange => 'Orange';

  @override
  String get appColorPresetRose => 'Rosé';

  @override
  String get appColorPresetCustom => 'Eigene Farbe';

  @override
  String get appColorPresetSystem => 'Systemfarben';

  @override
  String get appColorCustomDialogTitle => 'Farbe auswählen';

  @override
  String get appColorHexLabel => 'Hex-Farbcode';

  @override
  String get appColorHexInvalid => 'Gib einen sechsstelligen Hex-Farbcode ein.';

  @override
  String get appColorHexOutOfRange =>
      'Wähle eine Farbe mit 40–82 % Helligkeit.';

  @override
  String get appColorHueLabel => 'Farbton';

  @override
  String get appColorSaturationLabel => 'Sättigung';

  @override
  String get appColorBrightnessLabel => 'Helligkeit';

  @override
  String get appColorCancel => 'Abbrechen';

  @override
  String get appColorApply => 'Übernehmen';

  @override
  String get settingsAppIconSectionTitle => 'App-Symbol';

  @override
  String get settingsAppIconSyncTitle => 'Mit App-Farbe synchronisieren';

  @override
  String get settingsAppIconSyncSubtitle =>
      'Passt das Symbol automatisch an die gewählte App-Farbe an.';

  @override
  String get settingsAppIconChooseTitle => 'App-Symbol auswählen';

  @override
  String get settingsAppIconPickerTitle => 'App-Symbol wählen';

  @override
  String get settingsAppIconDefaultBadge => 'Standard';

  @override
  String get settingsAppIconSwitchFailed =>
      'App-Symbol konnte nicht aktualisiert werden. Bitte erneut versuchen.';

  @override
  String get appIconVariantWhite => 'Weiß';

  @override
  String get appIconVariantRed => 'Rot';

  @override
  String get appIconVariantGold => 'Gold';

  @override
  String get appIconVariantGray => 'Grau';

  @override
  String get settingsFoodDbSectionTitle => 'Lebensmittel-Datenbank';

  @override
  String get settingsFoodDbRegionTitle => 'Region der Lebensmittel-Datenbank';

  @override
  String get settingsFoodDbRegionSubtitle =>
      'Wähle, welche Open-Food-Facts-Region für die Produktsuche verwendet wird.';

  @override
  String get settingsFoodDbRegionCurrent => 'Aktive Region';

  @override
  String get settingsFoodDbRegionDialogTitle =>
      'Region der Lebensmittel-Datenbank auswählen';

  @override
  String get settingsFoodDbRegionDialogSubtitle =>
      'Dies ändert die Open-Food-Facts-Katalogquelle für die Produktsuche.';

  @override
  String get settingsFoodDbRegionSearchPlaceholder => 'Region suchen...';

  @override
  String get settingsFoodDbRegionNoResults => 'Keine Region gefunden';

  @override
  String get settingsFoodDbRegionIssueHint =>
      'Wenn dein Land noch nicht gelistet ist, eröffne gerne ein GitHub-Issue und fordere Unterstützung an.';

  @override
  String get settingsFoodDbRegionGermany => 'Deutschland (DE)';

  @override
  String get settingsFoodDbRegionSwitzerland => 'Schweiz (CH)';

  @override
  String get settingsFoodDbRegionUnitedStates => 'Vereinigte Staaten (US)';

  @override
  String get settingsFoodDbRegionFrance => 'Frankreich (FR)';

  @override
  String get settingsFoodDbRegionItaly => 'Italien (IT)';

  @override
  String get settingsFoodDbRegionJapan => 'Japan (JP)';

  @override
  String get settingsFoodDbRegionAustria => 'Österreich (AT)';

  @override
  String get settingsFoodDbRegionNetherlands => 'Niederlande (NL)';

  @override
  String get settingsFoodDbRegionSpain => 'Spanien (ES)';

  @override
  String get settingsFoodDbRegionAustralia => 'Australien (AU)';

  @override
  String get settingsFoodDbRegionSweden => 'Schweden (SE)';

  @override
  String get settingsColorfulMacroBadgesTitle => 'Bunte Nährwert-Badges';

  @override
  String get settingsColorfulMacroBadgesSubtitle =>
      'Nutzt das farbcodierte Badge-Design aus der KI-Prüfung auch im Tagebuch.';

  @override
  String get settingsFoodDbRegionUnitedKingdom => 'Vereinigtes Königreich (UK)';

  @override
  String settingsFoodDbRegionChanged(String region) {
    return 'Region der Lebensmittel-Datenbank auf $region gesetzt. Änderungen gelten beim nächsten Katalog-Refresh/Import.';
  }

  @override
  String get searchBaseFoodHint => 'Suche Grundnahrungsmittel';

  @override
  String get searchNoHits => 'Keine Treffer.';

  @override
  String get onbSubtitleWelcome =>
      'Dein zentrales Werkzeug für Fitness, Ernährung & Fortschritt.';

  @override
  String get onbBodyWelcome =>
      'Wir helfen dir, deine Ziele zu setzen und zu verfolgen. Du kannst Workouts, Ernährung, Supps und Körpermaße effizient protokollieren.';

  @override
  String get onbBodyNutritionVisual =>
      'Erfasse Mahlzeiten mit wenigen Klicks. Behalte Kalorien, Makros und Wasser im Blick, um dein Ziel mühelos zu verfolgen.';

  @override
  String get onbBodyMeasurementsVisual =>
      'Visualisiere deinen Fortschritt. Der Gewichts- und Umfangsverlauf macht deinen Erfolg sichtbar und motiviert dich.';

  @override
  String get onbBodyWorkoutVisual =>
      'Erstelle Routinen und starte dein Training in Sekunden. Protokolliere Sätze, Gewichte und Pausen für maximale Progression.';

  @override
  String get onbTitleAppLayout => 'Navigation & Quick-Add';

  @override
  String get onbBodyAppLayout =>
      'Die Bottom Bar ermöglicht den schnellen Wechsel zwischen den Bereichen. Mit dem großen [+] Button kannst du sofort alles protokollieren.';

  @override
  String get dataHubTitle => 'Data Hub';

  @override
  String get resumeButton => 'Fortsetzen';

  @override
  String get onboardingWelcomeTitle => 'Willkommen bei Train Libre';

  @override
  String get onboardingWelcomeSubtitle =>
      'Lass uns dein Profil einrichten, um loszulegen.';

  @override
  String get onboardingMissionTitle => 'Unsere Mission';

  @override
  String get onboardingMissionBody =>
      'Train Libre ist für engagierte Natural-Bodybuilder, die wissenschaftlich fundierten, datengesteuerten Fortschritt verlangen.';

  @override
  String get onboardingFeatureWorkoutTitle => 'Workout-Tracker';

  @override
  String get onboardingFeatureWorkoutBody =>
      'Logge Sätze (RPE) und verfolge deine Muskel-Regeneration.';

  @override
  String get onboardingFeatureTdeeTitle => 'Adaptives TDEE';

  @override
  String get onboardingFeatureTdeeBody =>
      'Ein integrierter Kalman-Filter berechnet deinen echten Kalorienverbrauch.';

  @override
  String get onboardingFeatureNutritionTitle => 'Ernährung & Wasser';

  @override
  String get onboardingFeatureNutritionBody =>
      'Tracke Makros, Wasser und nutze optionale KI-Bilderkennung.';

  @override
  String get onboardingFeaturePrivacyTitle => 'Lokal zuerst & Datenschutz';

  @override
  String get onboardingFeaturePrivacyBody =>
      'Keine Accounts, kein Cloud-Zwang. Deine Daten gehören dir.';

  @override
  String get onboardingSettingsHint =>
      'Alle Einstellungen können später jederzeit in den Einstellungen geändert werden.';

  @override
  String get adaptiveRatePerWeekLabel => 'Wöchentliche Zielrate';

  @override
  String get customTargetRateOption => 'Eigener Wert';

  @override
  String get customTargetRateDialogTitle => 'Eigene Zielrate festlegen';

  @override
  String get onboardingNameTitle => 'Wie heißt du?';

  @override
  String get onboardingNameLabel => 'Dein Name';

  @override
  String get onboardingProfilePhotoSubtitle =>
      'Füge optional ein Profilbild hinzu, damit sich dein Profil direkt nach dir anfühlt.';

  @override
  String get onboardingProfilePhotoAdd => 'Profilbild hinzufügen';

  @override
  String get onboardingNameError => 'Bitte gib deinen Namen ein';

  @override
  String get onboardingDobTitle => 'Wann bist du geboren?';

  @override
  String get onboardingAgeTitle => 'Wie alt bist du?';

  @override
  String get onboardingDobLabel => 'Geburtsdatum';

  @override
  String get onboardingDobPlaceholder => 'Datum auswählen';

  @override
  String get onboardingDobError => 'Bitte wähle dein Geburtsdatum';

  @override
  String get onboardingDobUnderageError =>
      'Du musst mindestens 16 Jahre alt sein, um Train Libre nutzen zu können.';

  @override
  String get onboardingWeightTitle => 'Aktuelles Gewicht';

  @override
  String get onboardingWeightLabel => 'Gewicht';

  @override
  String get onboardingWeightError => 'Bitte gib ein gültiges Gewicht ein';

  @override
  String get onboardingGoalsTitle => 'Deine Ernährungsziele';

  @override
  String get onboardingGoalsSubtitle =>
      'Du kannst diese später in den Einstellungen ändern.';

  @override
  String get onboardingGoalCalories => 'Tagesziel Kalorien (kcal)';

  @override
  String get onboardingGoalProtein => 'Protein (g)';

  @override
  String get onboardingGoalCarbs => 'Kohlenhydrate (g)';

  @override
  String get onboardingGoalFat => 'Fett (g)';

  @override
  String get onboardingGoalWater => 'Wasser';

  @override
  String get onboardingExperienceLevelTitle =>
      'Wie viel Trainingserfahrung hast du?';

  @override
  String get onboardingExperienceLevelSubtitle =>
      'Wir passen die Begriffe und Optionen im Trainingsbereich an deinen Wissensstand an.';

  @override
  String get onboardingNext => 'Weiter';

  @override
  String get onboardingBack => 'Zurück';

  @override
  String get onboardingFinish => 'Loslegen';

  @override
  String get onboardingAiHealthTitle => 'KI & Gesundheit';

  @override
  String get onboardingAiHealthSubtitle =>
      'Optionale Einrichtung: Konfiguriere die KI-Mahlzeitenerkennung mit BYOK (Bring Your Own Key) und wähle, welche Gesundheitsdaten Train Libre lesen darf.';

  @override
  String get onboardingOpenSettings => 'Öffnen';

  @override
  String get onboardingUnitSystemTitle => 'Wähle dein Einheitensystem';

  @override
  String get onboardingUnitSystemSubtitle =>
      'Du kannst dies später in den Einstellungen ändern.';

  @override
  String get onboardingUnitMetric => 'Metrisch';

  @override
  String get onboardingUnitMetricSubtitle => 'kg, cm, ml';

  @override
  String get onboardingUnitImperial => 'Imperial';

  @override
  String get onboardingUnitImperialSubtitle => 'lbs, in, fl oz';

  @override
  String get onboardingHeightLabel => 'Größe';

  @override
  String get onboardingHeightTitle => 'Wie groß bist du?';

  @override
  String get onboardingHeightSubtitle =>
      'Ziehe den Regler nach oben oder unten, um deine Größe festzulegen.';

  @override
  String get onboardingGenderLabel => 'Geschlecht';

  @override
  String get onboardingBioDataInfo =>
      'Dein Alter und biologisches Geschlecht bestimmen die basalen Regenerationsfenster deines Muskel-Recovery-Modells und fließen in die Algorithmen deiner Sleep Health Engine ein.';

  @override
  String get onboardingFieldCannotBeEmpty =>
      'Dieses Feld darf nicht leer sein.';

  @override
  String get onboardingPhysiologicalRangeWarning =>
      'Warnung: Dieser Wert liegt außerhalb des erwarteten physiologischen Bereichs. Unsere sportwissenschaftlichen Analysen und heuristischen Engines sind nicht für extreme Messwerte kalibriert. Wenn dieser Wert beabsichtigt ist, klicke erneut auf \'Weiter\', um trotzdem fortzufahren.';

  @override
  String get onboardingMeasurementsTitle => 'Maße & Baseline';

  @override
  String get onboardingMeasurementsSubtitle =>
      'Lege deine aktuelle Ausgangsbasis für die adaptive Empfehlung fest.';

  @override
  String get onboardingMeasurementsDisclaimer =>
      'Du kannst dein Gewicht, Körperfett und weitere Messdaten jederzeit im Dashboard eintragen und loggen.';

  @override
  String get onboardingActivityTitle => 'Wie aktiv bist du aktuell?';

  @override
  String get onboardingActivitySubtitle =>
      'Deine aktuelle Alltagsaktivität und bestehendes Ausdauertraining helfen bei der Einschätzung deines aktuellen Energieverbrauchs. Zukünftig geplantes Training fließt hier noch nicht ein.';

  @override
  String get onboardingGoalDecisionTitle =>
      'Möchtest du ein persönliches Ernährungsziel verfolgen?';

  @override
  String get onboardingGoalDecisionSubtitle =>
      'Lege Zielrichtung, Zielgewicht und Tempo fest. Du kannst diesen Schritt auch überspringen und dein aktuelles Gewicht halten.';

  @override
  String get onboardingGoalDecisionSetupNow => 'Jetzt einrichten';

  @override
  String get onboardingGoalDecisionSetupLater => 'Später einrichten';

  @override
  String onboardingWaterNeedLabel(String unit) {
    return 'Wasserbedarf ($unit)';
  }

  @override
  String get genderMale => 'Männlich';

  @override
  String get genderFemale => 'Weiblich';

  @override
  String get genderDiverse => 'Divers';

  @override
  String get vegan => 'Vegan';

  @override
  String get vegetarian => 'Vegetarisch';

  @override
  String get ingredients => 'Zutaten';

  @override
  String get aiSettingsTitle => 'KI-Funktionen';

  @override
  String get aiSettingsDescription =>
      'KI-Funktionen wie Chat und Mahlzeitenerkennung konfigurieren.';

  @override
  String get aiProviderSection => 'KI-Anbieter';

  @override
  String get aiProviderLabel => 'Anbieter';

  @override
  String get aiApiKeySection => 'API-Schlüssel';

  @override
  String get aiApiKeyLabel => 'API-Schlüssel';

  @override
  String get aiApiKeyHint => 'API-Schlüssel hier einfügen';

  @override
  String get aiSaveKey => 'Speichern';

  @override
  String get aiTestConnection => 'Test';

  @override
  String get aiTestSuccess => 'Verbindung erfolgreich!';

  @override
  String get aiStoredKeyHint => 'Gespeichert. Leer lassen zum Behalten.';

  @override
  String get foodOftenPaired => 'Häufig dazu';

  @override
  String get foodViewSuggestion => 'Ansehen';

  @override
  String get aiKeySaved => 'API-Schlüssel sicher gespeichert.';

  @override
  String get aiPrivacySection => 'Datenschutz';

  @override
  String get aiPrivacyDisclosure =>
      'KI-Funktionen können Text, Bilder und Kontext an das verwendete Modell senden. Der Chat kann auf einen anderen eingerichteten Anbieter zurückgreifen. Gespeicherte App-Daten erfordern eine Zugriffsfreigabe, sofern die automatische Freigabe nicht aktiviert ist. Prüfe die Anbieterbedingungen; API-Schlüssel werden im sicheren Speicher der Plattform abgelegt.';

  @override
  String get aiMealCapture => 'KI-Mahlzeit';

  @override
  String get aiChatAction => 'KI-Chat';

  @override
  String get aiCaptureTitle => 'KI-Mahlzeitenerkennung';

  @override
  String get aiCaptureTabPhoto => 'Foto';

  @override
  String get aiCaptureTabText => 'Text';

  @override
  String get aiCapturePhotoHint =>
      'Mache oder wähle bis zu 4 Fotos deiner Mahlzeit.';

  @override
  String get aiCaptureTextHint =>
      'Beschreibe deine Mahlzeit (z.B. \"Gegrilltes Hähnchen mit Reis und Salat\")...';

  @override
  String get aiAnalyzeButton => 'Analysieren';

  @override
  String get aiAnalyzing => 'Mahlzeit wird analysiert...';

  @override
  String get aiReviewTitle => 'Vorschläge prüfen';

  @override
  String aiReviewFoundItems(int count) {
    return 'KI hat $count Zutaten erkannt';
  }

  @override
  String get aiReviewNoMatch => 'Kein Treffer — tippe zum Suchen';

  @override
  String get aiValidationCandidateSelectionRequired =>
      'Bitte prüfe und bearbeite die Zutaten, bevor du speicherst.';

  @override
  String aiReviewUncertain(int percent) {
    return 'Unsicher ($percent%)';
  }

  @override
  String get aiReviewConfidence => 'Konfidenz';

  @override
  String get aiReviewAddItem => 'Zutat manuell hinzufügen';

  @override
  String get aiReviewReplaceItem => 'Zutat ersetzen';

  @override
  String get aiReviewSaveToDiary => 'Ins Tagebuch speichern';

  @override
  String aiReviewTokensUsed(int count) {
    return '$count Tokens';
  }

  @override
  String get aiReviewTokensPending => 'wird aktualisiert…';

  @override
  String get aiReviewTokensUnknown => 'KI-Nutzung: nicht verfügbar';

  @override
  String get aiReviewPreliminaryNutrition =>
      'Vorläufige Nährwerte – die Prüfung läuft noch.';

  @override
  String get aiReviewScanFailed =>
      'Der Scan konnte nicht abgeschlossen werden. Bitte gehe zurück und versuche es erneut.';

  @override
  String get aiReviewScanTimedOut =>
      'Die KI-Anfrage hat zu lange gedauert. Der Scan wurde beendet. Bitte gehe zurück und versuche es erneut.';

  @override
  String get aiReviewAdjustPortions => 'Schätzung anpassen';

  @override
  String get aiReviewPortionsLarger => 'Portionen größer';

  @override
  String get aiReviewPortionsSmaller => 'Portionen kleiner';

  @override
  String get aiReviewFeedbackHint =>
      'Beschreibe, was die KI falsch erkannt hat...';

  @override
  String get aiReviewRetryButton => 'Mit Korrektur erneut versuchen';

  @override
  String get aiReviewFeedbackSection => 'Korrektur';

  @override
  String get aiErrorNoKey =>
      'Kein API-Schlüssel konfiguriert. Bitte unter Einstellungen → KI-Funktionen eingeben.';

  @override
  String get aiErrorNetwork =>
      'Netzwerkfehler. Bitte Verbindung prüfen und erneut versuchen.';

  @override
  String get aiErrorAuth =>
      'Authentifizierung fehlgeschlagen. Bitte API-Schlüssel prüfen.';

  @override
  String get aiErrorParse =>
      'KI-Antwort konnte nicht verarbeitet werden. Bitte erneut versuchen.';

  @override
  String get aiErrorRateLimit => 'Zu viele Anfragen. Bitte kurz warten.';

  @override
  String get aiEnableTitle => 'KI-Funktionen aktivieren';

  @override
  String get aiEnableSubtitle =>
      'Aktiviert KI-Funktionen wie Chat und Mahlzeitenerkennung. Bei Deaktivierung werden alle KI-Einstiegspunkte ausgeblendet.';

  @override
  String get aiNutritionEngineLabel => 'Methode der Nährwertbestimmung';

  @override
  String get aiNutritionEngineSubtitle =>
      'Die direkte Schätzung legt Nährwerte ohne Abgleich mit der Lebensmitteldatenbank an. Der Katalogmodus nutzt weiterhin den lokalen Lebensmittelabgleich.';

  @override
  String get aiNutritionEngineEstimate => 'Direkte KI-Schätzung';

  @override
  String get aiNutritionEngineCatalog => 'Lokaler Lebensmittelkatalog';

  @override
  String get aiDirectEstimateLabel => 'KI-Schätzung';

  @override
  String get aiFloatingAssistantTitle => 'Schwebenden KI-Assistenten anzeigen';

  @override
  String get aiFloatingAssistantSubtitle =>
      'Zeigt die KI-Wolke über der App. Der KI-Chat bleibt bei deaktivierter Wolke über das Plus-Menü erreichbar.';

  @override
  String get aiStatusAndFeaturesSectionTitle => 'Status & Features';

  @override
  String get aiProviderSectionTitle => 'KI-Modell & Anbieter';

  @override
  String get aiAdvancedOptionsTitle => 'Erweiterte Optionen';

  @override
  String get aiCustomInstructionsTitle => 'Globale KI-Anweisungen';

  @override
  String get aiCustomInstructionsSubtitle =>
      'Gib der KI feste Regeln mit (z.B. Allergien, No-Go-Foods wie \'keine Bowls\' oder Intoleranzen), die bei jeder Mahlzeiten-Erfassung beachtet werden sollen.';

  @override
  String get aiValidationNoMatchedItemsSaveYet =>
      'Noch keine zugeordneten Einträge können gespeichert werden.';

  @override
  String get aiValidationNoMatchedIngredientsSaveYet =>
      'Noch keine zugeordneten Zutaten können gespeichert werden.';

  @override
  String get aiValidationSomeItemsNeedReviewTitle =>
      'Einige Einträge müssen geprüft werden';

  @override
  String get aiValidationSomeIngredientsNeedReviewTitle =>
      'Einige Zutaten müssen geprüft werden';

  @override
  String get aiValidationSaveMatchedItemsButton =>
      'Zuordnete Einträge speichern';

  @override
  String get aiValidationSaveMatchedIngredientsButton =>
      'Zuordnete Zutaten speichern';

  @override
  String get aiValidationValidationPassedTitle => 'Validierung bestanden';

  @override
  String get aiValidationReviewSuggestedTitle => 'Überprüfung empfohlen';

  @override
  String get aiValidationMacroFitValidatedTitle => 'Makro-Fit bestätigt';

  @override
  String get aiValidationNeedsReviewTitle => 'Prüfung nötig';

  @override
  String get aiValidationRepairLimitReachedReview =>
      'Automatische Reparaturgrenze erreicht. Bitte vor dem Speichern prüfen.';

  @override
  String get aiValidationRecentMealContextIncluded =>
      'Der Kontext letzter Mahlzeiten wurde einbezogen.';

  @override
  String get aiValidationGeneratedWithoutRecentMealHistory =>
      'Ohne Verlauf letzter Mahlzeiten erzeugt.';

  @override
  String get aiValidationApiKeyRequiredTitle => 'API-Schlüssel erforderlich';

  @override
  String aiValidationScoreLabel(int score) {
    return 'Punktzahl $score/100';
  }

  @override
  String aiValidationDeltaSummary(
    int kcalDelta,
    int proteinDelta,
    int carbsDelta,
    int fatDelta,
  ) {
    return 'Differenz: $kcalDelta kcal · ${proteinDelta}g Protein · ${carbsDelta}g Kohlenhydrate · ${fatDelta}g Fett';
  }

  @override
  String aiValidationPartialSaveItemsMessage(
    int unmatchedCount,
    int matchedCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      unmatchedCount,
      locale: localeName,
      other:
          '$unmatchedCount Einträge haben keinen Treffer in der lokalen Datenbank und werden nicht gespeichert.',
      one: '1 Eintrag hat keinen Treffer in der lokalen Datenbank und wird nicht gespeichert.',
    );
    return '$_temp0 Die $matchedCount zugeordneten Einträge speichern?';
  }

  @override
  String aiValidationPartialSaveIngredientsMessage(
    int unmatchedCount,
    int matchedCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      unmatchedCount,
      locale: localeName,
      other:
          '$unmatchedCount Zutaten haben keinen Treffer in der lokalen Datenbank und werden nicht gespeichert.',
      one: '1 Zutat hat keinen Treffer in der lokalen Datenbank und wird nicht gespeichert.',
    );
    return '$_temp0 Die $matchedCount zugeordneten Zutaten speichern?';
  }

  @override
  String get aiValidationEmptyItemName =>
      'Ein Eintrag hat keinen Lebensmittelnamen.';

  @override
  String aiValidationDuplicateItemMerged(String name) {
    return 'Doppelte Einträge für \"$name\" wurden vor der Validierung zusammengeführt.';
  }

  @override
  String get aiValidationInvalidQuantity =>
      'Die Menge muss größer als 0 g sein.';

  @override
  String get aiValidationTinyQuantity =>
      'Die Menge ist sehr klein; bitte die Grammangabe prüfen.';

  @override
  String get aiValidationExtremeQuantity =>
      'Die Menge ist für ein einzelnes Mahlzeiten-Element unrealistisch hoch.';

  @override
  String get aiValidationLargeQuantity =>
      'Die Menge ist ungewöhnlich groß; bitte die Grammangabe prüfen.';

  @override
  String get aiValidationLowAiConfidence =>
      'Die KI-Konfidenz für diesen Eintrag ist niedrig.';

  @override
  String get aiValidationUnmatchedItem =>
      'Kein Treffer in der lokalen Datenbank gefunden.';

  @override
  String get aiValidationWeakDbMatch => 'Der Datenbank-Treffer ist schwach.';

  @override
  String get aiValidationPartialDbMatch =>
      'Der Datenbank-Treffer ist teilweise passend.';

  @override
  String get aiValidationAmbiguousDbMatch =>
      'Mehrere lokale Datenbank-Treffer wirken ähnlich plausibel.';

  @override
  String get aiValidationStateMismatch =>
      'Der Zustand des KI-Eintrags passt möglicherweise nicht zum Datenbankeintrag.';

  @override
  String get aiValidationZeroNutritionMatch =>
      'Der zugeordnete Datenbankeintrag enthält keine nutzbaren Nährwertdaten.';

  @override
  String get aiValidationImplausibleFoodDensity =>
      'Das zugeordnete Lebensmittel hat ungewöhnlich viele kcal pro 100 g.';

  @override
  String get aiValidationMacroEnergyMismatch =>
      'Die Makros des zugeordneten Lebensmittels passen nicht gut zu den kcal.';

  @override
  String get aiValidationImplausibleItemNutrition =>
      'Die Nährwerte für diese Menge sind ungewöhnlich hoch.';

  @override
  String get aiValidationEmptyMeal =>
      'Die KI hat keine Mahlzeiten-Elemente zurückgegeben.';

  @override
  String get aiValidationAllItemsUnmatched =>
      'Kein Element konnte der lokalen Lebensmitteldatenbank zugeordnet werden.';

  @override
  String aiValidationPartialUnmatchedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Elemente können erst gespeichert werden, wenn sie zugeordnet sind.',
      one: '1 Element kann erst gespeichert werden, wenn es zugeordnet ist.',
    );
    return '$_temp0';
  }

  @override
  String get aiValidationZeroTotalKcal =>
      'Die zugeordneten Elemente ergeben 0 kcal.';

  @override
  String get aiValidationCaptureTotalKcalExtreme =>
      'Die Gesamt-kcal sind für eine erfasste Mahlzeit unrealistisch hoch.';

  @override
  String get aiValidationCaptureTotalKcalHigh =>
      'Die Gesamt-kcal sind ungewöhnlich hoch; bitte die Portionen prüfen.';

  @override
  String get aiValidationMacroTotalExtreme =>
      'Die Gesamt-Makros sind unrealistisch hoch.';

  @override
  String get aiValidationMacroTotalHigh =>
      'Die Gesamt-Makros sind ungewöhnlich hoch; bitte die Portionen prüfen.';

  @override
  String aiValidationTargetKcalMismatch(int delta) {
    return 'Die Kalorien weichen um $delta kcal vom Ziel ab.';
  }

  @override
  String aiValidationTargetProteinMismatch(int delta) {
    return 'Das Protein weicht um $delta g vom Ziel ab.';
  }

  @override
  String aiValidationTargetCarbsMismatch(int delta) {
    return 'Die Kohlenhydrate weichen um $delta g vom Ziel ab.';
  }

  @override
  String aiValidationTargetFatMismatch(int delta) {
    return 'Das Fett weicht um $delta g vom Ziel ab.';
  }

  @override
  String aiValidationUnknownIssue(String code) {
    return 'Validierungsproblem: $code';
  }

  @override
  String get currentlyTracking => 'Aktuell';

  @override
  String get currentlyTrackingDesc => 'In der täglichen Übersicht anzeigen';

  @override
  String get filter3Months => '3 Monate';

  @override
  String get filter6Months => '6 Monate';

  @override
  String get sectionConsistency => 'Konsistenz & Frequenz';

  @override
  String get metricsWorkoutsWeek => 'Workouts (Woche)';

  @override
  String get metricsCurrentStreak => 'Aktueller Streak';

  @override
  String get metricsActiveWeeks => 'Wochen aktiv';

  @override
  String get placeholderCalendarHeatmap => 'Kalender Heatmap';

  @override
  String get consistencyTrackerTitle => 'Trainingsrhythmus';

  @override
  String get consistencyTrackerComingSoon =>
      'Konsistenz & Habit Tracker (In Kürze)';

  @override
  String get sectionMuscleVolume => 'Muskelgruppen & Volumen';

  @override
  String get metricsTopTrained => 'Oft trainiert';

  @override
  String get metricsMostNeglected => 'Vernachlässigt';

  @override
  String get placeholderMuscleHeatmap => 'Muskelgruppen Heatmap';

  @override
  String get muscleAnalyticsTitle => 'Muskelgruppen Analyse';

  @override
  String get muscleAnalyticsComingSoon => 'Muskelvolumen & Heatmaps (In Kürze)';

  @override
  String get sectionPerformance => 'Leistung & PRs';

  @override
  String get metricsRecentPrs => 'Aktuelle PRs';

  @override
  String get metricsVolumeLifted => 'Volumen';

  @override
  String get metricsMostImproved => 'Größte Steigerung';

  @override
  String get exerciseAnalyticsTitle => 'Übungs-Analyse';

  @override
  String get exerciseAnalyticsSubtitle =>
      'Spezifische Übungen suchen & analysieren';

  @override
  String get prDashboardTitle => 'PR Dashboard';

  @override
  String get prDashboardComingSoon => 'Rekorde & Fortschritte (In Kürze)';

  @override
  String get exerciseAnalyticsComingSoon => 'Übungssuche & Trends (In Kürze)';

  @override
  String get sectionRecovery => 'Erholung';

  @override
  String get metricsMuscleReadiness => 'Muskel-Bereitschaft';

  @override
  String get recoveryTrackerTitle => 'Erholungs-Tracker';

  @override
  String get recoveryTrackerComingSoon =>
      'Muskel-Bereitschaft & Ermüdung (In Kürze)';

  @override
  String get recoveryOverallInsufficientData =>
      'Noch nicht genug Daten für eine Erholungs-Einschätzung';

  @override
  String recoveryHubCountsSummary(int recovering, int ready, int fresh) {
    return 'In Erholung: $recovering  Bereit: $ready  Frisch: $fresh';
  }

  @override
  String get recoveryHubNoDataSummary =>
      'Tracke weitere Workouts, um Erholungs-Einblicke freizuschalten.';

  @override
  String get recoveryByMuscleTitle => 'Erholung je Muskel';

  @override
  String get recoveryStateRecovering => 'In Erholung';

  @override
  String get recoveryStateReady => 'Bereit';

  @override
  String get recoveryStateFresh => 'Frisch';

  @override
  String get recoveryStateUnknown => 'Unbekannt';

  @override
  String recoveryReadyInHours(int hours) {
    return 'Voraussichtlich bereit in ca. $hours h';
  }

  @override
  String recoveryFreshInHours(int hours) {
    return 'Voraussichtlich frisch in ca. $hours h';
  }

  @override
  String get recoveryStillRecovering => 'Noch in Erholung';

  @override
  String get recoveryReadyForNormalTraining => 'Bereit für normales Training';

  @override
  String get recoveryFreshForFullTraining =>
      'Frisch · bereit für volle Belastung';

  @override
  String get recoveryDetailLastSession => 'Letzte Session';

  @override
  String get recoveryNoRecentLoad => 'Keine erfasste signifikante Belastung';

  @override
  String get recoveryDetailEquivalentSets => 'äquivalente Sätze';

  @override
  String get recoveryDataConfidence => 'Datenvertrauen';

  @override
  String get recoveryDetailEligibleSets => 'berücksichtigte Sätze';

  @override
  String get recoveryDetailResidualLoad => 'Restlast';

  @override
  String get recoveryDetailDirectLoad => 'direkte Last';

  @override
  String get recoveryDetailIndirectLoad => 'indirekte Last';

  @override
  String get recoveryDetailAverageRir => 'mittleres RIR';

  @override
  String get recoveryDetailAverageRpe => 'mittleres RPE';

  @override
  String get recoveryMovementPatterns => 'Bewegungsmuster';

  @override
  String get recoveryDetailForecast => 'Prognose';

  @override
  String get recoveryDetailRirData => 'RPE-Daten';

  @override
  String recoveryCompactHours(int hours) {
    return '≈ $hours h';
  }

  @override
  String recoverySessionLoadAndAge(String load, int hours) {
    return '$load Belastungseinheiten · vor $hours h';
  }

  @override
  String recoveryLastSessionDetails(String load, int hours) {
    return 'Letzte Session: $load Belastungseinheiten · vor $hours h';
  }

  @override
  String recoveryRirCoverage(int covered, int total) {
    return 'RPE für $covered von $total Sätzen erfasst';
  }

  @override
  String recoveryLastLoadedHours(int hours) {
    return 'Zuletzt signifikant belastet: vor $hours h';
  }

  @override
  String get recoveryFatigueContextHigh =>
      'Ermüdungskontext: hohe Session-Ermüdung';

  @override
  String get recoveryFatigueContextBaseline =>
      'Ermüdungskontext: normale Session-Ermüdung';

  @override
  String recoveryExplanationWithHighFatigue(String muscle, int hours) {
    return '$muscle: zuletzt vor $hours h signifikant belastet, mit hoher Session-Ermüdung.';
  }

  @override
  String recoveryExplanationBasic(String muscle, int hours) {
    return '$muscle: zuletzt vor $hours h signifikant belastet.';
  }

  @override
  String get recoveryHeuristicDisclaimer =>
      'Dies ist eine konservative Heuristik auf Basis kürzlich signifikanter Belastung und Session-Anstrengung. Keine medizinische Erholungs-Messung.';

  @override
  String get recoveryReadinessLabel => 'Bereitschaft';

  @override
  String recoveryRecentLoad(String sets) {
    return 'Letzte Belastung: $sets äquivalente Sätze';
  }

  @override
  String recoveryLastLoadPressure(String level) {
    return 'Letzter Belastungsdruck: $level';
  }

  @override
  String get recoveryPressureLow => 'niedrig';

  @override
  String get recoveryPressureModerate => 'moderat';

  @override
  String get recoveryPressureHigh => 'hoch';

  @override
  String get recoveryPressureVeryHigh => 'sehr hoch';

  @override
  String recoveryCurrentWindow(int recoveringUpper, int readyUpper) {
    return 'Aktuelles Zeitfenster: erholt sich bis ca. $recoveringUpper h, bereit bis ca. $readyUpper h.';
  }

  @override
  String recoveryWindowHeuristic(int from, int to) {
    return 'Aktuelles Zeitfenster: erholt sich bis ca. $from h, bereit bis ca. $to h.';
  }

  @override
  String get recoveryRadarHeuristicCaption =>
      'Radar-Überblick zur aktuellen Bereitschaft je Muskel. Die Status-Badges bleiben das wichtigste Signal.';

  @override
  String get recoveryNoDataBody =>
      'Es wurden noch nicht genug signifikante Trainingsbelastungen erfasst, um die Muskel-Erholung einzuordnen.';

  @override
  String get sectionBodyNutrition => 'Körper & Ernährung';

  @override
  String get statisticsSectionTraining => 'Training';

  @override
  String get statisticsSectionBody => 'Körper';

  @override
  String get statisticsEditCardsTitle => 'Statistiken bearbeiten';

  @override
  String get statisticsPinnedTitle => 'Angepinnt';

  @override
  String get statisticsAddCardsTitle => 'Weitere Statistiken';

  @override
  String get statisticsMicronutrientsTitle => 'Mikronährstoffe';

  @override
  String get statisticsMicronutrientsCoverage =>
      'Nur für protokollierte BLS-Lebensmittel';

  @override
  String get statisticsMicronutrientsPreviewSubtitle =>
      'Vitamine, Mineralstoffe und weitere Nährstoffe';

  @override
  String get statisticsMicronutrientsNoData =>
      'Noch keine BLS-Lebensmittel protokolliert';

  @override
  String get statisticsAveragePerLoggedDay => 'Ø pro protokolliertem Tag';

  @override
  String get statisticsMicronutrientsLoggedDays => 'protokollierte Tage';

  @override
  String statisticsMicronutrientsNutrientCoverage(int count) {
    return 'Wert an $count Tagen erfasst';
  }

  @override
  String get diaryMicronutrientsAction =>
      'Mikronährstoffe dieses Tages ansehen';

  @override
  String get statisticsWaterDailyAverage => 'Tagesdurchschnitt';

  @override
  String get statisticsWaterNoData => 'Noch keine Getränke protokolliert';

  @override
  String statisticsWaterGoalProgress(int percent) {
    return '$percent% des Tagesziels';
  }

  @override
  String get statisticsActivityCategory => 'Aktivität';

  @override
  String get statisticsPinnedEmptyHint =>
      'Füge unten Statistiken hinzu, die du hier sehen möchtest.';

  @override
  String get statisticsAllDataTitle => 'Alle Daten';

  @override
  String get statisticsAllDataAction => 'Alle Daten anzeigen';

  @override
  String get statisticsRemoveCard => 'Statistik entfernen';

  @override
  String get statisticsEnableStepTrackingHint =>
      'Schritt-Tracking in den Einstellungen aktivieren';

  @override
  String get statisticsNoStepDataYet => 'Noch keine Schrittdaten';

  @override
  String get statisticsTotalSteps => 'Gesamtschrittzahl';

  @override
  String get statisticsLast7Days => 'Letzte 7 Tage';

  @override
  String get statisticsLast30Days => 'Letzte 30 Tage';

  @override
  String get statisticsLast3Months => 'Letzte 3 Monate';

  @override
  String get statisticsLast6Months => 'Letzte 6 Monate';

  @override
  String get metricsCurrentWeight => 'Aktuelles Gewicht';

  @override
  String get metricsAvgCalories => 'Ø Kalorien';

  @override
  String get placeholderWeightTrend => 'Gewichts-Trend Diagramm';

  @override
  String get exerciseAnalyticsPrsLabel => 'PERSÖNLICHE REKORDE';

  @override
  String get exerciseAnalyticsTrendsLabel => 'TRENDS';

  @override
  String get exerciseAnalyticsNoData =>
      'Keine aufgezeichneten Daten für diese Übung.';

  @override
  String get exerciseAnalyticsNotEnoughData => 'Nicht genug Daten';

  @override
  String get exerciseAnalyticsChartWeight => 'Gewicht im Zeitverlauf (kg)';

  @override
  String get exerciseAnalyticsChartVolume => 'Volumen im Zeitverlauf (kg)';

  @override
  String get exerciseAnalyticsChartSets => 'Sätze im Zeitverlauf';

  @override
  String get exerciseMetricMaxWeight => 'Max. Gewicht';

  @override
  String get exerciseMetricVolume => 'Volumen';

  @override
  String get exerciseMetricEst1RM => 'Schätz. 1RM';

  @override
  String get exerciseMetricDistance => 'Distanz';

  @override
  String get exerciseMetricDuration => 'Dauer';

  @override
  String get exerciseMetricPace => 'Tempo';

  @override
  String get prBannerBestMaxWeight => 'Bestes Max. Gewicht';

  @override
  String get prBannerBestVolumeSet => 'Bestes Volumen-Set';

  @override
  String get prBannerBest1RM => 'Bestes 1RM';

  @override
  String get newPersonalRecordLabel => 'Neuer persönlicher Rekord';

  @override
  String get prBadgeTooltip => 'Neuer persönlicher Rekord!';

  @override
  String get workoutSummaryNewRecordsTitle => 'Neue Rekorde';

  @override
  String get workoutRecordsTitle => 'Rekorde';

  @override
  String get allTimeRecordsLabel => 'Allzeit-Rekorde';

  @override
  String get recentActivityLabel => 'Letzte Aktivität';

  @override
  String get prsByRepRangeLabel => 'Bestes Set nach Wiederholungsbereich';

  @override
  String get volumeAnalyticsTitle => 'Volumen-Analyse';

  @override
  String get weeklyTonnageLabel => 'Wöchentliches Tonnage';

  @override
  String get volumeByMuscleLabel => 'Nach Muskelgruppe';

  @override
  String get topExercisesLabel => 'Top-Übungen';

  @override
  String get thisWeekLabel => 'Diese Woche';

  @override
  String get avgPerWeekLabel => 'Ø / Woche';

  @override
  String get streakLabel => 'Serie';

  @override
  String get trainingCalendarLabel => 'Trainingskalender';

  @override
  String get workoutsPerWeekLabel => 'Trainings pro Woche';

  @override
  String get totalWorkoutsLabel => 'Gesamt';

  @override
  String get weeksLabel => 'Wochen';

  @override
  String get tonnageKgLabel => 'Tonnage (kg)';

  @override
  String get noWorkoutDataLabel =>
      'Noch keine Daten. Starte ein Training, um Statistiken zu sehen.';

  @override
  String get analyticsSectionVolumeMuscles => 'Volumen & Muskelgruppen';

  @override
  String get analyticsSectionPerformanceRecords => 'Leistung & Rekorde';

  @override
  String get analyticsTopVolume => 'Top trainiert';

  @override
  String get analyticsLowestVolume => 'Niedrigstes Volumen';

  @override
  String get analyticsRecentRecords => 'Aktuelle Rekorde';

  @override
  String get analyticsNewBestPerformances => 'Neue Bestleistungen';

  @override
  String get analyticsTop => 'Top';

  @override
  String analyticsLastWeeks(int weeks) {
    return 'Letzte $weeks Wochen';
  }

  @override
  String get analyticsMuscleGroups => 'Muskelgruppen';

  @override
  String get analyticsStrongestBreakthrough => 'Größter Durchbruch';

  @override
  String get analyticsRecordOverview => 'Rekordübersicht';

  @override
  String get analyticsRecentlySet => 'Zuletzt aufgestellt';

  @override
  String get analyticsByRepetitionRange => 'Nach Wiederholungen';

  @override
  String analyticsPerfWithReps(String weight, int reps, Object unit) {
    return '$weight $unit x $reps';
  }

  @override
  String get analyticsKgThisWeek => 'kg (diese Woche)';

  @override
  String get analyticsRecoverySummary => '3 in Erholung, 8 belastbar';

  @override
  String get analyticsViewDetails => 'Details ansehen';

  @override
  String get analyticsRepRangeSuffix => ' Wdh.';

  @override
  String get analyticsNoRecordYet => 'Noch kein Rekord';

  @override
  String get analyticsNoRecordsInPeriod =>
      'Keine Bestleistungen in diesem Zeitraum';

  @override
  String get analyticsNotableImprovements => 'Bemerkenswerte Verbesserungen';

  @override
  String get analyticsNoPrTrendInWindow =>
      'In diesem Zeitraum gibt es noch keinen klaren Rekordtrend.';

  @override
  String analyticsE1rmProgress(String previous, String recent, Object unit) {
    return 'e1RM $previous -> $recent $unit';
  }

  @override
  String get analyticsUnitKg => 'kg';

  @override
  String get analyticsUnitSets => 'Sätze';

  @override
  String get analyticsViewLabel => 'Ansicht';

  @override
  String get analyticsViewChart => 'Diagramm';

  @override
  String get analyticsViewOverview => 'Übersicht';

  @override
  String get analyticsVolumeWeeklyAverage => 'Ø pro Woche';

  @override
  String get analyticsVolumeTotal => 'Gesamt';

  @override
  String get analyticsSwitchToChart => 'Diagramm anzeigen';

  @override
  String get analyticsSwitchToOverview => 'Übersicht anzeigen';

  @override
  String get analyticsViewWeek => 'Woche';

  @override
  String get analyticsViewMonth => 'Monat';

  @override
  String get analyticsViewByExercise => 'Nach Übung';

  @override
  String get analyticsViewByMuscle => 'Nach Muskelgruppe';

  @override
  String get analyticsMetricLabel => 'Messwert';

  @override
  String get analyticsMovedWeightKg => 'Bewegtes Gewicht (kg)';

  @override
  String get analyticsWorkSets => 'Arbeitssätze';

  @override
  String get analyticsVolumeContextWithSets =>
      'Bewegtes Gewicht = Gewicht x Wiederholungen. Für zählbasierte Belastung kannst du auf Arbeitssätze wechseln.';

  @override
  String get analyticsVolumeContextTonnageOnly =>
      'Diese Ansicht zeigt bewegtes Gewicht (Gewicht x Wiederholungen).';

  @override
  String get analyticsKpisHeader => 'Kennzahlen';

  @override
  String get analyticsTrainingDaysPerWeek => 'Trainingstage / Woche';

  @override
  String get analyticsLast4Weeks => 'letzte 4 Wochen';

  @override
  String get analyticsRhythm => 'Rhythmus';

  @override
  String get analyticsVsPrior4Weeks => 'gegenüber den 4 Wochen davor';

  @override
  String get analyticsRollingConsistency => 'Rollierende Konsistenz';

  @override
  String get analyticsWeeksAtLeast2Workouts =>
      'Wochen mit mindestens 2 Einheiten';

  @override
  String get analyticsInTimeframe => 'Im Zeitraum';

  @override
  String get analyticsVsPriorPeriod => 'gegenüber Vorperiode';

  @override
  String get analyticsCalendarExplainer => 'Die Farbe zeigt Einheiten pro Tag.';

  @override
  String get analyticsSelectDayPrompt =>
      'Wähle einen Tag aus, um die Anzahl der Einheiten zu sehen.';

  @override
  String analyticsSelectedDayWorkouts(String date, int count) {
    return '$date: $count Einheiten';
  }

  @override
  String get analyticsTotalSessions => 'Gesamte Einheiten';

  @override
  String get analyticsPlaceholderWeightValue => '82,5';

  @override
  String get analyticsPlaceholderWeightTrend => 'kg (-0,5)';

  @override
  String get analyticsPlaceholderCaloriesValue => '2.450';

  @override
  String get analyticsPlaceholderCaloriesUnit => 'kcal/Tag';

  @override
  String get analyticsMuscleWeeklySets => 'Wöchentliche Sätze';

  @override
  String get analyticsMuscleTopFrequency => 'Top-Frequenz';

  @override
  String get analyticsPerWeekAbbrev => 'Woche';

  @override
  String get analyticsKeepTrackingUnlockInsights =>
      'Weiter tracken, um Einblicke freizuschalten.';

  @override
  String get analyticsGuidanceNoClearWeakPoint =>
      'Hinweis: Kein klarer Schwachpunkt in diesem Zeitraum.';

  @override
  String analyticsGuidanceLowerEmphasis(String muscles) {
    return 'Hinweis: Zuletzt geringere Betonung bei $muscles.';
  }

  @override
  String get analyticsPeriodLabel => 'Zeitraum';

  @override
  String get analyticsCoverageMuscles => 'Muskeln';

  @override
  String get analyticsCoverageMovementPatterns => 'Bewegungsmuster';

  @override
  String get analyticsWorkingSetsByMuscle => 'Arbeitssätze je Muskel';

  @override
  String get analyticsWorkingSetsByPattern => 'Arbeitssätze je Bewegungsmuster';

  @override
  String get analyticsPrimaryMuscleCoverageCaption =>
      'Zeigt abgeschlossene normale Sätze und Versagenssätze nur für primär trainierte Muskeln.';

  @override
  String get analyticsMovementPatternCoverageCaption =>
      'Zeigt abgeschlossene normale Sätze und Versagenssätze nach Bewegungsmuster.';

  @override
  String get analyticsUnclassified => 'Nicht klassifiziert';

  @override
  String get analyticsPatternOther => 'Andere';

  @override
  String analyticsAverageWorkingSetsPerWeek(String value) {
    return 'Ø $value Arbeitssätze pro Woche';
  }

  @override
  String get analyticsFrequencyWorkingSetFooter =>
      'Die Frequenz zählt Trainingstage mit mindestens einem Arbeitssatz für diesen Muskel.';

  @override
  String analyticsAverageFrequencyPerWeek(String value) {
    return 'Ø Frequenz: $value / Woche';
  }

  @override
  String analyticsTotalWorkingSets(String value) {
    return '$value Arbeitssätze';
  }

  @override
  String get analyticsEquivalentSetsExplainer =>
      'Äquivalente Arbeitssätze nutzen Primär x1.0 und Sekundär x0.3. Frequenz zählt nur Tage mit >= 1.0 äquivalenten Sätzen.';

  @override
  String get analyticsWeeklySetsByMuscle => 'Ø Wöchentliche Sätze je Muskel';

  @override
  String get analyticsFrequencyByMuscle => 'Frequenz je Muskel';

  @override
  String get analyticsRecentDistributionHeatmap =>
      'Aktuelle Verteilungs-Heatmap';

  @override
  String get analyticsRadarOverviewTitle => 'Radar-Überblick';

  @override
  String get analyticsRadarVolumeCaption =>
      'Zeigt die relative Volumenverteilung über Muskelgruppen für eine schnelle Übersicht.';

  @override
  String get analyticsGuidanceTitle => 'Hinweise';

  @override
  String get analyticsGuidanceDirectionalDisclaimer =>
      'Dies ist ein richtungsweisender Hinweis auf Basis deiner letzten Satzverteilung, keine absolute Diagnose.';

  @override
  String get analyticsGuidanceSoftenedDisclaimer =>
      'Hinweise werden bewusst abgeschwächt, bis genug Daten vorliegen.';

  @override
  String analyticsWeekTotalEquivalentSets(String value) {
    return 'Ø $value äquivalente Sätze pro Woche';
  }

  @override
  String get analyticsFrequencyRuleFooter =>
      'Frequenz zählt nur Tage, an denen der Muskel >= 1.0 äquivalente Sätze erreicht.';

  @override
  String liveWorkoutE1rmCurrentSet(String value, Object unit) {
    return 'e1RM $value $unit';
  }

  @override
  String liveWorkoutE1rmBestSession(String value, Object unit) {
    return 'Beste e1RM in dieser Session: $value $unit';
  }

  @override
  String liveWorkoutE1rmVsLastSession(String delta, Object unit) {
    return 'vs letzte Session: $delta $unit';
  }

  @override
  String get bodyNutritionCorrelationTitle => 'Körper & Ernährung Trends';

  @override
  String get metricsWeightChange => 'Gewichtsänderung';

  @override
  String get analyticsKcalPerDay => 'kcal/Tag';

  @override
  String get analyticsDaysWithWeightData => 'Tage mit Gewicht';

  @override
  String get analyticsDayUnitLabel => 'Tage';

  @override
  String get analyticsPerDayLabel => 'pro Tag';

  @override
  String get analyticsEffectiveRangeLabel => 'Effektiver Bereich';

  @override
  String get analyticsAxisXLabel => 'X';

  @override
  String get analyticsAxisYLabel => 'Y';

  @override
  String get analyticsHighConfidenceLabel =>
      'Muster mit höherer Verlässlichkeit';

  @override
  String get analyticsLowConfidenceLabel =>
      'Muster mit niedrigerer Verlässlichkeit';

  @override
  String get analyticsObservedPatternLabel => 'Beobachtetes Muster';

  @override
  String get analyticsBodyNutritionTrendContext =>
      'Gewicht und Kalorien im Zeitverlauf';

  @override
  String analyticsBodyNutritionTrendContextHint(Object unit) {
    return 'Das Diagramm skaliert beide Reihen auf denselben Platz; Tooltips zeigen die Rohwerte in $unit und kcal.';
  }

  @override
  String analyticsBodyNutritionNormalizedHint(Object unit) {
    return 'Das Diagramm skaliert Gewicht und Kalorien auf denselben Platz; Tooltips zeigen die Rohwerte in $unit und kcal.';
  }

  @override
  String analyticsBodyNutritionTotalWeightLabel(Object unit) {
    return 'Gesamtgewicht ($unit)';
  }

  @override
  String get analyticsBodyNutritionTotalCaloriesLabel =>
      'Gesamtkalorien (kcal)';

  @override
  String analyticsWeightTrendLabel(String unit) {
    return 'Gewicht ($unit)';
  }

  @override
  String get analyticsCaloriesTrendLabel => 'Kalorien (kcal)';

  @override
  String get analyticsInterpretationTitle => 'Interpretation';

  @override
  String get analyticsBodyNutritionConfidenceHighHint =>
      'Die Datenabdeckung in diesem Bereich ist stark genug für eine verlässlichere Muster-Einordnung.';

  @override
  String get analyticsBodyNutritionConfidenceModerateHint =>
      'Die Datenabdeckung ist mittel. Nützlich als Kontext, aber weiteres Logging erhöht die Verlässlichkeit.';

  @override
  String get analyticsBodyNutritionConfidenceLowHint =>
      'Die Datenabdeckung in diesem Bereich ist noch begrenzt, daher als frühen Kontext lesen.';

  @override
  String get analyticsBodyNutritionLowConfidenceNudge =>
      'Regelmäßiges Logging von Gewicht und Kalorien verbessert die Verlässlichkeit.';

  @override
  String get analyticsBodyNutritionInterpretationConfidenceHigh =>
      'Interpretations-Verlässlichkeit: höher. Als Trend-Kontext nutzen, nicht als direkten Ursache-Beleg.';

  @override
  String get analyticsBodyNutritionInterpretationConfidenceLow =>
      'Interpretations-Verlässlichkeit: niedriger. Als frühes Muster-Signal nutzen und weiter tracken.';

  @override
  String get analyticsCorrelationDisclaimer =>
      'Diese Ansicht liefert Trend-Kontext. Sie beweist nicht, dass Kalorienveränderungen direkt Gewichtsveränderungen verursacht haben.';

  @override
  String get analyticsInsightStableWeightCaloriesUp =>
      'Der Gewichtstrend ist stabil, während die durchschnittlichen Kalorien gestiegen sind.';

  @override
  String get analyticsInsightWeightUpCaloriesUp =>
      'Das Gewicht zeigt einen Aufwärtstrend zusammen mit höherer durchschnittlicher Kalorienaufnahme.';

  @override
  String get analyticsInsightCaloriesDownWeightStable =>
      'Die jüngste Kalorienreduktion hat den Gewichtstrend noch nicht klar verändert.';

  @override
  String get analyticsInsightWeightDownCaloriesDown =>
      'Das Gewicht zeigt einen Abwärtstrend zusammen mit niedrigerer durchschnittlicher Kalorienaufnahme.';

  @override
  String get analyticsInsightMixedPattern =>
      'Gewichts- und Kalorientrends sind gemischt und noch nicht klar einzuordnen.';

  @override
  String get analyticsInsightNotEnoughData =>
      'Noch nicht genug konsistente Daten für eine sinnvolle Trend-Einschätzung.';

  @override
  String get analyticsModerateConfidenceLabel =>
      'Muster mit mittlerer Verlässlichkeit';

  @override
  String get analyticsInsufficientConfidenceLabel =>
      'Unzureichende Daten-Verlässlichkeit';

  @override
  String get analyticsTrendRising => 'Steigend';

  @override
  String get analyticsTrendFalling => 'Fallend';

  @override
  String get analyticsTrendStable => 'Stabil';

  @override
  String get analyticsTrendUnclear => 'Unklar';

  @override
  String get analyticsRelationshipAlignedCut =>
      'Niedrigere Kalorien und fallendes Gewicht sind konsistent.';

  @override
  String get analyticsRelationshipAlignedBulk =>
      'Höhere Kalorien und steigendes Gewicht sind konsistent.';

  @override
  String get analyticsRelationshipStableMaintenance =>
      'Gewicht und Kalorien wirken insgesamt stabil.';

  @override
  String get analyticsRelationshipMixed =>
      'Signale sind gemischt oder verzögert.';

  @override
  String get analyticsRelationshipInsufficient =>
      'Noch nicht genug konsistente Überlappung für eine klare Einordnung.';

  @override
  String analyticsBasedOnDataCoverage(int weightDays, int calorieDays) {
    return 'Basierend auf $weightDays Gewichtseinträgen und $calorieDays Kalorientagen';
  }

  @override
  String get restTimerNotificationTitle => 'Pause beendet';

  @override
  String get restTimerNotificationBody =>
      'Dein Pausentimer ist abgelaufen. Bereit für den nächsten Satz.';

  @override
  String get onboardingContinueSetup => 'Profil einrichten';

  @override
  String get onboardingRestoreFromBackup => 'Aus Backup wiederherstellen';

  @override
  String get onboardingRestoreImporting => 'Backup wird importiert...';

  @override
  String get onboardingRestoreSuccess =>
      'Backup erfolgreich wiederhergestellt!';

  @override
  String get onboardingRestoreFailed =>
      'Import fehlgeschlagen. Bitte prüfe die Datei und versuche es erneut.';

  @override
  String get onboardingRestoreFromICloud => 'Von iCloud wiederherstellen';

  @override
  String get onboardingRestoreICloudSuccess =>
      'iCloud-Backup erfolgreich wiederhergestellt!';

  @override
  String get onboardingRestoreICloudFailed =>
      'iCloud-Wiederherstellung fehlgeschlagen. Bitte prüfe deine Verbindung und versuche es erneut.';

  @override
  String get finishWorkoutTitleLabel => 'Workout-Titel';

  @override
  String get finishWorkoutNotesLabel => 'Notizen (optional)';

  @override
  String get finishWorkoutNotesHint => 'Wie lief das Workout?';

  @override
  String get sleepSectionTitle => 'Schlaf';

  @override
  String get sleepSectionSubtitleDayEntry =>
      'Tagesübersicht und Detail-Ansichten';

  @override
  String get sleepSectionSubtitleAllEntry =>
      'Tages-, Wochen- und Monatsansicht sind über diesen Einstieg verfügbar';

  @override
  String get sleepScopeDay => 'Tag';

  @override
  String get sleepScopeWeek => 'Woche';

  @override
  String get sleepScopeMonth => 'Monat';

  @override
  String get sleepWeekSummaryTitle => 'Wochenübersicht';

  @override
  String get sleepMonthSummaryTitle => 'Monatsübersicht';

  @override
  String get sleepSleepWindowTitle => 'Schlaffenster';

  @override
  String get sleepDailyScoreTitle => 'Tages-Score';

  @override
  String get sleepMonthDailyScoreStatesTitle => 'Tägliche Score-Zustände';

  @override
  String sleepMeanScoreLabel(String value) {
    return 'Durchschnittlicher Score: $value';
  }

  @override
  String get sleepHubScoreLabel => 'Schlaf-Score';

  @override
  String get sleepHubAverageLabel => 'Durchschnitt';

  @override
  String get sleepHubBedtimeLabel => 'Schlafenszeit';

  @override
  String get sleepHubInterruptionsLabel => 'Unterbrechungen';

  @override
  String sleepHubInterruptionsSummary(int count, String duration) {
    return '$count Wachphasen, $duration gesamt';
  }

  @override
  String sleepWeekdayAvgDurationLabel(String value) {
    return 'Durchschnitt Werktage: $value';
  }

  @override
  String sleepWeekendAvgDurationLabel(String value) {
    return 'Durchschnitt Wochenende: $value';
  }

  @override
  String get sleepWeekNoScoredNights =>
      'In dieser Woche sind noch keine bewerteten Schlafnächte verfügbar.';

  @override
  String get sleepMonthNoScoredNights =>
      'In diesem Monat sind noch keine bewerteten Schlafnächte verfügbar.';

  @override
  String get sleepSettingsSectionTitle => 'Schlaf';

  @override
  String get sleepEnableTrackingTitle => 'Schlaf-Tracking aktivieren';

  @override
  String get sleepEnableTrackingSubtitle =>
      'Schlaf- und nächtliche Herzfrequenzdaten aus Health Connect / HealthKit lesen';

  @override
  String get sleepHealthConnectionStatusTitle =>
      'Status der Gesundheitsverbindung';

  @override
  String get sleepRequestAccessTitle => 'Zugriff anfordern';

  @override
  String get sleepRequestAccessSubtitle =>
      'Schlaf-/Herzfrequenz-Berechtigungen anfordern oder erneut anfordern';

  @override
  String get sleepImportNowTitle => 'Schlafdaten jetzt importieren';

  @override
  String get sleepImportNowSubtitle =>
      'Importiert alle verfügbaren Schlafdaten (alle Zeiten)';

  @override
  String get sleepRawImportsTitle => 'Rohimporte anzeigen';

  @override
  String get sleepRawImportsSubtitle =>
      'Zeigt aktuelle Health-Connect-Payloads';

  @override
  String get sleepDataStatusTitle => 'Datenstatus';

  @override
  String get sleepDataStatusSubtitle =>
      'Berechtigungen erteilt. Wenn noch kein Schlaf angezeigt wird, unten manuell importieren.';

  @override
  String get sleepDataStatusSubtitleIos =>
      'Verbindung aktiv. Prüfe bei fehlenden Daten (0 Sitzungen importiert) manuell die Lese-Berechtigungen in der Apple Health App.';

  @override
  String get sleepNoPermissionSubtitle =>
      'Schlaf- und Pulsberechtigung sind notwendig um Schlafdaten zu importieren.';

  @override
  String get sleepFeatureUnavailableTitle => 'Funktion nicht verfügbar';

  @override
  String get sleepFeatureUnavailableSubtitle =>
      'Der Schlafimport ist auf diesem Gerät nicht verfügbar oder Health Connect ist nicht installiert.';

  @override
  String get sleepNoRawImportsFound =>
      'Es wurden noch keine Schlaf-Rohimporte gefunden.';

  @override
  String get sleepRawImportsSheetTitle => 'Schlaf-Rohimporte (neueste)';

  @override
  String sleepImportFinishedSessions(int count) {
    return 'Schlafimport abgeschlossen ($count Sitzungen).';
  }

  @override
  String get sleepImportUnavailableCheckPermissions =>
      'Schlafimport nicht verfügbar. Berechtigungen prüfen.';

  @override
  String get sleepStatusChecking => 'Berechtigungsstatus wird geprüft…';

  @override
  String get sleepStatusReady => 'Bereit';

  @override
  String get sleepStatusDenied => 'Abgelehnt';

  @override
  String get sleepStatusPartial => 'Teilzugriff';

  @override
  String get sleepStatusUnavailable => 'Auf diesem Gerät nicht verfügbar';

  @override
  String get sleepStatusNotInstalled => 'Health Connect nicht installiert';

  @override
  String get sleepStatusTechnicalError => 'Technischer Fehler';

  @override
  String get sleepConnectHealthDataTitle => 'Gesundheitsdaten verbinden';

  @override
  String get sleepConnectHealthDataMessage =>
      'Verbinde HealthKit oder Health Connect, um Schlafdaten zu importieren.';

  @override
  String get sleepPermissionDeniedTitle => 'Berechtigung verweigert';

  @override
  String get sleepPermissionDeniedMessage =>
      'Schlaf-Berechtigungen sind verweigert. Öffne die Einstellungen, um Zugriff zu gewähren.';

  @override
  String get sleepSourceUnavailableTitle => 'Quelle nicht verfügbar';

  @override
  String get sleepSourceUnavailableMessage =>
      'Die Schlafdatenquelle ist auf diesem Gerät nicht verfügbar oder nicht installiert.';

  @override
  String get sleepEmptyDayNoData =>
      'Für diesen Tag sind keine Schlafdaten verfügbar.';

  @override
  String get sleepEmptyDayConnectMessage =>
      'Verbinde Health Connect/HealthKit in den Einstellungen und importiere aktuelle Schlafdaten.';

  @override
  String get sleepOpenSettingsButton => 'Einstellungen öffnen';

  @override
  String get sleepImportNowButton => 'Jetzt importieren';

  @override
  String get sleepImportFinishedRefreshing =>
      'Schlafimport abgeschlossen. Aktualisiere...';

  @override
  String get sleepImportUnavailableSettingsHint =>
      'Schlafimport nicht verfügbar. Berechtigungen in den Einstellungen prüfen.';

  @override
  String get sleepTimelineTitle => 'Timeline';

  @override
  String get sleepTimelineUnavailable =>
      'Für diese Nacht ist keine Schlafphasen-Timeline verfügbar.';

  @override
  String get sleepSessionTypeCore => 'Hauptschlaf';

  @override
  String get sleepSessionTypeNap => 'Nickerchen';

  @override
  String get sleepIntervalsDrawerTitle => 'Schlafintervalle';

  @override
  String get sleepStageDeepLabel => 'Tief';

  @override
  String get sleepStageLightLabel => 'Leicht';

  @override
  String get sleepStageRemLabel => 'REM';

  @override
  String get sleepStageAwakeLabel => 'Wach';

  @override
  String get sleepScoreCardTitle => 'Schlafqualität';

  @override
  String get sleepScoreUnavailableForNight =>
      'Für diese Nacht ist kein Score verfügbar.';

  @override
  String sleepScoreCompletenessLabel(String value) {
    return 'Score-Vollständigkeit: $value';
  }

  @override
  String get sleepQualityGood => 'Gut';

  @override
  String get sleepQualityAverage => 'Durchschnittlich';

  @override
  String get sleepQualityPoor => 'Schlecht';

  @override
  String get sleepQualityUnavailable => 'Nicht verfügbar';

  @override
  String get sleepQualitySubtitleGood =>
      'Die Erholung sah über Nacht stark aus.';

  @override
  String get sleepQualitySubtitleAverage =>
      'Der Schlaf war okay, mit Verbesserungsraum.';

  @override
  String get sleepQualitySubtitlePoor =>
      'Die Erholungssignale waren heute Nacht schwach.';

  @override
  String get sleepQualitySubtitleUnavailable =>
      'Nicht genug Daten, um diese Nacht zu bewerten.';

  @override
  String get sleepQualityRegularityNotContributing =>
      'Regelmäßigkeit hat nicht beigetragen (<5 gültige Tage).';

  @override
  String get sleepQualityRegularityPreliminary =>
      'Regelmäßigkeit ist vorläufig (5-6 gültige Tage).';

  @override
  String sleepQualityRegularityStable(int days) {
    return 'Regelmäßigkeit ist stabil ($days Tage).';
  }

  @override
  String sleepRegularityNightView(int count) {
    return '$count-Nächte-Ansicht';
  }

  @override
  String get sleepMetricUnavailable => 'Nicht verfügbar';

  @override
  String get sleepMetricDurationTitle => 'Dauer';

  @override
  String get sleepMetricHeartRateTitle => 'Herzfrequenz';

  @override
  String get sleepMetricRegularityTitle => 'Regelmäßigkeit';

  @override
  String get sleepMetricDepthTitle => 'Tiefe';

  @override
  String get sleepMetricInterruptionsTitle => 'Unterbrechungen';

  @override
  String get sleepMetricDepthLowConfidence => 'Niedrige Verlässlichkeit';

  @override
  String get sleepMetricDepthStagesAvailable => 'Phasen verfügbar';

  @override
  String get sleepDurationUnavailable => 'Dauerdaten sind nicht verfügbar.';

  @override
  String get sleepDurationStatusWithinTarget => 'Im Zielbereich';

  @override
  String get sleepDurationStatusBelowTarget => 'Unter Zielbereich';

  @override
  String get sleepDurationSubtitle =>
      'Deine gesamte Schlafdauer für diese Nacht.';

  @override
  String get sleepDurationBenchmarkHint =>
      'Viele Erwachsene profitieren von etwa 7–9 Stunden. Dieser Benchmark zeigt, wo deine Nacht in diesem Bereich liegt.';

  @override
  String get sleepDepthUnavailable => 'Tiefendaten sind nicht verfügbar.';

  @override
  String get sleepDepthConfidenceTooLow =>
      'Die Phasen-Verlässlichkeit ist zu niedrig für eine zuverlässige Tiefenaufschlüsselung.';

  @override
  String get sleepDepthBreakdownUnavailable =>
      'Die Aufschlüsselung der Phasendauer ist für diese Nacht nicht verfügbar.';

  @override
  String get sleepDepthRatingRestorative => 'Erholsam';

  @override
  String get sleepDepthRatingLightLeaning => 'Eher leicht';

  @override
  String sleepDepthStageConfidenceLabel(String value) {
    return 'Phasen-Verlässlichkeit: $value';
  }

  @override
  String get sleepDepthSubtitle =>
      'Phasenverteilung auf Basis abgeleiteter Timeline-Segmente.';

  @override
  String get sleepInterruptionsUnavailable =>
      'Unterbrechungsdaten sind nicht verfügbar.';

  @override
  String get sleepInterruptionsStatusNoneDetected => 'Keine erkannt';

  @override
  String get sleepInterruptionsStatusDetected => 'Erkannt';

  @override
  String get sleepInterruptionsSubtitle =>
      'Qualifizierte Wachunterbrechungen über Nacht.';

  @override
  String get sleepInterruptionsTotalWakeDuration => 'Gesamte Wachdauer';

  @override
  String get sleepInterruptionsFootnote =>
      'Diese Ansicht enthält nur qualifizierte Unterbrechungen aus abgeleiteten Analyseergebnissen.';

  @override
  String get sleepRegularityUnavailable =>
      'Regelmäßigkeitsdaten sind nicht verfügbar.';

  @override
  String sleepRegularityNightRange(int count) {
    return '$count-Nächte-Bereich';
  }

  @override
  String get sleepRegularityStatusSufficientTrend => 'Ausreichend Trenddaten';

  @override
  String get sleepRegularityStatusLimitedTrend => 'Begrenzte Trenddaten';

  @override
  String get sleepRegularitySubtitle =>
      'Einschlaf- und Aufwachfenster der letzten Nächte.';

  @override
  String get sleepRegularityAverageBedtime => 'Durchschnittliche Schlafenszeit';

  @override
  String get sleepRegularityAverageWake => 'Durchschnittliches Aufwachen';

  @override
  String get sleepHeartRateUnavailable =>
      'Schlaf-Herzfrequenzdaten sind nicht verfügbar.';

  @override
  String get sleepHeartRateStatusNoSampleSeries =>
      'Keine Messreihe für diese Nacht';

  @override
  String get sleepHeartRateStatusBaselineNotEstablished =>
      'Baseline nicht etabliert';

  @override
  String get sleepHeartRateStatusComparisonUnavailable =>
      'Baseline-Vergleich nicht verfügbar';

  @override
  String get sleepHeartRateStatusBelowBaseline => 'Unter Baseline';

  @override
  String get sleepHeartRateStatusAboveBaseline => 'Über Baseline';

  @override
  String get sleepHeartRateNoSamplesText =>
      'Für diese Nacht sind keine gespeicherten Schlaf-Herzfrequenzmessungen verfügbar.';

  @override
  String get sleepHeartRateBaselineNotEstablishedText =>
      'Baseline ist noch nicht etabliert. Das ist am Anfang neutral und erwartbar.';

  @override
  String get sleepHeartRateComparisonUnavailableText =>
      'Baseline-Vergleich ist für diese Nacht derzeit nicht verfügbar.';

  @override
  String sleepHeartRateDeltaText(String direction, String delta, String unit) {
    return 'Deine Schlaf-HF liegt $direction der Baseline um $delta $unit.';
  }

  @override
  String get sleepHeartRateDirectionBelow => 'unter';

  @override
  String get sleepHeartRateDirectionAbove => 'über';

  @override
  String get sleepHeartRateComparedBaselineSubtitle =>
      'Verglichen mit deiner etablierten Schlaf-Baseline.';

  @override
  String get sleepHeartRateNoBaselineSubtitle =>
      'Baseline ist noch nicht etabliert. Das ist neutral.';

  @override
  String get sleepHeartRateSamplesUnavailable =>
      'Für diese Nacht wurden keine Herzfrequenzmessungen gespeichert. Trenddiagramm nicht verfügbar.';

  @override
  String sleepHeartRateDashedLineHint(String value, String unit) {
    return 'Gestrichelte Linie zeigt die Baseline ($value $unit).';
  }

  @override
  String get sleepBpmUnit => 'bpm';

  @override
  String get sleepRawImportImportedAt => 'Importiert am';

  @override
  String get sleepRawImportStatus => 'Status';

  @override
  String get sleepRawImportSource => 'Quelle';

  @override
  String get sleepRawImportApp => 'App';

  @override
  String get sleepRawImportConfidence => 'Vertrauen';

  @override
  String get sleepRawImportPayload => 'Payload';

  @override
  String get adaptiveBodyweightTargetSectionTitle => 'Adaptives Körperziel';

  @override
  String get adaptiveRecommendationSettingsSectionTitle =>
      'Empfehlungs-Einstellungen';

  @override
  String get adaptiveGoalDirectionLabel => 'Zielrichtung';

  @override
  String get adaptiveGoalLose => 'Abnehmen';

  @override
  String get adaptiveGoalMaintain => 'Gewicht halten';

  @override
  String get adaptiveGoalGain => 'Zunehmen';

  @override
  String adaptiveRatePerWeek(String value, Object unit) {
    return '$value $unit/Woche';
  }

  @override
  String get adaptivePriorActivityLabel => 'Alltagsaktivität (Basis)';

  @override
  String get adaptivePriorActivityLow => 'Niedrige Aktivität';

  @override
  String get adaptivePriorActivityModerate => 'Moderate Aktivität';

  @override
  String get adaptivePriorActivityHigh => 'Hohe Aktivität';

  @override
  String get adaptivePriorActivityVeryHigh => 'Sehr hohe Aktivität';

  @override
  String get adaptivePriorActivityHelpIntro =>
      'Nur Alltagsaktivität (getrennt von Extra-Cardio):';

  @override
  String get adaptivePriorActivityHelpLowLine =>
      'Niedrig: überwiegend sitzend, Schüler/Student oder Büro-Alltag.';

  @override
  String get adaptivePriorActivityHelpModerateLine =>
      'Moderat: Mix aus Sitzen, Gehen und Stehen.';

  @override
  String get adaptivePriorActivityHelpHighLine =>
      'Hoch: viel Gehen/Stehen oder körperlich aktiver Beruf.';

  @override
  String get adaptivePriorActivityHelpVeryHighLine =>
      'Sehr hoch: sehr bewegungsreicher Alltag/Beruf mit dauerhaft hoher täglicher Aktivität.';

  @override
  String get adaptiveExtraCardioLabel =>
      'Zusätzliches Cardio/Ausdauer außerhalb der App';

  @override
  String get adaptiveExtraCardioOption0 => '0 h/Woche';

  @override
  String get adaptiveExtraCardioOption1 => '1 h/Woche';

  @override
  String get adaptiveExtraCardioOption2 => '2 h/Woche';

  @override
  String get adaptiveExtraCardioOption3 => '3 h/Woche';

  @override
  String get adaptiveExtraCardioOption5 => '5 h/Woche';

  @override
  String get adaptiveExtraCardioOption7Plus => '7+ h/Woche';

  @override
  String get adaptiveExtraCardioHelp =>
      'Berücksichtige Joggen, Laufen, Radfahren, Schwimmen oder andere Ausdauer-Einheiten, die nicht als Train Libre-Workout erfasst sind.';

  @override
  String get onboardingAdaptiveGoalTitle => 'Adaptive Ernährungsempfehlung';

  @override
  String get onboardingAdaptiveGoalSubtitle =>
      'Wähle Richtung und Wochenrate. Wir erstellen eine konservative Starteinschätzung und passen sie mit deinen Logs an.';

  @override
  String get adaptiveRecommendationGenerating => 'Wird erstellt...';

  @override
  String get adaptiveRecommendationRefresh => 'Empfehlung aktualisieren';

  @override
  String get onboardingAdaptiveSummaryEmpty =>
      'Stelle deine Zielwerte ein und tippe auf Aktualisieren, um eine Startempfehlung zu sehen.';

  @override
  String get onboardingAdaptiveSummaryTitle => 'Empfehlungsvorschau';

  @override
  String onboardingAdaptiveSummaryCalories(int value) {
    return 'Kalorien: $value kcal';
  }

  @override
  String onboardingAdaptiveSummaryProtein(int value) {
    return 'Protein: $value g';
  }

  @override
  String onboardingAdaptiveSummaryCarbs(int value) {
    return 'Kohlenhydrate: $value g';
  }

  @override
  String onboardingAdaptiveSummaryFat(int value) {
    return 'Fett: $value g';
  }

  @override
  String onboardingAdaptiveSummaryConfidence(String value) {
    return 'Datenbasis: $value';
  }

  @override
  String get onboardingAdaptiveSummaryApply => 'Auf Tagesziele anwenden';

  @override
  String get onboardingAdaptiveSummaryApplied => 'Auf Tagesziele angewendet';

  @override
  String get onboardingBodyFatPageTitle => 'Körperfett %';

  @override
  String get onboardingBodyFatPageSubtitle =>
      'Optionaler Schritt: Trage einen groben Schätzwert ein, wenn du ihn kennst.';

  @override
  String get onboardingBodyFatOptionalLabel => 'Körperfett % (optional)';

  @override
  String get onboardingBodyFatOptionalHelper =>
      'Optional: Nur eintragen, wenn du deinen Wert ungefähr kennst. Leer lassen ist völlig okay. Der Wert hilft, die Starteinschätzung besser zu personalisieren.';

  @override
  String get onboardingBodyFatHelpAction => 'Wie kann ich das schätzen?';

  @override
  String get bodyFatGuidanceTitle => 'Körperfett-% Orientierung';

  @override
  String get bodyFatGuidanceIntro =>
      'Körperfett-Prozente lassen sich über das Aussehen nur grob schätzen. Das ist nur eine Orientierung, keine präzise Diagnose.';

  @override
  String get bodyFatGuidanceDisclaimer =>
      'Das Erscheinungsbild kann bei gleichem KFA stark variieren, z. B. durch Muskelmasse, Fettverteilung, Genetik, Wassereinlagerung, Haltung und Licht.';

  @override
  String get bodyFatGuidanceSexLabel => 'Bezugs-Geschlecht';

  @override
  String bodyFatGuidancePercent(int percent) {
    return '$percent%';
  }

  @override
  String get bodyFatGuidanceMale10 => 'Sehr lean, klare Definition.';

  @override
  String get bodyFatGuidanceMale15 => 'Athletisch, sichtbar definiert.';

  @override
  String get bodyFatGuidanceMale20 => 'Sportlich, leicht weicher.';

  @override
  String get bodyFatGuidanceMale25 =>
      'Weniger Definition, mehr Weichheit an Taille und Bauch.';

  @override
  String get bodyFatGuidanceMale30 => 'Klar weicher, runder.';

  @override
  String get bodyFatGuidanceMale35 =>
      'Sehr weich, fast keine sichtbare Definition.';

  @override
  String get bodyFatGuidanceMale40 =>
      'Deutlich runderes Erscheinungsbild, keine sichtbare Definition.';

  @override
  String get bodyFatGuidanceFemale15 => 'Sehr lean, sehr definiert.';

  @override
  String get bodyFatGuidanceFemale20 => 'Lean und athletisch.';

  @override
  String get bodyFatGuidanceFemale25 => 'Fit, leicht weich.';

  @override
  String get bodyFatGuidanceFemale30 =>
      'Weicher, gesund wirkender Durchschnitt zwischen athletisch und normal.';

  @override
  String get bodyFatGuidanceFemale35 => 'Merklich weicher.';

  @override
  String get bodyFatGuidanceFemale40 =>
      'Deutlich weicher, insgesamt runderes Erscheinungsbild.';

  @override
  String get adaptiveRecommendationCardTitle => 'Adaptive Empfehlung';

  @override
  String get adaptiveRecommendationEmptyBody =>
      'Tracke Gewicht und Ernährung etwa eine Woche, um die erste wöchentliche Empfehlung freizuschalten.';

  @override
  String adaptiveRecommendationGoalLine(String goal, String rate) {
    return 'Ziel: $goal ($rate)';
  }

  @override
  String adaptiveRecommendationMaintenanceLine(int value) {
    return 'Erhaltungsschätzung: $value kcal';
  }

  @override
  String adaptiveRecommendationMaintenanceRangeLine(int lower, int upper) {
    return 'Wahrscheinlicher Bereich: $lower-$upper kcal';
  }

  @override
  String get adaptiveRecommendationUncertaintyHintNarrow =>
      'Dein wahrscheinlicher Erhaltungsbereich ist recht eng. Kleine tägliche Schwankungen sind normal.';

  @override
  String get adaptiveRecommendationUncertaintyHintModerate =>
      'Dein wahrscheinlicher Erhaltungsbereich ist aktuell mittelbreit. Etwas Bewegung von Woche zu Woche ist normal.';

  @override
  String get adaptiveRecommendationUncertaintyHintWide =>
      'Dein wahrscheinlicher Erhaltungsbereich ist noch breit. Das ist normal, solange wir mehr stabile Daten sammeln.';

  @override
  String get adaptiveRecommendationStabilizingHint =>
      'Wir passen uns noch an deine letzte Phase an, daher kann sich die Schätzung aktuell stärker bewegen.';

  @override
  String adaptiveRecommendationCaloriesValue(int value) {
    return '$value kcal';
  }

  @override
  String adaptiveRecommendationProteinValue(int value) {
    return '$value g';
  }

  @override
  String adaptiveRecommendationCarbsValue(int value) {
    return '$value g';
  }

  @override
  String adaptiveRecommendationFatValue(int value) {
    return '$value g';
  }

  @override
  String adaptiveRecommendationConfidenceLine(String value) {
    return 'Datenbasis: $value';
  }

  @override
  String adaptiveRecommendationDataBasisLine(
    int windowDays,
    int weightLogs,
    int intakeDays,
  ) {
    return 'Datengrundlage: $windowDays Tage, $weightLogs Gewichtseinträge, $intakeDays Intake-Tage';
  }

  @override
  String adaptiveRecommendationActiveCaloriesLine(int value) {
    return 'Aktuelle aktive Kalorien: $value kcal';
  }

  @override
  String adaptiveRecommendationCalculatedAtLine(String value) {
    return 'Berechnet am: $value';
  }

  @override
  String adaptiveRecommendationNextDueLine(String value) {
    return 'Nächste adaptive Empfehlung fällig: $value';
  }

  @override
  String adaptiveRecommendationNextDueShort(String value) {
    return 'Nächste $value';
  }

  @override
  String get adaptiveRecommendationDueNowLine =>
      'Diese Woche ist eine neue adaptive Empfehlung fällig.';

  @override
  String get adaptiveRecommendationDueNowShort => 'Diese Woche fällig';

  @override
  String get adaptiveRecommendationMaintenanceLabel => 'Erhaltungsschätzung';

  @override
  String get adaptiveRecommendationWhyTitle => 'Warum diese Empfehlung?';

  @override
  String get adaptiveRecommendationWhySubtitle =>
      'Erhaltungsbedarf, Datenqualität und Berechnungsdetails';

  @override
  String get adaptiveRecommendationMaintenanceSourceLabel =>
      'Profil-Prior + aktuelle Logs';

  @override
  String get adaptiveRecommendationMaintenanceUnit => 'kcal/Tag';

  @override
  String get adaptiveRecommendationMacroTargetsLabel => 'Empfohlene Ziele';

  @override
  String get adaptiveRecommendationAlreadyActive => 'Bereits aktiv';

  @override
  String adaptiveRecommendationTargetChange(String value) {
    return '$value zum aktuellen Ziel';
  }

  @override
  String get adaptiveRecommendationTargetCaloriesLabel => 'Ziel-kcal';

  @override
  String get adaptiveRecommendationDataQualityLabel => 'Datenqualität';

  @override
  String adaptiveRecommendationTrajectoryCorrectionLine(String value) {
    return 'Verlaufsanpassung: $value kcal/Tag';
  }

  @override
  String get adaptiveRecommendationTrajectoryCorrectionExplanation =>
      'Eine begrenzte Anpassung hilft dabei, deine aktuelle Gewichtsrate wieder an dein Ziel heranzuführen.';

  @override
  String get adaptiveRecommendationRecalculateNowAction =>
      'Jetzt neu berechnen';

  @override
  String get adaptiveRecommendationRecalculating => 'Wird neu berechnet...';

  @override
  String get adaptiveRecommendationApplying => 'Wird angewendet...';

  @override
  String get adaptiveRecommendationApplyAction => 'Empfehlung anwenden';

  @override
  String get adaptiveRecommendationWarningCalorieFloor =>
      'Empfehlung wurde durch ein Mindest-Kalorien-Sicherheitslimit begrenzt. Bitte Profil und aktuelle Logs vor dem Anwenden prüfen.';

  @override
  String get adaptiveRecommendationWarningUnresolvedFood =>
      'Einige Ernährungseinträge konnten kalorisch nicht vollständig aufgelöst werden. Bitte prüfe deine letzten Logs vor dem Anwenden.';

  @override
  String get adaptiveRecommendationWarningLargeAdjustment =>
      'Große Anpassung erkannt. Bitte prüfe vor dem Anwenden die Vollständigkeit deiner letzten Logs.';

  @override
  String get adaptiveRecommendationWarningMacroConstrained =>
      'Die Makroverteilung wurde durch das Kalorienbudget begrenzt. Prüfe, ob deine Wochenrate zu aggressiv ist.';

  @override
  String get adaptiveRecommendationWarningConservative =>
      'Hinweis: Die Empfehlung wurde aufgrund von Datenschwankungen konservativ angepasst.';

  @override
  String get adaptiveRecommendationDataBasisHintDefault =>
      'Die Einschätzung berücksichtigt Ernährungs- und Gewichtsdaten sowie die Stabilität der Schätzung.';

  @override
  String get adaptiveRecommendationDataBasisHintPriorOnly =>
      'Für eine verlässliche Einschätzung fehlen derzeit ausreichend aussagekräftige Daten.';

  @override
  String get adaptiveRecommendationDataBasisHintSparseWeight =>
      'Es gibt nur wenige aktuelle Gewichtseinträge, daher ist die Trendqualität begrenzt.';

  @override
  String get adaptiveRecommendationDataBasisHintSparseIntake =>
      'Es gibt nur wenige aktuelle Intake-Logs, daher ist die Erhaltungsschätzung begrenzt.';

  @override
  String get adaptiveRecommendationDataBasisHintSparseWeightAndIntake =>
      'Gewichts- und Intake-Logs sind aktuell spärlich, deshalb ist diese Empfehlung konservativer.';

  @override
  String get adaptiveConfidenceNotEnoughData => 'Zu wenig verlässliche Daten';

  @override
  String get adaptiveConfidenceLow => 'Begrenzte Datengrundlage';

  @override
  String get adaptiveConfidenceMedium => 'Nutzbare aktuelle Logs';

  @override
  String get adaptiveConfidenceHigh => 'Starke aktuelle Logs';

  @override
  String get adaptiveRecommendationRecalculatedSnack =>
      'Empfehlung neu berechnet.';

  @override
  String get adaptiveRecommendationAppliedToGoalsSnack =>
      'Empfehlung auf aktive Ziele angewendet.';

  @override
  String get adaptiveRecommendationNotAvailableSnack =>
      'Keine Empfehlung zum Anwenden verfügbar.';

  @override
  String get settingsSectionApp => 'App';

  @override
  String get settingsAppearanceSubtitle => 'Design, Stil und Haptik anpassen';

  @override
  String get settingsShowSugarInDiaryOverviewTitle =>
      'Zucker in Tagebuch-Übersicht anzeigen';

  @override
  String get settingsShowSugarInDiaryOverviewSubtitle =>
      'Blendet Zucker in der oberen Tagesübersicht ein';

  @override
  String get settingsOverviewExtraNutrientTitle =>
      'Zusätzlicher Nährstoff in der Übersicht';

  @override
  String get settingsOverviewExtraNutrientSubtitle =>
      'Füge ein drittes Nährstoff-Feld zur Tagesübersicht hinzu';

  @override
  String get settingsSectionHealthTracking => 'Gesundheit & Tracking';

  @override
  String get healthSettingsTitle => 'Gesundheit';

  @override
  String get onboardingHealthSettingsDescription =>
      'Schritte, Schlaf, Puls und Apple Health oder Health Connect verwalten';

  @override
  String get healthSettingsStepActive => 'Schritt-Tracking ist aktiv';

  @override
  String get healthSettingsStepAvailable => 'Schrittdaten sind verfügbar';

  @override
  String get healthSettingsStepUnavailable =>
      'Schrittdaten sind nicht verfügbar';

  @override
  String get healthSettingsSyncPulse => 'Puls jetzt synchronisieren';

  @override
  String healthSettingsPulseSyncResult(int count) {
    return '$count Pulsmessungen aus dem letzten Jahr abgerufen';
  }

  @override
  String get healthSettingsSyncSteps => 'Schritte jetzt synchronisieren';

  @override
  String get healthSettingsSyncExport => 'Jetzt exportieren';

  @override
  String healthSettingsStepsSyncResult(int count) {
    return '$count Schrittabschnitte aktualisiert';
  }

  @override
  String healthSettingsSleepSyncResult(int count) {
    return '$count Schlafsitzungen importiert';
  }

  @override
  String get settingsStepsSubtitle =>
      'Tracking, Quellenrichtlinie und Provider';

  @override
  String get settingsSleepSubtitle => 'Import, Berechtigungen und Schlafstatus';

  @override
  String get settingsPulseSubtitle =>
      'Opt-in Pulsauswertung und Herzfrequenz-Zugriff';

  @override
  String get settingsHealthExportSubtitle =>
      'Apple Health und Health Connect Export verwalten';

  @override
  String get settingsSectionNutritionAndData => 'Ernährung & Daten';

  @override
  String get settingsSectionSupportAbout => 'Support & Info';

  @override
  String get settingsHapticFeedbackTitle => 'Haptisches Feedback';

  @override
  String get settingsHapticFeedbackSubtitle =>
      'Leichte Vibrationen bei Bestätigungen und KI-Warten';

  @override
  String get stepsSettingsEnableTrackingTitle => 'Schritte-Tracking aktivieren';

  @override
  String get stepsSettingsEnableTrackingSubtitle =>
      'Schrittdaten aus Apple Health / Health Connect lesen';

  @override
  String get stepsSettingsSourcePolicyTitle => 'Quellenrichtlinie';

  @override
  String get stepsSettingsSourcePolicyAutoDominant => 'Auto (dominante Quelle)';

  @override
  String get stepsSettingsSourcePolicyAutoDominantSubtitle =>
      'Empfohlen: eine Quelle pro Tag, um Doppelzählungen zu vermeiden.';

  @override
  String get stepsSettingsSourcePolicyMaxPerHour =>
      'Zusammenführen (max pro Stunde)';

  @override
  String get stepsSettingsSourcePolicyMaxPerHourSubtitle =>
      'Quellen kombinieren, indem pro Stunde der höchste Wert verwendet wird.';

  @override
  String get stepsSettingsProviderFilterTitle => 'Provider-Filter';

  @override
  String get pulseTitle => 'Puls';

  @override
  String get pulseChartTitle => 'Pulsverlauf';

  @override
  String get pulseRangeLabel => 'Bereich';

  @override
  String get pulseAverageLabel => 'Durchschnitt';

  @override
  String get pulseRestingLabel => 'Ruhepuls';

  @override
  String get pulseEstimatedRestingLabel => 'Ruhepuls (geschätzt)';

  @override
  String get pulseEstimateLabel => 'Geschätzt';

  @override
  String get pulseInsufficientData =>
      'Zu wenige Pulswerte für eine verlässliche Kurve.';

  @override
  String get pulseMethodNote =>
      'Train Libre übernimmt den Ruhepuls aus Apple Health oder Health Connect, sofern er dort vorliegt. Sonst wird er aus den Pulsmessungen geschätzt.';

  @override
  String pulseSampleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Werte',
      one: '1 Wert',
      zero: 'Keine Werte',
    );
    return '$_temp0';
  }

  @override
  String get pulseQualityReady => 'Gute Abdeckung';

  @override
  String get pulseQualityLimited => 'Begrenzte Daten';

  @override
  String get pulseQualityInsufficient => 'Sehr wenige Daten';

  @override
  String get pulseQualityNoData => 'Keine Daten';

  @override
  String get pulseNoDataDisabled =>
      'Pulsauswertung ist in den Einstellungen deaktiviert.';

  @override
  String get pulseNoDataPermissionDenied =>
      'Pulserlaubnis ist erforderlich, um diese Auswertung zu zeigen.';

  @override
  String get pulseNoDataUnavailable =>
      'Pulswerte sind auf diesem Gerät derzeit nicht verfügbar.';

  @override
  String get pulseNoDataQueryFailed =>
      'Pulswerte konnten nicht gelesen werden.';

  @override
  String get pulseNoDataDefault =>
      'Keine Pulswerte für diesen Zeitraum gefunden.';

  @override
  String get pulseSettingsEnableTitle => 'Pulsauswertung aktivieren';

  @override
  String get pulseSettingsEnableSubtitle =>
      'Liest Herzfrequenzdaten nur für die Pulsansicht, wenn du es einschaltest.';

  @override
  String get pulseSettingsPermissionTitle => 'Herzfrequenz-Zugriff erlauben';

  @override
  String get pulseSettingsPermissionSubtitle =>
      'Erlaube den Zugriff auf Puls und Ruhepuls in Health Connect.';

  @override
  String get pulseSettingsAnalysisSubtitle =>
      'Zeigt Pulsbereich, Durchschnitt und Ruhepuls.';

  @override
  String get pulseSettingsPermissionGranted =>
      'Herzfrequenz-Zugriff ist bereit.';

  @override
  String get pulseSettingsPermissionFailed =>
      'Herzfrequenz-Zugriff wurde nicht erteilt.';

  @override
  String get pulseOptInChip => 'Opt-in';

  @override
  String get statisticsPulseDescription =>
      'Bereich, zeitgewichteter Durchschnitt und Ruhepuls für ausgewählte Zeiträume.';

  @override
  String get statisticsPulseOpenCaption => 'Öffnet die Pulsauswertung';

  @override
  String get healthExportTitle => 'Health Export';

  @override
  String get healthExportAppleHealthTitle => 'Apple Health Export';

  @override
  String get healthExportHealthConnectTitle => 'Health Connect Export';

  @override
  String get healthExportDomainNutritionHydration => 'Ernährung & Hydration';

  @override
  String get healthNutritionImportTitle => 'Ernährung importieren';

  @override
  String get healthNutritionImportSubtitle =>
      'Tageswerte aus Apple Health oder Health Connect ins Tagebuch übernehmen.';

  @override
  String get healthNutritionImportPolicy =>
      'Manuelle Einträge bleiben separat. Importierte Tage werden bei Änderungen in Train Libre nicht überschrieben und nach dem Löschen nicht erneut importiert.';

  @override
  String get healthExportDomainWorkouts => 'Workouts';

  @override
  String get healthExportStateIdle => 'Leerlauf';

  @override
  String get healthExportStateExporting => 'Export läuft';

  @override
  String get healthExportStateSuccess => 'Erfolgreich';

  @override
  String get healthExportStateFailed => 'Fehlgeschlagen';

  @override
  String get healthExportStatePermissionRequired => 'Berechtigung erforderlich';

  @override
  String get healthExportStateDisabled => 'Deaktiviert';

  @override
  String get healthExportResultComplete => 'Export abgeschlossen';

  @override
  String get healthExportResultFailed => 'Export fehlgeschlagen';

  @override
  String get healthExportAppleHealthSubtitle =>
      'Einweg-Export zu Apple Health. Train Libre liest nur selbst exportierte Einträge, damit Änderungen sie sicher ersetzen können.';

  @override
  String get healthExportHealthConnectSubtitle =>
      'Einweg-Export von Train Libre nach Health Connect';

  @override
  String get healthExportAppleHealthStatusTitle => 'Export-Status Apple Health';

  @override
  String get healthExportHealthConnectStatusTitle =>
      'Export-Status Health Connect';

  @override
  String get healthConnectWeightImportTitle =>
      'Körpermesswerte aus Health Connect importieren';

  @override
  String get healthConnectWeightImportSubtitle =>
      'Importiert Gewicht und Körperfett von Waagen und anderen Apps. Train-Libre-Einträge werden ignoriert.';

  @override
  String get appleHealthWeightImportTitle =>
      'Körpermesswerte aus Apple Health importieren';

  @override
  String get appleHealthWeightImportSubtitle =>
      'Importiert Gewicht, Körperfett und Taillenumfang aus Apple Health. Train-Libre-Einträge werden ignoriert.';

  @override
  String get healthConnectWeightImportReady =>
      'Vollständiger Historienzugriff aktiviert';

  @override
  String get healthConnectWeightImportLimited =>
      'Auf die verfügbare jüngere Historie begrenzt';

  @override
  String get healthConnectWeightImportUnavailable =>
      'Health Connect ist nicht verfügbar';

  @override
  String get healthConnectWeightImportNow => 'Jetzt importieren';

  @override
  String healthConnectWeightImportResult(int imported, int updated) {
    return '$imported importiert, $updated aktualisiert';
  }

  @override
  String get settingsBaseFoodLanguageTitle =>
      'Anzeigesprache Grundnahrungsmittel';

  @override
  String get settingsBaseFoodLanguageSubtitle =>
      'Wähle, in welcher Sprache Grundnahrungsmittel angezeigt werden.';

  @override
  String get settingsBaseFoodLanguageFollowApp => 'App-Sprache verwenden';

  @override
  String get settingsBaseFoodLanguageEnglish => 'Englisch';

  @override
  String get settingsBaseFoodLanguageGerman => 'Deutsch';

  @override
  String get settingsBaseFoodLanguageFrench => 'Französisch';

  @override
  String get settingsBaseFoodLanguageItalian => 'Italienisch';

  @override
  String get settingsBaseFoodLanguageJapanese => 'Japanisch';

  @override
  String get settingsBaseFoodLanguageSpanish => 'Spanisch';

  @override
  String get settingsBaseFoodLanguageDutch => 'Niederländisch';

  @override
  String get settingsBaseFoodLanguageSwedish => 'Schwedisch';

  @override
  String get aiModelLabel => 'Modell';

  @override
  String get aiModelListFallbackTitle =>
      'Eingebaute Modell-Liste wird angezeigt';

  @override
  String get aiModelListRetry => 'Modelle neu laden';

  @override
  String get aiModelListErrorMissingKey =>
      'Speichere deinen API-Schlüssel, um die aktuellen Modelle vom Anbieter zu laden.';

  @override
  String get aiModelListErrorNetwork =>
      'Der Anbieter war nicht erreichbar. Prüfe deine Internetverbindung.';

  @override
  String get aiModelListErrorTimeout =>
      'Der Anbieter hat nicht innerhalb des eingestellten Timeouts geantwortet.';

  @override
  String aiModelListErrorAuth(Object status) {
    return 'Der Anbieter hat deinen API-Schlüssel abgelehnt (HTTP $status). Prüfe den Schlüssel und seine Berechtigungen.';
  }

  @override
  String aiModelListErrorRateLimit(Object status) {
    return 'Der Anbieter drosselt gerade oder das Kontingent ist aufgebraucht (HTTP $status). Versuche es gleich noch einmal.';
  }

  @override
  String aiModelListErrorHttp(Object status) {
    return 'Der Anbieter hat mit HTTP $status geantwortet.';
  }

  @override
  String get aiModelListErrorResponse =>
      'Die Modell-Liste des Anbieters konnte nicht gelesen werden.';

  @override
  String get autoBackupStoragePickerUnavailable =>
      'Speicherordner-Auswahl nicht verfügbar. Bitte die App nach dem Update vollständig neu starten/neu installieren.';

  @override
  String autoBackupFolderPickerFailed(Object error) {
    return 'Ordnerauswahl fehlgeschlagen: $error';
  }

  @override
  String get healthExportPermissionDenied => 'Berechtigung verweigert';

  @override
  String get healthExportAdapterUnavailable => 'Adapter nicht verfügbar';

  @override
  String get healthExportPlatformUnavailable => 'Plattform nicht verfügbar';

  @override
  String get healthExportPlatformNotInstalled => 'Plattform nicht installiert';

  @override
  String get healthExportExportDisabled => 'Export deaktiviert';

  @override
  String get onboardingMacrosStepTitle => 'Makronährstoffe';

  @override
  String get onboardingMacrosStepSubtitle =>
      'Wie setzt sich deine Ernährung zusammen?';

  @override
  String get statisticsProviderAppleHealth => 'Apple Health';

  @override
  String get statisticsProviderHealthConnect => 'Health Connect';

  @override
  String get statisticsProviderWithings => 'Withings';

  @override
  String get statisticsProviderGarmin => 'Garmin';

  @override
  String get statisticsProviderFitbit => 'Fitbit';

  @override
  String get statisticsProviderLocal => 'Lokal';

  @override
  String get unit_milliliters => 'ml';

  @override
  String get unit_kilograms => 'kg';

  @override
  String get mealEditorHintExample => 'z. B. Hähnchen Bowl';

  @override
  String get mealEditorNoIngredientsYet => 'Noch keine – kommt später';

  @override
  String get foodDetailSavedBaseDb => 'Gespeichert (Basis-DB)';

  @override
  String foodDetailExportError(Object error) {
    return 'Export-Fehler: $error';
  }

  @override
  String get stepsModulePrevious => 'Zurück';

  @override
  String get stepsModuleNext => 'Weiter';

  @override
  String get stepsModuleTotalSteps => 'Schritte insgesamt';

  @override
  String get stepsModuleThisWeek => 'Diese Woche';

  @override
  String get stepsModuleThisMonth => 'Diesen Monat';

  @override
  String stepsModuleUpdated(String time) {
    return 'Aktualisiert $time';
  }

  @override
  String get stepsModuleScopeSwitcherSemantics => 'Schrittansicht wechseln';

  @override
  String get stepsModuleDay => 'Tag';

  @override
  String get stepsModuleWeek => 'Woche';

  @override
  String get stepsModuleMonth => 'Monat';

  @override
  String get stepsModuleHourlyTimeline => 'Stündlicher Verlauf';

  @override
  String get stepsModuleTotal => 'Gesamt';

  @override
  String get stepsModuleActiveHours => 'Aktive Stunden';

  @override
  String get stepsModulePeakHour => 'Aktivste Stunde';

  @override
  String get stepsModuleAvgPerDay => 'Durchschnitt / Tag';

  @override
  String get stepsModuleGoalHit => 'Ziel erreicht';

  @override
  String get stepsModuleGoalDays => 'Tage am Ziel';

  @override
  String get diarySyncingSteps => 'Schritte werden synchronisiert...';

  @override
  String get diaryLoadingSleep => 'Schlaf wird geladen...';

  @override
  String get unit_milligrams => 'mg';

  @override
  String get scannerPermissionRequired =>
      'Kamerazugriff wird benötigt, um Barcodes zu scannen.';

  @override
  String get scannerPermissionPermanentlyDenied =>
      'Der Kamerazugriff wurde dauerhaft verweigert. Bitte aktiviere ihn in den Einstellungen, um Barcodes zu scannen.';

  @override
  String get scannerOpenSettings => 'Einstellungen öffnen';

  @override
  String get scannerGrantPermission => 'Weiter';

  @override
  String get scannerAlignInstruction =>
      'Barcode horizontal an der roten Laserlinie ausrichten';

  @override
  String get scannerToggleFlash => 'Blitz ein-/ausschalten';

  @override
  String get about_train_libre => 'Über Train Libre';

  @override
  String get legal_notice => 'Impressum';

  @override
  String get privacy_policy => 'Datenschutzerklärung';

  @override
  String get terms_of_service => 'Nutzungsbedingungen';

  @override
  String get view_in_browser => 'Im Browser ansehen';

  @override
  String get legal_document_version => 'Version';

  @override
  String get legal_document_last_updated => 'Letzte Aktualisierung';

  @override
  String get used_libraries => 'Verwendete Bibliotheken';

  @override
  String get licensing_info => 'Lizenz-Informationen';

  @override
  String get project_website => 'Projekt-Website';

  @override
  String get github_repository => 'GitHub Repository';

  @override
  String get appleHealthOnboardingPermissions =>
      'Wähle die Funktionen aus. Apple Health fragt anschließend gemeinsam nach den nötigen Berechtigungen. Importierte Daten können in Backups enthalten sein oder bei Nutzung der KI mit ihr geteilt werden. Du kannst den Zugriff in den Geräteeinstellungen ändern.';

  @override
  String get health_permission_dialog_title =>
      'Gesundheitsdaten & Privatsphäre';

  @override
  String get health_permission_dialog_body =>
      'Train Libre nutzt Schrittdaten für Tages- und Wochenstatistiken. Importierte Daten können auch in Sicherungen enthalten sein oder bei Nutzung der KI-Funktion an diese weitergegeben werden. Verwalte den Gesundheitszugriff in den Geräteeinstellungen.';

  @override
  String get health_permission_continue => 'Fortfahren';

  @override
  String get health_permission_not_now => 'Jetzt nicht';

  @override
  String get welcome_privacy_title => 'Willkommen & Datenschutz';

  @override
  String get welcome_privacy_body =>
      'Um Workout-Tracking und Trainingsanalysen bereitzustellen, verarbeiten wir deine Fitness- und Aktivitätsdaten wie in unserer Datenschutzerklärung beschrieben.';

  @override
  String get i_agree_to_privacy_policy =>
      'Ich willige ausdrücklich in die Verarbeitung meiner Fitness- und Gesundheitsdaten für Workout-Tracking und Trainingsanalysen ein, wie in der Datenschutzerklärung beschrieben. Für Fragen zum Widerruf meiner Einwilligung wende ich mich an feedback@schotte.me.';

  @override
  String get i_agree_to_optional_telemetry =>
      '(Optional) Ich möchte pseudonymisierte Nutzungsstatistiken teilen. Ereignisse können technische Kennungen und Kennzahlen enthalten, die auch ohne Namen personenbezogen oder gesundheitsbezogen sein können.';

  @override
  String get welcome_back_updated_legal_title =>
      'Willkommen zurück & Aktualisierte Richtlinien';

  @override
  String legal_update_body(String version) {
    return 'Wir haben unsere Datenschutzerklärung und Nutzungsbedingungen aktualisiert (Version $version). Um Train Libre weiterhin zu nutzen, bestätige bitte die aktualisierten Datenschutz-Bestimmungen. Deine bisherigen Daten bleiben vollständig auf deinem Gerät erhalten.';
  }

  @override
  String i_agree_to_updated_privacy_policy(String version) {
    return 'Ich willige in die aktualisierte Datenschutzerklärung (v$version) und die Verarbeitung meiner Fitness- und Gesundheitsdaten ein.';
  }

  @override
  String get accept_and_continue => 'Akzeptieren & Weiter';

  @override
  String get by_tapping_accept_continue =>
      'Mit dem Tippen auf \"Akzeptieren & Weiter\" stimmst du den aktualisierten';

  @override
  String get acceptTermsPrompt => 'Ich akzeptiere die Nutzungsbedingungen';

  @override
  String get viewTermsInline => 'Nutzungsbedingungen';

  @override
  String get accept_and_get_started => 'Akzeptieren & Loslegen';

  @override
  String get by_tapping_accept =>
      'Mit dem Tippen auf \"Akzeptieren & Loslegen\" stimmst du unseren';

  @override
  String get and_acknowledge => 'zu und nimmst unsere';

  @override
  String get about_section => 'Über';

  @override
  String get legal_section => 'Rechtliches';

  @override
  String get aiSettingsInstructionTitle =>
      'Wie die KI-Funktionen funktionieren';

  @override
  String get aiSettingsInstructionBody =>
      'KI-Funktionen umfassen Chat und Mahlzeitenerkennung. Nachrichten, Bilder und Kontext werden an das verwendete Modell gesendet. Der Chat kann einen Ausweichanbieter nutzen. Gespeicherte Daten benötigen eine Freigabe, sofern die automatische Freigabe nicht aktiviert ist.';

  @override
  String get aiSettingsSetupGuideTitle => 'Einrichtungs-Anleitung';

  @override
  String get aiSettingsSetupGuideBody =>
      'Um diese Funktion zu nutzen, benötigst du einen API-Key von einem KI-Anbieter (z. B. Google Gemini, da hierfür aktuell ein kostenloser Key erhältlich ist).';

  @override
  String get aiSettingsGetApiKeyButton => 'Schritt-für-Schritt Anleitung';

  @override
  String get legal_document_version_value => '1.2';

  @override
  String get legal_document_last_updated_value => '20. Mai 2026';

  @override
  String get muscleChest => 'Brust';

  @override
  String get muscleBack => 'Rücken';

  @override
  String get muscleShoulders => 'Schultern';

  @override
  String get muscleBiceps => 'Bizeps';

  @override
  String get muscleTriceps => 'Trizeps';

  @override
  String get muscleQuads => 'Quadrizeps';

  @override
  String get muscleHamstrings => 'Oberschenkelrückseite';

  @override
  String get muscleLegs => 'Beine';

  @override
  String get muscleArms => 'Arme';

  @override
  String get muscleGlutes => 'Gesäß';

  @override
  String get muscleCalves => 'Waden';

  @override
  String get muscleLowerBack => 'Unterer Rücken';

  @override
  String get muscleAbs => 'Bauch';

  @override
  String get muscleAdductors => 'Adduktoren';

  @override
  String get muscleForearms => 'Unterarme';

  @override
  String get sleepDetailAnalysisHeader => 'Detail-Analyse';

  @override
  String get sleepMetricDurationLabel => 'Schlafdauer';

  @override
  String get sleepMetricContinuityLabel => 'Kontinuität (WASO/SE)';

  @override
  String get sleepMetricDepthLabel => 'Schlafphasen-Tiefe';

  @override
  String get sleepMetricTimingLabel => 'Zirkadianes Timing';

  @override
  String get sleepMetricRegularityLabel => 'Regelmäßigkeit';

  @override
  String get sleepBannerTstBottleneck =>
      'Abzug für Schlafdauer active: Dein Gesamtschlafvolumen lag unter dem regenerativen Optimum von 6.5 Stunden, was den anabolen Hormonausstoß einschränkt.';

  @override
  String get sleepBannerRemBottleneck =>
      'Abzug für REM-Phasen-Mangel: Dein REM-Schlaf lag unter 60 Minuten. Dies beeinträchtigt die neuronale Erholung und mentale Frische.';

  @override
  String get sleepBannerN3Bottleneck =>
      'Abzug für Tiefschlaf-Mangel: Kritischer Mangel an N3-Tiefschlaf (<70 Min). Die physische Muskelgewebe-Reparatur ist suboptimal.';

  @override
  String get sleepBannerTimingBottleneck =>
      'Abzug für zirkadiane Phasenverschiebung: Deine Schlafmitte lag nach 05:30 Uhr morgens. Schlaf gegen die innere Uhr vermindert die Schlafqualität und Insulinsensitivität.';

  @override
  String get sleepBannerDefaultPenalty =>
      'Klinische Schutzbremse aktiv: Dein Schlafvolumen war suboptimal (<6h) oder das zirkadiane Timing (Einschlafzeitpunkt) war stark verschoben. Der Gesamtwert wurde limitiert.';

  @override
  String get infoTdeeTitle => 'Adaptiver Kalorien- & TDEE-Schätzer';

  @override
  String get infoTdeeExplanation =>
      'Schätzt deine täglichen Erhaltungskalorien (TDEE) basierend auf deinem Profil, deinen protokollierten Mahlzeiten und deinen Körpergewichtsänderungen.';

  @override
  String get infoTdeeKeyPoints =>
      '• Nutzt deine letzten 14 Tage mit Gewichts- und Intake-Logs zur Schätzung des Erhaltungsbedarfs.\n• Behandelt frühe Gewichtsschwankungen nach einem Phasenwechsel als zusätzliche Unsicherheit.\n• Nutzt eine separate begrenzte Anpassung, wenn deine Rate dauerhaft vom Ziel abweicht.';

  @override
  String get infoTdeeTechnicalTitle => 'Bayes-Filter & metabolisches Smoothing';

  @override
  String get infoTdeeTechnicalExplanation =>
      'Train Libre schätzt den Erhaltungsbedarf mit einem rekursiven Kalman-Filter als dynamischen verborgenen Zustand. Wöchentliche Prozessunsicherheit lässt die Schätzung realen Stoffwechseländerungen folgen, während Beobachtungsunsicherheit Reaktionen auf Wassergewicht und unvollständige Logs begrenzt. Nach zwei gleichgerichteten Ratenabweichungen kann ein separater gedeckelter Regler das Kalorienziel anpassen, ohne die Erhaltungsschätzung zu verändern.';

  @override
  String get infoRecoveryTitle => 'Muskelregenerations-Rechner';

  @override
  String get infoRecoveryExplanation =>
      'Schätzt die muskelspezifische Bereitschaft und deine Regenerationskurven basierend auf deinem Trainingsvolumen, der Intensität und der Nähe zum Muskelversagen.';

  @override
  String get infoRecoveryKeyPoints =>
      '• Berücksichtigt überlappende Muskelbelastungen (z. B. wird Bankdrücken der Brust, dem Trizeps und der vorderen Schulter angerechnet).\n• Skaliert die Regenerationsgeschwindigkeit basierend auf RIR/RPE und verlängert das Fenster bei Sätzen bis zum Muskelversagen.\n• Kalibriert die Basis-Erholungszeit je nach Größe der Muskelgruppe.';

  @override
  String get infoRecoveryTechnicalTitle =>
      'Equivalent Set Fatigue & Piecewise Decay Model';

  @override
  String get infoRecoveryTechnicalExplanation =>
      'Berechnet die dynamische Muskelbereitschaft über nicht-lineare Abklingskurven. Das Volumen-Tracking ordnet Sätze automatisch primären und sekundären Zielmuskeln zu, wodurch die Belastung bei Verbundübungen auf synergistische Fasern verteilt wird. Die Erholungsgeschwindigkeit skaliert basierend auf der Nähe zum Muskelversagen (RIR) und verhängt eine strikte Verlängerung für Sätze bis zum absoluten Versagen.';

  @override
  String get infoScientificReferencesButton =>
      'Wissenschaftliche Referenzen & Quellen ansehen';

  @override
  String get infoScientificDisclaimer =>
      'Diese Funktion basiert auf etablierter sportwissenschaftlicher und metabolischer Fachliteratur. Die vollständige Liste der begutachteten Quellen ist auf unserer Website verfügbar.';

  @override
  String get infoAiMealTitle => 'KI-Mahlzeitenerkennung Hub';

  @override
  String get infoAiMealExplanation =>
      'Im Katalogmodus werden KI-Vorschläge mit lokalen Lebensmitteldaten abgeglichen. Im direkten Schätzmodus kann die KI Nährwerte schätzen. Prüfe die Ergebnisse vor dem Speichern.';

  @override
  String get infoAiMealKeyPoints =>
      'Im Katalogmodus werden KI-Vorschläge mit lokalen Lebensmitteldaten abgeglichen. Im direkten Schätzmodus kann die KI Nährwerte schätzen. Prüfe die Ergebnisse vor dem Speichern.';

  @override
  String get infoAiMealTechnicalTitle =>
      'Hybrid BYOK KI & Jaro-Winkler-Matching';

  @override
  String get infoAiMealTechnicalExplanation =>
      'Im Katalogmodus werden KI-Vorschläge mit lokalen Lebensmitteldaten abgeglichen. Im direkten Schätzmodus kann die KI Nährwerte schätzen. Prüfe die Ergebnisse vor dem Speichern.';

  @override
  String get infoSleepTitle => 'Schlafscore';

  @override
  String get infoSleepExplanation =>
      'Eine Schätzung anhand der verfügbaren Daten.';

  @override
  String get infoSleepKeyPoints =>
      'Dauer, Kontinuität, Tiefschlaf, REM und Regelmäßigkeit fließen ein.\nFehlende Beiträge werden ausgelassen.\nSchlafphasen sind ungenaue Schätzungen.';

  @override
  String get infoSleepTechnicalTitle => 'So wird gerechnet';

  @override
  String get infoSleepTechnicalExplanation =>
      'Dauer 45 %, Kontinuität 25 %, Tiefschlaf 10 %, REM 10 %, Regelmäßigkeit 10 %. Kurze Dauer kann den Gesamtscore begrenzen. Kein klinischer Messwert.';

  @override
  String get tdeeRecalculationNotificationTitle =>
      'TDEE-Berechnung abgeschlossen';

  @override
  String tdeeRecalculationNotificationBody(
    int calories,
    int protein,
    int carbs,
    int fat,
  ) {
    return 'Neue Zielwerte: $calories kcal | ${protein}g Protein | ${carbs}g Kohlenhydrate | ${fat}g Fett';
  }

  @override
  String recommendationBannerText(String delta) {
    return 'Neue Zielwerte verfügbar ($delta kcal).';
  }

  @override
  String get recommendationBannerApply => 'Anwenden';

  @override
  String get cancelingAndRollingBack => 'Abbrechen, sicheres Zurückrollen...';

  @override
  String get sleepSyncTitle => 'Schlafdaten synchronisieren...';

  @override
  String get backupExportTitle => 'Backup exportieren...';

  @override
  String get backupImportTitle => 'Backup importieren...';

  @override
  String progressImportingNight(int index, int total) {
    return 'Importiere Nacht $index/$total...';
  }

  @override
  String progressExportingTable(String table) {
    return 'Exportiere $table...';
  }

  @override
  String progressImportingTable(String table) {
    return 'Stelle $table wieder her...';
  }

  @override
  String get shareDailyLogTitle => 'Tagesprotokoll';

  @override
  String get shareSleepStartTime => 'Einschlafzeit';

  @override
  String get shareSleepEndTime => 'Aufwachzeit';

  @override
  String get shareSleepDeep => 'Tiefschlaf';

  @override
  String get shareSleepLight => 'Leichtschlaf';

  @override
  String get shareSleepRem => 'REM-Schlaf';

  @override
  String get shareSleepAwake => 'Wach/Unterbrechungen';

  @override
  String get shareTotalWater => 'Flüssigkeitszufuhr gesamt';

  @override
  String get shareNutritionSummary => 'Ernährungszusammenfassung';

  @override
  String get shareSleepEfficiency => 'Effizienz';

  @override
  String get shareSleepRestingHeartRate => 'Ruhepuls';

  @override
  String get shareAsTextOrCopy => 'Als Text teilen / kopieren';

  @override
  String get editExercise => 'Übung bearbeiten';

  @override
  String exerciseCopyCreated(String exerciseName) {
    return 'Kopie von \'$exerciseName\' wurde erstellt.';
  }

  @override
  String get copySystemExerciseTitle => 'System-Übung kopieren';

  @override
  String get copySystemExerciseBody =>
      'Diese Übung ist vom System bereitgestellt und kann nicht direkt bearbeitet werden. Möchtest du eine Kopie erstellen, um sie anzupassen?';

  @override
  String get createCopyAndEdit => 'Kopie erstellen & bearbeiten';

  @override
  String get profileEdit => 'Profil bearbeiten';

  @override
  String get selectBirthday => 'Geburtsdatum wählen';

  @override
  String get exerciseNoteTitle => 'Übungsnotiz';

  @override
  String get exerciseNoteHint => 'Notizen oder Hinweise eingeben...';

  @override
  String get editExerciseNotes => 'Notiz hinzufügen/bearbeiten';

  @override
  String get workoutNoteAddHint => 'Notiz hier hinzufügen...';

  @override
  String get noteTypeTitle => 'Notiztyp';

  @override
  String get pinnedExerciseNoteTitle => 'Gepinnte Übungsnotiz';

  @override
  String get pinnedExerciseNoteDescription =>
      'Wird bei jeder Anmeldung dieser Übung vorausgefüllt.';

  @override
  String get pinnedRoutineNoteTitle => 'Gepinnte Routine-Notiz';

  @override
  String get pinnedRoutineNoteDescription =>
      'Wird nur für diese Übung in dieser Routine vorausgefüllt.';

  @override
  String get workoutExerciseNotesLimit =>
      'Die Notizen für diese Übung sind zu lang. Kürze eine Notiz und versuche es erneut.';

  @override
  String get workoutExerciseNoteTitle => 'Workout-Notiz';

  @override
  String get workoutExerciseNoteDescription =>
      'Gilt nur für diese Übung in diesem Workout.';

  @override
  String get deleteNoteTooltip => 'Notiz löschen';

  @override
  String get emptyStateAddFirstExerciseSubtitle =>
      'Füge eine Übung hinzu, um mit dem Protokollieren zu beginnen.';

  @override
  String get syncRoutineTitle => 'Routine aktualisieren?';

  @override
  String get syncRoutineSubtitle =>
      'Struktur- oder Reihenfolgeänderungen erkannt.';

  @override
  String syncRoutineBody(String routineName) {
    return 'Möchtest du die Routine \'$routineName\' mit den aktuellen Workout-Daten (Übungen, Reihenfolge, Sätze) aktualisieren?';
  }

  @override
  String get discard => 'Verwerfen';

  @override
  String get updateNow => 'Jetzt aktualisieren';

  @override
  String get syncRoutineSuccess => 'Routine erfolgreich aktualisiert!';

  @override
  String syncRoutineError(String error) {
    return 'Fehler beim Aktualisieren der Routine: $error';
  }

  @override
  String createRoutineError(String error) {
    return 'Fehler beim Erstellen der Routine: $error';
  }

  @override
  String nutritionPerQuantity(String quantity) {
    return 'Nährwerte pro ${quantity}g';
  }

  @override
  String get settingsLocalModelName => 'Lokaler Modellname';

  @override
  String get settingsCustomBaseUrl => 'Benutzerdefinierte Basis-URL';

  @override
  String get settingsCustomModelName => 'Benutzerdefinierter Modellname';

  @override
  String get settingsAiFoodNameLanguage => 'Sprache für KI-Lebensmittelnamen';

  @override
  String get settingsRequestTimeout => 'Anforderungs-Timeout';

  @override
  String settingsSeconds(int seconds) {
    return '$seconds Sekunden';
  }

  @override
  String get semanticsApplyRecommendation => 'Empfehlung anwenden';

  @override
  String get semanticsDismissBanner => 'Banner schließen';

  @override
  String get importedWorkout => 'Importiertes Workout';

  @override
  String get unknownExercise => 'Unbekannte Übung';

  @override
  String get devExportBaseDb => 'Basis-DB exportieren';

  @override
  String get initCheckingExercises => 'Prüfe Übungen...';

  @override
  String get initLoadingRemoteManifest => 'Remote-Manifest wird geladen...';

  @override
  String get initExercisesUpToDate => 'Übungen aktuell';

  @override
  String get initNoDownloadRequired => 'Kein Remote-Download erforderlich.';

  @override
  String get initLoadingExercises => 'Lade Übungen...';

  @override
  String initDownloadingRemoteCatalog(String version) {
    return 'Remote-Übungskatalog $version wird heruntergeladen.';
  }

  @override
  String get initPreparingImport =>
      'Download wird für den Import vorbereitet...';

  @override
  String get initExercisesReady => 'Übungen bereit';

  @override
  String initImportingRemoteCatalog(String version) {
    return 'Remote-Übungskatalog $version wird importiert.';
  }

  @override
  String initCheckingProductDatabase(String country) {
    return 'Prüfe Produktdatenbank ($country)...';
  }

  @override
  String get initProductDatabaseUpToDate => 'Produktdatenbank aktuell';

  @override
  String get initLoadingProductDatabase => 'Lade Produktdatenbank...';

  @override
  String initDownloadingProductBundle(String version) {
    return 'Remote-Produkt-Bundle $version wird heruntergeladen.';
  }

  @override
  String get initProductDatabaseReady => 'Produktdatenbank bereit';

  @override
  String initImportingProductBundle(String version) {
    return 'Remote-Produkt-Bundle $version wird importiert.';
  }

  @override
  String get initNoOffBundle =>
      'Kein OFF-Bundle/Remote verfügbar. Vorhandene lokale OFF-Daten bleiben unverändert.';

  @override
  String initEntriesProgress(String processed, String totalCount) {
    return '$processed / $totalCount Einträge';
  }

  @override
  String initUpdateTask(String task) {
    return 'Update $task';
  }

  @override
  String initCheckingTask(String task) {
    return 'Prüfe $task...';
  }

  @override
  String initTaskUpToDate(String task) {
    return '$task aktuell';
  }

  @override
  String get initInitializing => 'Initialisiere...';

  @override
  String get initPreparation => 'Vorbereitung...';

  @override
  String get initReady => 'Bereit';

  @override
  String yearsOld(int age) {
    return '$age Jahre alt';
  }

  @override
  String get customFoodsTitle => 'Eigene Lebensmittel';

  @override
  String get deleteFoodConfirmTitle => 'Lebensmittel löschen';

  @override
  String get deleteFoodConfirmBody =>
      'Bist du sicher, dass du dieses eigene Lebensmittel löschen möchtest? Historische Einträge bleiben erhalten.';

  @override
  String get foodItemDeleted => 'Lebensmittel gelöscht';

  @override
  String get copySystemFoodTitle => 'System-Lebensmittel kopieren';

  @override
  String get copySystemFoodBody =>
      'System-Lebensmittel können nicht direkt bearbeitet werden. Möchtest du eine eigene Kopie erstellen und bearbeiten?';

  @override
  String foodCopyCreated(String name) {
    return 'Kopie erstellt: $name';
  }

  @override
  String get nutritionPer100g => 'Nährwerte pro 100g';

  @override
  String nutritionPerPortion(int grams) {
    return 'Nährwerte pro Portion (${grams}g)';
  }

  @override
  String get workoutConflictTitle => 'Laufendes Training';

  @override
  String get workoutConflictContent =>
      'Du hast bereits ein aktives Training. Möchtest du dieses fortsetzen oder verwerfen, um ein neues zu starten?';

  @override
  String get resumeWorkoutButton => 'Training fortsetzen';

  @override
  String get discardAndStartButton => 'Verwerfen & neu starten';

  @override
  String get profileTapToSetUp => 'Tippen zum Einrichten';

  @override
  String get customLabel => 'Eigene';

  @override
  String get noData => 'Keine Daten';

  @override
  String get languageAuto => 'Automatisch';

  @override
  String aiValidationCostEstimation(num tokenCount) {
    return 'Kosten: ~$tokenCount Tokens';
  }

  @override
  String showAllWithCount(num count) {
    return 'Alle anzeigen ($count)';
  }

  @override
  String repsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wdh.',
      one: '1 Wdh.',
    );
    return '$_temp0';
  }

  @override
  String get offDownloadTitle => 'Datenbank-Kataloge herunterladen';

  @override
  String get offDownloadBody =>
      'Lade die lokalen Kataloge herunter, um Basis-Lebensmittel, verpackte Produkte, Barcodes, Übungen und KI-Mahlzeitenerkennung offline zu nutzen. Der BLS-4.0-Zutatenkatalog ist etwa 25,6 MB groß; Produkt- und Übungskataloge werden separat geladen.';

  @override
  String get offDownloadConfirm => 'Jetzt herunterladen';

  @override
  String get offDownloadCancel => 'Später';

  @override
  String get offDownloadCTA => 'Datenbank herunterladen';

  @override
  String get offPlaceholderText =>
      'Für Ernährungsfunktionen ist die lokale Produktdatenbank erforderlich.';

  @override
  String get backupImportLockedTitle => 'Datenbank-Katalog erforderlich';

  @override
  String get backupImportLockedBody =>
      'Vor dem Importieren eines Backups müssen sowohl der Übungskatalog als auch der Lebensmittelkatalog vollständig heruntergeladen und initialisiert sein, um Dateninkonsistenzen zu vermeiden. Bitte laden Sie zuerst die erforderlichen Datenbanken herunter.';

  @override
  String get wgerPlaceholderText =>
      'Der Übungskatalog erfordert das Herunterladen der lokalen Übungsdatenbank.';

  @override
  String get onboardingRegionTitle => 'Region auswählen';

  @override
  String get onboardingRegionExplanation =>
      'Wähle das Land aus, in dem du deine Lebensmittel kaufst. Dies stellt sicher, dass wir die richtige Open Food Facts-Datenbank für deine lokalen Produkte herunterladen.';

  @override
  String get onboardingRegionSettingsHint =>
      'Du kannst dies später jederzeit unter Einstellungen → Ernährung → Datenbank-Region ändern.';

  @override
  String get clearSearch => 'Suche leeren';

  @override
  String rollingDaysLabel(int days) {
    return 'Letzte $days Tage (rollierend)';
  }

  @override
  String get muscleTraps => 'Nacken';

  @override
  String get muscleObliques => 'Seitliche Bauchmuskeln';

  @override
  String get icloudSyncErrorTitle => 'iCloud-Synchronisierung fehlgeschlagen';

  @override
  String get icloudSyncErrorHelp =>
      'Bitte stelle sicher, dass iCloud Drive in den iOS-Systemeinstellungen unter Einstellungen -> [Dein Name] -> iCloud -> iCloud Drive aktiviert ist.';

  @override
  String get icloudSyncErrorCopyLog => 'Technisches Fehlerprotokoll kopieren';

  @override
  String get icloudSyncErrorClose => 'Schließen';

  @override
  String get icloudSyncErrorCopied =>
      'Fehlerprotokoll in die Zwischenablage kopiert!';

  @override
  String icloudLastSynced(String date) {
    return 'Letztes Backup: $date';
  }

  @override
  String get icloudNeverSynced => 'Noch nie synchronisiert';

  @override
  String get emptyStateDiaryColdStartTitle => 'Willkommen im Tagebuch!';

  @override
  String get emptyStateDiaryColdStartSubtitle =>
      'Hier behältst du den Überblick über deine Ernährung und Flüssigkeitszufuhr.';

  @override
  String get emptyStateActiveGapOverlay =>
      'Keine Daten für diesen Zeitraum verfügbar';

  @override
  String get emptyStateDiaryColdStartCallToAction =>
      'Trage hier deinen ersten Eintrag ein';

  @override
  String get statisticsColdStartTitle => 'Willkommen in deinen Statistiken!';

  @override
  String get statisticsColdStartSubtitle =>
      'Hier wird dein Fortschritt visualisiert, sobald du deine ersten Workouts, Mahlzeiten oder Schritte und Schlaf trackst.';

  @override
  String get statisticsActiveGapTitle => 'Keine Daten verfügbar';

  @override
  String get reviewPromptTitle => 'Gefällt dir Train Libre?';

  @override
  String get reviewPromptSubtitle =>
      'Dein Feedback hilft uns sehr, die App ohne Werbung oder Tracker weiterzuverbessern.';

  @override
  String get reviewPromptYes => 'Ja, gefällt mir';

  @override
  String get reviewPromptNo => 'Nein, nicht wirklich';

  @override
  String get reviewPromptLater => 'Erinnere mich später';

  @override
  String get updateAvailableTitle => 'Update verfügbar';

  @override
  String get statusReady => 'Bereit';

  @override
  String get statusRequired => 'Erforderlich';

  @override
  String get updatesAvailableBody =>
      'Neue Updates für deine lokalen Kataloge sind verfügbar. Möchtest du sie jetzt aktualisieren?';

  @override
  String get exerciseCatalogWger => 'Übungskatalog (OpenExerciseDB)';

  @override
  String get nutritionCatalogOff => 'Nährwertkatalog (OFF)';

  @override
  String get workoutImportZeroNew =>
      '0 neue Workouts importiert (alle existierten bereits).';

  @override
  String get telemetryDeleteDialogTitle => 'Telemetrie-Daten löschen?';

  @override
  String get telemetryDeleteDialogBody =>
      'Train Libre versucht, lokale Telemetriekennungen und Zähler zurückzusetzen und eine Löschanfrage an PostHog zu senden. Die Anfrage kann fehlschlagen, bestätigt keine serverseitige Löschung und erfasst möglicherweise frühere Kennungen oder Backups nicht.';

  @override
  String get telemetryDeleteConfirmButton => 'Daten jetzt löschen';

  @override
  String get telemetryConsentTitle => 'Train Libre verbessern?';

  @override
  String get telemetryConsentBody =>
      'Train Libre wird von einem einzelnen Entwickler unabhängig gebaut, ohne Benutzerkonten und ohne Werbung. Wenn du möchtest, kannst du pseudonymisierte Nutzungsstatistiken teilen. Sie helfen mir zu verstehen, welche Funktionen genutzt werden und wo die App verbessert werden kann.';

  @override
  String get telemetryConsentPointAnonymous =>
      'Pseudonymisiert: Ereignisse können technische Kennungen, App- und Gerätekontext, Bildschirm- und Funktionsnutzung, genaue Trainingszähler und -dauer, Ernährungseintragszähler, den Status von KI-Anfragen sowie Kennzahlen aus Ernährungs- oder Gewichtsbereichen enthalten. Auch ohne Namen können diese Daten personenbezogen oder gesundheitsbezogen sein.';

  @override
  String get telemetryConsentPointNotSold =>
      'Keine Werbung in der App: Train Libre zeigt keine Werbung. Nutzungsereignisse werden für App-Statistiken übermittelt; Verarbeitung und Hosting hängen von der Dienstkonfiguration ab.';

  @override
  String get telemetryConsentPointRevocable =>
      'Freiwillig: Künftige Übermittlungen kannst du in den Einstellungen ausschalten. Die Löschfunktion setzt lokale Kennungen und Zähler zurück und versucht eine Löschanfrage; sie bestätigt keine serverseitige Löschung.';

  @override
  String get telemetryConsentAccept => 'Ja, Nutzungsdaten teilen';

  @override
  String get telemetryConsentDecline => 'Nein, danke';

  @override
  String get settingsTelemetryToggleTitle =>
      'Pseudonymisierte Nutzungsstatistiken teilen';

  @override
  String get settingsTelemetryToggleSubtitle =>
      'Optionale Nutzungsstatistiken können technische Kennungen und Kennzahlen enthalten, die auch ohne Namen personenbezogen oder gesundheitsbezogen sein können.';

  @override
  String get settingsTelemetryDeleteTitle => 'Telemetrie-Daten löschen';

  @override
  String get settingsTelemetryDeleteSubtitle =>
      'Setzt lokale Kennungen zurück und versucht eine Löschanfrage; eine serverseitige Löschung wird nicht bestätigt.';

  @override
  String liveActivitySetPosition(int index, int total) {
    return 'Satz $index von $total';
  }

  @override
  String get liveActivityOverdueLabel => 'überfällig seit';

  @override
  String get liveActivityRirLabel => 'RIR';

  @override
  String get liveActivityRpeLabel => 'RPE';

  @override
  String get liveActivityAddExercise => 'Übung hinzufügen';

  @override
  String get liveActivityOpenApp => 'App öffnen';

  @override
  String get unit_pounds => 'lbs';

  @override
  String get unit_kilometers => 'km';

  @override
  String get unit_miles => 'mi';

  @override
  String get liveActivitySkipShort => 'Skip';

  @override
  String get whatsNewTitle => 'Was ist neu';

  @override
  String get whatsNewSubtitle =>
      'Das hat sich seit deinem letzten Update geändert.';

  @override
  String whatsNewVersionHeader(String version) {
    return 'Version $version';
  }

  @override
  String get whatsNewCta => 'Los geht\'s';

  @override
  String get whatsNewAboutRow => 'Was ist neu';

  @override
  String get whatsNewAboutRowSubtitle =>
      'Highlights dieser und früherer Versionen';

  @override
  String get mealAnalysisPreparing => 'Aufnahme wird vorbereitet';

  @override
  String get mealAnalysisAnalyzing => 'Mahlzeit wird analysiert';

  @override
  String get mealAnalysisMatching => 'Zutaten werden abgeglichen';

  @override
  String get mealAnalysisRepairing => 'Ergebnis wird verbessert';

  @override
  String get mealAnalysisFailed => 'Das hat nicht geklappt';

  @override
  String get mealAnalysisProcessingTag => 'AI VISION PROCESSING';

  @override
  String get aiScannerTitle => 'KI-Scanner';

  @override
  String get aiCaptureAnalyzing => 'Analysiere…';

  @override
  String aiCaptureAnalyzeMeal(int count) {
    return 'Mahlzeit analysieren ($count)';
  }

  @override
  String get aiCaptureAnalyzeText => 'Text analysieren';

  @override
  String get aiCaptureDescribeHint =>
      'Mahlzeit beschreiben (z. B. 2 Eier mit Toast)…';

  @override
  String get aiCaptureBarcodeDetected => 'Barcode erkannt';

  @override
  String get aiCaptureLogBarcode => 'Loggen';

  @override
  String aiCaptureBarcodeFallback(String code) {
    return 'Barcode $code';
  }

  @override
  String get aiCaptureMoveCloser => 'Etwas näher herangehen';

  @override
  String get aiCaptureMoveAway => 'Etwas weiter weg gehen';

  @override
  String get aiCaptureOpenSettings => 'Einstellungen öffnen';

  @override
  String get voiceDictationTitle => 'Mahlzeit diktieren';

  @override
  String get voiceHoldToTalk => 'Zum Sprechen gedrückt halten';

  @override
  String get voiceSpeakNow => 'Sprich jetzt — loslassen zum Beenden';

  @override
  String get voiceExampleStandalone =>
      'z. B. „Ein Teller Gemüsedöner mit Fladenbrot und Knoblauchsauce“';

  @override
  String get voiceExampleWithPhoto =>
      'Ergänze, was das Foto nicht zeigt — z. B. „in zwei Esslöffeln Olivenöl gebraten“';

  @override
  String get voiceNetworkNotice =>
      'Dieses Gerät erkennt Sprache nicht lokal. Die Aufnahme wird zur Umwandlung an die Spracherkennung des Systems gesendet.';

  @override
  String get voiceTapToRecord => 'Zum Aufnehmen tippen';

  @override
  String get voiceTapToFinish => 'Hört zu — zum Beenden tippen';

  @override
  String get aiChatAddImage => 'Bild hinzufügen';

  @override
  String get aiChatTakePhoto => 'Foto aufnehmen';

  @override
  String get aiChatChoosePhoto => 'Aus Galerie auswählen';

  @override
  String get aiChatRemoveImage => 'Bild entfernen';

  @override
  String get aiChatCameraUnavailable =>
      'Die Kamera ist auf diesem Gerät nicht verfügbar.';

  @override
  String get aiChatCameraPermission =>
      'Erlaube den Kamerazugriff, um ein Foto aufzunehmen.';

  @override
  String get aiChatCapture => 'Foto aufnehmen';

  @override
  String get aiChatCameraOptions => 'Kameraoptionen';

  @override
  String get aiChatFlash => 'Blitz';

  @override
  String get aiChatSwitchCamera => 'Kamera wechseln';

  @override
  String get aiChatImageLimit => 'Du kannst bis zu 4 Bilder anhängen.';

  @override
  String get aiChatImageQuestion =>
      'Wenn das Bild Essen oder Getränke zeigt, schätze bitte die Nährwerte und bereite einen passenden Tagebucheintrag zur Überprüfung vor. Falls nicht, beschreibe kurz, was auf dem Bild zu sehen ist.';

  @override
  String get aiChatImageUnsupported =>
      'Das ausgewählte KI-Modell unterstützt keine Bilder. Dein Entwurf bleibt im Eingabefeld.';

  @override
  String get voiceStarting => 'Einen Moment…';

  @override
  String get voiceTidyingUp => 'Text wird aufgeräumt…';

  @override
  String get voiceNothingHeard =>
      'Nichts erkannt. Versuch es noch einmal oder tippe den Text.';

  @override
  String get voiceLanguage => 'Sprache';

  @override
  String get voiceLanguageTitle => 'Diktiersprache';

  @override
  String get voiceLanguageSystem => 'Wie das Gerät';

  @override
  String get voiceLanguageHint =>
      'Wähle die Sprache, die du sprichst — nicht die der App.';

  @override
  String get voiceCleanedNotice => 'Füllwörter entfernt';

  @override
  String get voiceRetake => 'Neu aufnehmen';

  @override
  String voiceTidiedIn(String seconds) {
    return 'Von der KI aufbereitet in $seconds s';
  }

  @override
  String get aiDepthImageTitle => 'Tiefenkarte mitsenden';

  @override
  String get aiDepthImageSubtitle =>
      'Hängt das Falschfarben-Relief der Mahlzeit als zweites Bild an, damit das Modell auch die Höhe beurteilen kann, nicht nur den Umriss. Kostet ein zusätzliches Bild pro Analyse.';

  @override
  String get aiVoiceTidyTitle => 'Diktat per KI aufbereiten';

  @override
  String get aiVoiceTidySubtitle =>
      'Nach dem Sprechen wird der Text korrigiert und in Stichpunkte zerlegt. Kostet eine Anfrage und ein paar Sekunden.';

  @override
  String get voicePermissionTitle => 'Mikrofon und Spracherkennung';

  @override
  String get voicePermissionBody =>
      'Zum Diktieren einer Mahlzeit braucht Train Libre das Mikrofon, solange du aufnimmst, und die Spracherkennung, um das Gesagte in Text umzuwandeln. Die Erkennung läuft auf deinem Gerät, wann immer das möglich ist. Es wird nichts aufgezeichnet oder aufbewahrt.';

  @override
  String get voicePermissionContinue => 'Weiter';

  @override
  String get voiceApplyText => 'Text übernehmen';

  @override
  String get voiceTranscriptHint => 'Erkannter Text — hier korrigierbar';

  @override
  String get voiceUnavailablePermission =>
      'Ohne Mikrofon- und Spracherkennungsfreigabe geht das Diktat nicht. Du kannst den Text weiterhin eintippen.';

  @override
  String get voiceUnavailableUnsupported =>
      'Dieses Gerät bietet keine Spracherkennung an. Du kannst den Text eintippen.';

  @override
  String get voiceUnavailableFailed =>
      'Die Spracherkennung ließ sich nicht starten. Du kannst den Text eintippen.';

  @override
  String get mealFallbackTitle => 'Mahlzeit';

  @override
  String mealIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zutaten',
      one: '1 Zutat',
    );
    return '$_temp0';
  }

  @override
  String get mealDetailOptions => 'Optionen';

  @override
  String get mealDetailViewMode => 'Ansicht';

  @override
  String get mealDetailAddIngredient => 'Zutat hinzufügen';

  @override
  String get mealDetailSaveAsTemplate => 'Als Vorlage speichern';

  @override
  String get mealDetailSavedAsTemplate => 'Als Mahlzeiten-Vorlage gespeichert.';

  @override
  String get mealDetailChangeMealType => 'Mahlzeitentyp ändern';

  @override
  String get mealDetailSelectMealType => 'Mahlzeitentyp wählen';

  @override
  String get mealDetailAmountInGrams => 'Menge in Gramm';

  @override
  String get mealDetailApply => 'Übernehmen';

  @override
  String get mealDeleteQuestion => 'Was soll mit dieser Mahlzeit passieren?';

  @override
  String get mealDeleteUngroupTitle => 'Nur Gruppierung auflösen';

  @override
  String mealDeleteUngroupBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Foto und Gruppierung werden entfernt. Die $count Einträge bleiben einzeln im Tagebuch — deine Tageswerte ändern sich nicht.',
      one: 'Foto und Gruppierung werden entfernt. Der Eintrag bleibt einzeln im Tagebuch — deine Tageswerte ändern sich nicht.',
    );
    return '$_temp0';
  }

  @override
  String get mealDeleteAllTitle => 'Mahlzeit samt Einträgen löschen';

  @override
  String mealDeleteAllBody(int count, int kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Foto, Gruppierung und alle $count Einträge verschwinden aus dem Tagebuch. $kcal kcal werden von deinem Tag abgezogen.',
      one:
          'Foto, Gruppierung und der Eintrag verschwinden aus dem Tagebuch. $kcal kcal werden von deinem Tag abgezogen.',
    );
    return '$_temp0';
  }

  @override
  String get reanalysisTitle => 'Neues Ergebnis';

  @override
  String get reanalysisSubtitle => 'Du entscheidest, was gespeichert bleibt.';

  @override
  String get reanalysisPrevious => 'BISHER';

  @override
  String get reanalysisNew => 'NEU';

  @override
  String get reanalysisKeepPrevious => 'Bisheriges behalten';

  @override
  String get reanalysisApplyNew => 'Neues übernehmen';

  @override
  String get reanalysisDiffHint =>
      'Markiert = weicht vom gespeicherten Stand ab';

  @override
  String get aiReviewDiscardTitle => 'Mahlzeit verwerfen?';

  @override
  String get aiReviewDiscardBody =>
      'Die Analyse wurde nicht gespeichert und geht verloren.';

  @override
  String get aiLidarScaleTitle => 'LiDAR-Maßstab senden';

  @override
  String get aiLidarScaleSubtitle =>
      'Misst Abstand und Bildausschnitt in Zentimetern und gibt sie der KI mit. Ausschalten, um zu vergleichen, ob die Schätzung dadurch besser wird.';

  @override
  String get mealPhotoStorageSection => 'Mahlzeitenfotos (Speicher)';

  @override
  String get mealPhotoRetentionTitle => 'Aufbewahrungsdauer';

  @override
  String get mealPhotoRetentionBody =>
      'Fotos werden nach Ablauf der Frist automatisch gelöscht. Die Nährwerteinträge im Tagebuch bleiben erhalten.';

  @override
  String mealPhotoRetentionDays(int days) {
    return '$days Tage';
  }

  @override
  String get mealPhotoRetentionDefaultSuffix => '(Standard)';

  @override
  String get mealPhotoRetentionUnlimited => 'Unbegrenzt';

  @override
  String get mealPhotoRetentionSaved => 'Aufbewahrungsdauer gespeichert.';

  @override
  String get mealPhotoDeleteAll => 'Alle lokalen Fotos löschen';

  @override
  String get mealPhotoDeleteAllTitle => 'Alle Mahlzeitenfotos löschen?';

  @override
  String get mealPhotoDeleteAllBody =>
      'Nur die Bilddateien werden vom Gerät entfernt. Deine Einträge und Kalorien im Tagebuch bleiben vollständig erhalten.';

  @override
  String get mealPhotoDeleted => 'Fotos gelöscht.';

  @override
  String get speechSectionTitle => 'Spracheingabe & Diktat';

  @override
  String get speechOnDeviceActive => 'On-Device-Spracherkennung aktiv';

  @override
  String get speechOnDeviceBody =>
      'Gesprochene Mahlzeiten („2 Eier mit Toast und Kaffee“) werden direkt auf deinem Gerät in Text umgewandelt und bleiben privat.';

  @override
  String get aiCaptureTourStepShutterTitle => 'Mahlzeit fotografieren';

  @override
  String get aiCaptureTourStepShutterDesc =>
      'Nimm mit dem Auslöser bis zu 4 Fotos deiner Mahlzeit aus verschiedenen Winkeln auf. Bei unterstützten Geräten erfasst LiDAR automatisch Tiefendaten für noch präzisere Portionsschätzungen.';

  @override
  String get aiCaptureTourStepBarcodeTitle => 'Automatische Barcode-Erkennung';

  @override
  String get aiCaptureTourStepBarcodeDesc =>
      'Halte verpackte Lebensmittel vor die Kamera – der Barcode wird automatisch in Echtzeit erkannt. Über diesen Knopf kannst du den Scanner jederzeit ein- oder ausschalten.';

  @override
  String get aiCaptureTourBarcodeDemoProduct => 'Bio-Haferflocken 500g';

  @override
  String get aiCaptureTourBarcodeDemoHint =>
      'Jo, so sieht\'s aus, wenn du einen Barcode scannst!';

  @override
  String get aiCaptureTourStepGalleryTitle => 'Fotos aus der Mediathek';

  @override
  String get aiCaptureTourStepGalleryDesc =>
      'Bereits Fotos von deinem Essen gemacht? Wähle bis zu 4 Bilder direkt aus deiner Fotogalerie aus.';

  @override
  String get aiCaptureTourStepVoiceTitle => 'Sprachaufnahme & Diktat';

  @override
  String get aiCaptureTourStepVoiceDesc =>
      'Tippe aufs Mikrofon und nenne Zutaten und Mengen. Tippe auf Stopp, um den Text vor der Analyse zu prüfen.';

  @override
  String get aiCaptureTourStepTextTitle => 'Text & Notizen eingeben';

  @override
  String get aiCaptureTourStepTextDesc =>
      'Füge schriftliche Hinweise hinzu oder beschreibe deine Mahlzeit komplett per Text, falls du kein Foto machen möchtest.';

  @override
  String get aiCaptureTourStepAnalyzeTitle => 'Smarte KI-Analyse';

  @override
  String get aiCaptureTourStepAnalyzeDesc =>
      'Sobald ein Foto, Diktat oder Text vorhanden ist, erkennt die KI deine Lebensmittel, schätzt Gramm-Angaben und gleicht sie mit deinen Nährwerten ab.';

  @override
  String get aiCaptureTourReplayTooltip => 'Einführung ansehen';

  @override
  String get workoutPhotoAdd => 'Foto hinzufügen';

  @override
  String get workoutPhotoTake => 'Foto aufnehmen';

  @override
  String get workoutPhotoFromLibrary => 'Aus Mediathek wählen';

  @override
  String get workoutPhotoRemove => 'Foto entfernen';

  @override
  String get workoutPhotoRemoveConfirm =>
      'Möchtest du dieses Foto wirklich entfernen?';

  @override
  String get workoutPhotoLimitReached => 'Maximal 4 Fotos erreicht';

  @override
  String workoutPhotoPagination(int current, int total) {
    return '$current von $total';
  }

  @override
  String get catalogFilterTitle => 'Filter';

  @override
  String get catalogFilterBodyRegion => 'Körperregion';

  @override
  String get catalogFilterEquipment => 'Gerät';

  @override
  String get catalogFilterUsage => 'Einsatzzweck';

  @override
  String get catalogFilterReset => 'Zurücksetzen';

  @override
  String get catalogFilterCombineHint =>
      'Mehrere Angaben in einem Abschnitt erweitern die Treffer, Angaben in mehreren Abschnitten grenzen sie ein.';

  @override
  String get catalogFilterDifficulty => 'Schwierigkeit';

  @override
  String get catalogFilterMechanic => 'Mechanik';

  @override
  String get catalogFilterLaterality => 'Seiten';

  @override
  String get catalogFilterAlreadyDone => 'Bereits trainiert';

  @override
  String get catalogTrainedBadge => 'Trainiert';

  @override
  String get catalogLastTrainedToday => 'Heute trainiert';

  @override
  String get catalogLastTrainedYesterday => 'Gestern trainiert';

  @override
  String catalogLastTrainedDaysAgo(int days) {
    return 'Vor $days Tagen';
  }

  @override
  String catalogLastTrainedOn(String date) {
    return 'Zuletzt am $date';
  }

  @override
  String get noTrainedExercisesFound =>
      'Noch keine trainierten Übungen vorhanden.';

  @override
  String get exerciseDifficultyBeginner => 'Einsteiger';

  @override
  String get exerciseDifficultyIntermediate => 'Fortgeschritten';

  @override
  String get exerciseDifficultyAdvanced => 'Sehr fortgeschritten';

  @override
  String get exerciseMechanicCompound => 'Grundübung';

  @override
  String get exerciseMechanicIsolation => 'Isolation';

  @override
  String get exerciseLateralityBilateral => 'Beidseitig';

  @override
  String get exerciseLateralityUnilateral => 'Einseitig';

  @override
  String get exerciseLateralityAlternating => 'Im Wechsel';

  @override
  String get exerciseClassificationTitle => 'Klassifizierung';

  @override
  String get exerciseMovementPatternLabel => 'Bewegungsmuster';

  @override
  String get exerciseForceVectorLabel => 'Bewegungsrichtung';

  @override
  String get exerciseMechanicLabel => 'Übungsart';

  @override
  String get exerciseLateralityLabel => 'Ausführung';

  @override
  String get exerciseDifficultyLabel => 'Schwierigkeitsgrad';

  @override
  String get exerciseClassificationNotSpecified => 'Nicht festgelegt';

  @override
  String get exercisePatternOther => 'Andere';

  @override
  String get exerciseUsageWarmup => 'Aufwärmen';

  @override
  String get exerciseUsageActivation => 'Aktivierung';

  @override
  String get exerciseUsageMainLift => 'Hauptübung';

  @override
  String get exerciseUsageAccessory => 'Zusatzübung';

  @override
  String get exerciseUsageConditioning => 'Kondition';

  @override
  String get exerciseUsageFinisher => 'Abschluss';

  @override
  String get exerciseUsageCooldown => 'Abwärmen';

  @override
  String get exerciseUsagePrehab => 'Prävention';

  @override
  String get exerciseForcePush => 'Drücken';

  @override
  String get exerciseForcePull => 'Ziehen';

  @override
  String get exerciseForceStatic => 'Statisch';

  @override
  String get exercisePatternHorizontalPush => 'Horizontales Drücken';

  @override
  String get exercisePatternHorizontalPull => 'Horizontales Ziehen';

  @override
  String get exercisePatternVerticalPush => 'Vertikales Drücken';

  @override
  String get exercisePatternVerticalPull => 'Vertikales Ziehen';

  @override
  String get exercisePatternSquat => 'Kniebeuge';

  @override
  String get exercisePatternHinge => 'Hüftbeuge';

  @override
  String get exercisePatternLunge => 'Ausfallschritt';

  @override
  String get exercisePatternGait => 'Gehen und Laufen';

  @override
  String get exercisePatternCarry => 'Tragen';

  @override
  String get exercisePatternRotation => 'Rotation';

  @override
  String get exercisePatternAntiRotation => 'Anti-Rotation';

  @override
  String get exercisePatternAntiExtension => 'Anti-Extension';

  @override
  String get exercisePatternAntiFlexion => 'Anti-Flexion';

  @override
  String get exercisePatternAntiLateralFlexion => 'Anti-Seitneigung';

  @override
  String get exercisePatternSpinalFlexion => 'Rumpfbeugung';

  @override
  String get exercisePatternSpinalExtension => 'Rumpfstreckung';

  @override
  String get exercisePatternElbowFlexion => 'Ellbogenbeugung';

  @override
  String get exercisePatternElbowExtension => 'Ellbogenstreckung';

  @override
  String get exercisePatternShoulderFlexion => 'Schulterbeugung';

  @override
  String get exercisePatternShoulderAbduction => 'Schulterabduktion';

  @override
  String get exercisePatternScapularElevation => 'Schulterblattheben';

  @override
  String get exercisePatternHipExtension => 'Hüftstreckung';

  @override
  String get exercisePatternHipAbduction => 'Hüftabduktion';

  @override
  String get exercisePatternHipAdduction => 'Hüftadduktion';

  @override
  String get exercisePatternKneeFlexion => 'Kniebeugung';

  @override
  String get exercisePatternKneeExtension => 'Kniestreckung';

  @override
  String get exercisePatternPlantarFlexion => 'Plantarflexion';

  @override
  String get exercisePatternDorsiflexion => 'Dorsalextension';

  @override
  String get exercisePatternWristFlexion => 'Handgelenkbeugung';

  @override
  String get exercisePatternWristExtension => 'Handgelenkstreckung';

  @override
  String get settingsDeveloperTitle => 'Developer';

  @override
  String get settingsDeveloperSubtitle =>
      'Diagnose und experimentelle Optionen';

  @override
  String get developerLabExperienceSection => 'Erfahrungsstufe';

  @override
  String get developerLabExperienceLabel => 'Erfahrungsstufe';

  @override
  String get developerLabExperienceHint =>
      'Nur zum Testen — die Stufe wird im Onboarding noch nicht abgefragt.';

  @override
  String get experienceLevelBeginner => 'Anfänger';

  @override
  String get experienceLevelAdvanced => 'Fortgeschritten';

  @override
  String get experienceLevelPro => 'Profi';

  @override
  String get experienceLevelBeginnerDescription =>
      'Ideal für den Einstieg: Fokus auf das Wesentliche mit Gewicht und Wiederholungen. Muskeln nutzen einfache Alltagsbegriffe wie „Schulter“.';

  @override
  String get experienceLevelAdvancedDescription =>
      'Für Trainierende mit Routine: Detaillierte anatomische Bezeichnungen der Muskelpartien (z. B. vorderer, seitlicher und hinterer Deltamuskel).';

  @override
  String get experienceLevelProDescription =>
      'Für erfahrene Sportler mit guter Einschätzung der Anstrengung: ergänzt RPE und Cardio-Intensitätszonen.';

  @override
  String get diaryWeightLabel => 'Gewicht';

  @override
  String get diaryWeightPitch =>
      'Mit deinem Gewichtsverlauf wird deine Kalorienempfehlung genauer';

  @override
  String get diaryWeightStaleNudge =>
      'Länger nicht gewogen – regelmäßige Einträge halten deine Kalorienempfehlung genau';

  @override
  String get diaryWeightLog => 'Eintragen';

  @override
  String get diaryWeightLogLong => 'Gewicht eintragen';

  @override
  String diaryWeightDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'vor $days Tagen',
      one: 'vor 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get diaryWeightToday => 'heute';

  @override
  String get diaryWeightRange => 'Wert außerhalb des üblichen Bereichs';

  @override
  String get diaryWeightLoadError => 'Gewicht konnte nicht geladen werden.';

  @override
  String get diaryWeightSaveError =>
      'Gewicht konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get diaryWeightRetry => 'Erneut versuchen';

  @override
  String get settingsTrainingExperienceTitle => 'Trainingserfahrung';

  @override
  String get settingsTrainingExperienceSubtitle =>
      'Detailgrad der Begriffe und Intensitätsspalten';

  @override
  String get settingsTrainingProgressionTitle => 'Trainingsprogression';

  @override
  String get settingsTrainingProgressionSubtitle =>
      'Gewichtsvorschläge aus deiner Historie';

  @override
  String get progressionPromptTitle => 'Progressive Engine aktivieren?';

  @override
  String get progressionPromptDescription =>
      'Train Libre hat frühere Leistungen für dein Training gefunden. Die Progressive Engine kann dir automatisch das passende Gewicht für deinen nächsten Satz vorschlagen und dein Training intelligent steigern.';

  @override
  String get progressionPromptFeatureSmartWeights =>
      'Automatische Gewichtsvorschläge basierend auf deinen letzten Sätzen';

  @override
  String get progressionPromptFeatureStayInControl =>
      'Du behältst jederzeit die volle Kontrolle und kannst jeden Wert überschreiben';

  @override
  String get progressionPromptEnableAction => 'Vorschläge aktivieren';

  @override
  String get progressionPromptDismissAction => 'Nein, danke';

  @override
  String get trainingProgressionOff => 'Aus';

  @override
  String get trainingProgressionSuggest => 'Vorschlagen';

  @override
  String get progressionTogether => 'Sätze gemeinsam entwickeln';

  @override
  String get progressionIndividually => 'Sätze einzeln entwickeln';

  @override
  String get progressionPolicy => 'Satzprogression';

  @override
  String get progressionToggleEnabled => 'Automatische Trainingsprogression an';

  @override
  String get progressionToggleDisabled =>
      'Automatische Trainingsprogression aus';

  @override
  String get workoutKeyboardNextField => 'Zum nächsten Feld wechseln';

  @override
  String get workoutKeyboardClose => 'Tastatur schließen';

  @override
  String get progressionSetOutcome => 'Satz gewertet als';

  @override
  String get progressionDetails => 'Progression und Geräte';

  @override
  String get progressionLargeStep =>
      'Die nächste verfügbare Last ist ein großer Schritt. Bestätige den Versuch oder behalte die aktuelle Last.';

  @override
  String get progressionBridge =>
      'Optionales Übergangsziel: zwei Wiederholungen über der Bereichsobergrenze. Dein Bereich bleibt unverändert. Danach wird der echte Lastschritt erneut angeboten.';

  @override
  String get progressionUnavailable =>
      'Kein nächster Lastschritt verfügbar. Behalte die Last, korrigiere verfügbare Lasten für Mikrogewichte oder wähle eine neue Ausgangslast.';

  @override
  String get progressionOvershoot =>
      'Dieser Eintrag liegt mindestens drei Wiederholungen über der Obergrenze. Bestätige ihn und wähle den nächsten Lastschritt oder ausdrücklich eine neue Ausgangslast.';

  @override
  String get progressionStall =>
      'Diese Position lag in drei vergleichbaren Einheiten unter ihrem Bereich. Du kannst die vorgeschlagene leichtere Last wählen, den Plan behalten oder den Bereich bearbeiten. Nichts ändert sich automatisch.';

  @override
  String get progressionBoundary =>
      'Neue Messgröße und Ausgangsbasis. Bestätige den Wechsel für diese Übung; Unterstützung, Körpergewicht und Zusatzlast sind getrennte Messgrößen.';

  @override
  String get progressionAccept => 'Ziel bestätigen';

  @override
  String get progressionDecline => 'Aktuelle Last behalten';

  @override
  String get progressionDismiss => 'Hinweis schließen';

  @override
  String get progressionRecalibrate => 'Neue Ausgangslast wählen';

  @override
  String get progressionConfirmLog =>
      'Eintrag bestätigen und nächsten Schritt prüfen';

  @override
  String get progressionLoads => 'Verfügbare Lasten (mit Semikolon trennen)';

  @override
  String get progressionEquipment => 'Gerätekennung (optional)';

  @override
  String get progressionContext =>
      'Kontext oder vorübergehender Grund (optional)';

  @override
  String get progressionCompleted => 'Regulär abgeschlossen';

  @override
  String get progressionAbandoned => 'Vorzeitig abgebrochen';

  @override
  String get progressionPain => 'Wegen Schmerzen gestoppt';

  @override
  String get progressionEquipmentInterrupted => 'Gerät oder Setup hat gestört';

  @override
  String get progressionPainGuidance =>
      'Beende diesen Satz. Ziehe vor dem Fortsetzen eine geeignete Abklärung in Betracht; es wird keine Last empfohlen.';

  @override
  String get progressionUserLadder => 'Deine verfügbaren Lasten';

  @override
  String get progressionEquipmentLadder => 'Laststufen des Geräts';

  @override
  String get progressionFallback => 'Ersatzweise Geräteschritt';

  @override
  String get progressionHold =>
      'Last halten; Wiederholungen folgen Bereich und Verlauf dieser Position.';

  @override
  String get progressionOrdinary =>
      'Obergrenze erreicht: nächste verfügbare Last, Wiederholungen beginnen am Bereichsminimum.';

  @override
  String get progressionAnchor =>
      'Verknüpfte Positionen behalten heute den Lastabstand der letzten Einheit.';

  @override
  String get progressionNewPosition =>
      'Neue Position: vorläufige Ausgangslast aus dem heutigen Arbeitssatz, kein historischer Progressionsnachweis.';

  @override
  String get progressionWithheld =>
      'Keine vergleichbare Grundlage für einen Vorschlag.';

  @override
  String get progressionOffered => 'Angeboten';

  @override
  String get progressionAccepted => 'Angenommen';

  @override
  String get progressionRejected => 'Abgelehnt';

  @override
  String get progressionInvalidLoads =>
      'Gib nicht negative Lasten ein; mindestens ein verfügbarer Wert ist erforderlich.';

  @override
  String get progressionBodyweight => 'Körpergewicht';

  @override
  String get progressionWeighted => 'Körpergewicht mit Zusatzlast';

  @override
  String get progressionAssisted => 'Unterstützung';

  @override
  String get createGoalTitle => 'Neues Ziel festlegen';

  @override
  String get goalConfirmCreateButton => 'Ziel aktivieren';

  @override
  String get goalStep1Question => 'Was möchtest du erreichen?';

  @override
  String get goalStep1Description =>
      'Wähle eine Zielrichtung oder beschreibe dein Vorhaben in eigenen Worten.';

  @override
  String goalStepProgress(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get goalStartingPointAndTargetTitle =>
      'Dein Ausgangspunkt und dein Ziel';

  @override
  String get goalStartingPointAndTargetDescription =>
      'Bestätige deinen Startwert und wähle anschließend ein Ziel, das zu deiner Richtung passt.';

  @override
  String get goalTargetDirectionLoseError =>
      'Wähle für eine Gewichtsabnahme ein Ziel unter deinem Ausgangsgewicht.';

  @override
  String get goalTargetDirectionGainError =>
      'Wähle für eine Gewichtszunahme ein Ziel über deinem Ausgangsgewicht.';

  @override
  String get goalDriverSettingDescription =>
      'Train Libre passt anhand dieses Ziels deine täglichen Kalorien- und Makroziele an.';

  @override
  String get goalPresetLoseWeight => 'Gewicht reduzieren';

  @override
  String get goalPresetLoseWeightDescription =>
      'Fett abbauen und Körpergewicht gezielt senken.';

  @override
  String get goalPresetGainWeight => 'Gewicht aufbauen';

  @override
  String get goalPresetGainWeightDescription =>
      'Muskelmasse und Körpergewicht gezielt aufbauen.';

  @override
  String get goalPresetMaintainWeight => 'Gewicht halten';

  @override
  String get goalPresetMaintainWeightDescription =>
      'Gewicht in einem stabilen Korridor stabilisieren.';

  @override
  String get goalPresetRecomposition => 'Body Recomposition';

  @override
  String get goalPresetRecompositionDescription =>
      'Fett verlieren und gleichzeitig Muskeln aufbauen.';

  @override
  String get goalPresetCustom => 'Eigenes Vorhaben';

  @override
  String get goalPresetCustomDescription =>
      'Ein freies Ziel in deinen eigenen Worten formulieren.';

  @override
  String get goalCustomTitleLabel => 'Titel deines Vorhabens';

  @override
  String get goalCustomTitleHint =>
      'z. B. Sommerform oder Halbmarathon-Vorbereitung';

  @override
  String get goalStep2Question => 'Wie möchtest du den Fortschritt messen?';

  @override
  String get goalStep2Description =>
      'Wähle die passende Messgröße für dein Ziel.';

  @override
  String get goalMetricWeightTitle => 'Körpergewicht';

  @override
  String get goalMetricWeightSubtitle =>
      'Gewicht in kg oder lbs über regelmäßige Wiegungen.';

  @override
  String get goalMetricBodyFatTitle => 'Körperfettanteil';

  @override
  String get goalMetricBodyFatSubtitle => 'Körperfett in Prozent erfassen.';

  @override
  String get goalMetricCircumferenceTitle => 'Körpermaß / Umfang';

  @override
  String get goalMetricCircumferenceSubtitle =>
      'Taillenumfang oder andere Umfänge verfolgen.';

  @override
  String get goalMetricDirectionalOnlyTitle => 'Nur Richtung vorgeben';

  @override
  String get goalMetricDirectionalOnlySubtitle =>
      'Ohne feste Zielzahl einfach dem Prozess folgen.';

  @override
  String get goalStep3Question => 'Tempo & Parameter';

  @override
  String get goalStep3Description =>
      'Definiere optional einen Zielwert und die gewünschte Wochenrate.';

  @override
  String get goalCustomDirectionPrompt =>
      'Soll dieses Ziel deine Ernährung steuern?';

  @override
  String get goalCustomDirectionNone => 'Nur dokumentieren';

  @override
  String get goalTargetValueOptionalLabel => 'Zielwert (optional)';

  @override
  String get goalWeeklyRateLabel => 'Geplante Wochenrate';

  @override
  String get goalStep4Question => 'Gibt es ein Zieldatum?';

  @override
  String get goalStep4Description =>
      'Ein Zieldatum ist rein optional. Train Libre setzt dich niemals unter Druck.';

  @override
  String get goalNoDeadlineOption => 'Ohne festes Enddatum';

  @override
  String get goalSelectDatePrompt => 'Datum auswählen';

  @override
  String get goalRemoveDeadlineChip => 'Zieldatum entfernen';

  @override
  String get goalStep5Question => 'Startzeitpunkt & Baseline';

  @override
  String get goalStep5Description =>
      'Wann beginnt oder begann dieses Vorhaben? Train Libre sucht automatisch die passende Basismessung.';

  @override
  String get goalStartDateLabel => 'Startdatum';

  @override
  String get goalBaselineFoundTitle => 'Basismessung gefunden';

  @override
  String get goalBaselineNotFoundTitle => 'Keine Basismessung vorhanden';

  @override
  String get goalBaselineNotFoundDescription =>
      'Das Ziel startet im Status \'Wartet auf Messung\', bis du deine erste Wiegung einträgst.';

  @override
  String get goalStep6Question => 'Warum ist dir das wichtig?';

  @override
  String get goalStep6Description =>
      'Deine persönliche Motivation hilft dir, fokussiert zu bleiben. Rein lokal gespeichert.';

  @override
  String get goalStepBaselineQuestion => 'Startzeitpunkt & Ausgangsgewicht';

  @override
  String get goalStepBaselineDescription =>
      'Wann beginnt dieses Vorhaben? Train Libre nutzt dein Gewicht an diesem Datum als Ausgangspunkt.';

  @override
  String get goalStepTargetWeightQuestion => 'Was ist dein Zielgewicht?';

  @override
  String get goalStepTargetWeightDescription =>
      'Trage dein gewünschtes Zielgewicht ein.';

  @override
  String get goalStepTrajectoryQuestion => 'Tempo & Zieldatum planen';

  @override
  String get goalStepTrajectoryDescription =>
      'Wähle ein Zieldatum oder eine wöchentliche Rate – der jeweils andere Wert wird live berechnet.';

  @override
  String goalEnterBaselineWeightPrompt(String unit) {
    return 'Ausgangsgewicht eingeben ($unit)';
  }

  @override
  String goalTargetWeightLabel(String unit) {
    return 'Zielgewicht ($unit)';
  }

  @override
  String get goalWeightDifferenceLabel => 'Geplante Veränderung';

  @override
  String get goalPlanByDate => 'Nach Zieldatum planen';

  @override
  String get goalPlanByRate => 'Nach Wochenrate planen';

  @override
  String get goalEstimatedDailyDelta => 'Tägliche Kalorienanpassung';

  @override
  String goalEstimatedDuration(int weeks) {
    return 'Dauer: $weeks Wochen';
  }

  @override
  String get goalRateGentle => 'Sanft (0.25 kg/Woche)';

  @override
  String get goalRateModerate => 'Moderat (0.50 kg/Woche)';

  @override
  String get goalRateAthletic => 'Sportlich (0.75 kg/Woche)';

  @override
  String get goalRateAggressive => 'Ambitioniert (1.00 kg/Woche)';

  @override
  String get goalRateCustom => 'Benutzerdefiniertes Tempo (Schieberegler)';

  @override
  String get goalDurationCustom => 'Zieldatum im Kalender wählen...';

  @override
  String get goalPaceFeedbackSafe =>
      'Empfohlenes, gesundes und nachhaltiges Tempo (0.5% - 1.0% KG/Woche).';

  @override
  String get goalPaceFeedbackAggressive =>
      'Sehr ambitioniertes Tempo. Achte auf ausreichend Protein und Regeneration.';

  @override
  String get goalPaceFeedbackGentle =>
      'Sehr sanftes Tempo, besonders leicht langfristig durchzuhalten.';

  @override
  String get goalPaceFeedbackMaintain =>
      'Gewicht stabilisieren bei ausgeglichener Energiebilanz.';

  @override
  String get goalReasonSuggestionHealth => 'Gesundheit & Vitalität';

  @override
  String get goalReasonSuggestionFitness => 'Fitness & Leistungsfähigkeit';

  @override
  String get goalReasonSuggestionShape => 'Wohlfühlgewicht & Optik';

  @override
  String get goalReasonSuggestionEvent => 'Wettkampf & Event';

  @override
  String get goalReasonSuggestionEnergy => 'Mehr Energie im Alltag';

  @override
  String get goalReasonSuggestionStrength => 'Kraft & Muskelaufbau';

  @override
  String get goalReasonSuggestionConfidence =>
      'Selbstbewusstsein & Wohlbefinden';

  @override
  String get goalReasonSuggestionLongevity => 'Langlebigkeit & Vorsorge';

  @override
  String get goalReasonSuggestionHabits => 'Gesunde Routine & Disziplin';

  @override
  String get goalReasonSuggestionClothing => 'Kleidung passt wieder perfekt';

  @override
  String get goalReasonPlaceholder =>
      'z. B. Ich möchte mich wieder fitter und beweglicher fühlen...';

  @override
  String get goalReasonPrivacyNotice =>
      'Deine Notiz wird in der App gespeichert und kann in Sicherungen oder einer freigegebenen KI-Anfrage enthalten sein.';

  @override
  String get goalStep7Question => 'Prüfen & Aktivieren';

  @override
  String get goalStep7Description =>
      'Überprüfe deine Angaben, bevor das Ziel scharf geschaltet wird.';

  @override
  String get goalAreaLabel => 'Zielbereich';

  @override
  String get goalStartLabel => 'Startwert';

  @override
  String get goalWaitingForMeasurementShort => 'Wartet auf Messung';

  @override
  String get goalTargetLabel => 'Zielvorgabe';

  @override
  String get goalDirectionalOnly => 'Prozessorientiert';

  @override
  String get goalTargetDateLabel => 'Zieldatum';

  @override
  String get goalDriverSettingLabel => 'Steuert Ernährung';

  @override
  String get noActiveGoalTitle => 'Kein aktives Ziel';

  @override
  String get noActiveGoalSubtitle =>
      'Train Libre funktioniert vollkommen ohne Zielvorgaben.';

  @override
  String get noActiveGoalDescription =>
      'Du kannst jederzeit ein Ziel für Körpergewicht, Körperfett oder ein eigenes Vorhaben definieren, um deine Trajektorie und wöchentliche Analysen zu aktivieren.';

  @override
  String get createGoalButton => 'Ziel festlegen';

  @override
  String get goalWaitingForBaselineLabel => 'Wartet auf Messung';

  @override
  String get goalBaselineHeader => 'Start (Baseline)';

  @override
  String get goalCurrentHeader => 'Aktuell';

  @override
  String get goalTargetHeader => 'Ziel';

  @override
  String get goalProgressSectionTitle => 'Fortschritt';

  @override
  String goalRemainingDistanceLabel(String distance) {
    return 'Noch $distance verbleibend';
  }

  @override
  String get weekShort => 'Woche';

  @override
  String get goalNoTargetDateShort => 'Ohne Enddatum';

  @override
  String get reviewStatusOnTrack => 'Auf Zielkurs';

  @override
  String get reviewStatusSlower => 'Etwas langsamer als geplant';

  @override
  String get reviewStatusFaster => 'Schneller als geplant';

  @override
  String get reviewStatusCalibrating => 'In Kalibrierung';

  @override
  String get reviewStatusBehind => 'Hinter dem Plan';

  @override
  String get reviewStatusAhead => 'Vor dem Plan';

  @override
  String get reviewStatusTargetReached => 'Ziel erreicht';

  @override
  String get reviewStatusTargetDateNeedsReview => 'Zieldatum prüfen';

  @override
  String reviewOverallSummary(String overall, String momentum) {
    return 'Gesamtverlauf: $overall. Letzte 7 Tage: $momentum.';
  }

  @override
  String get reviewMomentumMatchingPlan => 'entsprechend dem Plan';

  @override
  String get reviewMomentumCatchingUp => 'du holst auf';

  @override
  String get reviewMomentumFallingBehind => 'du fällst weiter zurück';

  @override
  String get reviewMomentumMovingFaster => 'du bewegst dich schneller';

  @override
  String get reviewMomentumMovingSlower => 'du bewegst dich langsamer';

  @override
  String get reviewMomentumUnclear => 'noch nicht eindeutig';

  @override
  String reviewNextAnalysisScheduled(String date) {
    return 'Nächste adaptive Analyse am $date (mind. 3 Wiegungen & 4 Kalorientage)';
  }

  @override
  String get weeklyReviewCardHeaderBadge => 'Wöchentlicher Review';

  @override
  String get weeklyReviewCardOverallLabel => 'Gesamtverlauf';

  @override
  String get weeklyReviewCardRecentLabel => 'Letzte 7 Tage';

  @override
  String get weeklyReviewPendingDefaultExplanation =>
      'Die adaptive Engine vergleicht deinen 7-Tage-Trend mit deiner Zieltrajektorie.';

  @override
  String get weeklyReviewNutritionSectionTitle => 'Ernährungsempfehlung';

  @override
  String get weeklyReviewCaloriesTitle => 'Tägliches Kalorienziel';

  @override
  String get weeklyReviewCaloriesCurrent => 'Aktuell';

  @override
  String get weeklyReviewCaloriesRecommended => 'Empfohlen';

  @override
  String weeklyReviewCaloriesChange(String change) {
    return '$change kcal pro Tag';
  }

  @override
  String weeklyReviewCaloriesComparison(
    String current,
    String recommended,
    String change,
  ) {
    return '$current → $recommended kcal/Tag ($change)';
  }

  @override
  String get weeklyReviewWeightProgressTitle => 'Verlauf zum Gewichtsziel';

  @override
  String get weeklyReviewWeightPlannedLabel => 'Bis jetzt geplant';

  @override
  String get weeklyReviewWeightTrendLabel => 'Aktueller Trend';

  @override
  String get weeklyReviewAdjustPlanTitle => 'Gewichtsziel anpassen';

  @override
  String get weeklyReviewAdjustRate => 'Rate anpassen';

  @override
  String get weeklyReviewAdjustDate => 'Zieldatum ändern';

  @override
  String get weeklyReviewDetailsTitle => 'Details zum Verlauf';

  @override
  String get weeklyReviewDecisionTitle => 'Dein nächster Schritt';

  @override
  String get weeklyReviewContinueLogging => 'Weiter protokollieren';

  @override
  String get weeklyReviewPreviewNoChanges =>
      'Sandbox-Vorschau: Es wurden keine Änderungen gespeichert.';

  @override
  String get reviewOpenDetailsButton => 'Review ansehen';

  @override
  String get applyRecommendationButton => 'Empfehlung anwenden';

  @override
  String get weeklyReviewScreenTitle => 'Wöchentliche Ziel-Analyse';

  @override
  String get reviewSufficiencyGateTitle => 'Datenbasis der letzten 7 Tage';

  @override
  String get reviewWeighInsCountLabel => 'Gewichtseinträge';

  @override
  String get reviewLoggedDaysCountLabel => 'Tage mit Ernährung';

  @override
  String get reviewTrajectoryComparisonTitle => 'Trajektorien-Vergleich';

  @override
  String get reviewPlanVsRealityTitle => 'Plan und tatsächlicher Verlauf';

  @override
  String get reviewExpectedByNowLabel => 'Bis heute geplant';

  @override
  String get reviewSmoothedCurrentLabel => 'Aktueller Trendwert';

  @override
  String get reviewTrajectoryGapLabel => 'Abstand zum Plan';

  @override
  String get reviewRequiredRateLabel => 'Ab jetzt erforderlich';

  @override
  String get reviewProjectedDateLabel => 'Voraussichtliches Zieldatum';

  @override
  String get reviewNutritionAdjustTargets =>
      'Dein Gewichtsverlauf weicht vom geplanten Tempo ab. Die protokollierten Tage reichen aus, um eine Anpassung deiner Tagesziele zu empfehlen.';

  @override
  String get reviewNutritionKeepTargetsIntakeDiffers =>
      'Deine aktuellen Ziele passen weiterhin. Deine protokollierte Zufuhr weicht davon ab; eine Planänderung würde daher nicht die Hauptursache lösen.';

  @override
  String get reviewNutritionKeepTargets =>
      'Diese Woche wird keine Änderung deiner Tagesziele empfohlen.';

  @override
  String get reviewNutritionTrajectoryChangeNeeded =>
      'Die nötige Rate für das aktuelle Datum ist keine sinnvolle Ernährungsanpassung. Ändere stattdessen Ziel, Rate oder Datum.';

  @override
  String get reviewNutritionInsufficientData =>
      'Protokolliere einfach weiter. Für eine verlässliche Ernährungsanpassung fehlen noch aktuelle Daten.';

  @override
  String get reviewObservedRateLabel => 'Beobachteter Trend';

  @override
  String get reviewTargetRateLabel => 'Geplante Rate';

  @override
  String get reviewEstimatedTDEELabel => 'Geschätzter Erhaltungsbedarf (TDEE)';

  @override
  String get reviewRecommendationTitle => 'Empfohlene Tageswerte';

  @override
  String get reviewActionApplyRecommendation =>
      'Empfohlene Tageswerte übernehmen';

  @override
  String get weeklyReviewApplyTargetsAction => 'Tagesziele übernehmen';

  @override
  String get weeklyReviewDateExtensionTitle => 'Zieldatum angepasst';

  @override
  String weeklyReviewDateExtensionContent(String rate, String date) {
    return 'Das erforderliche Tempo für dein bisheriges Enddatum wäre gesundheitlich bedenklich. Dein wöchentliches Tempo wurde auf $rate begrenzt und das Zieldatum auf den $date verschoben.';
  }

  @override
  String get weeklyReviewRateTitle => 'Wöchentliche Rate';

  @override
  String get weeklyReviewDateTitle => 'Zieldatum';

  @override
  String get weeklyReviewRateNoChange => 'Unverändert';

  @override
  String get weeklyReviewDateOnTrack => 'Planmäßig';

  @override
  String weeklyReviewDateDaysChange(String days) {
    return '$days Tage';
  }

  @override
  String get weeklyReviewPlanUpdatedSnack =>
      'Tagesziele und Zieltrajektorie erfolgreich aktualisiert.';

  @override
  String get reviewActionAdjustTrajectory => 'Ziel & Trajektorie anpassen';

  @override
  String get weeklyReviewKeepGoalAction => 'Ziel beibehalten';

  @override
  String get reviewDismissedSnack =>
      'Review geschlossen. Bisherige Werte bleiben aktiv.';

  @override
  String get adjustGoalTitle => 'Ziel anpassen';

  @override
  String get adjustGoalDescription =>
      'Passe Zielgewicht, Enddatum oder Wochenrate an. Die anderen Variablen werden synchron neu berechnet.';

  @override
  String get adjustGoalFixOptionKeepDate => 'Zieldatum fest';

  @override
  String get adjustGoalFixOptionKeepRate => 'Wochenrate fest';

  @override
  String get adjustGoalExtremeRateWarning =>
      'Hinweis: Diese Rate weicht stark von physiologisch empfohlenen Werten ab.';

  @override
  String get adjustGoalApplyAsSuccessorButton => 'Als Nachfolgeziel übernehmen';

  @override
  String get adjustGoalConfirmTitle => 'Plan aktualisieren?';

  @override
  String get adjustGoalConfirmContent =>
      'Dein bisheriger Fortschritt und alle Messwerte bleiben erhalten. Die neue Trajektorie gilt ab heute.';

  @override
  String get adjustGoalUpdatePlanButton => 'Plan aktualisieren';

  @override
  String get adjustGoalAcceptRecommendationAndUpdatePlan =>
      'Empfehlung annehmen und Plan aktualisieren';

  @override
  String get adjustGoalRecommendedTitle => 'Empfohlene Anpassung';

  @override
  String adjustGoalRecommendedPlan(String date, String rate) {
    return 'Realistisches Tempo beibehalten und das Zieldatum auf $date verschieben ($rate).';
  }

  @override
  String adjustGoalRecommendedKeepDatePlan(String date, String rate) {
    return 'Zieldatum $date beibehalten und das Tempo auf $rate anpassen.';
  }

  @override
  String get adjustGoalSelectRecommendedPlan => 'Empfehlung auswählen';

  @override
  String get adjustGoalConfirmButton => 'Übernehmen';

  @override
  String get adjustGoalTargetWeightLabel => 'Zielgewicht';

  @override
  String get adjustGoalTargetDateLabel => 'Zieldatum';

  @override
  String get adjustGoalWeeklyRateLabel => 'Geplante Wochenrate';

  @override
  String get goalDetailScreenTitle => 'Ziel-Details';

  @override
  String get retireGoalDialogTitle => 'Ziel beenden?';

  @override
  String get retireGoalDialogContent =>
      'Das Ziel wird geordnet archiviert und steuert die adaptive Ernährung nicht mehr. Du kannst es später jederzeit reaktivieren.';

  @override
  String get retireGoalConfirmButton => 'Ziel beenden';

  @override
  String get goalRetiredSuccessSnack =>
      'Ziel wurde erfolgreich beendet und archiviert.';

  @override
  String get resumeGoalDialogTitle => 'Ziel reaktivieren?';

  @override
  String get resumeGoalDialogContent =>
      'Dieses Ziel wird wieder als dein aktives Ziel gesetzt und übernimmt die Steuerung der Ernährung.';

  @override
  String get resumeGoalConfirmButton => 'Reaktivieren';

  @override
  String get goalResumedSuccessSnack => 'Ziel wurde erfolgreich reaktiviert.';

  @override
  String get goalStatusActive => 'Aktiv';

  @override
  String get goalStatusRetired => 'Beendet';

  @override
  String get goalStatusSuperseded => 'Ersetzt';

  @override
  String goalStartedOnLabel(String date) {
    return 'Gestartet am $date';
  }

  @override
  String get goalDrivesNutritionBadge => 'Steuert Ernährung';

  @override
  String get goalDocumentationOnlyBadge => 'Reine Dokumentation';

  @override
  String get goalWaitingForBaselineCalloutTitle => 'Startmessung erforderlich';

  @override
  String get goalWaitingForBaselineCalloutDescription =>
      'Für dieses Ziel liegt noch keine Messung am oder vor dem Startdatum vor. Trage deine erste Wiegung ein, um Fortschritt und Trajektorie zu berechnen.';

  @override
  String get recordFirstMeasurementButton => 'Erste Messung eintragen';

  @override
  String get goalWeightHistoryChartTitle => 'Gewichtsverlauf & Zielreferenz';

  @override
  String get goalPersonalMotivationTitle => 'Deine persönliche Motivation';

  @override
  String get retireGoalButton => 'Ziel beenden';

  @override
  String get resumeGoalButton => 'Ziel reaktivieren';

  @override
  String get myGoalsOperativeTargetsBanner =>
      'Zu den operativen Tageszielen (Kalorien, Makros & Wasser)';

  @override
  String get myGoalsActiveGoalSectionHeader => 'Aktives Ziel';

  @override
  String get myGoalsHistorySectionHeader => 'Ziel-Historie';

  @override
  String get goalsScreenToMyGoalsBannerTitle =>
      'Suchst du nach langfristigen Zielen?';

  @override
  String get goalsScreenToMyGoalsBannerSubtitle =>
      'Verwalte deine Gewichts-Trajektorien und Reviews in \'Meine Ziele\'.';

  @override
  String get dailyOperatingTargetsTitle => 'Tagesziele';

  @override
  String get dailyOperatingTargetsSubtitle =>
      'Kalorien, Makronährstoffe & Wasser';

  @override
  String get adjustDailyTargetsButton => 'Tagesziele anpassen';

  @override
  String get targetCaloriesLabel => 'Tagesbedarf';

  @override
  String get goalNotificationSettingsTitle =>
      'Ziel- & Review-Benachrichtigungen';

  @override
  String get goalNotificationWeeklyReviewTitle => 'Wöchentlicher Review bereit';

  @override
  String get goalNotificationWeeklyReviewSubtitle =>
      'Benachrichtigt dich, sobald eine 7-Tage-Analyse verfügbar ist.';

  @override
  String get goalNotificationAdaptiveDueTitle =>
      'Neue adaptive Empfehlung fällig';

  @override
  String get goalNotificationAdaptiveDueSubtitle =>
      'Informiert dich über anstehende Anpassungen der Tagesziele.';

  @override
  String get goalNotificationTargetDateTitle => 'Zieldatum-Orientierung';

  @override
  String get goalNotificationTargetDateSubtitle =>
      'Ruhige Orientierung bei Annäherung an dein Zieldatum (ohne Druck).';

  @override
  String get goalNotificationPrivacyNotice =>
      'Alle Benachrichtigungen werden rein lokal auf deinem Gerät verwaltet. Private Gewichts- oder Kaloriendaten erscheinen niemals auf dem Sperrbildschirm.';

  @override
  String get goalMaintainCorridor => '± 1,0 kg (Erhaltung)';

  @override
  String get goalNeedsFirstMeasurementPrompt =>
      'Trage deine erste Wiegung ein, um Fortschritt und Trend zu sehen.';

  @override
  String goalRemainingDistanceText(String distance) {
    return 'Noch $distance verbleibend';
  }

  @override
  String get goalMaintenanceStable => 'Stabil im Zielkorridor';

  @override
  String get goalMaintenanceDrifting => 'Leichte Abweichung vom Korridor';

  @override
  String get goalJourneyInProgress => 'Dein Ziel ist in Bewegung';

  @override
  String get goalExtendAction => 'Ziel verlängern';

  @override
  String get goalTapToContinue => 'Zum Fortfahren tippen';

  @override
  String get goalJourneyTargetReached => 'Du hast dein Ziel erreicht';

  @override
  String get goalNotifyWeeklyReviewTitle => 'Wöchentlicher Review bereit';

  @override
  String get goalNotifyWeeklyReviewSubtitle =>
      'Benachrichtigt dich, sobald eine 7-Tage-Analyse verfügbar ist.';

  @override
  String get goalNotifyRecommendationDueTitle =>
      'Neue adaptive Empfehlung fällig';

  @override
  String get goalNotifyRecommendationDueSubtitle =>
      'Informiert dich über anstehende Anpassungen der Tagesziele.';

  @override
  String get goalNotifyTargetDateTitle => 'Zieldatum-Orientierung';

  @override
  String get goalNotifyTargetDateSubtitle =>
      'Ruhige Orientierung bei Annäherung an dein Zieldatum (ohne Druck).';

  @override
  String get goalNotifyPrivacyTitle => 'Privatsphäre & Datenschutz';

  @override
  String get goalNotifyPrivacyBody =>
      'Ziel- und Review-Benachrichtigungen werden lokal verarbeitet und können hilfreiche Ziel-, Gewichts- oder Kaloriendetails enthalten. Sperrbildschirm-Vorschauen und Ruhezeiten steuerst du in den Einstellungen deines Betriebssystems.';

  @override
  String get goalNotificationSettingsSubtitle =>
      'Lokale Benachrichtigungen für Reviews und Zieldaten';

  @override
  String get notificationSettingsTitle => 'Benachrichtigungen';

  @override
  String get notificationSettingsSubtitle => 'Training, Tagebuch und Ziele';

  @override
  String get notificationExactAlarmTitle => 'Genaue Timer erlauben';

  @override
  String get notificationExactAlarmSubtitle =>
      'Erlaube Wecker und Erinnerungen in den Android-Einstellungen, damit Pausentöne im Hintergrund pünktlich erklingen.';

  @override
  String get notificationLiveWorkoutSectionTitle => 'Live-Workout';

  @override
  String get notificationRestTimerTitle => 'Pausentimer-Benachrichtigungen';

  @override
  String get notificationRestTimerSubtitle =>
      'Systembenachrichtigung anzeigen, wenn ein Pausentimer endet.';

  @override
  String get notificationIgnoreSilentTitle => 'Stummmodus ignorieren';

  @override
  String get notificationIgnoreSilentSubtitle =>
      'Pausenton in der geöffneten App auch im Stummmodus abspielen. Hintergrundbenachrichtigungen folgen den Systemeinstellungen.';

  @override
  String get notificationWorkoutSectionTitle => 'Trainingsplan';

  @override
  String get notificationGoalsSectionTitle => 'Ziele & Reviews';

  @override
  String get workoutPlanNotifyTitle => 'An Trainingstage erinnern';

  @override
  String get workoutPlanNotifySubtitle =>
      'Nur an geplanten Trainingstagen. Keine Nachhol- oder Schuldenerinnerungen.';

  @override
  String get workoutPlanNotifyTimeTitle => 'Uhrzeit';

  @override
  String get workoutPlanNotifyNoActivePlan =>
      'Die Erinnerung wird aktiv, sobald ein Trainingsplan aktiv ist.';

  @override
  String get notificationPermissionDenied =>
      'Benachrichtigungen sind in den Systemeinstellungen deaktiviert.';

  @override
  String get notificationPrivacyTitle => 'Lokal & unter deiner Kontrolle';

  @override
  String get notificationPrivacyBody =>
      'Die App plant Erinnerungen lokal und aktualisiert sie beim Öffnen und bei Änderungen im Tagebuch.';

  @override
  String get workoutPlanReminderTitle => 'Dein Workout ist geplant';

  @override
  String workoutPlanReminderBody(String routineName, String planName) {
    return '$routineName ist als Nächstes in $planName vorgesehen.';
  }

  @override
  String get weeklyGoalReviewNotificationTitle => 'Wöchentlicher Review bereit';

  @override
  String get weeklyGoalReviewNotificationBody =>
      'Dein neuer 7-Tage-Review steht im Nutrition Hub bereit.';

  @override
  String weeklyGoalReviewNotificationDetailedBody(
    String goalTitle,
    int calories,
  ) {
    return '$goalTitle: Deine aktualisierte Empfehlung beträgt $calories kcal pro Tag. Öffne den Review für die vollständige Begründung.';
  }

  @override
  String get goalTargetDateReminderTitle => 'Zieldatum erreicht';

  @override
  String goalTargetDateReachedBody(String goalTitle) {
    return 'Dein Zieldatum für \'$goalTitle\' ist heute.';
  }

  @override
  String goalTargetDateApproachingBody(String goalTitle) {
    return 'Dein Zieldatum für \'$goalTitle\' rückt näher.';
  }

  @override
  String get back => 'Zurück';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nein';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get saving => 'Wird gespeichert...';

  @override
  String get emptyStateMeasurements => 'Noch keine Messungen erfasst.';

  @override
  String get goalTrackingModeTitle => 'Wie möchtest du planen?';

  @override
  String get goalTrackingModeDescription =>
      'Wähle, wodurch dein Ernährungsziel bestimmt wird.';

  @override
  String get goalTrackingModeOpen => 'Offenes Ziel';

  @override
  String get goalTrackingModeOpenDescription =>
      'Ohne Zielgewicht, Termin oder eigene Wochenrate.';

  @override
  String get goalTrackingModeWeeklyRate => 'Wochenrate';

  @override
  String get goalTrackingModeWeeklyRateDescription =>
      'Lege fest, wie stark sich dein Gewicht pro Woche ändern soll.';

  @override
  String get goalTrackingModeTargetWeight => 'Zielgewicht';

  @override
  String get goalTrackingModeTargetWeightDescription =>
      'Lege ein Zielgewicht und optional einen Termin fest.';

  @override
  String goalTrackingModeDefaultRateInfo(String rate) {
    return 'Für Empfehlungen wird der ausgewiesene sichere Standard von $rate verwendet.';
  }

  @override
  String get goalTrackingOpenReady =>
      'Dein offenes Ziel ist bereit. Empfehlungen verwenden den sicheren Standard für diese Richtung.';

  @override
  String get goalTargetDateOptional => 'Zieldatum (optional)';

  @override
  String get goalReplaceActiveTitle => 'Aktives Ernährungsziel ersetzen?';

  @override
  String get goalReplaceActiveBody =>
      'Dein bisheriges Ernährungsziel wird abgeschlossen und ersetzt. Tagesziele ändern sich erst, wenn du eine Empfehlung anwendest.';

  @override
  String get goalReplaceActiveConfirm => 'Ziel ersetzen';

  @override
  String goalCreateError(String error) {
    return 'Das Ziel konnte nicht gespeichert werden: $error';
  }

  @override
  String goalAdjustError(String error) {
    return 'Das Ziel konnte nicht angepasst werden: $error';
  }

  @override
  String reviewActionError(String error) {
    return 'Die Review-Aktion ist fehlgeschlagen: $error';
  }

  @override
  String get calculationBasisTitle => 'Berechnungsgrundlagen';

  @override
  String get calculationBasisSubtitle =>
      'Alltagsaktivität und zusätzliches Cardio';

  @override
  String get estimatedOneRepMaxInfoTitle => 'Geschätztes 1RM (Brzycki-Formel)';

  @override
  String get estimatedOneRepMaxInfoExplanation =>
      'Schätzt die Kraft anhand eines absolvierten Satzes, um den Fortschritt nachzuverfolgen.';

  @override
  String get estimatedOneRepMaxInfoPoints =>
      '1RM ≈ effektive Last × (36 / (37 − Wiederholungen)), für 1–12 Wiederholungen.\nDer Wert ist eine Schätzung aus einem Satz, kein direkter Maximaltest.\nBei Eigengewichts- und unterstützten Übungen berücksichtigt die effektive Last Körpergewicht und Unterstützung.';

  @override
  String get estimatedOneRepMaxInfoDetailsTitle => 'Details zur Brzycki-Formel';

  @override
  String get estimatedOneRepMaxInfoDetails =>
      'Train Libre schätzt das Einwiederholungsmaximum (1RM) anhand der effektiven Satzlast mit der Brzycki-Formel: 1RM = effektive Last × (36 / (37 − Wiederholungen)). Sätze mit mehr als 12 Wiederholungen werden nicht verwendet. Der Wert bleibt eine Schätzung; individuelle Technik und Leistung können vom Ergebnis abweichen.';

  @override
  String get setTimerStart => 'Timer starten';

  @override
  String get setTimerRunning => 'Timer läuft';

  @override
  String get setTimerStop => 'Timer stoppen';

  @override
  String get aiScanLogsTitle => 'KI-Mahlzeitenerkennung · Logs';

  @override
  String get aiScanLogsPrivacy =>
      'Nur auf diesem Gerät gespeichert. Keine Mahlzeitentexte, Fotos oder Schlüssel. Bis zu 20 Scans.';

  @override
  String get aiScanLogsEmpty => 'Noch keine KI-Mahlzeitenscans protokolliert.';

  @override
  String aiScanLogsCount(int count) {
    return '$count Scans';
  }

  @override
  String get aiScanLogsCopyAll => 'Alle kopieren';

  @override
  String get aiScanLogsClear => 'Logs löschen';

  @override
  String get aiScanLogsCopy => 'Log kopieren';

  @override
  String get aiScanLogsCopied => 'Log in die Zwischenablage kopiert';

  @override
  String get aiScanLogsPhotos => 'Fotos';

  @override
  String get aiScanLogsFirstPass => 'Erste Prüfung bestanden';

  @override
  String get aiScanLogsValidations => 'Prüfungen ausgewählt / gesamt';

  @override
  String get aiScanLogsRepairs => 'Automatische Reparaturen';

  @override
  String get aiScanLogsHedge => 'Parallelanfrage';

  @override
  String get aiScanLogsTokens => 'Tokens gesamt (Ein / Aus)';

  @override
  String get aiScanLogsUnknown => 'Unbekannt';

  @override
  String get aiScanLogsCalls => 'Anbieteranfragen';

  @override
  String get aiScanLogsReview => 'Review-Ergebnis';

  @override
  String get aiScanLogsCorrections => 'Nutzer-KI-Korrekturen';

  @override
  String get aiScanLogsTimeline => 'Zeitverlauf';

  @override
  String get aiScanLogsInputText => 'Text';

  @override
  String get aiScanLogsInputPhoto => 'Foto';

  @override
  String get aiScanLogsInputMixed => 'Foto + Text';

  @override
  String get aiScanLogsRunning => 'Läuft';

  @override
  String get aiScanLogsAccepted => 'Freigegeben';

  @override
  String get aiScanLogsNeedsRepair => 'Reparatur nötig';

  @override
  String get aiScanLogsFailed => 'Fehlgeschlagen';

  @override
  String get aiScanLogsCancelled => 'Abgebrochen';

  @override
  String get aiScanLogsSavedUnchanged => 'Unverändert gespeichert';

  @override
  String get aiScanLogsSavedEdited => 'Nach Bearbeitung gespeichert';

  @override
  String get aiScanLogsSavedCorrected => 'Nach KI-Korrektur gespeichert';

  @override
  String get aiScanLogsDiscarded => 'Verworfen';

  @override
  String get aiScanLogsStageRequested => 'Scan gestartet';

  @override
  String get aiScanLogsStagePrepared => 'Vorbereitung beendet';

  @override
  String get aiScanLogsStagePrimary => 'Erste KI-Anfrage gestartet';

  @override
  String get aiScanLogsStageHedge => 'Parallele KI-Anfrage gestartet';

  @override
  String get aiScanLogsStageProvider => 'KI-Antwort erhalten';

  @override
  String get aiScanLogsStageValidation => 'Lokale Prüfung beendet';

  @override
  String get aiScanLogsStageRepairStart => 'KI-Reparatur gestartet';

  @override
  String get aiScanLogsStageRepairEnd => 'KI-Reparaturantwort erhalten';

  @override
  String get aiScanLogsStageReview => 'Review sichtbar';

  @override
  String get aiScanLogsStagePreliminaryNutrition => 'Erste Nährwerte verfügbar';

  @override
  String get aiScanLogsStageReviewReady => 'Review speicherbereit';

  @override
  String get aiScanLogsStageCorrectionStart => 'Nutzerkorrektur gestartet';

  @override
  String get aiScanLogsStageCorrectionEnd => 'Nutzerkorrektur beendet';

  @override
  String get aiScanLogsClearConfirm =>
      'Alle lokal gespeicherten KI-Scan-Logs löschen?';

  @override
  String get aiScanLogsStageSelected => 'Kandidat ausgewählt';

  @override
  String get aiScanLogsCandidatePrimary => 'Erste Anfrage';

  @override
  String get aiScanLogsCandidateHedge => 'Parallele Anfrage';

  @override
  String get aiScanLogsScore => 'Wertung';

  @override
  String get aiScanLogsIssueSemantic => 'Katalogauswahl';

  @override
  String get aiScanLogsIssueCatalog => 'Katalogtreffer';

  @override
  String get aiScanLogsIssueQuantity => 'Menge';

  @override
  String get aiScanLogsIssueNutrition => 'Nährwertanker';

  @override
  String get aiScanLogsIssuePreparation => 'Zubereitungsart';

  @override
  String get aiScanLogsIssueConfidence => 'Sicherheit';

  @override
  String get aiScanLogsIssueOther => 'Weitere Prüfung';

  @override
  String get aiScanLogsStageUsage => 'Anbieter-Nutzung gemeldet';

  @override
  String get aiScanLogsCall => 'Anfrage';

  @override
  String get blsModificationsDetail =>
      'Ergänzungen von Train Libre: Übersetzungen, Suchaliasnamen und Kategorien.';

  @override
  String get nutritionCatalogBls => 'Basis-Lebensmittelkatalog (BLS)';

  @override
  String get blsCatalogManagementDescription =>
      'Lade den Offline-Zutatenkatalog BLS 4.0 herunter und aktualisiere ihn (25,6 MB).';

  @override
  String get blsCatalogRefresh => 'Katalog auf Aktualisierungen prüfen';

  @override
  String get blsCatalogUpdated => 'BLS-Katalog aktualisiert.';

  @override
  String get blsCatalogCurrent => 'Der BLS-Katalog ist aktuell.';

  @override
  String get blsCatalogRefreshFailed =>
      'Der BLS-Katalog konnte nicht aktualisiert werden. Versuche es später erneut.';

  @override
  String get blsCompleteNutrientProfile =>
      'Vollständiges Nährstoffprofil (BLS)';

  @override
  String blsNutrientCount(int count) {
    return '$count Nährstoffwerte pro 100 g';
  }

  @override
  String get blsNutrientsUnavailable =>
      'Nährstoffdetails sind verfügbar, sobald der BLS-Katalog installiert ist.';

  @override
  String get blsNutrientDetails => 'Details';

  @override
  String get blsNutrientOrigin => 'Messung oder Berechnung';

  @override
  String get blsNutrientReference => 'Quellenangabe';

  @override
  String get blsFoodSourceLabel => 'Quelle und Lizenz';

  @override
  String get blsFoodSource =>
      'Bundeslebensmittelschlüssel (BLS) 4.0 — Max Rubner-Institut';

  @override
  String get blsFoodLicense => 'BLS-Daten: CC BY 4.0';

  @override
  String get blsFoodModifications =>
      'Übersetzungen und Kategorien von Train Libre';

  @override
  String get developerAiOverlayDemoTitle => 'AI Overlay';

  @override
  String get developerAiOverlayDemoSubtitle =>
      'Scrollbare UI-Vorschau mit Beispielkarten';

  @override
  String get aiOverlayDemoGlobalEnabledTitle =>
      'KI-Assistent app-weit anzeigen';

  @override
  String get aiOverlayDemoGlobalEnabledSubtitle =>
      'Die schwebende KI-Wolke auf allen Screens anzeigen.';

  @override
  String get aiOverlayDemoScreenTitle => 'AI Overlay – UI-Demo';

  @override
  String get aiOverlayDemoIntroTitle => 'So könnte der Assistent aussehen';

  @override
  String get aiOverlayDemoIntroBody =>
      'Scrolle durch Beispielinhalte im Stil der App und probiere die Freigabe-Vorschau aus.';

  @override
  String get aiOverlayDemoPreviewNote =>
      'Nur Beispieldaten. Keine KI-Aufrufe und kein Zugriff auf echte Trainings- oder Ernährungsdaten.';

  @override
  String get aiOverlayDemoTodaySection => 'Dein Tag';

  @override
  String get aiOverlayDemoNutritionSection => 'Ernährung';

  @override
  String get aiOverlayDemoActivitySection => 'Aktivität';

  @override
  String get aiOverlayDemoWorkoutTitle => 'Krafttraining';

  @override
  String get aiOverlayDemoWorkoutSubtitle => 'Oberkörper A · vor 2 Stunden';

  @override
  String get aiOverlayDemoWorkoutMeta => '47 Min. · 6 Übungen · 12 Sätze';

  @override
  String get aiOverlayDemoExerciseOne => 'Bankdrücken';

  @override
  String get aiOverlayDemoExerciseTwo => 'Rudern am Kabelzug';

  @override
  String get aiOverlayDemoStepsValue => '7.842 von 10.000 Schritten';

  @override
  String get aiOverlayDemoWaterValue => '1,6 von 2,5 l';

  @override
  String get aiOverlayDemoAssistantSection => 'Vorschlag mit Freigabe';

  @override
  String get aiOverlayNewChat => 'Neuer Chat';

  @override
  String get aiOverlayChatHistory => 'Chatverlauf';

  @override
  String get aiOverlayAutoApprove => 'Datenanfragen automatisch freigeben';

  @override
  String get aiOverlayDemoAssistantMessage =>
      'Du hast diese Woche dreimal trainiert. Soll ich deine Trainingslast vergleichen?';

  @override
  String get aiOverlayDemoRequestLabel => 'Dafür benötigte Daten';

  @override
  String get aiOverlayDemoScope => 'Trainingseinheiten der letzten 7 Tage';

  @override
  String get aiOverlayDemoScopeDetails => 'Dauer und Umfang der Einheiten';

  @override
  String get aiOverlayDemoPurpose => 'Zweck: Trainingslast vergleichen';

  @override
  String get aiOverlayDemoDeny => 'Ablehnen';

  @override
  String get aiOverlayDemoAllowOnce => 'Einmal freigeben';

  @override
  String get aiOverlayDemoApprovedFeedback =>
      'Freigabe in dieser Demo simuliert.';

  @override
  String get aiOverlayDemoDeniedFeedback =>
      'Vorschlag in dieser Demo abgelehnt.';

  @override
  String get aiOverlayDemoCloudHint =>
      'Wolke horizontal ziehen. Die Position wird gespeichert.';

  @override
  String get aiOverlayDemoAssistantHint => 'KI-Assistent öffnen';

  @override
  String get aiOverlayDemoColorSectionTitle => 'Schwarz und Weiß';

  @override
  String get aiOverlayDemoColorWhite => 'Weiß';

  @override
  String get aiOverlayDemoColorBlack => 'Schwarz';

  @override
  String get aiOverlayDemoLivelinessTitle => 'Lebhaftigkeit der Wolke';

  @override
  String get aiOverlayDemoLivelinessDescription =>
      'Steuert die Bewegung der erweiterten KI-Wolke.';

  @override
  String get aiOverlayDemoSafeSpaceTitle =>
      'Punkte für den sicheren Bereich anzeigen';

  @override
  String get aiOverlayDemoSafeSpaceSubtitle =>
      'Ecken zum Anpassen des Bereichs einblenden';

  @override
  String get aiOverlayDemoFullscreenTitle => 'Direkt im Vollbild öffnen';

  @override
  String get aiOverlayDemoFullscreenSubtitle =>
      'Zwischenansicht beim Öffnen der Wolke überspringen';

  @override
  String get developerNutritionLabSubtitle =>
      'Ernährungslogik und adaptive Empfehlungen prüfen';

  @override
  String get appleFoundationReadyTitle => 'Auf diesem Gerät verfügbar';

  @override
  String get appleFoundationEnableTitle =>
      'In den iOS-Einstellungen aktivieren';

  @override
  String get appleFoundationNoTransferSubtitle =>
      'Keine Datenübertragung und keine API-Kosten.';

  @override
  String get telemetryDeleteSuccess =>
      'Das Zurücksetzen der Telemetrie wurde versucht. Die Löschung auf dem Server wurde nicht bestätigt.';

  @override
  String aiAssistantAskModelHint(String model) {
    return 'Frage $model';
  }

  @override
  String get aiStarterCheckNutritionTitle => 'Heutige Nährwerte prüfen';

  @override
  String get aiStarterCheckNutritionPrompt =>
      'Wie sieht meine Nährwert- und Makrobilanz für heute aus? Zeige mir die bereits aufgenommenen Kalorien, Proteine, Kohlenhydrate und Fette im Vergleich zu meinen Tageszielen und was mir noch fehlt.';

  @override
  String get aiStarterCheckRecoveryTitle => 'Erholungsstatus abfragen';

  @override
  String get aiStarterCheckRecoveryPrompt =>
      'Wie ist mein aktueller Erholungsstatus? Welche Muskelgruppen sind vollständig regeneriert und welche Muskeln brauchen noch Erholung vor dem nächsten Training?';

  @override
  String get aiStarterSuggestMealTitle => 'Mahlzeit nach Makros vorschlagen';

  @override
  String get aiStarterSuggestMealPrompt =>
      'Prüfe mein heutiges Ernährungstagebuch und meine verbleibenden Makros: Welche Mahlzeiten habe ich heute schon erfasst und was kann ich als nächste Mahlzeit essen, um meine noch offenen Kalorien und Nährwerte optimal abzudecken?';

  @override
  String get aiAssistantThinking => 'Denkt nach …';

  @override
  String get aiAssistantProcessingData => 'Wertet freigegebene Daten aus …';

  @override
  String get macroEntryButton => 'Makros';

  @override
  String get macroEntryTitle => 'Makros eintragen';

  @override
  String get macroEntryName => 'Name (optional)';

  @override
  String get macroEntryAmount => 'Menge (optional)';

  @override
  String get macroEntryAmountTotalHint =>
      'Leer lassen: Nährwerte gelten für den ganzen Eintrag.';

  @override
  String get macroEntryAmountPer100GramHint =>
      'Menge angegeben: Nährwerte gelten pro 100 g.';

  @override
  String get macroEntryAmountPer100MlHint =>
      'Menge angegeben: Nährwerte gelten pro 100 ml.';

  @override
  String get macroEntryCalculate => 'Automatisch berechnen';

  @override
  String get macroEntryInvalidValues =>
      'Die eingegebenen Werte ergeben keinen gültigen Makrowert.';

  @override
  String get macroEntryLogAsFluid => 'Zusätzlich als Flüssigkeit erfassen';

  @override
  String get macroEntryFluidAmountRequired =>
      'Für Flüssigkeiten bitte eine Menge in ml angeben.';

  @override
  String get macroEntryExtraNutrients => 'Weitere Nährwerte hinzufügen';

  @override
  String get macroEntrySugar => 'Zucker';

  @override
  String get macroEntryFiber => 'Ballaststoffe';

  @override
  String get macroEntrySalt => 'Salz';

  @override
  String get macroEntryCaffeine => 'Koffein';

  @override
  String get macroEntryPer100 => 'Pro 100';

  @override
  String get macroEntryPortion => 'Portion';

  @override
  String get macroEntrySaved => 'Makros wurden eingetragen.';

  @override
  String get macroEntryDefaultName => 'Makroeintrag';

  @override
  String get macroEntryDetailTitle => 'Nährwerte';

  @override
  String get macroEntryFillThreeValues =>
      'Bitte genau drei der vier Makrowerte eintragen.';

  @override
  String get macroEntryDeleteConfirm =>
      'Dieser Eintrag ist mit einem Makroeintrag verknüpft. Beim Löschen werden Getränk und Makroeintrag entfernt.';

  @override
  String get recoveryMixedReadyZoneTitle => 'Gemischt / Bereit';

  @override
  String get feedbackReportDirectRequiresTelemetry =>
      'Für den Direktversand muss die pseudonymisierte Nutzungsstatistik aktiviert sein. Aktiviere sie in den Einstellungen oder nutze stattdessen E-Mail oder Teilen.';

  @override
  String get feedbackReportDirectSent =>
      'PostHog hat den Bericht angenommen. Vielen Dank!';

  @override
  String get feedbackReportConfirmTitle => 'Diagnosebericht senden?';

  @override
  String get feedbackReportConfirmBody =>
      'Der gesamte angezeigte Bericht kann persönliche Angaben und Gesundheitsdaten enthalten. Mit deiner Zustimmung wird er über PostHog an den Entwickler übermittelt, damit dieser dein Problem untersuchen kann. Bitte prüfe die Vorschau und vermeide Namen, Adressen, Kontaktdaten und andere persönliche Angaben in deiner Notiz. Der Versand ist freiwillig.';

  @override
  String get feedbackReportConfirmSend => 'Ich stimme zu und sende';

  @override
  String get feedbackReportDirectFailed =>
      'Der Versand konnte nicht bestätigt werden. Der Bericht bleibt verfügbar. Prüfe deine Verbindung oder nutze Kopieren, Speichern, Teilen oder E-Mail. Ein sehr großer Bericht kann nicht direkt gesendet werden.';

  @override
  String get feedbackReportPolicyDisclosure =>
      'Ein Diagnosebericht kann freiwillig und nur nach ausdrücklicher Bestätigung für jeden einzelnen Versand vollständig über PostHog an den Entwickler übermittelt werden. Die Vorschau einschließlich einer gewählten Notiz kann persönliche Angaben und Gesundheitsdaten enthalten und dient der Untersuchung von Problemen. Vor dem Versand können Sie die Auswahl und den Inhalt prüfen oder abbrechen.';

  @override
  String get feedbackReportDirectSend => 'Direkt an den Entwickler senden';

  @override
  String get aiAssistantUpdateIntroTitle => 'Der neue KI-Chat';

  @override
  String get aiAssistantUpdateIntroBody =>
      'Stelle Fragen zu Training und Ernährung oder erstelle Entwürfe. Deine Nachricht und Bilder werden beim Senden an das Modell übermittelt. Der Zugriff auf gespeicherte Daten benötigt eine Freigabe, sofern die automatische Freigabe nicht aktiviert ist. Durch einen Ausweichanbieter kann sich der Empfänger ändern.';

  @override
  String get aiAssistantUpdateIntroDemoLabel => 'Beispiel-Chat';

  @override
  String get aiAssistantUpdateIntroExampleQuestion =>
      'Was kann der neue KI-Chat in Train Libre?';

  @override
  String get aiAssistantUpdateIntroExampleAnswer =>
      'Der Assistent kann Routinen, Pläne und Rezepte als Entwürfe erstellen. Prüfe Vorschläge und Mahlzeiten vor dem Übernehmen oder Speichern.';

  @override
  String get aiAssistantUpdateIntroAiEnabled => 'KI-Funktionen aktivieren';

  @override
  String get aiAssistantUpdateIntroAiEnabledHint =>
      'Steuert den KI-Chat und die anderen KI-Funktionen.';

  @override
  String get aiAssistantUpdateIntroLauncherEnabled =>
      'Schwebenden KI-Chat anzeigen';

  @override
  String get aiAssistantUpdateIntroLauncherEnabledHint =>
      'Blende die Chat-Wolke ein oder aus. Der Chat bleibt auch über das Hinzufügen-Menü erreichbar.';

  @override
  String get aiAssistantIntroAboutRow => 'KI-Chat ausprobieren';

  @override
  String get aiAssistantIntroAboutRowSubtitle =>
      'Öffne die Vorschau des neuen KI-Chats jederzeit erneut.';

  @override
  String get aiFailureTitle => 'Analyse fehlgeschlagen';

  @override
  String get aiFailureEmptyTitle => 'Keine Lebensmittel erkannt';

  @override
  String get aiFailureTimeoutTitle => 'Die Anfrage dauert zu lange';

  @override
  String get aiFailureUnavailableTitle => 'KI nicht verfügbar';

  @override
  String get aiFailureNetworkTitle => 'Verbindung fehlgeschlagen';

  @override
  String get aiFailureSetupTitle => 'KI-Einrichtung erforderlich';

  @override
  String get aiFailureRateTitle => 'Anfragelimit erreicht';

  @override
  String get aiFailureGenericBody =>
      'Die KI-Antwort konnte nicht verarbeitet werden. Versuche es erneut oder wähle ein anderes Modell.';

  @override
  String get aiFailureEmptyBody =>
      'Es wurden keine Lebensmittel zurückgegeben. Das Bild oder die Beschreibung zeigt die Mahlzeit möglicherweise nicht deutlich, oder das Modell hat einen Fehler gemacht.';

  @override
  String get aiFailureTimeoutBody =>
      'Die eingestellte Wartezeit wurde erreicht. Erhöhe sie in den KI-Einstellungen oder versuche ein anderes Modell.';

  @override
  String get aiFailureNetworkBody =>
      'Der KI-Anbieter konnte nicht erreicht werden. Prüfe deine Verbindung oder den Server.';

  @override
  String get aiFailureSetupBody =>
      'Prüfe den KI-Anbieter und deine Zugangsdaten in den KI-Einstellungen.';

  @override
  String get aiFailureRateBody => 'Warte einen Moment und versuche es erneut.';

  @override
  String get aiFailureUnavailableBody =>
      'Prüfe, ob Apple Intelligence aktiviert und verfügbar ist, oder wähle einen anderen Anbieter.';

  @override
  String get aiFailureAppleHint =>
      'Apple Intelligence erkennt Mahlzeiten und ihre Angaben möglicherweise nicht zuverlässig. Ein anderes KI-Modell könnte ein besseres Ergebnis liefern.';

  @override
  String get aiFailureEdit => 'Eingabe bearbeiten';

  @override
  String get aiFailureSettings => 'KI-Einstellungen öffnen';

  @override
  String get aiFailureSlowHint =>
      'Je nach Gerät und Modell kann das etwas länger dauern.';

  @override
  String get aiFailureUnsupportedImage =>
      'Apple Intelligence kann auf diesem Gerät oder dieser iOS-Version keine Fotos verwenden. Beschreibe die Mahlzeit als Text oder wähle einen anderen Anbieter.';

  @override
  String get aiFailureAppleTimeoutBody =>
      'Die eingestellte Wartezeit wurde erreicht. Erhöhe sie in den KI-Einstellungen oder wähle einen anderen Anbieter.';

  @override
  String get glassCustomizationTitle => 'Glasdarstellung';

  @override
  String get glassTint => 'Glasfarbton';

  @override
  String get glassTintClear => 'Klar';

  @override
  String get glassTintTinted => 'Getönt';

  @override
  String get glassBlur => 'Unschärfe';

  @override
  String get glassBlurOff => 'Aus';

  @override
  String get glassOpacity => 'Deckkraft';

  @override
  String get glassOpacityClear => '0 % (Klar)';

  @override
  String get glassReset => 'Zurücksetzen';

  @override
  String get glassCustomizationDescription =>
      'Passe die Glasdarstellung von klar bis getönt an.';

  @override
  String get sessionMusclesTitle => 'Beanspruchte Muskeln';

  @override
  String get sessionMusclesWorked => 'Bereits trainiert';

  @override
  String get sessionMusclesRemaining => 'Noch ausstehend';

  @override
  String get discardWorkoutAction => 'Workout verwerfen';

  @override
  String get sleepDashboardScore => 'Schlafscore';

  @override
  String get sleepDashboardGoal => 'Schlafziel';

  @override
  String get sleepDashboardGoalEight => '8-Stunden-Ziel';

  @override
  String sleepDashboardSevenDays(int count) {
    return 'Letzte $count Tage';
  }

  @override
  String get sleepDashboardRecordedNights => 'Erfasste Nächte';

  @override
  String get sleepDashboardStageEstimate => 'Schlafphasen sind Schätzungen.';

  @override
  String get sleepDashboardStageHint =>
      'Tippe auf das Diagramm, um eine Phase anzusehen.';

  @override
  String get sleepDashboardEfficiency => 'Effizienz';

  @override
  String get sleepDashboardStart => 'Beginn';

  @override
  String get sleepDashboardEnd => 'Ende';

  @override
  String get sleepDashboardEmpty =>
      'Für diesen Tag sind keine Schlafdaten vorhanden.';

  @override
  String get sleepDashboardNightHeartRate => 'Puls im Schlaf';

  @override
  String get sleepDashboardNightHrv => 'HRV im Schlaf';

  @override
  String get sleepDashboardSamples => 'Verfügbare Messungen';

  @override
  String get sleepDashboardContributors => 'Score-Beiträge';

  @override
  String get sleepDashboardInsufficient => 'Nicht genügend Daten';

  @override
  String get sleepDashboardAsleep => 'Schlafdauer';

  @override
  String get hrvTitle => 'Herzfrequenzvariabilität';

  @override
  String get hrvUnavailable => 'Keine HRV-Daten verfügbar';

  @override
  String get hrvMethodNote =>
      'Mittelwert der verfügbaren Apple-Health-SDNN-Messungen in Millisekunden.';

  @override
  String get hrvNoData => 'Keine HRV-Daten verfügbar';

  @override
  String get sleepDashboardDebtNote =>
      'Nur erfasste Nächte; kein physiologisches Maß für Schlafschuld.';

  @override
  String get sleepDashboardEstimate => 'Schätzung · eingeschränkte Datenbasis';

  @override
  String get sleepDashboardDurationCap => 'Schlafdauer begrenzt den Score';

  @override
  String get sleepDashboardHrvError =>
      'HRV-Messungen konnten nicht geladen werden.';

  @override
  String get pulseSettingsEnableSubtitleIos =>
      'Liest Puls, Ruhepuls und HRV aus Apple Health, wenn du die Pulsauswertung aktivierst.';

  @override
  String get pulseSettingsPermissionSubtitleIos =>
      'Erlaube den Zugriff auf Puls, Ruhepuls und HRV in Apple Health.';

  @override
  String get pulseHealthStatusIos =>
      'Apple Health gibt nicht preis, ob Lesezugriff erlaubt wurde. Prüfe bei fehlenden Werten die Freigaben in Health.';

  @override
  String get sleepDashboardTonightDelta => 'Diese Nacht gegenüber dem Ziel';

  @override
  String get sleepDashboardMinimum => 'Minimum';

  @override
  String get sleepDashboardAverage => 'Durchschnitt';

  @override
  String get sleepDashboardPersonalBaseline =>
      'Persönlicher Vergleich (vorherige 30 Tage)';

  @override
  String get sleepDashboardBaselineUnavailable =>
      'Nicht genügend vergleichbare Nächte für einen Vergleich';

  @override
  String get hrvQueryFailed =>
      'HRV konnte nicht geladen werden. Versuche es erneut.';

  @override
  String get statisticsOverviewTitle => 'Überblick';

  @override
  String get statisticsOverviewWorkouts => 'Trainings';

  @override
  String get statisticsOverviewAllTime => 'Gesamt';

  @override
  String get statisticsOverview30Days => 'Letzte 30 Tage';

  @override
  String get statisticsOverviewWeightChange => 'Gewichtsänderung';

  @override
  String get statisticsOverviewVolume => 'Volumen';

  @override
  String get statisticsOverviewSets => 'Sätze';

  @override
  String get statisticsOverviewCalories => 'Kalorien / Tag';

  @override
  String get statisticsOverviewProtein => 'Protein / Tag';

  @override
  String get statisticsOverviewTrackedDays => '30 Tage · erfasste Tage';

  @override
  String statisticsOverviewSince(String date) {
    return 'Seit $date';
  }

  @override
  String get statisticsEmptySteps =>
      'Keine Schritte in den letzten 7 Tagen erfasst.';

  @override
  String get statisticsEmptySleep =>
      'Kein Schlaf in den letzten 7 Tagen erfasst.';

  @override
  String get statisticsEmptyPulse =>
      'Keine Pulswerte in den letzten 7 Tagen erfasst.';

  @override
  String get statisticsEmptyTraining =>
      'Schließe ein Training ab, um deinen Trainingsrhythmus zu sehen.';

  @override
  String get statisticsEmptyRecords =>
      'Keine neuen Bestleistungen in den letzten 30 Tagen.';

  @override
  String get statisticsEmptyMuscles =>
      'Schließe Kraftsätze ab, um deine Muskelgruppen zu sehen.';

  @override
  String get statisticsEmptyBody =>
      'Erfasse Gewicht oder Ernährung, um deine Trends zu sehen.';

  @override
  String get statisticsEmptyNutrition =>
      'Keine Ernährung in den letzten 7 Tagen erfasst.';

  @override
  String get analyticsDailyBreakdown => 'Tagesverlauf';

  @override
  String get analyticsCarbsShort => 'KH';

  @override
  String get analyticsCalorieTargetLine => 'Kalorienziel';

  @override
  String get analyticsWeightSlopePerWeek => 'Gewichtstempo';

  @override
  String analyticsSlopePerWeekUnit(String value, String unit) {
    return '$value $unit/Wo.';
  }

  @override
  String analyticsThisWeekSummary(int count) {
    return 'Diese Woche: $count';
  }

  @override
  String analyticsTrainingDaysCompact(String days) {
    return 'Trainingstage: $days/Wo.';
  }

  @override
  String get analyticsAtLeast2PerWeekCompact => '≥ 2 Trainings / Wo.';

  @override
  String get analyticsConsecutiveWeeks => 'Wochen in Folge';

  @override
  String get analyticsSelectWorkout => 'Workout auswählen';

  @override
  String get analyticsNoWorkoutsOnDay => 'Keine Workouts an diesem Tag';

  @override
  String get analyticsPrImprovementsWindowHint =>
      'Steigerung ggü. bisheriger Bestleistung';

  @override
  String get analyticsAllTimeBadge => 'Allzeit';

  @override
  String get stepsModuleGoalProgress => 'Zielerreichung';

  @override
  String get analyticsWaterTargetLabel => 'Tagesziel';

  @override
  String get analyticsWaterLoggedDays => 'Erfasste Tage';

  @override
  String get statisticsOverviewTotalWorkouts => 'Workouts gesamt';

  @override
  String get statisticsOverviewWorkouts30d => 'Workouts (30T)';

  @override
  String sleepHubNightsLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Nächte erfasst',
      one: '1 Nacht erfasst',
    );
    return '$_temp0';
  }

  @override
  String statisticsMicronutrientsHubSummary(int days, int count) {
    return '$days erfasste Tage · $count Nährstoffe';
  }

  @override
  String get statisticsResetDefaults => 'Standard wiederherstellen';

  @override
  String statisticsBestPerformancesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Bestleistungen',
      one: '1 neue Bestleistung',
      zero: 'Keine neuen Bestleistungen',
    );
    return '$_temp0';
  }

  @override
  String get diaryNutritionDayOptions => 'Optionen für diesen Ernährungstag';

  @override
  String get diaryMarkNutritionDayIncomplete => 'Als unvollständig markieren';

  @override
  String get diaryIncludeNutritionDay => 'Wieder in Statistik aufnehmen';

  @override
  String get diaryIncompleteDayTitle => 'Tag unvollständig';

  @override
  String get diaryIncompleteDayDetail => 'Nicht in Statistik berücksichtigt';

  @override
  String get diaryNutritionDayIncompleteStatus =>
      'Unvollständig · Aus der Ernährungsstatistik ausgeschlossen';

  @override
  String nutritionStatisticsDayCoverage(int included, int incomplete) {
    String _temp0 = intl.Intl.pluralLogic(
      included,
      locale: localeName,
      other: '$included Tage ausgewertet',
      one: '1 Tag ausgewertet',
    );
    return '$_temp0 · $incomplete unvollständig';
  }

  @override
  String get rpeEffortTitle => 'Empfundene Anstrengung';

  @override
  String get rpeQuestion => 'Wie schwer war dieser Satz?';

  @override
  String get rpeNoReps => 'Keine Wiederholung mehr möglich';

  @override
  String rpeRepsLeft(Object count) {
    return 'Noch etwa $count Wiederholungen möglich';
  }

  @override
  String get rpeFourPlus => 'Noch 4 oder mehr Wiederholungen möglich';

  @override
  String get rpeClear => 'Löschen';

  @override
  String get rpeSave => 'Speichern';

  @override
  String get rpeHelpTitle => 'Was ist RPE?';

  @override
  String get rpeHelpBody =>
      'RPE beschreibt, wie schwer sich ein Satz angefühlt hat. Schätze, wie viele Wiederholungen du noch geschafft hättest.';

  @override
  String get rpeInvalid =>
      'Gib einen RPE-Wert von 6 bis 10 in 0,5er-Schritten ein.';

  @override
  String get rpeMaximumEffort => 'Maximale Anstrengung';

  @override
  String get rpeHardEffort => 'Schwer';

  @override
  String get rpeModerateEffort => 'Moderat';

  @override
  String get wbTitle => 'Befinden';

  @override
  String get wbAdd => 'Eintragen';

  @override
  String get wbEdit => 'Eintrag bearbeiten';

  @override
  String get wbSave => 'Speichern';

  @override
  String get wbDelete => 'Löschen';

  @override
  String get wbKind => 'Was möchtest du erfassen?';

  @override
  String get wbComplaint => 'Beschwerde';

  @override
  String get wbBowel => 'Stuhlgang';

  @override
  String get wbAppetite => 'Hunger & Sättigung';

  @override
  String get wbEnergy => 'Energie';

  @override
  String get wbSleep => 'Schlafgefühl';

  @override
  String get wbSymptom => 'Welche Beschwerde?';

  @override
  String get wbCustom => 'Eigene Beschwerde';

  @override
  String get wbMore => 'Weitere Beschwerden';

  @override
  String get wbStrength => 'Stärke';

  @override
  String get wbUnknown => 'Keine Angabe';

  @override
  String get wbMild => 'Leicht';

  @override
  String get wbModerate => 'Mittel';

  @override
  String get wbSevere => 'Stark';

  @override
  String get wbStart => 'Beginn';

  @override
  String get wbStatus => 'Status';

  @override
  String get wbOngoing => 'Läuft noch';

  @override
  String get wbEnded => 'Beendet';

  @override
  String get wbDetails => 'Weitere Angaben';

  @override
  String get wbNote => 'Notiz';

  @override
  String get wbDuration => 'Dauer in Minuten';

  @override
  String get wbEnd => 'Ende';

  @override
  String get wbConsistency => 'Konsistenz';

  @override
  String get wbUrgent => 'Dringlich';

  @override
  String get wbStraining => 'Pressen';

  @override
  String get wbExact => 'Genau';

  @override
  String get wbApproximate => 'Ungefähr';

  @override
  String get wbPartOfDay => 'Tagesabschnitt';

  @override
  String get wbDateOnly => 'Nur Datum';

  @override
  String get wbMorning => 'Morgens';

  @override
  String get wbNoon => 'Mittags';

  @override
  String get wbAfternoon => 'Nachmittags';

  @override
  String get wbEvening => 'Abends';

  @override
  String get wbNight => 'Nachts';

  @override
  String get wbHunger => 'Hunger';

  @override
  String get wbFullness => 'Sättigung';

  @override
  String get wbNoHunger => 'Kein Hunger';

  @override
  String get wbLittle => 'Wenig';

  @override
  String get wbHigh => 'Hoch';

  @override
  String get wbVeryHigh => 'Sehr hoch';

  @override
  String get wbVeryLow => 'Sehr niedrig';

  @override
  String get wbNotRested => 'Gar nicht erholt';

  @override
  String get wbSlightlyRested => 'Wenig erholt';

  @override
  String get wbPartlyRested => 'Teilweise erholt';

  @override
  String get wbWellRested => 'Gut erholt';

  @override
  String get wbVeryRested => 'Sehr erholt';

  @override
  String get wbHard => 'Hart';

  @override
  String get wbFormed => 'Geformt';

  @override
  String get wbSoft => 'Weich';

  @override
  String get wbLiquid => 'Flüssig';

  @override
  String get wbBloating => 'Blähungen';

  @override
  String get wbAbdominalPain => 'Bauchschmerzen';

  @override
  String get wbDiscomfort => 'Völlegefühl';

  @override
  String get wbNausea => 'Übelkeit';

  @override
  String get wbHeartburn => 'Sodbrennen';

  @override
  String get wbDiarrhea => 'Durchfall';

  @override
  String get wbConstipation => 'Verstopfung';

  @override
  String get wbHeadache => 'Kopfschmerzen';

  @override
  String get wbError => 'Fehler beim Speichern';

  @override
  String get wbRequired => 'Bitte einen Wert auswählen';

  @override
  String get wbInvalidEnd => 'Ende muss nach dem Beginn liegen';

  @override
  String get wellbeingTitle => 'Befinden';

  @override
  String get wellbeingActiveTitle => 'Aktuell laufende Beschwerden';

  @override
  String get wellbeingAdd => 'Eintragen';

  @override
  String get wellbeingHistory => 'Verlauf ansehen';

  @override
  String get wellbeingEmpty => 'Keine Einträge';

  @override
  String get wellbeingOngoing => 'Läuft noch';

  @override
  String get wellbeingEnded => 'Beendet';

  @override
  String get wellbeingEndNow => 'Jetzt beenden';

  @override
  String get wellbeingUndo => 'Rückgängig';

  @override
  String get wellbeingEdit => 'Bearbeiten';

  @override
  String get wellbeingAll => 'Alle';

  @override
  String get wellbeingPeriod => 'Zeitraum';

  @override
  String get wellbeingType => 'Eintragstyp';

  @override
  String get wellbeingAllTime => 'Gesamter Zeitraum';

  @override
  String get wellbeingNoResults => 'Keine Einträge für diese Auswahl';

  @override
  String wellbeingSince(String date) {
    return 'Seit $date';
  }

  @override
  String wellbeingFinishSuccess(String name) {
    return '$name beendet';
  }

  @override
  String get wellbeingLoadError =>
      'Befindenseinträge konnten nicht geladen werden.';

  @override
  String get wellbeingSaveError => 'Eintrag konnte nicht gespeichert werden';

  @override
  String get wellbeingDelete => 'Löschen';

  @override
  String get wbSleepAlreadyExists =>
      'Für diesen Tag gibt es bereits ein Schlafgefühl. Bitte bearbeite den vorhandenen Eintrag.';

  @override
  String get wbEditConflict =>
      'Der Eintrag wurde zwischenzeitlich geändert. Öffne ihn erneut.';

  @override
  String get wbFutureDate =>
      'Der Zeitpunkt muss in der Vergangenheit oder jetzt liegen.';

  @override
  String get wbLogTitle => 'Befinden eintragen';

  @override
  String get wbNow => 'Jetzt';

  @override
  String get wbTime => 'Uhrzeit';

  @override
  String get wbWholeDay => 'Ganzer Tag';

  @override
  String get wbQuestionHunger => 'Wie stark ist dein Hunger?';

  @override
  String get wbQuestionSatiety => 'Wie satt fühlst du dich?';

  @override
  String get wbQuestionEnergy => 'Wie hoch ist deine Energie?';

  @override
  String get wbQuestionSleep => 'Wie erholt bist du aufgewacht?';

  @override
  String get wbSelectRating => 'Wähle eine Stufe';

  @override
  String get wbWhenBowel => 'Wann war dein Stuhlgang?';

  @override
  String get wbWhenFeeling => 'Wann hast du dich so gefühlt?';

  @override
  String get wbWhenSleep => 'Wann bist du aufgewacht?';

  @override
  String get wbTapToChange => 'Zum Ändern tippen';

  @override
  String get wbQuestionWhen => 'Wann hat es begonnen?';

  @override
  String wbQuestionWhenItem(String name) {
    return 'Wann hat $name begonnen?';
  }

  @override
  String get wbQuestionSeverity => 'Wie stark ist deine Beschwerde?';

  @override
  String get wbQuestionStatus => 'Besteht deine Beschwerde noch?';

  @override
  String get wbQuestionBowel => 'Welche Konsistenz hatte dein Stuhlgang?';

  @override
  String get wbQuestionKind => 'Was möchtest du zu deinem Befinden festhalten?';

  @override
  String get wbRecent => 'Zuletzt';

  @override
  String get wbSearchSymptom => 'Suchen oder eigene eingeben…';

  @override
  String wbCreateSymptom(String name) {
    return '+ „$name“ anlegen';
  }

  @override
  String get wbNone => 'Keine';

  @override
  String get wbAssociatedFeatures => 'Begleitmerkmale';

  @override
  String get wbRating => 'Bewertung';

  @override
  String get wbAddNote => 'Notiz hinzufügen…';

  @override
  String get wbPartShort => 'Abschnitt';

  @override
  String get wbApply => 'Fertig';

  @override
  String get wbApproximateShort => 'ca.';

  @override
  String get exerciseDetailTabSummary => 'Zusammenfassung';

  @override
  String get exerciseDetailTabHistory => 'Historie';

  @override
  String get exerciseDetailTabHowTo => 'So geht’s';

  @override
  String get repModeReps => 'Wiederholungen';

  @override
  String get repModeRange => 'Wiederholungsbereich';

  @override
  String get repRangeShortLabel => 'Wdh-Bereich';

  @override
  String get repRangeSeparator => 'bis';

  @override
  String get repRangeInvalidError =>
      'Mindestwiederholungen dürfen nicht größer als Maximalwiederholungen sein.';

  @override
  String get curatedFilterType => 'Typ';

  @override
  String get curatedDiscover => 'Vorlagen entdecken';

  @override
  String get curatedPlans => 'Trainingspläne';

  @override
  String get curatedRoutines => 'Routinen';

  @override
  String curatedBy(String author) {
    return 'Kuratiert von $author';
  }

  @override
  String get curatedSavePlan => 'Plan übernehmen';

  @override
  String get curatedSaveRoutine => 'Routine übernehmen';

  @override
  String get curatedOpenPlan => 'Gespeicherten Plan öffnen';

  @override
  String get curatedOpenRoutine => 'Gespeicherte Routine öffnen';

  @override
  String get curatedPlanSaved => 'In deinen Trainingsplänen gespeichert.';

  @override
  String get curatedRoutineSaved => 'In deinen Routinen gespeichert.';

  @override
  String get curatedSaveError =>
      'Die Vorlage konnte nicht gespeichert werden. Versuche es erneut.';

  @override
  String get curatedEmpty => 'Keine Vorlagen verfügbar.';

  @override
  String get curatedCopySaved => 'Kopie gespeichert';

  @override
  String get curatedSaveAnother => 'Weitere Kopie speichern';

  @override
  String get curatedPlanInactive =>
      'Dieser Plan wird inaktiv gespeichert. Du kannst ihn in deinen Plänen bearbeiten und aktivieren.';

  @override
  String get curatedEquipment => 'Ausrüstung';

  @override
  String get curatedSource => 'Quelle';

  @override
  String get curatedSchedule => 'Ablauf';

  @override
  String get curatedExercises => 'Übungen';

  @override
  String get curatedUpdateAvailable =>
      'Eine neue Ausgabe ist verfügbar. Du kannst sie als neue Kopie speichern.';

  @override
  String get curatedActivatePlanTitle => 'Trainingsplan aktivieren?';

  @override
  String get curatedActivatePlanBody =>
      'Der Plan wurde gespeichert. Möchtest du ihn jetzt direkt als aktiven Trainingsplan festlegen?';

  @override
  String curatedActivatePlanReplaceBody(String planName) {
    return 'Der Plan wurde gespeichert. Wenn du ihn jetzt aktivierst, wird dein aktueller Plan „$planName“ pausiert.';
  }

  @override
  String get curatedActivateNow => 'Jetzt aktivieren';

  @override
  String get curatedNotNow => 'Später';

  @override
  String get curatedPlanActivated => 'Trainingsplan aktiviert.';

  @override
  String get workoutMyRoutines => 'Meine Routinen';

  @override
  String get workoutNewFolder => 'Neuer Ordner';

  @override
  String get workoutCreateFolderTitle => 'Neuen Ordner erstellen';

  @override
  String get workoutRenameFolderTitle => 'Ordner umbenennen';

  @override
  String get workoutNewFolderHint => 'Neuer Ordner';

  @override
  String get workoutFolderNameExists =>
      'Ein Ordner mit diesem Namen existiert bereits.';

  @override
  String get workoutFolderAddRoutine => 'Routine hinzufügen';

  @override
  String get workoutRenameFolder => 'Ordner umbenennen';

  @override
  String get workoutDeleteFolder => 'Ordner löschen';

  @override
  String get workoutDeleteFolderTitle => 'Ordner löschen';

  @override
  String get workoutDeleteFolderConfirmContent =>
      'Durch das Löschen dieses Ordners werden alle Routinen in den Ordner „Meine Routinen“ verschoben.';

  @override
  String get suppSchedule => 'Einnahmeplan';

  @override
  String get suppScheduleDaily => 'Täglich';

  @override
  String get suppScheduleWeekdays => 'Bestimmte Wochentage';

  @override
  String get suppScheduleInterval => 'Alle N Tage';

  @override
  String get suppScheduleAsNeeded => 'Nach Bedarf';

  @override
  String get suppScheduleEveryDays => 'Wiederholung alle (Tage)';

  @override
  String get suppScheduleStartDate => 'Startdatum';

  @override
  String get suppScheduleSelectDay => 'Mindestens einen Wochentag auswählen';

  @override
  String get suppSchedulePositiveInteger =>
      'Eine ganze Zahl größer als null eingeben';

  @override
  String get suppRecommendationUnverified =>
      'Die rechtliche Einordnung oder medizinische Eignung für deinen Standort ist nicht geprüft. Nicht ohne medizinische Beratung einnehmen. Es ist keine automatische Dosierungsempfehlung verfügbar.';

  @override
  String get suppCreatineCalculate => 'Kreatinmenge berechnen (0,1 g/kg)';

  @override
  String get suppCreatineNoWeight =>
      'Bitte zuerst dein Körpergewicht in den Körpermaßen erfassen.';

  @override
  String get suppMedicalAdvice =>
      'Dieses Mittel nur nach ärztlicher Beratung und unter ärztlicher Betreuung anwenden. Es gibt keine automatische Dosierungsempfehlung.';

  @override
  String get suppAdviceUnknown =>
      'Für diesen Stoff liegt keine ausreichende Einordnung vor. Bitte vor der Einnahme ärztlich beraten lassen.';

  @override
  String get suppExtraSettings => 'Weitere Einstellungen';

  @override
  String get suppOverviewGoal => 'Tagesziel';

  @override
  String get suppOverviewLimit => 'Tageslimit';

  @override
  String get suppRecommendationRegion => 'Land auswählen';

  @override
  String get suppRecommendationRegionHelp =>
      'Für welche Region soll die Empfehlung gelten? Es erfolgt keine automatische Standortbestimmung.';

  @override
  String get suppRecommendationAdult =>
      'Ich bestätige, dass ich volljährig bin.';

  @override
  String get suppBasisConfirmTitle => 'Mengenbasis bestätigen';

  @override
  String get suppBasisConfirmHelp =>
      'Sind deine bisherigen Mengen und Ziele auf derselben Grundlage erfasst? Die bestehenden Werte werden nicht umgerechnet. Wenn nicht, brich ab.';

  @override
  String get suppStack => 'Mein Stack';

  @override
  String get suppAllCatalog => 'Alle Supplemente';

  @override
  String get suppAddStack => 'Zum Stack hinzufügen';

  @override
  String get suppRemoveConfirm =>
      'Dieses Supplement aus deinem Stack entfernen? Deine bisherigen Einträge bleiben erhalten.';

  @override
  String get liveReplaceExercise => 'Übung ersetzen';

  @override
  String get checkWeightTitle => 'Gewicht prüfen';

  @override
  String checkWeightMessage(String previous, String current) {
    return 'Zuletzt $previous, jetzt $current. Möchtest du diesen Wert speichern?';
  }

  @override
  String get reminderTest => 'Testmitteilung senden';

  @override
  String get reminderTestBody => 'Mitteilungen sind aktiviert.';

  @override
  String get reminderQuiet => 'Ruhezeiten';

  @override
  String get reminderQuietHint =>
      'In dieser Zeit entfallen Erinnerungen. Der Pausentimer bleibt aktiv.';

  @override
  String get reminderQuietConflict => 'Fällt in die Ruhezeit';

  @override
  String get reminderFrom => 'Von';

  @override
  String get reminderUntil => 'Bis';

  @override
  String get reminderSpacing => 'Mindestabstand';

  @override
  String reminderMinutes(int count) {
    return '$count Min.';
  }

  @override
  String get reminderWindowError => 'Prüfe Start- und Endzeit.';

  @override
  String get reminderWater => 'Wassererinnerungen';

  @override
  String get reminderWaterHint =>
      'Nur wenn dir im Tagesverlauf mindestens ein Glas zum Zwischenziel fehlt.';

  @override
  String get reminderWaterBody => 'Zeit für ein Glas Wasser?';

  @override
  String get reminderFood => 'Abendliche Erinnerung';

  @override
  String get reminderFoodHint => 'Nur an Tagen ohne Essenseintrag.';

  @override
  String get reminderFoodBody => 'Möchtest du dein Essen für heute eintragen?';

  @override
  String get reminderWeight => 'Morgens ans Wiegen erinnern';

  @override
  String get reminderWeightHint =>
      'Nur wenn heute noch kein Gewicht eingetragen ist.';

  @override
  String get reminderWeightBody => 'Möchtest du dein Gewicht eintragen?';

  @override
  String get reminderProtein => 'Protein-Check am Abend';

  @override
  String get reminderProteinHint =>
      'Nur wenn du Essen eingetragen hast und noch deutlich unter deinem Proteinziel liegst.';

  @override
  String get reminderProteinBody =>
      'Schau nach, wie viel Protein du heute eingetragen hast.';

  @override
  String get drinkSparkling => 'Mineral';

  @override
  String get drinkTea => 'Tee';

  @override
  String get drinkCoffee => 'Kaffee';

  @override
  String get drinkSoda => 'Softdrink';

  @override
  String get drinkZero => 'Zero';

  @override
  String get drinkJuice => 'Saft';

  @override
  String get drinkEnergy => 'Energy';

  @override
  String get drinkBeer => 'Bier';

  @override
  String get drinkWine => 'Wein';

  @override
  String get drinkSpirits => 'Schnaps';

  @override
  String get drinkCustom => 'Eigenes';

  @override
  String get drinkAlcohol => 'Alkohol';

  @override
  String get drinkEstimate => 'Geschätzte Werte';

  @override
  String drinkLogAmount(String amount) {
    return '$amount eintragen';
  }

  @override
  String get drinkEdit => 'Getränk bearbeiten';

  @override
  String drinkInvalidVolume(String amount) {
    return 'Gib eine Menge bis $amount ein.';
  }

  @override
  String get aiFailureServerOverloadedTitle =>
      'KI-Anbieter vorübergehend ausgelastet';

  @override
  String get aiFailureServerOverloadedBody =>
      'Der KI-Anbieter ist momentan überlastet oder nicht erreichbar. Warte einen Moment und versuche es erneut, oder wähle ein anderes Modell.';

  @override
  String get aiFailureProviderUnsupportedImage =>
      'Der gewählte KI-Anbieter unterstützt keine Fotoanalyse. Beschreibe die Mahlzeit als Text oder wähle einen anderen Anbieter.';

  @override
  String get developerInternalDeviceTitle => 'Internes Testgerät';

  @override
  String get developerInternalDeviceSubtitle =>
      'Markiert alle Telemetrie-Events dieses Geräts als intern, damit sie in Auswertungen herausgefiltert werden können.';

  @override
  String get feedbackReportDirectAlreadySent => 'Bericht gesendet';

  @override
  String get statisticsStrengthTitle => 'Stärke';

  @override
  String get bigThreeActual => 'Tatsächlich';

  @override
  String get bigThreeSquat => 'Kniebeuge';

  @override
  String get bigThreeBench => 'Bankdrücken';

  @override
  String get bigThreeDeadlift => 'Kreuzheben';

  @override
  String get bigThreePair => 'Gewicht pro Hand (×2)';

  @override
  String get bigThreeInvalid =>
      'Wähle eine andere Übung mit Gewicht und Wiederholungen.';

  @override
  String get bigThreeInfo =>
      'Deine besten Arbeitssätze aus allen Trainingstagen. e1RM schätzt das Maximum aus 1–12 Wiederholungen nach Brzycki. DOTS berücksichtigt das jeweils zuletzt erfasste Körpergewicht. Bei einzelnen Übungen zeigt der Verlauf den besten Satz pro Trainingstag.';

  @override
  String get bigThreeMissing =>
      'Für DOTS brauchst du alle drei Übungen, dein Körpergewicht und die Angabe männlich oder weiblich im Profil.';

  @override
  String get bigThreeSelection => 'Eigene Auswahl';

  @override
  String get bigThreeCustom =>
      'Eigene Auswahl · Nur mit derselben Übungsauswahl vergleichbar.';

  @override
  String get bigThreeBest => 'Bestwert';

  @override
  String get anyChartTitle => 'Any-Chart';

  @override
  String get anyChartCategoryExplore => 'Vergleich & Analyse';

  @override
  String get anyChartEmptyStateHint =>
      'Tracke Daten für die gewählten Metriken, um sie hier zu vergleichen.';

  @override
  String get anyChartAddSecondMetric => '2. Metrik wählen';

  @override
  String get anyChartRemoveSecondMetric => 'Nur 1 Metrik anzeigen';

  @override
  String get anyChartSwapMetrics => 'Metriken tauschen';

  @override
  String get anyChartPrimaryMetric => 'Metrik 1';

  @override
  String get anyChartSecondaryMetric => 'Metrik 2';

  @override
  String get anyChartSelectMetricTitle => 'Metrik auswählen';

  @override
  String get anyChartSearchMetricsHint => 'Metriken suchen...';

  @override
  String get anyChartCategoryAll => 'Alle';

  @override
  String get anyChartCategorySleep => 'Schlaf';

  @override
  String get anyChartCategoryPulse => 'Puls & HRV';

  @override
  String get anyChartCategoryNutrition => 'Ernährung';

  @override
  String get anyChartCategoryBody => 'Körper';

  @override
  String get anyChartCategoryActivity => 'Aktivität';

  @override
  String get anyChartCategoryTraining => 'Training';

  @override
  String get anyChartCategoryWellbeing => 'Wohlbefinden';

  @override
  String get anyChartCategorySupplements => 'Supplements';

  @override
  String get anyChartCategoryMicronutrients => 'Mikronährstoffe';

  @override
  String get anyChartOnlyWithData => 'Nur mit Daten';

  @override
  String get anyChartNoMatchingMetrics => 'Keine passenden Metriken gefunden.';

  @override
  String get anyChartProfilesTitle => 'Profile';

  @override
  String anyChartProfileDefaultName(int number) {
    return 'Profil $number';
  }

  @override
  String get anyChartPresetRecovery => 'Erholung';

  @override
  String get anyChartPresetBodyNutrition => 'Körper & Ernährung';

  @override
  String get anyChartPresetActivitySleep => 'Aktivität & Schlaf';

  @override
  String get anyChartNewProfile => 'Neues Profil';

  @override
  String get anyChartRenameProfile => 'Profil umbenennen';

  @override
  String get anyChartDeleteProfile => 'Profil löschen';

  @override
  String get anyChartProfileNameHint => 'Profilname';

  @override
  String get anyChartResetProfiles => 'Standard-Profile wiederherstellen';

  @override
  String get anyChartOptionsTitle => 'Chart-Optionen';

  @override
  String get anyChartTimeline => 'Verlauf';

  @override
  String get anyChartAreaHint =>
      'Fläche füllt den Bereich unter der Linie aus.';

  @override
  String get anyChartModeLabel => 'Chart-Typ';

  @override
  String get anyChartModeAuto => 'Auto';

  @override
  String get anyChartModeLine => 'Linie';

  @override
  String get anyChartModeBar => 'Balken';

  @override
  String get anyChartModeScatter => 'Korrelation';

  @override
  String get anyChartSeriesStyleLabel => 'Darstellung pro Metrik';

  @override
  String get anyChartStyleArea => 'Fläche';

  @override
  String get anyChartSmoothingTitle => 'Trend glätten';

  @override
  String get anyChartSmoothingSubtitle => '7-Tage-Schnitt bzw. EWMA-Trend';

  @override
  String get anyChartShowPointsTitle => 'Datenpunkte anzeigen';

  @override
  String get anyChartLagTitle => 'Zeitversatz in Tagen';

  @override
  String anyChartLagSubtitle(String offset) {
    return 'Die zweite Metrik wird um $offset Tage versetzt verglichen.';
  }

  @override
  String anyChartLagChip(String offset) {
    return 'Versatz ${offset}T';
  }

  @override
  String get anyChartSmoothedChip => 'Geglättet';

  @override
  String get anyChartCorrelationSection => 'Zusammenhang';

  @override
  String get anyChartSummarySection => 'Zusammenfassung';

  @override
  String anyChartOverlapDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gemeinsame Tage',
      one: '1 gemeinsamer Tag',
    );
    return '$_temp0';
  }

  @override
  String get anyChartCorrelationInsufficient =>
      'Mindestens 7 gemeinsame Tage nötig, um einen Zusammenhang zu bewerten.';

  @override
  String get anyChartCorrelationStrongPositive =>
      'Starker positiver Zusammenhang';

  @override
  String get anyChartCorrelationModeratePositive =>
      'Moderater positiver Zusammenhang';

  @override
  String get anyChartCorrelationWeakPositive => 'Leicht positiver Zusammenhang';

  @override
  String get anyChartCorrelationNeutral => 'Kein klarer Zusammenhang';

  @override
  String get anyChartCorrelationWeakNegative => 'Leicht negativer Zusammenhang';

  @override
  String get anyChartCorrelationModerateNegative =>
      'Moderater negativer Zusammenhang';

  @override
  String get anyChartCorrelationStrongNegative =>
      'Starker negativer Zusammenhang';

  @override
  String anyChartSplitInsight(
    String threshold,
    String metricA,
    String metricB,
    String highValue,
    String lowValue,
  ) {
    return 'Bei $metricA ab $threshold lag der Durchschnitt für $metricB bei $highValue, darunter bei $lowValue.';
  }

  @override
  String anyChartIncompleteDaysExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unvollständige Ernährungstage ausgeblendet',
      one: '1 unvollständiger Ernährungstag ausgeblendet',
    );
    return '$_temp0';
  }

  @override
  String get anyChartAvgLabel => 'Durchschnitt';

  @override
  String get anyChartLatestLabel => 'Aktuell';

  @override
  String get anyChartRangeLabel => 'Min – Max';

  @override
  String get anyChartTrackedDaysLabel => 'Tage mit Daten';

  @override
  String get anyChartScatterNeedsTwoMetrics =>
      'Wähle eine 2. Metrik, um das Korrelationsdiagramm zu sehen.';

  @override
  String get anyChartScatterInsufficientPoints =>
      'Mindestens 2 gemeinsame Tage für das Streudiagramm nötig.';

  @override
  String get anyChartMetricSleepScore => 'Schlafscore';

  @override
  String get anyChartMetricSleepDuration => 'Schlafdauer';

  @override
  String get anyChartMetricSleepEfficiency => 'Schlafeffizienz';

  @override
  String get anyChartMetricSleepRegularity => 'Schlaf-Regularität';

  @override
  String get anyChartMetricSleepDeep => 'Tiefschlaf';

  @override
  String get anyChartMetricSleepRem => 'REM-Schlaf';

  @override
  String get anyChartMetricSleepLight => 'Leichtschlaf';

  @override
  String get anyChartMetricSleepAwake => 'Wachzeit (Schlaf)';

  @override
  String get anyChartMetricSleepInterruptions => 'Schlafunterbrechungen';

  @override
  String get anyChartMetricSleepRestingHr => 'Schlaf-Ruhepuls';

  @override
  String get anyChartMetricPulseResting => 'Ruhepuls';

  @override
  String get anyChartMetricPulseAvg => 'Durchschnittspuls';

  @override
  String get anyChartMetricPulseMin => 'Minimalpuls';

  @override
  String get anyChartMetricPulseMax => 'Maximalpuls';

  @override
  String get anyChartMetricPulseHrv => 'HRV (SDNN)';

  @override
  String get anyChartMetricCalories => 'Kalorien';

  @override
  String get anyChartMetricProtein => 'Protein';

  @override
  String get anyChartMetricCarbs => 'Kohlenhydrate';

  @override
  String get anyChartMetricFat => 'Fett';

  @override
  String get anyChartMetricWater => 'Flüssigkeit';

  @override
  String get anyChartMetricCaffeine => 'Koffein';

  @override
  String get anyChartMetricSugar => 'Zucker';

  @override
  String get anyChartMetricFiber => 'Ballaststoffe';

  @override
  String get anyChartMetricSalt => 'Salz';

  @override
  String get anyChartMetricCalorieDelta => 'Kalorien vs. Ziel';

  @override
  String get anyChartMetricWeight => 'Körpergewicht';

  @override
  String get anyChartMetricWeightTrend => 'Gewichtstrend';

  @override
  String get anyChartMetricBodyFat => 'Körperfettanteil';

  @override
  String get anyChartMetricSteps => 'Schritte';

  @override
  String get anyChartMetricCardioDuration => 'Cardio-Dauer';

  @override
  String get anyChartMetricCardioDistance => 'Cardio-Distanz';

  @override
  String get anyChartMetricCardioCalories => 'Cardio-Kalorien';

  @override
  String get anyChartMetricTrainingVolume => 'Trainingsvolumen';

  @override
  String get anyChartMetricTrainingSets => 'Absolvierte Sätze';

  @override
  String get anyChartMetricTrainingReps => 'Wiederholungen';

  @override
  String get anyChartMetricTrainingDuration => 'Trainingsdauer';

  @override
  String get anyChartMetricTrainingWorkouts => 'Workouts';

  @override
  String get anyChartMetricTrainingRpe => 'Ø RPE';

  @override
  String get anyChartMetricTrainingRir => 'Ø RIR';

  @override
  String get anyChartMetricTrainingMaxE1rm => 'Tages-Spitzen-e1RM';

  @override
  String get anyChartMetricWellbeingEnergy => 'Energie';

  @override
  String get anyChartMetricWellbeingSleep => 'Erholtheit';

  @override
  String get anyChartMetricWellbeingHunger => 'Hunger';

  @override
  String get anyChartMetricWellbeingSatiety => 'Sättigung';

  @override
  String get anyChartMetricWellbeingComplaints => 'Beschwerden';

  @override
  String get anyChartMetricWellbeingSeverity => 'Beschwerden-Stärke';

  @override
  String get anyChartMetricWellbeingBowel => 'Stuhlgang';

  @override
  String get anyChartMetricSupplementsLogs => 'Supplement-Einnahmen';

  @override
  String get surveyTitle => 'Dein Feedback';

  @override
  String get surveyInvite => 'Was wünschst du dir als Nächstes?';

  @override
  String get surveyLetter =>
      'Danke, dass du Train Libre nutzt! Was hilft dir im Alltag und was fehlt dir noch? Ich lese jede Antwort persönlich und nutze deine Ideen, um zu entscheiden, was ich als Nächstes entwickle.';

  @override
  String get surveyTime => 'Ca. 2 Minuten';

  @override
  String get surveyStart => 'Feedback geben';

  @override
  String get surveyLater => 'Später';

  @override
  String get surveyNo => 'Nein, danke';

  @override
  String get surveyUses => 'Wofür nutzt du Train Libre?';

  @override
  String get surveyMultiple => 'Wähle alles aus, was auf dich zutrifft.';

  @override
  String get surveyPrimary => 'Was ist dir am wichtigsten?';

  @override
  String get surveyUseOptions =>
      'Training · Ernährung · Abnehmen · Muskelaufbau · Kraft · Statistiken · Schlaf & Erholung · Gesundheitsdaten · Supplements · KI-Assistent · Trainingsplanung · Gewohnheiten · Sonstiges';

  @override
  String get surveyLayout => 'Was soll im Mittelpunkt stehen?';

  @override
  String get surveyLayoutHint =>
      'Stell dir vor, du öffnest morgen Train Libre. Was möchtest du sehen?';

  @override
  String get surveyLayoutOptions =>
      'Nur Training · Nur Ernährung · Alles zusammen · Selbst zusammenstellen';

  @override
  String get surveyLayoutDetail =>
      'Workouts, Pläne und Kraftwerte · Mahlzeiten, Nährstoffe und Ziele · Training und Ernährung nebeneinander · Ich wähle selbst, welche Bereiche sichtbar sind';

  @override
  String get surveyPriorities => 'Was soll ich als Nächstes entwickeln?';

  @override
  String get surveyRankHint =>
      'Wähle nur aus, was dir wichtig ist. Tippe auf eine Zahl, um den Wunsch nach oben zu rücken, oder auf die Zeile, um ihn zu entfernen.';

  @override
  String get surveyFeatures =>
      'Smartwatch-App · Übungsanimationen · Freunde & Community · Öffentliche Trainingspläne · Mehr Statistiken · Kraftvergleich · Eigene App-Ansicht · Tablet-App · Mahlzeiten planen · KI ohne eigenen API-Key · Private Synchronisierung & Backups · Streaks & Erfolge · Shortcuts & Automatisierung · Bestehende Funktionen verbessern';

  @override
  String get surveyWatch => 'Würdest du Train Libre am Handgelenk nutzen?';

  @override
  String get surveyWatchOptions =>
      'Apple Watch · Wear OS · Garmin · Andere Smartwatch · Vielleicht später · Nein';

  @override
  String get surveyWatchActions => 'Was möchtest du auf der Uhr machen?';

  @override
  String get surveyWatchTasks =>
      'Sätze abschließen · Gewicht und Wiederholungen ändern · Pausentimer nutzen · Herzfrequenz sehen · Ohne Smartphone trainieren · Essen und Wasser eintragen';

  @override
  String get surveySocial => 'Wie wichtig ist dir die Community?';

  @override
  String get surveySocialItems =>
      'Freunden folgen · Fortschritte teilen · Trainingspläne entdecken · Leute entdecken';

  @override
  String get surveyImportance => 'Gar nicht · Wenig · Wichtig · Sehr';

  @override
  String get surveyPublish => 'Würdest du eigene Pläne teilen?';

  @override
  String get surveyPublishing =>
      'Öffentlich · Nur mit Freunden · Vielleicht · Nur Pläne entdecken · Kein Interesse';

  @override
  String get surveyAi => 'Wie möchtest du KI nutzen?';

  @override
  String get surveyAiHint =>
      'Integrierte KI ohne eigenen Schlüssel verursacht für mich laufende Kosten. Nur diese Option wäre kostenpflichtig. Die Grundfunktionen bleiben kostenlos.';

  @override
  String get surveyAiOptions =>
      'Eigenen API-Key behalten · Für integrierte KI bezahlen · Nur kostenlos nutzen · Lieber lokale KI · Ich nutze keine KI · Die Einrichtung war mir unklar';

  @override
  String get surveyPrice => 'Welcher Monatspreis wäre fair?';

  @override
  String get surveyPrices => 'Bis 2 € · 3–5 € · 6–8 € · Ab 9 €';

  @override
  String get surveyStyle => 'Wie soll sich Train Libre anfühlen?';

  @override
  String get surveyStats => 'Umfang der Statistiken';

  @override
  String get surveyStatsOptions => 'Weniger · Genau richtig · Mehr';

  @override
  String get surveyDesign => 'Gestaltung';

  @override
  String get surveyDesignOptions =>
      'Minimalistisch und datenorientiert · Persönlicher und motivierender · Verspielt mit Animationen · Individuell anpassbar';

  @override
  String get surveyMotivation => 'Was würde dich motivieren?';

  @override
  String get surveyRewards =>
      'Streaks · Abzeichen · Wochenberichte · Jahresrückblicke · Farben & Designs · So lassen';

  @override
  String get surveyRating => 'Wie zufrieden bist du mit Train Libre?';

  @override
  String get surveyLow => 'Unzufrieden';

  @override
  String get surveyHigh => 'Sehr zufrieden';

  @override
  String get surveyWrite =>
      'Wenn du eine Sache ändern könntest, welche wäre das?';

  @override
  String get surveyHint => 'Was fehlt dir? Was soll bleiben?';

  @override
  String get surveyPrivate =>
      'Bitte lass persönliche und medizinische Angaben weg.';

  @override
  String get surveyOnce =>
      'Nur deine Antworten gehen mit einer zufälligen Einmalkennung an PostHog EU. Profil, Trainingsdaten und Geräte-ID bleiben außen vor. Die Nutzungsanalyse bleibt aus.';

  @override
  String get surveySend => 'Feedback senden';

  @override
  String get surveySendOnce => 'Einmalig Feedback senden';

  @override
  String get surveyDecline => 'Feedback nicht senden';

  @override
  String get surveySure => 'Bist du dir sicher?';

  @override
  String get surveyHelp => 'Dein Feedback würde mir sehr helfen.';

  @override
  String get surveyOnceShort =>
      'Einmalig an PostHog EU. Die Nutzungsanalyse bleibt aus.';

  @override
  String get surveySendInstead => 'Nein, Feedback senden';

  @override
  String get surveyDiscard => 'Antworten verwerfen?';

  @override
  String get surveyConfirm => 'Ja, verwerfen';

  @override
  String get surveyStay => 'Weiter bearbeiten';

  @override
  String get surveyReassure =>
      'Beim Senden übermittelst du deine Antworten mit einer Einmalkennung. Dein Profil und deine Trainingsdaten werden nicht angehängt. Deine Einstellung zur Nutzungsanalyse bleibt unverändert.';

  @override
  String get surveyThanks => 'Danke für deine Hilfe!';

  @override
  String get surveySent =>
      'Dein Feedback ist angekommen. Ich lese es persönlich, wenn ich die nächsten Schritte für Train Libre plane.';

  @override
  String get surveyError =>
      'Der Versand konnte nicht bestätigt werden. Deine Antworten sind noch da. Bitte versuche es erneut.';

  @override
  String get surveyOptional => 'Alle Fragen sind freiwillig.';

  @override
  String get surveySkip => 'Überspringen';

  @override
  String get surveyEmpty =>
      'Wähle eine Antwort oder schreibe etwas, um Feedback zu senden.';
}
