// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String goalDistanceToTarget(String distance, String target) {
    return '$distance kvar till $target';
  }

  @override
  String get goalTrendLegend => 'Vikttrend';

  @override
  String get goalTargetLegend => 'Mållinje';

  @override
  String get goalNewAction => 'Nytt mål';

  @override
  String get goalPrevious => 'Tidigare mål';

  @override
  String get suppRemovedItems => 'Borttagna kosttillskott';

  @override
  String get suppRemove => 'Ta bort från mina kosttillskott';

  @override
  String get suppRemoved => 'Borttaget från mina kosttillskott';

  @override
  String get suppRestore => 'Lägg till igen';

  @override
  String get suppNotListedNote =>
      'Att ett ämne saknas i listan betyder inte att det är tillåtet.';

  @override
  String get suppInformation => 'Information';

  @override
  String get suppFuture => 'Kommande';

  @override
  String get suppExpired => 'Utgånget';

  @override
  String get suppCurrent => 'Aktuellt';

  @override
  String get suppExplorerTitle => 'Lägg till kosttillskott';

  @override
  String get suppSearch => 'Sök kosttillskott';

  @override
  String get suppFilters => 'Filter';

  @override
  String get suppCategory => 'Kategori';

  @override
  String get suppAll => 'Alla';

  @override
  String get suppMyFilter => 'Mina kosttillskott';

  @override
  String get suppAdded => 'Tillagt';

  @override
  String get suppNotAdded => 'Inte tillagt';

  @override
  String get suppAuthority => 'Idrottsorganisation';

  @override
  String get suppSportStatus => 'Status inom idrotten';

  @override
  String get suppUnknown => 'Okänd';

  @override
  String get suppApply => 'Tillämpa';

  @override
  String get suppReset => 'Återställ';

  @override
  String get suppCreateCustom => 'Skapa eget kosttillskott';

  @override
  String get suppMySupplement => 'Mitt kosttillskott';

  @override
  String get suppAddMine => 'Lägg till';

  @override
  String get suppAbout => 'Om';

  @override
  String get suppEffects => 'Effekter och vetenskapligt stöd';

  @override
  String get suppMedicalUse => 'Medicinsk användning';

  @override
  String get suppAmounts => 'Studerade mängder';

  @override
  String get suppSafety => 'Säkerhet';

  @override
  String get suppEvidence => 'Evidensens kvalitet och källor';

  @override
  String get suppLegal => 'Idrottsregler och rättslig status';

  @override
  String get suppRelated => 'Relaterade ämnen';

  @override
  String get suppEvidenceCertainty => 'Evidensens tillförlitlighet';

  @override
  String get suppPopulation => 'Studiepopulation';

  @override
  String get suppLastReviewed => 'Senast granskat';

  @override
  String get suppSourceList => 'Källor';

  @override
  String get suppOpenSource => 'Öppna källa';

  @override
  String get suppReviewAi => 'AI-genererat · Inte granskat av en människa';

  @override
  String get suppNoMedicalAdvice =>
      'Endast för information. Ersätter inte medicinsk rådgivning.';

  @override
  String get suppLinkExisting => 'Koppla ett befintligt kosttillskott';

  @override
  String get suppAlreadyLinked => 'Den här katalogposten är redan kopplad.';

  @override
  String get suppNoCandidates =>
      'Det finns inga lediga kosttillskott att koppla.';

  @override
  String get suppLinked => 'Kosttillskottet har kopplats.';

  @override
  String get suppLinkError => 'Det gick inte att koppla kosttillskottet.';

  @override
  String get suppNoResults => 'Inga resultat';

  @override
  String get suppCatalogError => 'Det gick inte att öppna katalogen.';

  @override
  String get suppNoValue => 'Inte angivet';

  @override
  String get suppOn => 'På';

  @override
  String get suppOff => 'Av';

  @override
  String get suppLastChecked => 'Senast kontrollerat';

  @override
  String get suppEffective => 'Gäller från';

  @override
  String get suppConditions => 'Villkor';

  @override
  String get suppContentLanguage => 'Innehållets språk';

  @override
  String get suppAllSources => 'Alla källor';

  @override
  String get suppSourceUnavailable => 'Uppgifter om källan saknas';

  @override
  String get suppOther => 'Övrig information';

  @override
  String get suppFormulations => 'Relaterade ämnen';

  @override
  String get suppAddedAction => 'Kosttillskott tillagt';

  @override
  String get settingsWorkoutDisplay => 'Träningsvisning';

  @override
  String get settingsShowWorkoutE1rm => 'Visa uppskattat 1RM';

  @override
  String get settingsShowWorkoutE1rmSubtitle =>
      'Visar uppskattat maxlyft för en repetition i set och passjämförelser.';

  @override
  String get selectDateTitle => 'Välj datum';

  @override
  String get selectTimeTitle => 'Välj tid';

  @override
  String get selectDateTimeTitle => 'Välj datum och tid';

  @override
  String get mealDetailChangeDateTime => 'Ändra datum och tid';

  @override
  String mealMovedToDate(String date) {
    return 'Måltid flyttad till $date';
  }

  @override
  String get removeTimer => 'Ta bort timer';

  @override
  String get connectSuperset => 'Koppla som superset';

  @override
  String get disconnectSuperset => 'Lös upp superset';

  @override
  String get connectSupersetShort => 'Superset';

  @override
  String get disconnectSupersetShort => 'Koppla loss';

  @override
  String get noTimerLabel => 'Ingen timer';

  @override
  String get appTitle => 'Train Libre';

  @override
  String get bannerText => 'Rekommendation / Aktuellt pass';

  @override
  String get calories => 'Kalorier';

  @override
  String get water => 'Vatten';

  @override
  String get protein => 'Protein';

  @override
  String get carbs => 'Kolhydrater';

  @override
  String get fat => 'Fett';

  @override
  String get steps => 'Steg';

  @override
  String get daily => 'Dagligen';

  @override
  String get nowLabel => 'Nu';

  @override
  String get today => 'Idag';

  @override
  String get workoutSection => 'Träningssektion – ännu inte implementerad';

  @override
  String get addMenuTitle => 'Vad vill du lägga till?';

  @override
  String get addFoodOption => 'Lägg till mat';

  @override
  String get addLiquidOption => 'Lägg till dryck';

  @override
  String get searchHintText => 'Sök...';

  @override
  String get mealtypeBreakfast => 'Frukost';

  @override
  String get mealtypeLunch => 'Lunch';

  @override
  String get mealtypeDinner => 'Middag';

  @override
  String get mealtypeSnack => 'Mellanmål';

  @override
  String get waterHeader => 'Vatten och drycker';

  @override
  String get openFoodFactsSource => 'Data från Open Food Facts';

  @override
  String get tabRecent => 'Relevans';

  @override
  String get tabSearch => 'Sök';

  @override
  String get tabFavorites => 'Favoriter';

  @override
  String get fabCreateOwnFood => 'Eget livsmedel';

  @override
  String get recentEmptyState =>
      'Här visas relevanta livsmedel från din dagbok.';

  @override
  String get favoritesEmptyState =>
      'Du har inga favoriter ännu.\nMarkera ett livsmedel med hjärtat för att se det här.';

  @override
  String get searchInitialHint => 'Ange ett sökord.';

  @override
  String get searchNoResults => 'Inga resultat hittades.';

  @override
  String get createFoodScreenTitle => 'Skapa eget livsmedel';

  @override
  String get formFieldName => 'Livsmedlets namn';

  @override
  String get formFieldBrand => 'Varumärke (valfritt)';

  @override
  String get formSectionMainNutrients => 'Huvudnäringsämnen (per 100 g)';

  @override
  String get formFieldCalories => 'Kalorier (kcal)';

  @override
  String get formFieldProtein => 'Protein (g)';

  @override
  String get formFieldCarbs => 'Kolhydrater (g)';

  @override
  String get formFieldFat => 'Fett (g)';

  @override
  String get formSectionOptionalNutrients =>
      'Ytterligare näringsämnen (valfritt, per 100 g)';

  @override
  String get formFieldSugar => 'Varav sockerarter (g)';

  @override
  String get formFieldFiber => 'Fibrer (g)';

  @override
  String get formFieldKj => 'Kilojoule (kJ)';

  @override
  String get formFieldSalt => 'Salt (g)';

  @override
  String get formFieldSodium => 'Natrium (mg)';

  @override
  String get formFieldCalcium => 'Kalcium (mg)';

  @override
  String get buttonSave => 'Spara';

  @override
  String get validatorPleaseEnterName => 'Ange ett namn.';

  @override
  String get validatorPleaseEnterNumber => 'Ange ett giltigt tal.';

  @override
  String snackbarSaveSuccess(String foodName) {
    return '$foodName sparades.';
  }

  @override
  String get foodDetailSegmentPortion => 'Portion';

  @override
  String get foodDetailSegment100g => '100 g';

  @override
  String get foodDetailEnergyGroup => 'Energi';

  @override
  String get foodDetailMacronutrientsGroup => 'Makronäringsämnen';

  @override
  String get foodDetailOtherNutrientsGroup => 'Övriga näringsämnen';

  @override
  String get sugar => 'Socker';

  @override
  String get fiber => 'Fibrer';

  @override
  String get salt => 'Salt';

  @override
  String get caffeine => 'Koffein';

  @override
  String get nutritionScreenTitle => 'Näringsanalys';

  @override
  String get entriesForDateRangeLabel => 'Poster för';

  @override
  String get noEntriesForPeriod => 'Inga poster för denna period ännu.';

  @override
  String get waterEntryTitle => 'Vatten';

  @override
  String get profileScreenTitle => 'Profil';

  @override
  String get profileDailyGoals => 'Dagliga mål';

  @override
  String get profileDailyGoalsCL => 'DAGLIGA MÅL';

  @override
  String get snackbarGoalsSaved => 'Målen sparades!';

  @override
  String get measurementsScreenTitle => 'Mått';

  @override
  String get measurementsEmptyState =>
      'Inga mått registrerade ännu.\nBörja med \"+\"-knappen.';

  @override
  String get addMeasurementDialogTitle => 'Lägg till nytt mått';

  @override
  String get formFieldMeasurementType => 'Typ av mätning';

  @override
  String formFieldMeasurementValue(Object unit) {
    return 'Värde ($unit)';
  }

  @override
  String get validatorPleaseEnterValue => 'Ange ett värde';

  @override
  String get measurementWeight => 'Kroppsvikt';

  @override
  String get measurementFatPercent => 'Kroppsfett';

  @override
  String get measurementNeck => 'Nacke';

  @override
  String get measurementShoulder => 'Axlar';

  @override
  String get measurementChest => 'Bröst';

  @override
  String get measurementLeftBicep => 'Vänster biceps';

  @override
  String get measurementRightBicep => 'Höger biceps';

  @override
  String get measurementLeftForearm => 'Vänster underarm';

  @override
  String get measurementRightForearm => 'Höger underarm';

  @override
  String get measurementAbdomen => 'Mage';

  @override
  String get measurementWaist => 'Midja';

  @override
  String get measurementHips => 'Höfter';

  @override
  String get measurementLeftThigh => 'Vänster lår';

  @override
  String get measurementRightThigh => 'Höger lår';

  @override
  String get measurementLeftCalf => 'Vänster vad';

  @override
  String get measurementRightCalf => 'Höger vad';

  @override
  String get drawerMenuTitle => 'Train Libre-meny';

  @override
  String get drawerDashboard => 'Översikt';

  @override
  String get drawerDataManagement => 'Säkerhetskopia';

  @override
  String get drawerMeasurements => 'Mått';

  @override
  String get dataManagementTitle => 'Säkerhetskopia';

  @override
  String get exportCardTitle => 'Exportera data';

  @override
  String get exportCardDescription =>
      'Sparar alla dina dagboksposter, favoriter och egna livsmedel i en enda säkerhetskopia.';

  @override
  String get exportCardButton => 'Skapa säkerhetskopia';

  @override
  String get importCardTitle => 'Importera data';

  @override
  String get importCardDescription =>
      'Återställer dina data från en tidigare skapad säkerhetskopia. VARNING: All data som för närvarande finns lagrad i appen skrivs över!';

  @override
  String get importCardButton => 'Återställ säkerhetskopia';

  @override
  String get recommendationDefault => 'Logga din första måltid!';

  @override
  String recommendationOverTarget(Object count, Object difference) {
    return 'Senaste $count dagarna: +$difference kcal över målet';
  }

  @override
  String recommendationUnderTarget(Object count, Object difference) {
    return 'Senaste $count dagarna: $difference kcal under målet';
  }

  @override
  String recommendationOnTarget(Object count) {
    return 'Senaste $count dagarna: Målet nått ✅';
  }

  @override
  String get recommendationFirstEntry => 'Toppen, din första post är loggad!';

  @override
  String get dialogConfirmTitle => 'Bekräftelse krävs';

  @override
  String get dialogConfirmImportContent =>
      'Vill du verkligen återställa data från den här säkerhetskopian?\n\nVARNING: Alla dina nuvarande poster, favoriter och egna livsmedel raderas permanent och ersätts.';

  @override
  String get dialogButtonCancel => 'Avbryt';

  @override
  String get dialogButtonOverwrite => 'Ja, skriv över allt';

  @override
  String get snackbarNoFileSelected => 'Ingen fil vald.';

  @override
  String get snackbarImportSuccessTitle => 'Importen lyckades!';

  @override
  String get snackbarImportSuccessContent =>
      'Dina data har återställts. Vi rekommenderar att du startar om appen för korrekt visning.';

  @override
  String get snackbarButtonOK => 'OK';

  @override
  String get snackbarImportError => 'Fel vid import av data.';

  @override
  String get snackbarExportSuccess =>
      'Säkerhetskopian har överlämnats till systemet. Välj en plats att spara den på.';

  @override
  String get snackbarExportFailed => 'Exporten avbröts eller misslyckades.';

  @override
  String get profileUserHeight => 'Längd (cm)';

  @override
  String get workoutRoutinesTitle => 'Rutiner';

  @override
  String get workoutHistoryTitle => 'Träningshistorik';

  @override
  String get workoutHistoryButton => 'Historik';

  @override
  String get emptyRoutinesTitle => 'Inga rutiner hittades';

  @override
  String get emptyRoutinesSubtitle =>
      'Skapa din första rutin eller starta ett fritt träningspass.';

  @override
  String get createFirstRoutineButton => 'Skapa första rutin';

  @override
  String get startEmptyWorkoutButton => 'Fritt pass';

  @override
  String get editRoutineSubtitle =>
      'Tryck för att redigera eller starta passet.';

  @override
  String get startButton => 'Starta';

  @override
  String get addRoutineButton => 'Ny rutin';

  @override
  String get freeWorkoutTitle => 'Fritt pass';

  @override
  String get finishWorkoutButton => 'Avsluta';

  @override
  String get addSetButton => 'Lägg till set';

  @override
  String get addExerciseToWorkoutButton => 'Lägg till övning i passet';

  @override
  String get lastTimeLabel => 'Senast';

  @override
  String get setLabel => 'Set';

  @override
  String kgLabel(String unit) {
    return 'Vikt ($unit)';
  }

  @override
  String get repsLabel => 'Reps';

  @override
  String cardioDistanceLabel(String unit) {
    return 'Distans ($unit)';
  }

  @override
  String get cardioTimeLabel => 'Tid';

  @override
  String get cardioIntensityLabel => 'Intens.';

  @override
  String get cardioIntensityShortLabel => 'Int.';

  @override
  String get restTimerLabel => 'Vila';

  @override
  String get pauseTimerLabel => 'Vilotimer';

  @override
  String get timerOffLabel => 'Av';

  @override
  String get skipButton => 'Hoppa över';

  @override
  String get appInitStarting => 'Startar appen...';

  @override
  String get appInitFailed =>
      'Train Libre kunde inte startas. Dina sparade data har inte raderats. Försök igen.';

  @override
  String get appInitInitializing => 'Initierar...';

  @override
  String get appInitFinalizing => 'Slutför';

  @override
  String get appInitCheckingBackups => 'Kontrollerar säkerhetskopior...';

  @override
  String get appInitSkipDownload => 'Hoppa över nedladdning';

  @override
  String get appInitSkippingRemoteDownload => 'Hoppar över fjärrnedladdning...';

  @override
  String get emptyHistory => 'Inga avslutade träningspass ännu.';

  @override
  String get workoutDetailsTitle => 'Passdetaljer';

  @override
  String get workoutHeartRateSectionTitle => 'Puls';

  @override
  String get workoutHeartRateAverageLabel => 'Snitt';

  @override
  String get workoutHeartRateMaxLabel => 'Max';

  @override
  String get workoutHeartRateMinLabel => 'Min';

  @override
  String get workoutHeartRateQualityReady => 'Bra täckning';

  @override
  String get workoutHeartRateQualityLimited => 'Begränsad data';

  @override
  String get workoutHeartRateQualityInsufficient => 'Mycket gles data';

  @override
  String get workoutHeartRateQualityNoData => 'Ingen data';

  @override
  String get workoutHeartRateNoDataGeneral =>
      'Inga pulsmätningar hittades för detta träningspass.';

  @override
  String get workoutHeartRateNoDataPermission =>
      'Behörighet till puls krävs för att visa träningens puls.';

  @override
  String get workoutHeartRateNoDataUnavailable =>
      'Pulsdata är för närvarande inte tillgänglig på den här enheten.';

  @override
  String get workoutHeartRateNoDataWorkoutNotFinished =>
      'Pulssammanfattningen visas efter ett avslutat träningspass.';

  @override
  String get workoutHeartRateNoDataInvalidWindow =>
      'Tidsintervallet för passet är ogiltigt, så pulsen kan inte analyseras.';

  @override
  String get workoutHeartRateNoDataQueryFailed =>
      'Det gick inte att läsa pulsdata för detta träningspass.';

  @override
  String get workoutHeartRateLimitedChartHint =>
      'För få sammanhängande mätpunkter för ett tillförlitligt diagram.';

  @override
  String workoutHeartRateSampleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mätpunkter',
      one: '1 mätpunkt',
      zero: 'Inga mätpunkter',
    );
    return '$_temp0';
  }

  @override
  String get workoutNotFound => 'Träningspasset hittades inte.';

  @override
  String get totalVolumeLabel => 'Total volym';

  @override
  String get notesLabel => 'Anteckningar';

  @override
  String get workoutImportTitle => 'Extern träningsimport';

  @override
  String get workoutImportDescription =>
      'Importera din träningshistorik från en CSV- eller Excel-exportfil.';

  @override
  String workoutImportPreviewSummary(int workouts, int sets, int duplicates) {
    return '$workouts träningspass och $sets set är redo. $duplicates befintliga pass hoppas över.';
  }

  @override
  String get workoutImportHevyInstructions =>
      'Hevy-export identifierad. Exportera från Profile > Settings > Export & Import Data > Export Data > Export Workouts.';

  @override
  String get workoutImportStrongInstructions =>
      'Strong-export identifierad. Välj \"Export Strong Data\" på iOS eller \"Export Data\" på Android i inställningarna.';

  @override
  String get workoutImportGenericInstructions =>
      'Allmän CSV- eller Excel-fil identifierad. Bekräfta viktenheten före import.';

  @override
  String workoutImportPreviewInvalidRows(int count) {
    return '$count rader med saknat eller ogiltigt datum hoppas över.';
  }

  @override
  String get onboardingWorkoutImportHint =>
      'Loggar du redan träning någon annanstans? Importera din historik i nästa steg eller senare under Inställningar > Data och säkerhetskopiering.';

  @override
  String get onboardingWorkoutImportTitle =>
      'Vill du ta med dig din träningshistorik?';

  @override
  String get onboardingWorkoutImportDescription =>
      'Importera din träningshistorik från Hevy, Strong eller en CSV-fil. Du kan granska en förhandsvisning innan något läggs till.';

  @override
  String get onboardingWorkoutImportButton => 'Välj exportfil';

  @override
  String get onboardingWorkoutImportLater => 'Jag gör det senare';

  @override
  String get onboardingWorkoutImportPrivacy =>
      'Din export bearbetas lokalt på den här enheten. Om pseudonymiserad användningsstatistik är aktiverad kan importstatusen registreras; träningsdetaljer från importen inkluderas inte.';

  @override
  String get workoutImportButton => 'Importera träningsdata';

  @override
  String workoutImportSuccess(Object count) {
    return '$count träningspass importerades!';
  }

  @override
  String get workoutImportFailed => 'Importen misslyckades. Kontrollera filen.';

  @override
  String get importUnitSelectionTitle => 'Importenhet';

  @override
  String get importUnitSelectionDescription =>
      'Vilken enhet används för datan i filen?';

  @override
  String get unitMetricLabel => 'Metrisk (kg)';

  @override
  String get unitImperialLabel => 'Imperial (lbs)';

  @override
  String get excelExportButton => 'Fullständig dataexport (.xlsx)';

  @override
  String get exportWorkoutHistory => 'Träningshistorik';

  @override
  String get exportNutritionDiary => 'Kostdagbok';

  @override
  String get exportMeasurements => 'Mått';

  @override
  String get startWorkout => 'Starta pass';

  @override
  String get addMeasurement => 'Lägg till mått';

  @override
  String get filterToday => 'Idag';

  @override
  String get filter7Days => '7 dagar';

  @override
  String get filter30Days => '30 dagar';

  @override
  String get filter30DaysShort => '30D';

  @override
  String get filter90DaysShort => '90D';

  @override
  String get filter180DaysShort => '180D';

  @override
  String get filter1DayShort => '1D';

  @override
  String get filter7DaysShort => '7D';

  @override
  String get filter1MonthShort => '1M';

  @override
  String get filter3MonthsShort => '3M';

  @override
  String get filter6MonthsShort => '6M';

  @override
  String get filter1YearShort => '1Å';

  @override
  String get filterMax => 'MAX';

  @override
  String get filterAll => 'Alla';

  @override
  String get showLess => 'Visa mindre';

  @override
  String get showMoreDetails => 'Visa mer detaljer';

  @override
  String get deleteConfirmTitle => 'Bekräfta borttagning';

  @override
  String get deleteConfirmContent =>
      'Vill du verkligen ta bort den här posten?';

  @override
  String get cancel => 'Avbryt';

  @override
  String get delete => 'Ta bort';

  @override
  String get save => 'Spara';

  @override
  String get unsavedChangesTitle => 'Osparade ändringar';

  @override
  String get unsavedChangesContent =>
      'Du har osparade ändringar. Vill du spara dem innan du lämnar sidan?';

  @override
  String get share => 'Dela';

  @override
  String get shareWorkout => 'Dela träningspass';

  @override
  String get shareRoutine => 'Dela rutin';

  @override
  String get shareAsImage => 'Dela som bild';

  @override
  String get shareAsText => 'Dela som text';

  @override
  String get shareWebLink => 'Dela webblänk';

  @override
  String get shareFormattedText => 'Dela som formaterad text';

  @override
  String get sharePortableJson => 'Exportera som JSON / data';

  @override
  String get shareCopyJson => 'Kopiera JSON';

  @override
  String get shareJsonCopied => 'JSON kopierad till urklipp';

  @override
  String get shareJsonFile => 'Dela JSON-fil';

  @override
  String get shareImportFile => 'Importera delad JSON-fil';

  @override
  String get shareImportSectionTitle => 'Importera delat innehåll';

  @override
  String get shareImportSectionDescription =>
      'Importera rutiner, träningsplaner, recept eller träningspass från en JSON-fil, eller klistra in JSON-text som ett AI-svar. Granska innehållet innan du importerar.';

  @override
  String get shareImportPasteButton => 'Klistra in JSON-text';

  @override
  String get shareImportPasteTitle => 'Importera JSON-text';

  @override
  String get shareImportPasteDescription =>
      'Klistra in hela Train Libre-JSON-innehållet här. Du kan granska det innan du sparar.';

  @override
  String get shareImportPasteHint => 'Klistra in JSON här';

  @override
  String get shareImportReplaceWarning =>
      'Det öppna innehållet ersätts helt. Avslutade träningspass och äldre planversioner förblir oförändrade.';

  @override
  String get shareImportAddWarning =>
      'Det här innehållet importeras som en ny post. Befintliga rutiner, träningsplaner, recept och pass förblir oförändrade.';

  @override
  String get shareImportPreview => 'Importera delat objekt';

  @override
  String get shareImportConfirm => 'Importera till Train Libre';

  @override
  String get shareImportSuccess => 'Importerades';

  @override
  String get shareImportInvalid =>
      'Det här delade objektet kunde inte importeras.';

  @override
  String get shareImportRetry => 'Försök igen';

  @override
  String get sharePlanWeekly => 'Veckoplan';

  @override
  String get sharePlanSequence => 'Träningssekvens';

  @override
  String get shareRestDay => 'Vilodag';

  @override
  String get shareDay => 'Dag';

  @override
  String get shareDays => 'dagar';

  @override
  String get sharePortions => 'Portioner';

  @override
  String get shareIngredients => 'Ingredienser';

  @override
  String get shareRestSeconds => 'Vila (sekunder)';

  @override
  String get shareTargetMuscles => 'Målmuskler';

  @override
  String get shareTotal => 'Totalt';

  @override
  String get sharedFromTrainLibre => 'Delat från Train Libre';

  @override
  String get sharedWithTrainLibre => 'Delat med Train Libre';

  @override
  String get shareImageSummary => 'Sammanfattning';

  @override
  String get shareImageExercises => 'Övningar';

  @override
  String get shareImageMuscleFocus => 'Muskelfokus';

  @override
  String get shareImageMinimal => 'Minimal';

  @override
  String get volume => 'Volym';

  @override
  String moreExercises(int count) {
    return '+ $count fler övningar';
  }

  @override
  String shareSetNumber(int number) {
    return 'Set $number';
  }

  @override
  String get repsShort => 'reps';

  @override
  String get shareFailed => 'Delningen misslyckades';

  @override
  String get workoutShareTitle => 'Träningspass';

  @override
  String get routineShareTitle => 'Rutin';

  @override
  String get setTypeWarmup => 'Uppvärmning';

  @override
  String get setTypeWork => 'Arbetsset';

  @override
  String get setTypeFailure => 'Till utmattning';

  @override
  String get setTypeDropset => 'Dropset';

  @override
  String get setTypeSuperset => 'Superset';

  @override
  String get setTypeOther => 'Övrigt';

  @override
  String get setTypeWarmupSuffix => 'Uppvärmning';

  @override
  String get setTypeFailureSuffix => 'Till utmattning';

  @override
  String get setTypeDropsetSuffix => 'Dropset';

  @override
  String get setTypeSupersetSuffix => 'Superset';

  @override
  String get setTypeOtherSuffix => 'Övrigt';

  @override
  String warmupSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uppvärmningsset',
      one: '1 uppvärmningsset',
    );
    return '$_temp0';
  }

  @override
  String workSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arbetsset',
      one: '1 arbetsset',
    );
    return '$_temp0';
  }

  @override
  String failureSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count set till utmattning',
      one: '1 set till utmattning',
    );
    return '$_temp0';
  }

  @override
  String dropsetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dropset',
      one: '1 dropset',
    );
    return '$_temp0';
  }

  @override
  String supersetSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count superset',
      one: '1 superset',
    );
    return '$_temp0';
  }

  @override
  String otherSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count andra set',
      one: '1 annat set',
    );
    return '$_temp0';
  }

  @override
  String warmupCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uppvärmn.',
      one: '1 uppvärmn.',
    );
    return '$_temp0';
  }

  @override
  String workCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arbets.',
      one: '1 arbets.',
    );
    return '$_temp0';
  }

  @override
  String failureCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count utmattning',
      one: '1 utmattning',
    );
    return '$_temp0';
  }

  @override
  String dropsetCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dropset',
      one: '1 dropset',
    );
    return '$_temp0';
  }

  @override
  String supersetCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count superset',
      one: '1 superset',
    );
    return '$_temp0';
  }

  @override
  String otherCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count övriga',
      one: '1 övrigt',
    );
    return '$_temp0';
  }

  @override
  String get shareExercisesLabel => 'övningar';

  @override
  String get shareSetsLabel => 'set';

  @override
  String get shareSetLabel => 'set';

  @override
  String get tabBaseFoods => 'Baslivsmedel';

  @override
  String get baseFoodsEmptyState =>
      'Det här avsnittet kommer snart att fyllas med en utvald lista över baslivsmedel som frukt, grönsaker med mera.';

  @override
  String get noBrand => 'Inget varumärke';

  @override
  String get unknown => 'Okänd';

  @override
  String backupFileSubject(String timestamp) {
    return 'Train Libre-säkerhetskopia - $timestamp';
  }

  @override
  String foodItemSubtitle(String brand, int calories) {
    return '$brand - $calories kcal / 100 g';
  }

  @override
  String foodListSubtitle(int grams, String time) {
    return '$grams g - $time';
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
  String get exerciseCatalogTitle => 'Övningskatalog';

  @override
  String get filterByMuscle => 'Filtrera efter muskelgrupp';

  @override
  String get noExercisesFound => 'Inga övningar hittades.';

  @override
  String get noDescriptionAvailable => 'Ingen beskrivning tillgänglig.';

  @override
  String get filterByCategory => 'Filtrera efter kategori';

  @override
  String get edit => 'Redigera';

  @override
  String get repsLabelShort => 'reps';

  @override
  String get titleNewRoutine => 'Ny rutin';

  @override
  String get titleEditRoutine => 'Redigera rutin';

  @override
  String get editRoutine => 'Redigera rutin';

  @override
  String get validatorPleaseEnterRoutineName => 'Ange ett namn på rutinen.';

  @override
  String get snackbarRoutineCreated => 'Rutin skapad. Lägg nu till övningar.';

  @override
  String get snackbarRoutineSaved => 'Rutin sparad.';

  @override
  String get saveAsRoutineButton => 'Spara som rutin';

  @override
  String get saveAsRoutineTitle => 'Spara som rutin';

  @override
  String get saveAsRoutinePrompt => 'Ange ett namn på den nya rutinen:';

  @override
  String get saveAsRoutineSuccess => 'Rutin skapad!';

  @override
  String get snackbarRoutineSavedAction => 'Visa';

  @override
  String get formFieldRoutineName => 'Rutinens namn';

  @override
  String get emptyStateAddFirstExercise => 'Lägg till din första övning.';

  @override
  String setCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count set',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String get fabAddExercise => 'Lägg till övning';

  @override
  String get drawerExerciseCatalog => 'Övningskatalog';

  @override
  String get lastWorkoutTitle => 'Senaste passet';

  @override
  String get repeatButton => 'Upprepa';

  @override
  String get weightHistoryTitle => 'Vikthistorik';

  @override
  String get hideSummary => 'Dölj sammanfattning';

  @override
  String get showSummary => 'Visa sammanfattning';

  @override
  String get exerciseDataAttribution => 'Övningsdata från OpenExerciseDB';

  @override
  String get exerciseDataLicense => 'Licens för övningsdata';

  @override
  String get exerciseDataUpstream => 'Delvis härledd från wger';

  @override
  String get duplicate => 'Duplicera';

  @override
  String deleteRoutineConfirmContent(String routineName) {
    return 'Är du säker på att du vill ta bort rutinen \"$routineName\" permanent?';
  }

  @override
  String get editPauseTimeTitle => 'Redigera vilotid';

  @override
  String get pauseInSeconds => 'Vila i sekunder';

  @override
  String get editPauseTime => 'Redigera vila';

  @override
  String pauseDuration(int seconds) {
    return '$seconds sekunders vila';
  }

  @override
  String maxPauseDuration(int seconds) {
    return 'Vila upp till $seconds s';
  }

  @override
  String get deleteWorkoutConfirmContent =>
      'Är du säker på att du vill ta bort det här loggade passet permanent?';

  @override
  String get removeExercise => 'Ta bort övning';

  @override
  String get deleteExerciseConfirmTitle => 'Ta bort övning?';

  @override
  String deleteExerciseConfirmContent(String exerciseName) {
    return 'Är du säker på att du vill ta bort \"$exerciseName\" från den här rutinen?';
  }

  @override
  String get doneButtonLabel => 'Klar';

  @override
  String get setRestTimeButton => 'Ställ in vilotid';

  @override
  String get deleteExerciseButton => 'Ta bort övning';

  @override
  String get deleteCustomExerciseTitle => 'Ta bort egen övning';

  @override
  String deleteCustomExerciseBody(String name) {
    return 'Detta tar bort \"$name\" permanent. Åtgärden kan inte ångras.';
  }

  @override
  String get deleteCustomExerciseWithLogsWarning =>
      'Den här övningen finns i din träningshistorik. Dina loggposter sparas, men länken till övningen tas bort.';

  @override
  String get deleteCustomExerciseWithRoutinesWarning =>
      'Den här övningen används i en eller flera rutiner. Den tas bort från dessa rutiner.';

  @override
  String get deleteCustomExerciseSuccess => 'Övningen togs bort.';

  @override
  String get restOverLabel => 'Vilan är slut';

  @override
  String get workoutRunningLabel => 'Passet pågår …';

  @override
  String get continueButton => 'Fortsätt';

  @override
  String get discardButton => 'Kassera';

  @override
  String get workoutStatsTitle => 'Träning (7 dagar)';

  @override
  String get workoutsLabel => 'Pass';

  @override
  String get durationLabel => 'Tid';

  @override
  String get clearDuration => 'Rensa tid';

  @override
  String get volumeLabel => 'Volym';

  @override
  String get setsLabel => 'Set';

  @override
  String get muscleSplitLabel => 'Muskelfördelning';

  @override
  String get snackbar_could_not_open_open_link => 'Kunde inte öppna länken';

  @override
  String get chart_no_data_for_period => 'Inga diagramdata för denna period';

  @override
  String get amount_in_milliliters => 'Mängd';

  @override
  String get amount_in_grams => 'Mängd i gram';

  @override
  String get meal_label => 'Måltid';

  @override
  String get add_to_water_intake => 'Lägg till i vattenintag';

  @override
  String get create_exercise_screen_title => 'Skapa egen övning';

  @override
  String get exercise_name_label => 'Övningens namn';

  @override
  String get category_label => 'Kategori';

  @override
  String get description_optional_label => 'Beskrivning (valfritt)';

  @override
  String get primary_muscles_label => 'Primära muskler';

  @override
  String get primary_muscles_hint => 't.ex. Bröst, Triceps';

  @override
  String get secondary_muscles_label => 'Sekundära muskler (valfritt)';

  @override
  String get secondary_muscles_hint => 't.ex. Axlar';

  @override
  String get fluidNameLabel => 'Namn';

  @override
  String get sugarPer100mlLabel => 'Socker (g / 100 ml)';

  @override
  String get set_type_normal => 'Normalt';

  @override
  String get set_type_warmup => 'Uppvärmning';

  @override
  String get set_type_failure => 'Till utmattning';

  @override
  String get set_type_dropset => 'Dropset';

  @override
  String get set_type_info => 'Info och förklaringar';

  @override
  String get set_type_normal_help =>
      'Ett vanligt arbetsset. Efter uppvärmning är det första ofta ditt tunga fokusset; det räknas till progressionen.';

  @override
  String get set_type_warmup_help =>
      'Värm upp genom att gradvis öka vikten. Räknas inte till progressionen.';

  @override
  String get set_type_failure_help =>
      'Ett arbetsset som körs tills inga fler strikta repetitioner är möjliga. Räknas till progressionen.';

  @override
  String get set_type_dropset_help =>
      'Sänk vikten direkt efter ett arbetsset och fortsätt. Räknas inte till progressionen.';

  @override
  String get set_reps_hint => '8-12';

  @override
  String get data_export_button => 'Exportera';

  @override
  String get data_import_button => 'Importera';

  @override
  String get snackbar_button_ok => 'OK';

  @override
  String get measurement_session_detail_view =>
      'Detaljvy för mätningstillfälle';

  @override
  String get unit_grams => 'g';

  @override
  String get unit_kcal => 'kcal';

  @override
  String get delete_profile_picture_button => 'Ta bort profilbild';

  @override
  String get attribution_title => 'Erkännanden';

  @override
  String get add_liquid_title => 'Logga dryck';

  @override
  String get add_button => 'Lägg till';

  @override
  String get discard_button => 'Kassera';

  @override
  String get continue_workout_button => 'Fortsätt';

  @override
  String get minimizeWorkoutButton => 'Minimera';

  @override
  String get soon_available_snackbar => 'Den här vyn blir tillgänglig snart';

  @override
  String get start_button => 'Starta';

  @override
  String get today_overview_text => 'I KORTHET';

  @override
  String get quick_add_text => 'SNABBLÄGG TILL';

  @override
  String get scann_barcode_capslock => 'Skanna streckkod';

  @override
  String get protocol_today_capslock => 'PROTOKOLL';

  @override
  String get my_plans_capslock => 'MINA PLANER';

  @override
  String get overview_capslock => 'ÖVERSIKT';

  @override
  String get manage_all_plans => 'Hantera alla planer';

  @override
  String get workoutSectionStart => 'Starta';

  @override
  String get workoutSectionMyPlans => 'Mina planer';

  @override
  String get emptyStateWorkoutRoutinesCallout =>
      'Skapa din första rutin för att spåra dina pass på gymmet på ett strukturerat sätt.';

  @override
  String get workoutSectionHistoryLibrary => 'Historik och bibliotek';

  @override
  String get workoutAllRoutines => 'Alla rutiner';

  @override
  String get workoutEntryWorkouts => 'Träningspass';

  @override
  String get free_training => 'fritt pass';

  @override
  String get my_consistency => 'MIN KONSISTENS';

  @override
  String get calendar_currently_not_available =>
      'Kalendervyn blir tillgänglig snart.';

  @override
  String get datePickerCalendar => 'Kalendervy';

  @override
  String get datePickerWheel => 'Hjulvy';

  @override
  String get in_depth_analysis => 'DJUPANALYS';

  @override
  String get body_measurements => 'Kroppsmått';

  @override
  String get measurements_description =>
      'Analysera vikt, kroppsfettprocent och omfång.';

  @override
  String get nutrition_description => 'Utvärdera makros, kalorier och trender.';

  @override
  String get training_analysis => 'Träningsanalys';

  @override
  String get training_analysis_description =>
      'Följ volym, styrka och progression.';

  @override
  String get load_dots => 'laddar...';

  @override
  String get profile_capslock => 'PROFIL';

  @override
  String get settings_capslock => 'INSTÄLLNINGAR';

  @override
  String get settingsTitle => 'Inställningar';

  @override
  String get settingsUpdateFoodDatabase => 'Uppdatera databaser';

  @override
  String get settingsUpdateFoodDatabaseSubtitle =>
      'Sök manuellt efter uppdateringar av livsmedels- och övningsdatabaserna.';

  @override
  String get settingsUpdateFoodDatabaseSuccess =>
      'Databaserna har uppdaterats.';

  @override
  String settingsUpdateFoodDatabaseError(String error) {
    return 'Fel vid uppdatering av databaser: $error';
  }

  @override
  String get settingsGuidedTourSectionTitle => 'Guidad tur';

  @override
  String get settingsRestartAppTourTitle => 'Starta om app-turen';

  @override
  String get settingsRestartAppTourSubtitle =>
      'Kör den korta genomgången i appen igen.';

  @override
  String get my_goals => 'Mina mål';

  @override
  String get my_goals_description => 'Justera kalorier, makros och vatten.';

  @override
  String get backup_and_import => 'Säkerhetskopiering och import';

  @override
  String get backup_and_import_description =>
      'Skapa säkerhetskopior, återställ och importera data.';

  @override
  String get feedbackReportSettingsSectionTitle => 'Support';

  @override
  String get feedbackReportSettingsEntryTitle => 'Skicka feedback';

  @override
  String get feedbackReportSettingsEntrySubtitle =>
      'Skapa en lokal diagnostikrapport och välj hur du vill dela den.';

  @override
  String get about_and_legal_capslock => 'OM OCH JURIDISKT';

  @override
  String get feedbackReportScreenTitle => 'Feedbackrapport';

  @override
  String get feedbackReportPrivacyTitle => 'Integritet först';

  @override
  String get feedbackReportPrivacyBody =>
      'Den här rapporten skapas lokalt på din enhet. Inget skickas automatiskt. Endast det du ser i förhandsvisningen inkluderas när du väljer kopiera, spara, dela eller mejla. E-post öppnar ett utkast till feedback@schotte.me så att du kan granska, redigera eller avbryta innan du skickar.';

  @override
  String get feedbackReportOptionalNoteTitle => 'Valfri anteckning';

  @override
  String get feedbackReportOptionalNoteLabel => 'Din anteckning (valfritt)';

  @override
  String get feedbackReportOptionalNoteHint =>
      'Beskriv vad som hände, förväntat beteende och steg för att återskapa felet.';

  @override
  String get feedbackReportIncludeSectionTitle => 'Inkludera i rapporten';

  @override
  String get feedbackReportIncludeAdaptiveNutrition =>
      'Adaptiv näringsdiagnostik';

  @override
  String get feedbackReportIncludeBackupRestore =>
      'Diagnostik för säkerhetskopiering/återställning';

  @override
  String get feedbackReportIncludePerformance =>
      'Prestandalogg (bildrutetider)';

  @override
  String get settingsPerformanceLogTitle => 'Prestandalogg';

  @override
  String get settingsPerformanceLogSubtitle =>
      'Visar vilka vyer som tappar bildrutor';

  @override
  String get performanceLogIntro =>
      'Registrerar uppdateringsfrekvens och tappade bildrutor på den här enheten. Körs i bakgrunden och lämnar bara enheten när du delar loggen.';

  @override
  String get performanceLogDeviceLabel => 'Enhet';

  @override
  String get performanceLogDisplayLabel => 'Skärm';

  @override
  String get performanceLogFramesLabel => 'Bildrutor';

  @override
  String get performanceLogJankLabel => 'Tappade bildrutor';

  @override
  String get performanceLogStallsLabel => 'Frysningar';

  @override
  String get performanceLogCopyButton => 'Kopiera';

  @override
  String get performanceLogShareButton => 'Dela';

  @override
  String get performanceLogCopiedSnack => 'Prestandaloggen kopierad.';

  @override
  String get performanceLogScreensSection => 'Vyer';

  @override
  String get performanceLogEmpty => 'Inga bildrutor registrerade ännu.';

  @override
  String get performanceLogStallsSection => 'Frysningar (UI-tråden blockerad)';

  @override
  String get performanceLogStartupSection => 'Start och återupptagande';

  @override
  String get performanceLogStartupEmpty => 'Ingen start uppmätt ännu.';

  @override
  String get performanceLogStartupCold => 'Kallstart';

  @override
  String get performanceLogStartupResume => 'Återupptagande';

  @override
  String get performanceLogStartupUnattributed =>
      'Ramverk och första rendering';

  @override
  String get performanceLogSevereLabel => 'allvarlig';

  @override
  String get performanceLogPauseTitle => 'Pausa inspelning';

  @override
  String get performanceLogResetTitle => 'Återställ mätningar';

  @override
  String get performanceLogResetDialogBody =>
      'Alla registrerade bildrutestatistiker och frysningar tas bort. Inspelningen börjar om från noll efteråt.';

  @override
  String get performanceLogResetConfirm => 'Återställ';

  @override
  String get performanceLogResetDoneSnack => 'Mätningarna återställdes.';

  @override
  String get feedbackReportIncludeUserNote => 'Användaranteckning';

  @override
  String get feedbackReportGeneratePreview => 'Visa förhandsgranskning';

  @override
  String get feedbackReportHidePreview => 'Dölj förhandsgranskning';

  @override
  String get feedbackReportPreviewTitle => 'Förhandsvisning';

  @override
  String get feedbackReportActionCopy => 'Kopiera';

  @override
  String get feedbackReportActionSave => 'Spara';

  @override
  String get feedbackReportActionShare => 'Dela';

  @override
  String get feedbackReportActionEmail => 'E-post';

  @override
  String get feedbackReportCopied => 'Rapporten kopierades till urklipp.';

  @override
  String get feedbackReportSavedToTemporaryFile =>
      'Sparad till en temporär rapportfil.';

  @override
  String get feedbackReportShareCompleted => 'Delningsmenyn öppnad.';

  @override
  String get feedbackReportShareCanceled => 'Delningen avbröts.';

  @override
  String get feedbackReportEmailOpenFailed => 'Kunde inte öppna e-postappen.';

  @override
  String get feedbackReportEmailSubject => 'Train Libre feedbackrapport';

  @override
  String get feedbackReportReportTitle => 'Train Libre feedbackrapport';

  @override
  String get feedbackReportReportGeneratedAt => 'Skapad';

  @override
  String get feedbackReportReportAppVersion => 'Appversion';

  @override
  String get feedbackReportReportBuildNumber => 'Byggnummer';

  @override
  String get feedbackReportReportPlatform => 'Plattform';

  @override
  String get feedbackReportReportOsVersion => 'OS-version';

  @override
  String get feedbackReportUnavailable => 'ej tillgänglig';

  @override
  String get feedbackReportSectionUserNote => 'Användaranteckning';

  @override
  String get feedbackReportSectionAdaptiveNutrition =>
      'Adaptiv näringsdiagnostik';

  @override
  String get feedbackReportSectionBackupRestore =>
      'Diagnostik för säkerhetskopiering/återställning';

  @override
  String get attribution_and_license => 'Erkännanden och licenser';

  @override
  String get data_from_off_and_wger => 'Data från Open Food Facts och wger.';

  @override
  String get app_version => 'Appversion';

  @override
  String get all_measurements => 'ALLA MÅTT';

  @override
  String get all_measurements_no_cap => 'Alla mått';

  @override
  String get date_and_time_of_measurement => 'Datum och tid för mätning';

  @override
  String get onbWelcomeTitle => 'Välkommen till Train Libre';

  @override
  String get onbWelcomeBody =>
      'Låt oss börja med att ställa in personliga mål som vägleder din träning och kost.';

  @override
  String get onbTrackTitle => 'Spåra allt';

  @override
  String get onbTrackBody =>
      'Logga kost, träningspass och mått — allt på ett ställe.';

  @override
  String get onbPrivacyTitle => 'Offline först och integritet';

  @override
  String get onbPrivacyBody =>
      'Train Libre lagrar uppgifter främst på enheten. Valfria funktioner kan skicka eller kopiera data utanför enheten.';

  @override
  String get onbFinishTitle => 'Allt klart';

  @override
  String get onbFinishBody =>
      'Du är redo att utforska appen. Du kan ändra inställningarna när som helst.';

  @override
  String get onbFinishCta => 'Nu kör vi!';

  @override
  String get onbShowTutorialAgain => 'Visa introduktionen igen';

  @override
  String get appTourOfferTitle => 'Vill du ta en snabb rundtur i appen?';

  @override
  String get appTourOfferBody =>
      'Få en kort genomgång av appens huvuddelar. Du kan hoppa över nu och starta om senare i Inställningar.';

  @override
  String get appTourOfferStart => 'Starta rundtur';

  @override
  String get appTourOfferSkip => 'Kanske senare';

  @override
  String get appTourSkip => 'Hoppa över';

  @override
  String get appTourNext => 'Nästa';

  @override
  String get appTourDone => 'Klar';

  @override
  String get appTourStepNavigationTitle => 'Huvudnavigering';

  @override
  String get appTourStepNavigationBody =>
      'Använd flikarna längst ned för att växla mellan Dagbok, Träning, Statistik och Kost.';

  @override
  String get appTourStepQuickActionsTitle => 'Snabbåtgärder';

  @override
  String get appTourStepQuickActionsBody =>
      'Tryck på plusknappen för att snabbt lägga till mat, dryck, mått, träningspass och mer.';

  @override
  String get appTourStepDiaryTitle => 'Dagbok';

  @override
  String get appTourStepDiaryBody =>
      'Dagboken är din dagliga översikt. Följ måltider, vätska, kosttillskott och din dag i korthet.';

  @override
  String get appTourStepWorkoutTitle => 'Träning';

  @override
  String get appTourStepWorkoutBody =>
      'Under Träning startar du pass, hanterar rutiner och granskar din träningshistorik.';

  @override
  String get appTourStepNutritionTitle => 'Kost';

  @override
  String get appTourStepNutritionBody =>
      'Under Kost planerar du måltider, följer mål och använder verktyg som måltidsmallar.';

  @override
  String get appTourStepStatisticsTitle => 'Statistik';

  @override
  String get appTourStepStatisticsBody =>
      'Statistiken visar trender och framsteg så att du förstår hur dina data utvecklas över tid.';

  @override
  String get appTourRestartTitle => 'Visa app-turen';

  @override
  String get appTourRestartSubtitle =>
      'Gå igenom introduktionen och viktiga funktioner igen';

  @override
  String get onbSetGoalsCta => 'Ställ in mål';

  @override
  String get onbHeaderTitle => 'Introduktion';

  @override
  String get onbHeaderSkip => 'Hoppa över';

  @override
  String get onbBack => 'Tillbaka';

  @override
  String get onbNext => 'Nästa';

  @override
  String get onbGuideTitle => 'Så fungerar guiden';

  @override
  String get onbGuideBody =>
      'Svep mellan bilderna eller tryck på Nästa. Tryck på knapparna på varje sida för att testa funktioner. Du kan avsluta när som helst med Hoppa över.';

  @override
  String get onbCtaOpenNutrition => 'Öppna kost';

  @override
  String get onbCtaLearnMore => 'Läs mer';

  @override
  String get onbBadgeDone => 'Klar';

  @override
  String get onbTipSetGoals => 'Tips: justera dina mål först';

  @override
  String get onbTipAddEntry => 'Tips: lägg till en post idag';

  @override
  String get onbTipLocalControl => 'Du har lokal kontroll över all din data';

  @override
  String get onbTrackHowBody =>
      'Så loggar du kost:\n• Öppna fliken Dagbok.\n• Tryck på +-knappen.\n• Sök produkter eller skanna en streckkod.\n• Justera portion och tid.\n• Spara i din dagbok.';

  @override
  String get onbMeasureTitle => 'Spåra mått';

  @override
  String get onbMeasureBody =>
      'Så lägger du till mått:\n• Öppna fliken Statistik.\n• Tryck på +-knappen.\n• Välj ett mått (t.ex. vikt, midja, kroppsfett).\n• Ange värde och tid.\n• Spara i din historik.';

  @override
  String get onbTipMeasureToday =>
      'Tips: lägg till dagens vikt för att starta din graf';

  @override
  String get onbTrainTitle => 'Träna med rutiner';

  @override
  String get onbTrainBody =>
      'Skapa en rutin och starta ett pass:\n• Öppna fliken Träning.\n• Tryck på Skapa rutin för att lägga till övningar och set.\n• Spara rutinen.\n• Tryck på Starta för att börja, eller välj \"Fritt pass\".';

  @override
  String get onbTipStartWorkout =>
      'Tips: starta ett fritt pass för att logga en snabb session';

  @override
  String get unitsSection => 'Enheter';

  @override
  String get weightUnit => 'Viktenhet';

  @override
  String get lengthUnit => 'Längdenhet';

  @override
  String get comingSoon => 'Kommer snart';

  @override
  String get noFavorites => 'Inga favoriter';

  @override
  String get nothingTrackedYet => 'Inget loggat ännu';

  @override
  String snackbarBarcodeNotFound(String barcode) {
    return 'Ingen produkt hittades för streckkod \"$barcode\".';
  }

  @override
  String get categoryHint => 't.ex. Bröst, Rygg, Ben...';

  @override
  String get validatorPleaseEnterCategory => 'Ange en kategori.';

  @override
  String get dialogEnterPasswordImport =>
      'Ange lösenord för att importera säkerhetskopia';

  @override
  String get dataManagementBackupTitle => 'Train Libre-säkerhetskopia';

  @override
  String get dataManagementBackupDescription =>
      'Säkerhetskopiera eller återställ dina Train Libre-poster och förhandsvisningsbilder. Originalfoton stannar kvar på den här enheten.';

  @override
  String get exportEncrypted => 'Exportera krypterat';

  @override
  String get dialogPasswordForExport => 'Lösenord för krypterad export';

  @override
  String get snackbarEncryptedBackupShared => 'Krypterad säkerhetskopia delad.';

  @override
  String get exportFailed => 'Exporten misslyckades.';

  @override
  String get csvExportTitle => 'Dataexport';

  @override
  String get csvExportDescription =>
      'Exportera valda poster som CSV-filer, eller exportera all personlig tabelldata i en Excel-arbetsbok. Använd en säkerhetskopia för att återställa data.';

  @override
  String get snackbarSharingNutrition => 'Delar kostdagbok...';

  @override
  String get snackbarExportFailedNoEntries =>
      'Exporten misslyckades. Det kanske inte finns några poster ännu.';

  @override
  String get snackbarSharingMeasurements => 'Delar mått...';

  @override
  String get snackbarSharingWorkouts => 'Delar träningshistorik...';

  @override
  String get mapExercisesTitle => 'Koppla övningar';

  @override
  String get mapExercisesDescription =>
      'Koppla okända namn från loggar till wger-övningar.';

  @override
  String get mapExercisesButton => 'Starta koppling';

  @override
  String get autoBackupTitle => 'Automatiska säkerhetskopior';

  @override
  String get autoBackupDescription =>
      'Sparar regelbundet en säkerhetskopia i mappen. Nuvarande mapp:';

  @override
  String get autoBackupDefaultFolder =>
      'App-dokument/Säkerhetskopior (standard)';

  @override
  String get autoBackupChooseFolder => 'Välj mapp';

  @override
  String get autoBackupCopyPath => 'Kopiera sökväg';

  @override
  String get autoBackupRunNow => 'Kontrollera och kör auto-backup nu';

  @override
  String get icloudAutoBackupTitle => 'Automatisk iCloud-säkerhetskopia';

  @override
  String get icloudAutoBackupDescription =>
      'Synkroniserar automatiskt din databas till iCloud Drive när appen går till bakgrunden. Dina data kan återställas på en ny enhet eller efter ominstallation.';

  @override
  String get icloudBackupNow => 'Säkerhetskopiera till iCloud nu';

  @override
  String get icloudBackupUploading => 'Laddar upp…';

  @override
  String get icloudBackupSuccess => 'Säkerhetskopian laddades upp.';

  @override
  String get icloudBackupFailed =>
      'Säkerhetskopieringen misslyckades. Kontrollera din iCloud-anslutning.';

  @override
  String get autoBackupRequestAccessSubtitle =>
      'För att automatiskt säkerhetskopiera dina data behöver Train Libre åtkomst till en mapp som du väljer. Dina säkerhetskopior sparas där.';

  @override
  String get snackbarAutoBackupSuccess => 'Automatisk säkerhetskopia skapad.';

  @override
  String get snackbarAutoBackupFailed =>
      'Automatisk säkerhetskopiering misslyckades eller avbröts.';

  @override
  String get localDataDeletionCardTitle => 'Lokal appdata';

  @override
  String get localDataDeletionCardDescription =>
      'Radera poster, bilagor, inställningar och påminnelser på den här enheten.';

  @override
  String get deleteAllLocalAppData => 'Radera all lokal appdata';

  @override
  String get localDataDeletionConfirmTitle => 'Radera all lokal appdata?';

  @override
  String get localDataDeletionConfirmBody =>
      'Dina lokala poster, bilder, bilagor, inställningar och sparade API-nycklar raderas permanent. Påminnelser tas bort. Sparade säkerhetskopior, exporterade filer och data hos hälsoplattformar eller andra leverantörer finns kvar.';

  @override
  String get localDataDeletionTypeDeleteLabel =>
      'Skriv DELETE för att bekräfta';

  @override
  String get localDataDeletionSuccessTitle => 'Lokal data raderad';

  @override
  String get localDataDeletionSuccessBody =>
      'Train Libre återgår nu till sitt ursprungliga startläge.';

  @override
  String get localDataDeletionFailed =>
      'Lokal data kunde inte raderas. Försök igen.';

  @override
  String get noUnknownExercisesFound => 'Inga okända övningar hittades';

  @override
  String snackbarAutoBackupFolderSet(String path) {
    return 'Mapp för auto-backup inställd:\n$path';
  }

  @override
  String get snackbarPathCopied => 'Sökväg kopierad';

  @override
  String get passwordLabel => 'Lösenord';

  @override
  String get descriptionLabel => 'Beskrivning';

  @override
  String get involvedMuscles => 'Aktiverade muskler';

  @override
  String get primaryLabel => 'Primära:';

  @override
  String get secondaryLabel => 'Sekundära:';

  @override
  String get noMusclesSpecified => 'Inga muskler angivna.';

  @override
  String get frontLabel => 'Framsida';

  @override
  String get backLabel => 'Baksida';

  @override
  String get noSelection => 'Inget val';

  @override
  String get selectButton => 'Välj';

  @override
  String get applyingChanges => 'Tillämpar ändringar...';

  @override
  String get applyMapping => 'Tillämpa koppling';

  @override
  String get mappingSuggestions => 'Förslag';

  @override
  String get mappingSuggestionsEmpty => 'Inga matchande övningar hittades';

  @override
  String get personalData => 'Personuppgifter';

  @override
  String get personalDataCL => 'PERSONUPPGIFTER';

  @override
  String get macroDistribution => 'Makronäringsfördelning';

  @override
  String get dialogFinishWorkoutBody =>
      'Är du säker på att du vill avsluta det här träningspasset?';

  @override
  String get attributionText =>
      'Den här appen använder data från externa källor:\n\n● Övningsdata från OpenExerciseDB (github.com/rfivesix/OpenExerciseDB), licensierad under CC BY-SA 4.0, delvis härledd från wger-projektet (wger.de).\n\n● Livsmedelsdatabas från Open Food Facts (openfoodfacts.org), tillgänglig under Open Database License (ODbL).\n\n● Näringsdata för baslivsmedel från Bundeslebensmittelschlüssel (BLS) 4.0, publicerad av Max Rubner-Institut, DOI 10.25826/Data20251217-134202-0, licensierad under CC BY 4.0. Train Libre lägger till översättningar, söksynonymer och kategorier.';

  @override
  String get errorRoutineNotFound => 'Rutinen hittades inte';

  @override
  String get workoutHistoryEmptyTitle => 'Din historik är tom';

  @override
  String get workoutSummaryTitle => 'Pass avslutat';

  @override
  String get workoutSummaryExerciseOverview => 'Övningsöversikt';

  @override
  String get nutritionDiary => 'Dagbok';

  @override
  String get detailedNutrientGoals => 'Detaljerade näringsämnen';

  @override
  String get detailedNutrientGoalsCL => 'DETALJERADE NÄRINGSÄMNEN';

  @override
  String get supplementTrackerTitle => 'Kosttillskott';

  @override
  String get supplementTrackerDescription => 'Följ mål, gränser och intag.';

  @override
  String get createSupplementTitle => 'Lägg till kosttillskott';

  @override
  String get supplementNameLabel => 'Namn på kosttillskott';

  @override
  String get defaultDoseLabel => 'Standarddos';

  @override
  String get unitLabel => 'Enhet';

  @override
  String get dailyGoalLabel => 'Dagligt mål (valfritt)';

  @override
  String get dailyLimitLabel => 'Daglig gräns (valfritt)';

  @override
  String get dailyProgressTitle => 'Dagligt framsteg';

  @override
  String get todaysLogTitle => 'Dagens logg';

  @override
  String get logIntakeTitle => 'Logga intag';

  @override
  String get emptySupplementGoals =>
      'Ställ in mål eller gränser för kosttillskott för att se dina framsteg här.';

  @override
  String get emptySupplementLogs => 'Inget intag loggat för idag ännu.';

  @override
  String get doseLabel => 'Dos';

  @override
  String get settingsDescription => 'Tema, enheter, data med mera';

  @override
  String get settingsAppearance => 'Utseende';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Ljust';

  @override
  String get themeDark => 'Mörkt';

  @override
  String get caffeinePrompt => 'Koffein (valfritt)';

  @override
  String get caffeineUnit => 'mg per 100 ml';

  @override
  String get profile => 'Profil';

  @override
  String get measurementWeightCapslock => 'KROPPSVIKT';

  @override
  String get diary => 'Dagbok';

  @override
  String get analysis => 'Analys';

  @override
  String get yesterday => 'Igår';

  @override
  String get dayBeforeYesterday => 'I förrgår';

  @override
  String get statistics => 'Statistik';

  @override
  String get workout => 'Träning';

  @override
  String get addFoodTitle => 'lägg till mat';

  @override
  String get nutritionExplorerTitle => 'Livsmedelsutforskare';

  @override
  String get myMeals => 'Mina recept';

  @override
  String get myMealsCL => 'MINA RECEPT';

  @override
  String get nutritionSectionTodayInFocus => 'Idag i fokus';

  @override
  String get nutritionSectionMyMeals => 'Mina recept';

  @override
  String get emptyStateNutritionRecipesCallout =>
      'Skapa ditt första recept för att snabbt logga dina vanligaste måltider.';

  @override
  String get nutritionSectionToolsAndLibrary => 'Verktyg och bibliotek';

  @override
  String get supplement_caffeine => 'Koffein';

  @override
  String get supplement_creatine_monohydrate => 'Kreatinmonohydrat';

  @override
  String get manageSupplementsTitle => 'Hantera kosttillskott';

  @override
  String get deleted => 'raderad';

  @override
  String get operationNotAllowed => 'Den här åtgärden är inte tillåten';

  @override
  String get emptySupplements => 'Inga kosttillskott tillgängliga';

  @override
  String get undo => 'Ångra';

  @override
  String get deleteSupplementConfirm =>
      'Är du säker på att du vill ta bort det här kosttillskottet? All historisk data går förlorad.\n\nTips: Du kan istället bara sluta spåra det genom att redigera kosttillskottet.';

  @override
  String get editSupplementLogTitle => 'Redigera loggpost';

  @override
  String get deleteSupplementLogConfirm =>
      'Är du säker på att du vill ta bort den här loggposten?';

  @override
  String get fieldRequired => 'Obligatoriskt';

  @override
  String get unitNotSupported => 'Enheten stöds inte.';

  @override
  String get caffeineUnitLocked => 'För koffein är enheten fast: mg.';

  @override
  String get caffeineMustBeMg => 'Koffein måste registreras i mg.';

  @override
  String get tabCatalogSearch => 'Katalog';

  @override
  String get tabMeals => 'Recept';

  @override
  String get emptyCategory => 'Inga poster';

  @override
  String get searchSectionBase => 'Baslivsmedel';

  @override
  String get searchSectionOther => 'Övriga träffar';

  @override
  String get mealsComingSoonTitle => 'Recept (kommer snart)';

  @override
  String get mealsComingSoonBody =>
      'Snart kan du skapa dina egna recept från flera livsmedel.';

  @override
  String get mealsEmptyTitle => 'Inga receptmallar sparade';

  @override
  String get mealsEmptyBody =>
      'Skapa recept för att snabbt logga flera livsmedel samtidigt.';

  @override
  String get mealsEmptyBodyWithShortcut =>
      'Använd alternativet \"Spara som recept\" under din frukost eller middag i dagboken för att spara vanliga matkombinationer som en snabb mall.';

  @override
  String get mealsCreateManually => 'Skapa recept manuellt';

  @override
  String get saveMealTemplateShortcut => 'Spara som recept';

  @override
  String get mealsCreate => 'Skapa recept';

  @override
  String get mealsEdit => 'Redigera recept';

  @override
  String get mealsDelete => 'Ta bort recept';

  @override
  String get mealsAddToDiary => 'Lägg till mat';

  @override
  String get mealNameLabel => 'Receptnamn';

  @override
  String get mealNotesLabel => 'Anteckningar';

  @override
  String get mealIngredientsTitle => 'Ingredienser';

  @override
  String get mealAddIngredient => 'Lägg till ingrediens';

  @override
  String get mealIngredientAmountLabel => 'Mängd';

  @override
  String get mealTotalAmountLabel => 'Total receptmängd';

  @override
  String get aiMealRawEquivalent => 'Rå motsvarighet';

  @override
  String get aiMealServed => 'Serverad';

  @override
  String get mealWeightBasisLabel => 'Tillstånd';

  @override
  String get mealWeightBasisRaw => 'Rå';

  @override
  String get mealWeightBasisCooked => 'Tillagad';

  @override
  String get mealPreviewBasisLabel => 'Justera förhandsvisning efter';

  @override
  String get mealTotalNutrientsLabel => 'totalt';

  @override
  String mealTotalAmountHint(int grams) {
    return 'Hela receptet: $grams g. Ingredienser skalas proportionellt.';
  }

  @override
  String get mealServingCountLabel => 'Portioner i receptet';

  @override
  String get mealServingCountHint => 'Hur många portioner hela receptet ger.';

  @override
  String get mealCookedWeightLabel => 'Färdig vikt efter tillagning';

  @override
  String get mealCookedWeightHint =>
      'Valfritt: väg det färdiga receptet för att skala gramportioner exakt.';

  @override
  String mealServingsSummary(String count) {
    return '$count portioner';
  }

  @override
  String mealCookedWeightSummary(String weight) {
    return '$weight g tillagat';
  }

  @override
  String get mealPortionAmountLabel => 'Ätna portioner';

  @override
  String get mealDecreasePortion => 'Minska med 0,5 portion';

  @override
  String get mealIncreasePortion => 'Öka med 0,5 portion';

  @override
  String mealPortionAmountHint(int count) {
    return 'Sparat recept: $count portioner';
  }

  @override
  String get mealDuplicate => 'Duplicera recept';

  @override
  String get mealCopySuffix => '(kopia)';

  @override
  String get mealDeleteConfirmTitle => 'Ta bort recept';

  @override
  String mealDeleteConfirmBody(Object name) {
    return 'Är du säker på att du vill ta bort receptet \"$name\"? Alla dess ingredienser tas också bort.';
  }

  @override
  String mealAddedToDiary(Object name) {
    return 'Receptet \"$name\" har lagts till i din dagbok.';
  }

  @override
  String get mealSaved => 'Recept sparat.';

  @override
  String get mealDeleted => 'Recept borttaget.';

  @override
  String get confirm => 'Bekräfta';

  @override
  String get addMealToDiaryTitle => 'Lägg till i dagbok';

  @override
  String get mealTypeLabel => 'Recept';

  @override
  String get amountLabel => 'Mängd';

  @override
  String get mealAddedToDiarySuccess => 'Recept tillagt i dagbok';

  @override
  String get error => 'Fel';

  @override
  String get mealsViewTitle => 'Recept';

  @override
  String get noNotes => 'Inga anteckningar';

  @override
  String get ingredientsCapsLock => 'INGREDIENSER';

  @override
  String get nutritionSectionLabel => 'NÄRINGSVÄRDEN';

  @override
  String get nutritionCalculatedForCurrentAmounts => 'för aktuella mängder';

  @override
  String get startCapsLock => 'STARTA';

  @override
  String get nutritionHubSubtitle =>
      'Upptäck insikter, spåra måltider och planera din kost här snart.';

  @override
  String get nutritionHubTitle => 'Kost';

  @override
  String get nutrition => 'Kost';

  @override
  String get changeSetTypTitle => 'Ändra settyp';

  @override
  String get settingsVisualStyleTitle => 'Visuell stil';

  @override
  String get settingsVisualStyleStandard => 'Frostat glas';

  @override
  String get settingsVisualStyleLiquid => 'Liquid Glass (flytande)';

  @override
  String get settingsVisualStyleLiquidDesc => 'Rundade, svävande UI-element';

  @override
  String get settingsMaterialColorsTitle => 'Material-färger';

  @override
  String get settingsMaterialColorsSubtitle =>
      'Använd dynamiska systemfärger (Material You) istället för Train Libres varumärkesaccent';

  @override
  String get settingsAppColorTitle => 'Appfärg';

  @override
  String get settingsAppColorSubtitle =>
      'Välj en accentfärg som anpassas efter ljust och mörkt läge.';

  @override
  String get appColorPresetTrainLibre => 'Train Libre';

  @override
  String get appColorPresetMonochrome => 'Svartvitt';

  @override
  String get appColorPresetBlue => 'Blå';

  @override
  String get appColorPresetTeal => 'Turkos';

  @override
  String get appColorPresetPurple => 'Lila';

  @override
  String get appColorPresetOrange => 'Orange';

  @override
  String get appColorPresetRose => 'Rosé';

  @override
  String get appColorPresetCustom => 'Egen';

  @override
  String get appColorPresetSystem => 'Systemfärger';

  @override
  String get appColorCustomDialogTitle => 'Välj en färg';

  @override
  String get appColorHexLabel => 'Hexfärg';

  @override
  String get appColorHexInvalid => 'Ange en 6-siffrig hexfärg.';

  @override
  String get appColorHexOutOfRange => 'Välj en färg med 40–82 % ljusstyrka.';

  @override
  String get appColorHueLabel => 'Nyans';

  @override
  String get appColorSaturationLabel => 'Mättnad';

  @override
  String get appColorBrightnessLabel => 'Ljusstyrka';

  @override
  String get appColorCancel => 'Avbryt';

  @override
  String get appColorApply => 'Använd';

  @override
  String get settingsAppIconSectionTitle => 'Appikon';

  @override
  String get settingsAppIconSyncTitle => 'Synka med appfärg';

  @override
  String get settingsAppIconSyncSubtitle =>
      'Matchar automatiskt ikonen med din valda appfärg.';

  @override
  String get settingsAppIconChooseTitle => 'Välj appikon';

  @override
  String get settingsAppIconPickerTitle => 'Välj appikon';

  @override
  String get settingsAppIconDefaultBadge => 'Standard';

  @override
  String get settingsAppIconSwitchFailed =>
      'Det gick inte att uppdatera appikonen. Försök igen.';

  @override
  String get appIconVariantWhite => 'Vit';

  @override
  String get appIconVariantRed => 'Röd';

  @override
  String get appIconVariantGold => 'Guld';

  @override
  String get appIconVariantGray => 'Grå';

  @override
  String get settingsFoodDbSectionTitle => 'Livsmedelsdatabas';

  @override
  String get settingsFoodDbRegionTitle => 'Region för livsmedelsdatabas';

  @override
  String get settingsFoodDbRegionSubtitle =>
      'Välj vilken Open Food Facts-produktkatalog som ska användas vid livsmedelssökning.';

  @override
  String get settingsFoodDbRegionCurrent => 'Aktuell region';

  @override
  String get settingsFoodDbRegionDialogTitle =>
      'Välj region för livsmedelsdatabas';

  @override
  String get settingsFoodDbRegionDialogSubtitle =>
      'Detta ändrar vilken Open Food Facts-katalogkälla som används vid produktsökning.';

  @override
  String get settingsFoodDbRegionSearchPlaceholder => 'Sök region...';

  @override
  String get settingsFoodDbRegionNoResults => 'Ingen region hittades';

  @override
  String get settingsFoodDbRegionIssueHint =>
      'Om ditt land inte finns med ännu kan du gärna öppna ett ärende på GitHub och begära stöd.';

  @override
  String get settingsFoodDbRegionGermany => 'Tyskland (DE)';

  @override
  String get settingsFoodDbRegionSwitzerland => 'Schweiz (CH)';

  @override
  String get settingsFoodDbRegionUnitedStates => 'USA (US)';

  @override
  String get settingsFoodDbRegionFrance => 'Frankrike (FR)';

  @override
  String get settingsFoodDbRegionItaly => 'Italien (IT)';

  @override
  String get settingsFoodDbRegionJapan => 'Japan (JP)';

  @override
  String get settingsFoodDbRegionAustria => 'Österrike (AT)';

  @override
  String get settingsFoodDbRegionNetherlands => 'Nederländerna (NL)';

  @override
  String get settingsFoodDbRegionSpain => 'Spanien (ES)';

  @override
  String get settingsFoodDbRegionAustralia => 'Australien (AU)';

  @override
  String get settingsFoodDbRegionSweden => 'Sverige (SE)';

  @override
  String get settingsColorfulMacroBadgesTitle => 'Färgglada makromärken';

  @override
  String get settingsColorfulMacroBadgesSubtitle =>
      'Använder samma färgkodade märkesdesign från AI-verifieringen även i dagboken.';

  @override
  String get settingsFoodDbRegionUnitedKingdom => 'Storbritannien (UK)';

  @override
  String settingsFoodDbRegionChanged(String region) {
    return 'Region för livsmedelsdatabas satt till $region. Ändringen gäller vid nästa kataloguppdatering/import.';
  }

  @override
  String get searchBaseFoodHint => 'Sök baslivsmedel';

  @override
  String get searchNoHits => 'Inga träffar.';

  @override
  String get onbSubtitleWelcome =>
      'Ditt centrala verktyg för träning, kost och framsteg.';

  @override
  String get onbBodyWelcome =>
      'Vi hjälper dig att sätta och följa dina mål. Logga träningspass, kost, kosttillskott och kroppsmått effektivt.';

  @override
  String get onbBodyNutritionVisual =>
      'Logga måltider med några få tryck. Håll koll på kalorier, makros och vatten för att enkelt nå ditt mål.';

  @override
  String get onbBodyMeasurementsVisual =>
      'Visualisera dina framsteg. Vikt- och omfångsdiagrammet synliggör din utveckling och håller dig motiverad.';

  @override
  String get onbBodyWorkoutVisual =>
      'Skapa rutiner och starta din träning på några sekunder. Logga set, vikter och vila för maximal progression.';

  @override
  String get onbTitleAppLayout => 'Navigering och snabbval';

  @override
  String get onbBodyAppLayout =>
      'Fältet längst ned gör det enkelt att växla mellan vyer. Använd den stora [+]-knappen för att logga allt direkt.';

  @override
  String get dataHubTitle => 'Datahubb';

  @override
  String get resumeButton => 'Återuppta';

  @override
  String get onboardingWelcomeTitle => 'Välkommen till Train Libre';

  @override
  String get onboardingWelcomeSubtitle =>
      'Låt oss konfigurera din profil för bästa resultat.';

  @override
  String get onboardingMissionTitle => 'Vårt uppdrag';

  @override
  String get onboardingMissionBody =>
      'Train Libre är byggd för engagerade naturliga kroppsbyggare som kräver vetenskapligt baserade, datadrivna framsteg.';

  @override
  String get onboardingFeatureWorkoutTitle => 'Träningslogg';

  @override
  String get onboardingFeatureWorkoutBody =>
      'Logga set (RPE) och följ din muskelåterhämtning.';

  @override
  String get onboardingFeatureTdeeTitle => 'Adaptivt TDEE';

  @override
  String get onboardingFeatureTdeeBody =>
      'En integrerad Kalman-filtrering beräknar din verkliga kaloriförbrukning.';

  @override
  String get onboardingFeatureNutritionTitle => 'Kost och vatten';

  @override
  String get onboardingFeatureNutritionBody =>
      'Följ makros, vatten och använd valfri AI-bildigenkänning.';

  @override
  String get onboardingFeaturePrivacyTitle => 'Lokal först och integritet';

  @override
  String get onboardingFeaturePrivacyBody =>
      'Inga konton, inget molntvång. Din data tillhör dig.';

  @override
  String get onboardingSettingsHint =>
      'Alla inställningar kan ändras när som helst senare i Inställningar.';

  @override
  String get adaptiveRatePerWeekLabel => 'Veckomåltakt';

  @override
  String get customTargetRateOption => 'Eget värde';

  @override
  String get customTargetRateDialogTitle => 'Ange egen måltakt';

  @override
  String get onboardingNameTitle => 'Vad heter du?';

  @override
  String get onboardingNameLabel => 'Ditt namn';

  @override
  String get onboardingProfilePhotoSubtitle =>
      'Lägg valfritt till en profilbild så att profilen känns som din från start.';

  @override
  String get onboardingProfilePhotoAdd => 'Lägg till profilbild';

  @override
  String get onboardingNameError => 'Ange ditt namn';

  @override
  String get onboardingDobTitle => 'När är du född?';

  @override
  String get onboardingAgeTitle => 'Hur gammal är du?';

  @override
  String get onboardingDobLabel => 'Födelsedatum';

  @override
  String get onboardingDobPlaceholder => 'Välj ditt födelsedatum';

  @override
  String get onboardingDobError => 'Välj ditt födelsedatum';

  @override
  String get onboardingDobUnderageError =>
      'Du måste vara minst 16 år för att använda Train Libre.';

  @override
  String get onboardingWeightTitle => 'Nuvarande vikt';

  @override
  String get onboardingWeightLabel => 'Vikt';

  @override
  String get onboardingWeightError => 'Ange en giltig vikt';

  @override
  String get onboardingGoalsTitle => 'Dina kostmål';

  @override
  String get onboardingGoalsSubtitle =>
      'Du kan ändra dessa senare i inställningarna.';

  @override
  String get onboardingGoalCalories => 'Dagliga kalorier (kcal)';

  @override
  String get onboardingGoalProtein => 'Protein (g)';

  @override
  String get onboardingGoalCarbs => 'Kolhydrater (g)';

  @override
  String get onboardingGoalFat => 'Fett (g)';

  @override
  String get onboardingGoalWater => 'Vatten';

  @override
  String get onboardingExperienceLevelTitle =>
      'Hur mycket träningserfarenhet har du?';

  @override
  String get onboardingExperienceLevelSubtitle =>
      'Vi anpassar terminologi och alternativ i träningsvyn efter din kunskapsnivå.';

  @override
  String get onboardingNext => 'Nästa';

  @override
  String get onboardingBack => 'Tillbaka';

  @override
  String get onboardingFinish => 'Börja logga';

  @override
  String get onboardingAiHealthTitle => 'AI och hälsa';

  @override
  String get onboardingAiHealthSubtitle =>
      'Valfri konfiguration: ställ in AI-måltidsregistrering med BYOK (Bring Your Own Key) och välj vilka hälsodata Train Libre får läsa.';

  @override
  String get onboardingOpenSettings => 'Öppna';

  @override
  String get onboardingUnitSystemTitle => 'Välj ditt enhetssystem';

  @override
  String get onboardingUnitSystemSubtitle =>
      'Du kan ändra detta senare i Inställningar.';

  @override
  String get onboardingUnitMetric => 'Metriskt';

  @override
  String get onboardingUnitMetricSubtitle => 'kg, cm, ml';

  @override
  String get onboardingUnitImperial => 'Imperial';

  @override
  String get onboardingUnitImperialSubtitle => 'lbs, in, fl oz';

  @override
  String get onboardingHeightLabel => 'Längd';

  @override
  String get onboardingHeightTitle => 'Hur lång är du?';

  @override
  String get onboardingHeightSubtitle =>
      'Dra linjalen upp eller ned för att ställa in din längd.';

  @override
  String get onboardingGenderLabel => 'Kön';

  @override
  String get onboardingBioDataInfo =>
      'Din ålder och biologiska kön bestämmer grundläggande återhämtningsfönster för din muskelåterhämtningsmodell och ingår i algoritmerna för din Sleep Health Engine.';

  @override
  String get onboardingFieldCannotBeEmpty =>
      'Det här fältet får inte vara tomt.';

  @override
  String get onboardingPhysiologicalRangeWarning =>
      'Varning: Det här värdet ligger utanför det förväntade fysiologiska intervallet. Våra idrottsvetenskapliga analyser och heuristiska motorer är inte kalibrerade för extrema värden. Om detta värde är avsiktligt, tryck på \"Nästa\" igen för att fortsätta ändå.';

  @override
  String get onboardingMeasurementsTitle => 'Mått och utgångsläge';

  @override
  String get onboardingMeasurementsSubtitle =>
      'Ange ditt nuvarande utgångsläge för den adaptiva rekommendationen.';

  @override
  String get onboardingMeasurementsDisclaimer =>
      'Du kan ange och logga vikt, kroppsfett och andra mått när som helst i översikten.';

  @override
  String get onboardingActivityTitle => 'Hur aktiv är du för närvarande?';

  @override
  String get onboardingActivitySubtitle =>
      'Din dagliga aktivitet och nuvarande konditionsträning hjälper till att uppskatta din grundläggande energiförbrukning. Framtida träningsplaner räknas inte in här.';

  @override
  String get onboardingGoalDecisionTitle =>
      'Vill du sätta ett personligt kostmål?';

  @override
  String get onboardingGoalDecisionSubtitle =>
      'Ange riktning, målvikt och tempo. Du kan också hoppa över detta och behålla din nuvarande vikt.';

  @override
  String get onboardingGoalDecisionSetupNow => 'Ställ in nu';

  @override
  String get onboardingGoalDecisionSetupLater => 'Ställ in senare';

  @override
  String onboardingWaterNeedLabel(String unit) {
    return 'Vattenbehov ($unit)';
  }

  @override
  String get genderMale => 'Man';

  @override
  String get genderFemale => 'Kvinna';

  @override
  String get genderDiverse => 'Icke-binär';

  @override
  String get vegan => 'Vegansk';

  @override
  String get vegetarian => 'Vegetarisk';

  @override
  String get ingredients => 'Ingredienser';

  @override
  String get aiSettingsTitle => 'AI-funktioner';

  @override
  String get aiSettingsDescription =>
      'Konfigurera AI-funktioner som chatt och måltidsigenkänning.';

  @override
  String get aiProviderSection => 'AI-leverantör';

  @override
  String get aiProviderLabel => 'Leverantör';

  @override
  String get aiApiKeySection => 'API-nyckel';

  @override
  String get aiApiKeyLabel => 'API-nyckel';

  @override
  String get aiApiKeyHint => 'Klistra in din API-nyckel här';

  @override
  String get aiSaveKey => 'Spara nyckel';

  @override
  String get aiTestConnection => 'Testa';

  @override
  String get aiTestSuccess => 'Anslutningen lyckades!';

  @override
  String get aiStoredKeyHint => 'Sparad. Lämna tomt för att behålla.';

  @override
  String get foodOftenPaired => 'Ofta tillsammans med';

  @override
  String get foodViewSuggestion => 'Visa';

  @override
  String get aiKeySaved => 'API-nyckeln har sparats säkert.';

  @override
  String get aiPrivacySection => 'Integritet';

  @override
  String get aiPrivacyDisclosure =>
      'AI-funktioner kan skicka text, bilder och kontext till den modell som hanterar förfrågan. Chatten kan falla tillbaka på en annan konfigurerad leverantör. Lagrade appdata kräver godkännande av åtkomst om inte automatiskt godkännande är aktiverat. Kontrollera leverantörens villkor; API-nycklar lagras i plattformens säkra lagring.';

  @override
  String get aiMealCapture => 'AI-måltid';

  @override
  String get aiChatAction => 'AI-chatt';

  @override
  String get aiCaptureTitle => 'AI-måltidsregistrering';

  @override
  String get aiCaptureTabPhoto => 'Foto';

  @override
  String get aiCaptureTabText => 'Text';

  @override
  String get aiCapturePhotoHint =>
      'Ta eller välj upp till 4 foton av din måltid.';

  @override
  String get aiCaptureTextHint =>
      'Beskriv din måltid (t.ex. \"Grillad kyckling med ris och sallad\")...';

  @override
  String get aiAnalyzeButton => 'Analysera';

  @override
  String get aiAnalyzing => 'Analyserar din måltid...';

  @override
  String get aiReviewTitle => 'Granska förslag';

  @override
  String aiReviewFoundItems(int count) {
    return 'AI hittade $count poster';
  }

  @override
  String get aiReviewNoMatch => 'Ingen träff — tryck för att söka';

  @override
  String get aiValidationCandidateSelectionRequired =>
      'Granska och redigera ingredienserna innan du sparar.';

  @override
  String aiReviewUncertain(int percent) {
    return 'Osäker ($percent%)';
  }

  @override
  String get aiReviewConfidence => 'Tillförlitlighet';

  @override
  String get aiReviewAddItem => 'Lägg till post manuellt';

  @override
  String get aiReviewReplaceItem => 'Ersätt post';

  @override
  String get aiReviewSaveToDiary => 'Spara i dagbok';

  @override
  String aiReviewTokensUsed(int count) {
    return '$count token';
  }

  @override
  String get aiReviewTokensPending => 'uppdateras…';

  @override
  String get aiReviewTokensUnknown => 'AI-användning: ej tillgänglig';

  @override
  String get aiReviewPreliminaryNutrition =>
      'Preliminära näringsvärden – kontrollerar fortfarande.';

  @override
  String get aiReviewScanFailed =>
      'Skanningsförfrågan kunde inte slutföras. Gå tillbaka och försök igen.';

  @override
  String get aiReviewScanTimedOut =>
      'AI-förfrågan tog för lång tid. Skanningen avbröts. Gå tillbaka och försök igen.';

  @override
  String get aiReviewAdjustPortions => 'Justera uppskattning';

  @override
  String get aiReviewPortionsLarger => 'Större portioner';

  @override
  String get aiReviewPortionsSmaller => 'Mindre portioner';

  @override
  String get aiReviewFeedbackHint => 'Beskriv vad AI:n missuppfattade...';

  @override
  String get aiReviewRetryButton => 'Försök igen med feedback';

  @override
  String get aiReviewFeedbackSection => 'Korrigering';

  @override
  String get aiErrorNoKey =>
      'Ingen API-nyckel konfigurerad. Ange en under Inställningar → AI-funktioner.';

  @override
  String get aiErrorNetwork =>
      'Nätverksfel. Kontrollera anslutningen och försök igen.';

  @override
  String get aiErrorAuth =>
      'Autentiseringen misslyckades. Kontrollera din API-nyckel.';

  @override
  String get aiErrorParse => 'Kunde inte tolka AI-svaret. Försök igen.';

  @override
  String get aiErrorRateLimit => 'För många förfrågningar. Vänta en stund.';

  @override
  String get aiEnableTitle => 'Aktivera AI-funktioner';

  @override
  String get aiEnableSubtitle =>
      'Aktiverar AI-funktioner som chatt och måltidsigenkänning. Om detta stängs av döljs alla AI-ingångar.';

  @override
  String get aiNutritionEngineLabel => 'Metod för näringsuppskattning';

  @override
  String get aiNutritionEngineSubtitle =>
      'Direkta uppskattningar skapar näringsögonblicksbilder utan matchning mot livsmedelsdatabasen. Katalogläget fortsätter att matcha förslag mot den lokala livsmedelskatalogen.';

  @override
  String get aiNutritionEngineEstimate => 'Direkt AI-uppskattning';

  @override
  String get aiNutritionEngineCatalog => 'Lokal livsmedelskatalog';

  @override
  String get aiDirectEstimateLabel => 'AI-uppskattning';

  @override
  String get aiFloatingAssistantTitle => 'Visa svävande AI-assistent';

  @override
  String get aiFloatingAssistantSubtitle =>
      'Visar AI-molnet över appen. AI-chatten är fortfarande tillgänglig via Lägg till-menyn när molnet är dolt.';

  @override
  String get aiStatusAndFeaturesSectionTitle => 'Status och funktioner';

  @override
  String get aiProviderSectionTitle => 'AI-modell och leverantör';

  @override
  String get aiAdvancedOptionsTitle => 'Avancerade alternativ';

  @override
  String get aiCustomInstructionsTitle => 'Globala AI-instruktioner';

  @override
  String get aiCustomInstructionsSubtitle =>
      'Ge AI:n fasta regler (t.ex. allergier, undvikanden som \"inga bowls\" eller intoleranser) som ska följas vid varje registrering.';

  @override
  String get aiValidationNoMatchedItemsSaveYet =>
      'Inga matchade poster kan sparas ännu.';

  @override
  String get aiValidationNoMatchedIngredientsSaveYet =>
      'Inga matchade ingredienser kan sparas ännu.';

  @override
  String get aiValidationSomeItemsNeedReviewTitle =>
      'Vissa poster behöver granskas';

  @override
  String get aiValidationSomeIngredientsNeedReviewTitle =>
      'Vissa ingredienser behöver granskas';

  @override
  String get aiValidationSaveMatchedItemsButton => 'Spara matchade poster';

  @override
  String get aiValidationSaveMatchedIngredientsButton =>
      'Spara matchade ingredienser';

  @override
  String get aiValidationValidationPassedTitle => 'Valideringen godkänd';

  @override
  String get aiValidationReviewSuggestedTitle => 'Granskning rekommenderas';

  @override
  String get aiValidationMacroFitValidatedTitle => 'Makroanpassning bekräftad';

  @override
  String get aiValidationNeedsReviewTitle => 'Behöver granskas';

  @override
  String get aiValidationRepairLimitReachedReview =>
      'Gränsen för automatisk reparation har nåtts. Granska innan du sparar.';

  @override
  String get aiValidationRecentMealContextIncluded =>
      'Kontext från senaste måltider inkluderades.';

  @override
  String get aiValidationGeneratedWithoutRecentMealHistory =>
      'Genererad utan historik över senaste måltider.';

  @override
  String get aiValidationApiKeyRequiredTitle => 'API-nyckel krävs';

  @override
  String aiValidationScoreLabel(int score) {
    return 'Poäng $score/100';
  }

  @override
  String aiValidationDeltaSummary(
    int kcalDelta,
    int proteinDelta,
    int carbsDelta,
    int fatDelta,
  ) {
    return 'Skillnad: $kcalDelta kcal · $proteinDelta g protein · $carbsDelta g kolhydrater · $fatDelta g fett';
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
          '$unmatchedCount poster saknar träff i den lokala databasen och kommer inte att sparas.',
      one: '1 post saknar träff i den lokala databasen och kommer inte att sparas.',
    );
    return '$_temp0 Vill du spara enbart de $matchedCount matchade posterna?';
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
          '$unmatchedCount ingredienser saknar träff i den lokala databasen och kommer inte att sparas.',
      one: '1 ingrediens saknar träff i den lokala databasen och kommer inte att sparas.',
    );
    return '$_temp0 Vill du spara enbart de $matchedCount matchade ingredienserna?';
  }

  @override
  String get aiValidationEmptyItemName => 'En post saknar livsmedelsnamn.';

  @override
  String aiValidationDuplicateItemMerged(String name) {
    return 'Dubbletter av \"$name\" slogs samman före validering.';
  }

  @override
  String get aiValidationInvalidQuantity => 'Mängden måste vara större än 0 g.';

  @override
  String get aiValidationTinyQuantity =>
      'Mängden är mycket liten; kontrollera gramantalet.';

  @override
  String get aiValidationExtremeQuantity =>
      'Mängden är orimligt hög för en enskild måltidspost.';

  @override
  String get aiValidationLargeQuantity =>
      'Mängden är ovanligt stor; kontrollera gramantalet.';

  @override
  String get aiValidationLowAiConfidence =>
      'AI-tillförlitligheten är låg för den här posten.';

  @override
  String get aiValidationUnmatchedItem =>
      'Ingen träff hittades i den lokala databasen.';

  @override
  String get aiValidationWeakDbMatch =>
      'Träffen i den lokala databasen är svag.';

  @override
  String get aiValidationPartialDbMatch =>
      'Träffen i den lokala databasen är delvis.';

  @override
  String get aiValidationAmbiguousDbMatch =>
      'Flera träffar i den lokala databasen ser ungefär lika sannolika ut.';

  @override
  String get aiValidationStateMismatch =>
      'AI-postens tillstånd stämmer kanske inte överens med databasposten.';

  @override
  String get aiValidationZeroNutritionMatch =>
      'Den matchade databasposten saknar användbara näringsvärden.';

  @override
  String get aiValidationImplausibleFoodDensity =>
      'Matchat livsmedel har ovanligt högt kcal per 100 g.';

  @override
  String get aiValidationMacroEnergyMismatch =>
      'Det matchade livsmedlets makros stämmer inte väl med kcal.';

  @override
  String get aiValidationImplausibleItemNutrition =>
      'Näringsvärdena för den här mängden är ovanligt höga.';

  @override
  String get aiValidationEmptyMeal => 'AI:n returnerade inga måltidsposter.';

  @override
  String get aiValidationAllItemsUnmatched =>
      'Ingen post kunde matchas mot den lokala livsmedelsdatabasen.';

  @override
  String aiValidationPartialUnmatchedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poster kan inte sparas förrän de är matchade.',
      one: '1 post kan inte sparas förrän den är matchad.',
    );
    return '$_temp0';
  }

  @override
  String get aiValidationZeroTotalKcal => 'Matchade poster ger 0 kcal.';

  @override
  String get aiValidationCaptureTotalKcalExtreme =>
      'Total kcal är orimligt hög för en registrerad måltid.';

  @override
  String get aiValidationCaptureTotalKcalHigh =>
      'Total kcal är ovanligt hög; granska portionerna.';

  @override
  String get aiValidationMacroTotalExtreme => 'Totala makros är orimligt höga.';

  @override
  String get aiValidationMacroTotalHigh =>
      'Totala makros är ovanligt höga; granska portionerna.';

  @override
  String aiValidationTargetKcalMismatch(int delta) {
    return 'Kalorierna avviker från målet med $delta kcal.';
  }

  @override
  String aiValidationTargetProteinMismatch(int delta) {
    return 'Proteinet avviker från målet med $delta g.';
  }

  @override
  String aiValidationTargetCarbsMismatch(int delta) {
    return 'Kolhydraterna avviker från målet med $delta g.';
  }

  @override
  String aiValidationTargetFatMismatch(int delta) {
    return 'Fettet avviker från målet med $delta g.';
  }

  @override
  String aiValidationUnknownIssue(String code) {
    return 'Valideringsproblem: $code';
  }

  @override
  String get currentlyTracking => 'Aktuellt';

  @override
  String get currentlyTrackingDesc => 'Visa i den dagliga översikten';

  @override
  String get filter3Months => '3 månader';

  @override
  String get filter6Months => '6 månader';

  @override
  String get sectionConsistency => 'Konsistens och frekvens';

  @override
  String get metricsWorkoutsWeek => 'Pass (vecka)';

  @override
  String get metricsCurrentStreak => 'Nuvarande svit';

  @override
  String get metricsActiveWeeks => 'aktiva veckor';

  @override
  String get placeholderCalendarHeatmap => 'Kalender-värmekarta';

  @override
  String get consistencyTrackerTitle => 'Träningsrytm';

  @override
  String get consistencyTrackerComingSoon =>
      'Konsistens- och vanespårare (kommer snart)';

  @override
  String get sectionMuscleVolume => 'Muskelgrupper och volym';

  @override
  String get metricsTopTrained => 'Mest tränad';

  @override
  String get metricsMostNeglected => 'Minst tränad';

  @override
  String get placeholderMuscleHeatmap => 'Muskel-värmekarta';

  @override
  String get muscleAnalyticsTitle => 'Muskelgruppsanalys';

  @override
  String get muscleAnalyticsComingSoon =>
      'Muskelvolym och värmekartor (kommer snart)';

  @override
  String get sectionPerformance => 'Prestation och personbästa';

  @override
  String get metricsRecentPrs => 'Senaste PB';

  @override
  String get metricsVolumeLifted => 'Volym';

  @override
  String get metricsMostImproved => 'Störst ökning';

  @override
  String get exerciseAnalyticsTitle => 'Övningsanalys';

  @override
  String get exerciseAnalyticsSubtitle =>
      'Sök och analysera specifika övningar';

  @override
  String get prDashboardTitle => 'PB-översikt';

  @override
  String get prDashboardComingSoon => 'Rekord och framsteg (kommer snart)';

  @override
  String get exerciseAnalyticsComingSoon =>
      'Övningssökning och trender (kommer snart)';

  @override
  String get sectionRecovery => 'Återhämtning';

  @override
  String get metricsMuscleReadiness => 'Muskelberedskap';

  @override
  String get recoveryTrackerTitle => 'Återhämtning';

  @override
  String get recoveryTrackerComingSoon =>
      'Muskelberedskap och trötthet (kommer snart)';

  @override
  String get recoveryOverallInsufficientData =>
      'Inte tillräckligt med data för återhämtningsinsikt ännu';

  @override
  String recoveryHubCountsSummary(int recovering, int ready, int fresh) {
    return 'Återhämtar sig: $recovering  Redo: $ready  Fräsch: $fresh';
  }

  @override
  String get recoveryHubNoDataSummary =>
      'Fortsätt logga pass för att låsa upp återhämtningsinsikter.';

  @override
  String get recoveryByMuscleTitle => 'Återhämtning per muskel';

  @override
  String get recoveryStateRecovering => 'Återhämtar sig';

  @override
  String get recoveryStateReady => 'Redo';

  @override
  String get recoveryStateFresh => 'Fräsch';

  @override
  String get recoveryStateUnknown => 'Okänd';

  @override
  String recoveryReadyInHours(int hours) {
    return 'Beräknas vara redo om cirka $hours h';
  }

  @override
  String recoveryFreshInHours(int hours) {
    return 'Beräknas vara fräsch om cirka $hours h';
  }

  @override
  String get recoveryStillRecovering => 'Återhämtar sig fortfarande';

  @override
  String get recoveryReadyForNormalTraining => 'Redo för normal träning';

  @override
  String get recoveryFreshForFullTraining =>
      'Fräsch · redo för full belastning';

  @override
  String get recoveryDetailLastSession => 'Senaste passet';

  @override
  String get recoveryNoRecentLoad => 'Ingen registrerad betydande belastning';

  @override
  String get recoveryDetailEquivalentSets => 'ekvivalenta set';

  @override
  String get recoveryDataConfidence => 'Datatillförlitlighet';

  @override
  String get recoveryDetailEligibleSets => 'inkluderade set';

  @override
  String get recoveryDetailResidualLoad => 'kvarvarande belastning';

  @override
  String get recoveryDetailDirectLoad => 'direkt belastning';

  @override
  String get recoveryDetailIndirectLoad => 'indirekt belastning';

  @override
  String get recoveryDetailAverageRir => 'genomsnittligt RIR';

  @override
  String get recoveryDetailAverageRpe => 'genomsnittligt RPE';

  @override
  String get recoveryMovementPatterns => 'Rörelsemönster';

  @override
  String get recoveryDetailForecast => 'Prognos';

  @override
  String get recoveryDetailRirData => 'RPE-data';

  @override
  String recoveryCompactHours(int hours) {
    return '≈ $hours h';
  }

  @override
  String recoverySessionLoadAndAge(String load, int hours) {
    return '$load belastningsenheter · för $hours h sedan';
  }

  @override
  String recoveryLastSessionDetails(String load, int hours) {
    return 'Senaste passet: $load belastningsenheter · för $hours h sedan';
  }

  @override
  String recoveryRirCoverage(int covered, int total) {
    return 'RPE registrerat för $covered av $total set';
  }

  @override
  String recoveryLastLoadedHours(int hours) {
    return 'Senast betydligt belastad: för $hours h sedan';
  }

  @override
  String get recoveryFatigueContextHigh => 'Trötthetskontext: hög pasströtthet';

  @override
  String get recoveryFatigueContextBaseline =>
      'Trötthetskontext: normal pasströtthet';

  @override
  String recoveryExplanationWithHighFatigue(String muscle, int hours) {
    return '$muscle: senast betydligt belastad för $hours h sedan, med hög pasströtthet.';
  }

  @override
  String recoveryExplanationBasic(String muscle, int hours) {
    return '$muscle: senast betydligt belastad för $hours h sedan.';
  }

  @override
  String get recoveryHeuristicDisclaimer =>
      'Det här är en konservativ heuristik baserad på nylig betydande belastning och pasansträngning. Det är inte en medicinsk återhämtningsmätning.';

  @override
  String get recoveryReadinessLabel => 'Beredskap';

  @override
  String recoveryRecentLoad(String sets) {
    return 'Senaste belastning: $sets ekvivalenta set';
  }

  @override
  String recoveryLastLoadPressure(String level) {
    return 'Senaste belastningstryck: $level';
  }

  @override
  String get recoveryPressureLow => 'lågt';

  @override
  String get recoveryPressureModerate => 'måttligt';

  @override
  String get recoveryPressureHigh => 'högt';

  @override
  String get recoveryPressureVeryHigh => 'mycket högt';

  @override
  String recoveryCurrentWindow(int recoveringUpper, int readyUpper) {
    return 'Aktuellt fönster: återhämtar sig till ca $recoveringUpper h, redo till ca $readyUpper h.';
  }

  @override
  String recoveryWindowHeuristic(int from, int to) {
    return 'Aktuellt fönster: återhämtar sig till ca $from h, redo till ca $to h.';
  }

  @override
  String get recoveryRadarHeuristicCaption =>
      'Radaröversikt över aktuell beredskap per muskel. Statusmärken förblir den primära signalen.';

  @override
  String get recoveryNoDataBody =>
      'Det har ännu inte loggats tillräckligt med betydande träningsbelastning för att uppskatta muskelåterhämtningen.';

  @override
  String get sectionBodyNutrition => 'Kropp och kost';

  @override
  String get statisticsSectionTraining => 'Träning';

  @override
  String get statisticsSectionBody => 'Kropp';

  @override
  String get statisticsEditCardsTitle => 'Redigera statistik';

  @override
  String get statisticsPinnedTitle => 'Fäst';

  @override
  String get statisticsAddCardsTitle => 'Mer statistik';

  @override
  String get statisticsMicronutrientsTitle => 'Mikronäringsämnen';

  @override
  String get statisticsMicronutrientsCoverage =>
      'Endast BLS-livsmedel loggade i dagboken';

  @override
  String get statisticsMicronutrientsPreviewSubtitle =>
      'Vitaminer, mineraler och andra näringsämnen';

  @override
  String get statisticsMicronutrientsNoData =>
      'Inga BLS-livsmedel loggade ännu';

  @override
  String get statisticsAveragePerLoggedDay => 'Snitt per loggad dag';

  @override
  String get statisticsMicronutrientsLoggedDays => 'loggade dagar';

  @override
  String statisticsMicronutrientsNutrientCoverage(int count) {
    return 'Värde registrerat under $count dagar';
  }

  @override
  String get diaryMicronutrientsAction => 'Visa dagens mikronäringsämnen';

  @override
  String get statisticsWaterDailyAverage => 'Dagligt snitt';

  @override
  String get statisticsWaterNoData => 'Inga drycker loggade ännu';

  @override
  String statisticsWaterGoalProgress(int percent) {
    return '$percent% av dagligt mål';
  }

  @override
  String get statisticsActivityCategory => 'Aktivitet';

  @override
  String get statisticsPinnedEmptyHint =>
      'Lägg till statistik nedan för att visa den här.';

  @override
  String get statisticsAllDataTitle => 'All data';

  @override
  String get statisticsAllDataAction => 'Visa all data';

  @override
  String get statisticsRemoveCard => 'Ta bort statistik';

  @override
  String get statisticsEnableStepTrackingHint =>
      'Aktivera stegspårning i Inställningar';

  @override
  String get statisticsNoStepDataYet => 'Ingen stegdata ännu';

  @override
  String get statisticsTotalSteps => 'Totalt antal steg';

  @override
  String get statisticsLast7Days => 'Senaste 7 dagarna';

  @override
  String get statisticsLast30Days => 'Senaste 30 dagarna';

  @override
  String get statisticsLast3Months => 'Senaste 3 månaderna';

  @override
  String get statisticsLast6Months => 'Senaste 6 månaderna';

  @override
  String get metricsCurrentWeight => 'Aktuell vikt';

  @override
  String get metricsAvgCalories => 'Snitt kalorier';

  @override
  String get placeholderWeightTrend => 'Linjediagram för vikttrend';

  @override
  String get exerciseAnalyticsPrsLabel => 'PERSONBÄSTA';

  @override
  String get exerciseAnalyticsTrendsLabel => 'TRENDER';

  @override
  String get exerciseAnalyticsNoData =>
      'Ingen spårningsdata för den här övningen.';

  @override
  String get exerciseAnalyticsNotEnoughData => 'Inte tillräckligt med data';

  @override
  String get exerciseAnalyticsChartWeight => 'Vikt över tid (kg)';

  @override
  String get exerciseAnalyticsChartVolume => 'Volym över tid (kg)';

  @override
  String get exerciseAnalyticsChartSets => 'Set över tid';

  @override
  String get exerciseMetricMaxWeight => 'Maxvikt';

  @override
  String get exerciseMetricVolume => 'Volym';

  @override
  String get exerciseMetricEst1RM => 'Uppsk. 1RM';

  @override
  String get exerciseMetricDistance => 'Distans';

  @override
  String get exerciseMetricDuration => 'Tid';

  @override
  String get exerciseMetricPace => 'Tempo';

  @override
  String get prBannerBestMaxWeight => 'Bästa maxvikt';

  @override
  String get prBannerBestVolumeSet => 'Bästa volymset';

  @override
  String get prBannerBest1RM => 'Bästa 1RM';

  @override
  String get newPersonalRecordLabel => 'Nytt personbästa';

  @override
  String get prBadgeTooltip => 'Nytt personbästa!';

  @override
  String get workoutSummaryNewRecordsTitle => 'Nya rekord';

  @override
  String get workoutRecordsTitle => 'Rekord';

  @override
  String get allTimeRecordsLabel => 'Rekord genom tiderna';

  @override
  String get recentActivityLabel => 'Senaste aktivitet';

  @override
  String get prsByRepRangeLabel => 'Bästa set per repetitionsintervall';

  @override
  String get volumeAnalyticsTitle => 'Volymanalys';

  @override
  String get weeklyTonnageLabel => 'Veckotonnage';

  @override
  String get volumeByMuscleLabel => 'Per muskelgrupp';

  @override
  String get topExercisesLabel => 'Toppövningar';

  @override
  String get thisWeekLabel => 'Denna vecka';

  @override
  String get avgPerWeekLabel => 'Snitt / vecka';

  @override
  String get streakLabel => 'Svit';

  @override
  String get trainingCalendarLabel => 'Träningskalender';

  @override
  String get workoutsPerWeekLabel => 'Pass per vecka';

  @override
  String get totalWorkoutsLabel => 'Totalt';

  @override
  String get weeksLabel => 'Veckor';

  @override
  String get tonnageKgLabel => 'Tonnage (kg)';

  @override
  String get noWorkoutDataLabel =>
      'Ingen träningsdata ännu. Börja logga för att se statistik.';

  @override
  String get analyticsSectionVolumeMuscles => 'Volym och muskelgrupper';

  @override
  String get analyticsSectionPerformanceRecords => 'Prestation och rekord';

  @override
  String get analyticsTopVolume => 'Mest tränad';

  @override
  String get analyticsLowestVolume => 'Lägst volym';

  @override
  String get analyticsRecentRecords => 'Senaste rekord';

  @override
  String get analyticsNewBestPerformances => 'Nya personbästa';

  @override
  String get analyticsTop => 'Topp';

  @override
  String analyticsLastWeeks(int weeks) {
    return 'Senaste $weeks veckorna';
  }

  @override
  String get analyticsMuscleGroups => 'Muskelgrupper';

  @override
  String get analyticsStrongestBreakthrough => 'Största genombrott';

  @override
  String get analyticsRecordOverview => 'Rekordöversikt';

  @override
  String get analyticsRecentlySet => 'Nyligen satt';

  @override
  String get analyticsByRepetitionRange => 'Efter repetitioner';

  @override
  String analyticsPerfWithReps(String weight, int reps, Object unit) {
    return '$weight $unit x $reps';
  }

  @override
  String get analyticsKgThisWeek => 'kg (denna vecka)';

  @override
  String get analyticsRecoverySummary => '3 återhämtar sig, 8 redo';

  @override
  String get analyticsViewDetails => 'Visa detaljer';

  @override
  String get analyticsRepRangeSuffix => ' reps';

  @override
  String get analyticsNoRecordYet => 'Inget rekord ännu';

  @override
  String get analyticsNoRecordsInPeriod =>
      'Inga personbästa under denna period';

  @override
  String get analyticsNotableImprovements => 'Anmärkningsvärda förbättringar';

  @override
  String get analyticsNoPrTrendInWindow =>
      'Det finns ingen tydlig rekordtrend i det här fönstret ännu.';

  @override
  String analyticsE1rmProgress(String previous, String recent, Object unit) {
    return 'e1RM $previous -> $recent $unit';
  }

  @override
  String get analyticsUnitKg => 'kg';

  @override
  String get analyticsUnitSets => 'set';

  @override
  String get analyticsViewLabel => 'Vy';

  @override
  String get analyticsViewChart => 'Diagram';

  @override
  String get analyticsViewOverview => 'Översikt';

  @override
  String get analyticsVolumeWeeklyAverage => 'Veckosnitt';

  @override
  String get analyticsVolumeTotal => 'Totalt';

  @override
  String get analyticsSwitchToChart => 'Visa diagram';

  @override
  String get analyticsSwitchToOverview => 'Visa översikt';

  @override
  String get analyticsViewWeek => 'Vecka';

  @override
  String get analyticsViewMonth => 'Månad';

  @override
  String get analyticsViewByExercise => 'Per övning';

  @override
  String get analyticsViewByMuscle => 'Per muskelgrupp';

  @override
  String get analyticsMetricLabel => 'Mått';

  @override
  String get analyticsMovedWeightKg => 'Lyft vikt (kg)';

  @override
  String get analyticsWorkSets => 'Arbetsset';

  @override
  String get analyticsVolumeContextWithSets =>
      'Lyft vikt = vikt x reps. Byt till arbetsset för antalsbaserad belastning.';

  @override
  String get analyticsVolumeContextTonnageOnly =>
      'Den här vyn visar lyft vikt (vikt x reps).';

  @override
  String get analyticsKpisHeader => 'Nyckeltal';

  @override
  String get analyticsTrainingDaysPerWeek => 'Träningsdagar / vecka';

  @override
  String get analyticsLast4Weeks => 'senaste 4 veckorna';

  @override
  String get analyticsRhythm => 'Rytm';

  @override
  String get analyticsVsPrior4Weeks => 'jämfört med föregående 4 veckor';

  @override
  String get analyticsRollingConsistency => 'Rullande konsistens';

  @override
  String get analyticsWeeksAtLeast2Workouts => 'veckor med minst 2 pass';

  @override
  String get analyticsInTimeframe => 'Under perioden';

  @override
  String get analyticsVsPriorPeriod => 'jämfört med föregående period';

  @override
  String get analyticsCalendarExplainer => 'Färgen visar antal pass per dag.';

  @override
  String get analyticsSelectDayPrompt => 'Välj en dag för att se antal pass.';

  @override
  String analyticsSelectedDayWorkouts(String date, int count) {
    return '$date: $count pass';
  }

  @override
  String get analyticsTotalSessions => 'Totalt antal pass';

  @override
  String get analyticsPlaceholderWeightValue => '82,5';

  @override
  String get analyticsPlaceholderWeightTrend => 'kg (-0,5)';

  @override
  String get analyticsPlaceholderCaloriesValue => '2 450';

  @override
  String get analyticsPlaceholderCaloriesUnit => 'kcal/dag';

  @override
  String get analyticsMuscleWeeklySets => 'Set per vecka';

  @override
  String get analyticsMuscleTopFrequency => 'Högst frekvens';

  @override
  String get analyticsPerWeekAbbrev => 'v.';

  @override
  String get analyticsKeepTrackingUnlockInsights =>
      'Fortsätt logga för att låsa upp insikter.';

  @override
  String get analyticsGuidanceNoClearWeakPoint =>
      'Vägledning: Ingen tydlig svag punkt under denna period.';

  @override
  String analyticsGuidanceLowerEmphasis(String muscles) {
    return 'Vägledning: Lägre betoning på $muscles nyligen.';
  }

  @override
  String get analyticsPeriodLabel => 'Period';

  @override
  String get analyticsCoverageMuscles => 'Muskler';

  @override
  String get analyticsCoverageMovementPatterns => 'Rörelsemönster';

  @override
  String get analyticsWorkingSetsByMuscle => 'Arbetsset per muskel';

  @override
  String get analyticsWorkingSetsByPattern => 'Arbetsset per rörelsemönster';

  @override
  String get analyticsPrimaryMuscleCoverageCaption =>
      'Visar avslutade normala set och failure-set enbart för primära muskler.';

  @override
  String get analyticsMovementPatternCoverageCaption =>
      'Visar avslutade normala set och failure-set efter rörelsemönster.';

  @override
  String get analyticsUnclassified => 'Oklassificerad';

  @override
  String get analyticsPatternOther => 'Övrigt';

  @override
  String analyticsAverageWorkingSetsPerWeek(String value) {
    return 'Ø $value arbetsset per vecka';
  }

  @override
  String get analyticsFrequencyWorkingSetFooter =>
      'Frekvensen räknar träningsdagar med minst ett arbetsset för den muskeln.';

  @override
  String analyticsAverageFrequencyPerWeek(String value) {
    return 'Snittfrekvens: $value / v.';
  }

  @override
  String analyticsTotalWorkingSets(String value) {
    return '$value arbetsset';
  }

  @override
  String get analyticsEquivalentSetsExplainer =>
      'Ekvivalenta hårda set använder viktning 1,0 för primära och 0,3 för sekundära muskler. Frekvensen räknar endast dagar som når >= 1,0 ekvivalenta set.';

  @override
  String get analyticsWeeklySetsByMuscle => 'Ø veckoset per muskel';

  @override
  String get analyticsFrequencyByMuscle => 'Frekvens per muskel';

  @override
  String get analyticsRecentDistributionHeatmap =>
      'Senaste fördelning (värmekarta)';

  @override
  String get analyticsRadarOverviewTitle => 'Radaröversikt';

  @override
  String get analyticsRadarVolumeCaption =>
      'Visar relativ volymfördelning mellan muskler för en snabb överblick.';

  @override
  String get analyticsGuidanceTitle => 'Vägledning';

  @override
  String get analyticsGuidanceDirectionalDisclaimer =>
      'Det här är en riktgivande vägledning baserad på din senaste setfördelning, inte en absolut diagnos.';

  @override
  String get analyticsGuidanceSoftenedDisclaimer =>
      'Insikterna tonas ned tills tillräckligt med data finns tillgänglig.';

  @override
  String analyticsWeekTotalEquivalentSets(String value) {
    return 'Ø $value ekvivalenta set per vecka';
  }

  @override
  String get analyticsFrequencyRuleFooter =>
      'Frekvensen räknar endast dagar där muskeln nådde >= 1,0 ekvivalenta set.';

  @override
  String liveWorkoutE1rmCurrentSet(String value, Object unit) {
    return 'e1RM $value $unit';
  }

  @override
  String liveWorkoutE1rmBestSession(String value, Object unit) {
    return 'Bästa e1RM detta pass: $value $unit';
  }

  @override
  String liveWorkoutE1rmVsLastSession(String delta, Object unit) {
    return 'jmf. senaste passet: $delta $unit';
  }

  @override
  String get bodyNutritionCorrelationTitle => 'Kropps- och kosttrender';

  @override
  String get metricsWeightChange => 'Viktförändring';

  @override
  String get analyticsKcalPerDay => 'kcal/dag';

  @override
  String get analyticsDaysWithWeightData => 'dagar med vikt';

  @override
  String get analyticsDayUnitLabel => 'dagar';

  @override
  String get analyticsPerDayLabel => 'per dag';

  @override
  String get analyticsEffectiveRangeLabel => 'Effektivt intervall';

  @override
  String get analyticsAxisXLabel => 'X';

  @override
  String get analyticsAxisYLabel => 'Y';

  @override
  String get analyticsHighConfidenceLabel =>
      'Mönster med högre tillförlitlighet';

  @override
  String get analyticsLowConfidenceLabel =>
      'Mönster med lägre tillförlitlighet';

  @override
  String get analyticsObservedPatternLabel => 'Observerat mönster';

  @override
  String get analyticsBodyNutritionTrendContext => 'Vikt och kalorier över tid';

  @override
  String analyticsBodyNutritionTrendContextHint(Object unit) {
    return 'Diagrammet skalar serierna för att passa i samma vy; verktygstipsen visar råvärden i $unit och kcal.';
  }

  @override
  String analyticsBodyNutritionNormalizedHint(Object unit) {
    return 'Diagrammet skalar vikt och kalorier för att passa i samma vy; verktygstipsen visar råvärden i $unit och kcal.';
  }

  @override
  String analyticsBodyNutritionTotalWeightLabel(Object unit) {
    return 'Totalvikt ($unit)';
  }

  @override
  String get analyticsBodyNutritionTotalCaloriesLabel =>
      'Totala kalorier (kcal)';

  @override
  String analyticsWeightTrendLabel(String unit) {
    return 'Vikt ($unit)';
  }

  @override
  String get analyticsCaloriesTrendLabel => 'Kalorier (kcal)';

  @override
  String get analyticsInterpretationTitle => 'Tolkning';

  @override
  String get analyticsBodyNutritionConfidenceHighHint =>
      'Datatäckningen i detta intervall är tillräckligt stark för en mer tillförlitlig mönsteravläsning.';

  @override
  String get analyticsBodyNutritionConfidenceModerateHint =>
      'Datatäckningen är måttlig. Trender är användbar kontext, men fortsätt logga för högre tillförlitlighet.';

  @override
  String get analyticsBodyNutritionConfidenceLowHint =>
      'Datatäckningen i detta intervall är fortfarande begränsad, så se detta som en tidig indikation.';

  @override
  String get analyticsBodyNutritionLowConfidenceNudge =>
      'Fortsätt logga vikt och kalorier regelbundet för att förbättra tillförlitligheten.';

  @override
  String get analyticsBodyNutritionInterpretationConfidenceHigh =>
      'Tolkningstillförlitlighet: högre. Använd detta som trendkontext, inte som ett direkt orsakssamband.';

  @override
  String get analyticsBodyNutritionInterpretationConfidenceLow =>
      'Tolkningstillförlitlighet: lägre. Använd detta som en tidig mönstersignal och fortsätt spåra.';

  @override
  String get analyticsCorrelationDisclaimer =>
      'Den här vyn ger trendkontext. Den bevisar inte att förändrade kalorier direkt orsakade viktförändringar.';

  @override
  String get analyticsInsightStableWeightCaloriesUp =>
      'Vikttrenden är stabil medan genomsnittliga kalorier har ökat.';

  @override
  String get analyticsInsightWeightUpCaloriesUp =>
      'Vikten trendar uppåt tillsammans med högre genomsnittligt kaloriintag.';

  @override
  String get analyticsInsightCaloriesDownWeightStable =>
      'Den senaste kaloriminskningen har ännu inte tydligt förändrat vikttrenden.';

  @override
  String get analyticsInsightWeightDownCaloriesDown =>
      'Vikten trendar nedåt tillsammans med lägre genomsnittligt kaloriintag.';

  @override
  String get analyticsInsightMixedPattern =>
      'Vikt- och kaloritrenderna är blandade utan något tydligt samband ännu.';

  @override
  String get analyticsInsightNotEnoughData =>
      'Inte tillräckligt med konsekvent data ännu för en meningsfull trendavläsning.';

  @override
  String get analyticsModerateConfidenceLabel =>
      'Mönster med måttlig tillförlitlighet';

  @override
  String get analyticsInsufficientConfidenceLabel =>
      'Otillräcklig datatillförlitlighet';

  @override
  String get analyticsTrendRising => 'Stigande';

  @override
  String get analyticsTrendFalling => 'Fallande';

  @override
  String get analyticsTrendStable => 'Stabil';

  @override
  String get analyticsTrendUnclear => 'Oklar';

  @override
  String get analyticsRelationshipAlignedCut =>
      'Lägre intag och sjunkande kroppsvikt stämmer överens.';

  @override
  String get analyticsRelationshipAlignedBulk =>
      'Högre intag och stigande kroppsvikt stämmer överens.';

  @override
  String get analyticsRelationshipStableMaintenance =>
      'Vikt och intag verkar i stort sett stabila.';

  @override
  String get analyticsRelationshipMixed =>
      'Signalerna är blandade eller fördröjda.';

  @override
  String get analyticsRelationshipInsufficient =>
      'Inte tillräckligt med konsekvent överlappning för att klassificera mönstret ännu.';

  @override
  String analyticsBasedOnDataCoverage(int weightDays, int calorieDays) {
    return 'Baserat på $weightDays vägningar och $calorieDays kaloridagar';
  }

  @override
  String get restTimerNotificationTitle => 'Vilan är slut';

  @override
  String get restTimerNotificationBody =>
      'Din vilotimer har gått ut. Redo för nästa set.';

  @override
  String get onboardingContinueSetup => 'Skapa profil';

  @override
  String get onboardingRestoreFromBackup => 'Återställ från säkerhetskopia';

  @override
  String get onboardingRestoreImporting => 'Importerar säkerhetskopia...';

  @override
  String get onboardingRestoreSuccess => 'Säkerhetskopian återställdes!';

  @override
  String get onboardingRestoreFailed =>
      'Importen misslyckades. Kontrollera filen och försök igen.';

  @override
  String get onboardingRestoreFromICloud => 'Återställ från iCloud';

  @override
  String get onboardingRestoreICloudSuccess =>
      'iCloud-säkerhetskopian återställdes!';

  @override
  String get onboardingRestoreICloudFailed =>
      'iCloud-återställningen misslyckades. Kontrollera anslutningen och försök igen.';

  @override
  String get finishWorkoutTitleLabel => 'Passtitel';

  @override
  String get finishWorkoutNotesLabel => 'Anteckningar (valfritt)';

  @override
  String get finishWorkoutNotesHint => 'Hur gick träningspasset?';

  @override
  String get sleepSectionTitle => 'Sömn';

  @override
  String get sleepSectionSubtitleDayEntry => 'Dagsöversikt och detaljvyer';

  @override
  String get sleepSectionSubtitleAllEntry =>
      'Sömnvyer för dag, vecka och månad nås härifrån';

  @override
  String get sleepScopeDay => 'Dag';

  @override
  String get sleepScopeWeek => 'Vecka';

  @override
  String get sleepScopeMonth => 'Månad';

  @override
  String get sleepWeekSummaryTitle => 'Veckosammanfattning';

  @override
  String get sleepMonthSummaryTitle => 'Månadssammanfattning';

  @override
  String get sleepSleepWindowTitle => 'Sömnfönster';

  @override
  String get sleepDailyScoreTitle => 'Dagspoäng';

  @override
  String get sleepMonthDailyScoreStatesTitle => 'Dagliga poänglägen';

  @override
  String sleepMeanScoreLabel(String value) {
    return 'Medelpoäng: $value';
  }

  @override
  String get sleepHubScoreLabel => 'Sömnpoäng';

  @override
  String get sleepHubAverageLabel => 'Genomsnitt';

  @override
  String get sleepHubBedtimeLabel => 'Läggdags';

  @override
  String get sleepHubInterruptionsLabel => 'Avbrott';

  @override
  String sleepHubInterruptionsSummary(int count, String duration) {
    return '$count uppvaknanden, $duration totalt';
  }

  @override
  String sleepWeekdayAvgDurationLabel(String value) {
    return 'Snittid vardagar: $value';
  }

  @override
  String sleepWeekendAvgDurationLabel(String value) {
    return 'Snittid helger: $value';
  }

  @override
  String get sleepWeekNoScoredNights =>
      'Inga poängsatta sömnnätter tillgängliga denna vecka ännu.';

  @override
  String get sleepMonthNoScoredNights =>
      'Inga poängsatta sömnnätter tillgängliga denna månad ännu.';

  @override
  String get sleepSettingsSectionTitle => 'Sömn';

  @override
  String get sleepEnableTrackingTitle => 'Aktivera sömnspårning';

  @override
  String get sleepEnableTrackingSubtitle =>
      'Läs sömn och nattlig hjärtfrekvens från Health Connect / HealthKit';

  @override
  String get sleepHealthConnectionStatusTitle => 'Status för hälsoanslutning';

  @override
  String get sleepRequestAccessTitle => 'Begär åtkomst';

  @override
  String get sleepRequestAccessSubtitle =>
      'Begär eller begär på nytt behörigheter för sömn/puls';

  @override
  String get sleepImportNowTitle => 'Importera sömndata nu';

  @override
  String get sleepImportNowSubtitle =>
      'Importera all tillgänglig sömndata (all historik)';

  @override
  String get sleepRawImportsTitle => 'Visa råa sömnimporter';

  @override
  String get sleepRawImportsSubtitle => 'Visa senaste Health Connect-data';

  @override
  String get sleepDataStatusTitle => 'Datastatus';

  @override
  String get sleepDataStatusSubtitle =>
      'Behörigheter beviljade. Om ingen sömn visas ännu, kör en manuell import nedan.';

  @override
  String get sleepDataStatusSubtitleIos =>
      'Anslutning aktiv. Om data saknas (0 importerade sessioner), kontrollera läsbehörigheterna manuellt i Apple Hälsa-appen.';

  @override
  String get sleepNoPermissionSubtitle =>
      'Behörigheter för sömn och puls krävs för att importera sömndata.';

  @override
  String get sleepFeatureUnavailableTitle => 'Funktionen är inte tillgänglig';

  @override
  String get sleepFeatureUnavailableSubtitle =>
      'Sömnimport är inte tillgänglig på den här enheten eller så är Health Connect inte installerat.';

  @override
  String get sleepNoRawImportsFound => 'Inga råa sömnimporter hittades ännu.';

  @override
  String get sleepRawImportsSheetTitle => 'Råa sömnimporter (senaste)';

  @override
  String sleepImportFinishedSessions(int count) {
    return 'Sömnimport klar ($count sessioner).';
  }

  @override
  String get sleepImportUnavailableCheckPermissions =>
      'Sömnimport är inte tillgänglig. Kontrollera behörigheter.';

  @override
  String get sleepStatusChecking => 'Kontrollerar behörighetsstatus…';

  @override
  String get sleepStatusReady => 'Redo';

  @override
  String get sleepStatusDenied => 'Nekad';

  @override
  String get sleepStatusPartial => 'Delvis åtkomst';

  @override
  String get sleepStatusUnavailable => 'Ej tillgänglig på den här enheten';

  @override
  String get sleepStatusNotInstalled => 'Health Connect är inte installerat';

  @override
  String get sleepStatusTechnicalError => 'Tekniskt fel';

  @override
  String get sleepConnectHealthDataTitle => 'Anslut hälsodata';

  @override
  String get sleepConnectHealthDataMessage =>
      'Anslut HealthKit eller Health Connect för att importera sömnposter.';

  @override
  String get sleepPermissionDeniedTitle => 'Behörighet nekad';

  @override
  String get sleepPermissionDeniedMessage =>
      'Sömnbehörigheter har nekats. Öppna inställningarna för att ge åtkomst.';

  @override
  String get sleepSourceUnavailableTitle => 'Källa ej tillgänglig';

  @override
  String get sleepSourceUnavailableMessage =>
      'Sömndatakällan är inte tillgänglig eller installerad på den här enheten.';

  @override
  String get sleepEmptyDayNoData => 'Ingen sömndata tillgänglig för denna dag.';

  @override
  String get sleepEmptyDayConnectMessage =>
      'Anslut Health Connect/HealthKit i Inställningar och importera senaste sömndata.';

  @override
  String get sleepOpenSettingsButton => 'Öppna inställningar';

  @override
  String get sleepImportNowButton => 'Importera nu';

  @override
  String get sleepImportFinishedRefreshing => 'Sömnimport klar. Uppdaterar...';

  @override
  String get sleepImportUnavailableSettingsHint =>
      'Sömnimport är inte tillgänglig. Kontrollera behörigheter i Inställningar.';

  @override
  String get sleepTimelineTitle => 'Tidslinje';

  @override
  String get sleepTimelineUnavailable =>
      'Ingen stadie-tidslinje tillgänglig för denna natt.';

  @override
  String get sleepSessionTypeCore => 'Huvudsömn';

  @override
  String get sleepSessionTypeNap => 'Tupplur';

  @override
  String get sleepIntervalsDrawerTitle => 'Sömnintervall';

  @override
  String get sleepStageDeepLabel => 'Djup';

  @override
  String get sleepStageLightLabel => 'Lätt';

  @override
  String get sleepStageRemLabel => 'REM';

  @override
  String get sleepStageAwakeLabel => 'Vaken';

  @override
  String get sleepScoreCardTitle => 'Sömnkvalitet';

  @override
  String get sleepScoreUnavailableForNight =>
      'Poäng ej tillgänglig för denna natt.';

  @override
  String sleepScoreCompletenessLabel(String value) {
    return 'Poängfullständighet: $value';
  }

  @override
  String get sleepQualityGood => 'Bra';

  @override
  String get sleepQualityAverage => 'Medel';

  @override
  String get sleepQualityPoor => 'Dålig';

  @override
  String get sleepQualityUnavailable => 'Ej tillgänglig';

  @override
  String get sleepQualitySubtitleGood =>
      'Återhämtningen såg stark ut under natten.';

  @override
  String get sleepQualitySubtitleAverage =>
      'Sömnen var okej men med utrymme för förbättring.';

  @override
  String get sleepQualitySubtitlePoor =>
      'Återhämtningssignalerna var svaga i natt.';

  @override
  String get sleepQualitySubtitleUnavailable =>
      'Inte tillräckligt med data för att poängsätta denna natt.';

  @override
  String get sleepQualityRegularityNotContributing =>
      'Regelbundenhet bidrog inte (<5 giltiga dagar).';

  @override
  String get sleepQualityRegularityPreliminary =>
      'Regelbundenhet är preliminär (5–6 giltiga dagar).';

  @override
  String sleepQualityRegularityStable(int days) {
    return 'Regelbundenheten är stabil ($days dagar).';
  }

  @override
  String sleepRegularityNightView(int count) {
    return '$count-nättersvy';
  }

  @override
  String get sleepMetricUnavailable => 'Ej tillgänglig';

  @override
  String get sleepMetricDurationTitle => 'Varaktighet';

  @override
  String get sleepMetricHeartRateTitle => 'Hjärtfrekvens';

  @override
  String get sleepMetricRegularityTitle => 'Regelbundenhet';

  @override
  String get sleepMetricDepthTitle => 'Djup';

  @override
  String get sleepMetricInterruptionsTitle => 'Avbrott';

  @override
  String get sleepMetricDepthLowConfidence => 'Låg tillförlitlighet';

  @override
  String get sleepMetricDepthStagesAvailable => 'Stadier tillgängliga';

  @override
  String get sleepDurationUnavailable =>
      'Varaktighetsdata är inte tillgänglig.';

  @override
  String get sleepDurationStatusWithinTarget => 'Inom mål';

  @override
  String get sleepDurationStatusBelowTarget => 'Under mål';

  @override
  String get sleepDurationSubtitle => 'Din totala sömntid för denna natt.';

  @override
  String get sleepDurationBenchmarkHint =>
      'Vuxna mår ofta bäst av ungefär 7–9 timmar. Det här riktvärdet visar var din natt ligger i det intervallet.';

  @override
  String get sleepDepthUnavailable => 'Djupdata är inte tillgänglig.';

  @override
  String get sleepDepthConfidenceTooLow =>
      'Stadietillförlitligheten är för låg för en pålitlig djupuppdelning.';

  @override
  String get sleepDepthBreakdownUnavailable =>
      'Uppdelning av stadiernas längd är inte tillgänglig för denna natt.';

  @override
  String get sleepDepthRatingRestorative => 'Återhämtande';

  @override
  String get sleepDepthRatingLightLeaning => 'Övervägande lätt';

  @override
  String sleepDepthStageConfidenceLabel(String value) {
    return 'Stadietillförlitlighet: $value';
  }

  @override
  String get sleepDepthSubtitle =>
      'Stadiefördelning baserad på härledda tidslinjesegment.';

  @override
  String get sleepInterruptionsUnavailable =>
      'Avbrottsdata är inte tillgänglig.';

  @override
  String get sleepInterruptionsStatusNoneDetected => 'Inga upptäckta';

  @override
  String get sleepInterruptionsStatusDetected => 'Upptäckta';

  @override
  String get sleepInterruptionsSubtitle =>
      'Kvalificerade vakenavbrott under natten.';

  @override
  String get sleepInterruptionsTotalWakeDuration => 'Total vakentid';

  @override
  String get sleepInterruptionsFootnote =>
      'Den här vyn inkluderar endast kvalificerade avbrott från härledda analysresultat.';

  @override
  String get sleepRegularityUnavailable =>
      'Regelbundenhetsdata är inte tillgänglig.';

  @override
  String sleepRegularityNightRange(int count) {
    return '$count-nättersintervall';
  }

  @override
  String get sleepRegularityStatusSufficientTrend => 'Tillräcklig trenddata';

  @override
  String get sleepRegularityStatusLimitedTrend => 'Begränsad trenddata';

  @override
  String get sleepRegularitySubtitle =>
      'Läggdags- och uppvakningsfönster för de senaste nätterna.';

  @override
  String get sleepRegularityAverageBedtime => 'Genomsnittlig läggtid';

  @override
  String get sleepRegularityAverageWake => 'Genomsnittligt uppvaknande';

  @override
  String get sleepHeartRateUnavailable => 'Sömnpulsdata är inte tillgänglig.';

  @override
  String get sleepHeartRateStatusNoSampleSeries =>
      'Ingen mätserie för denna natt';

  @override
  String get sleepHeartRateStatusBaselineNotEstablished =>
      'Baslinje ej fastställd';

  @override
  String get sleepHeartRateStatusComparisonUnavailable =>
      'Baslinjejämförelse ej tillgänglig';

  @override
  String get sleepHeartRateStatusBelowBaseline => 'Under baslinjen';

  @override
  String get sleepHeartRateStatusAboveBaseline => 'Över baslinjen';

  @override
  String get sleepHeartRateNoSamplesText =>
      'Inga sparade sömnpulsmätningar finns tillgängliga för denna natt.';

  @override
  String get sleepHeartRateBaselineNotEstablishedText =>
      'Baslinjen är inte fastställd ännu. Det är neutralt och förväntat i början.';

  @override
  String get sleepHeartRateComparisonUnavailableText =>
      'Baslinjejämförelse är för närvarande inte tillgänglig för denna natt.';

  @override
  String sleepHeartRateDeltaText(String direction, String delta, String unit) {
    return 'Din sömnpuls är $delta $unit $direction baslinjen.';
  }

  @override
  String get sleepHeartRateDirectionBelow => 'under';

  @override
  String get sleepHeartRateDirectionAbove => 'över';

  @override
  String get sleepHeartRateComparedBaselineSubtitle =>
      'Jämfört med din etablerade sömnbaslinje.';

  @override
  String get sleepHeartRateNoBaselineSubtitle =>
      'Baslinjen är inte fastställd ännu. Det är neutralt.';

  @override
  String get sleepHeartRateSamplesUnavailable =>
      'Inga pulsmätningar sparades för denna natt. Trenddiagram är inte tillgängligt.';

  @override
  String sleepHeartRateDashedLineHint(String value, String unit) {
    return 'Streckad linje visar baslinjen ($value $unit).';
  }

  @override
  String get sleepBpmUnit => 'slag/min';

  @override
  String get sleepRawImportImportedAt => 'Importerad';

  @override
  String get sleepRawImportStatus => 'Status';

  @override
  String get sleepRawImportSource => 'Källa';

  @override
  String get sleepRawImportApp => 'App';

  @override
  String get sleepRawImportConfidence => 'Tillförlitlighet';

  @override
  String get sleepRawImportPayload => 'Nyttolast';

  @override
  String get adaptiveBodyweightTargetSectionTitle => 'Adaptivt kroppsviktsmål';

  @override
  String get adaptiveRecommendationSettingsSectionTitle =>
      'Rekommendationsinställningar';

  @override
  String get adaptiveGoalDirectionLabel => 'Målriktning';

  @override
  String get adaptiveGoalLose => 'Gå ner i vikt';

  @override
  String get adaptiveGoalMaintain => 'Behålla vikten';

  @override
  String get adaptiveGoalGain => 'Gå upp i vikt';

  @override
  String adaptiveRatePerWeek(String value, Object unit) {
    return '$value $unit/vecka';
  }

  @override
  String get adaptivePriorActivityLabel => 'Grundläggande vardagsaktivitet';

  @override
  String get adaptivePriorActivityLow => 'Låg aktivitet';

  @override
  String get adaptivePriorActivityModerate => 'Måttlig aktivitet';

  @override
  String get adaptivePriorActivityHigh => 'Hög aktivitet';

  @override
  String get adaptivePriorActivityVeryHigh => 'Mycket hög aktivitet';

  @override
  String get adaptivePriorActivityHelpIntro =>
      'Endast grundläggande vardagsaktivitet (separat från extra konditionsträning):';

  @override
  String get adaptivePriorActivityHelpLowLine =>
      'Låg: mestadels stillasittande, student/elev eller kontorsarbete.';

  @override
  String get adaptivePriorActivityHelpModerateLine =>
      'Måttlig: blandning av sittande, gång och stående.';

  @override
  String get adaptivePriorActivityHelpHighLine =>
      'Hög: mycket stående/gående eller ett fysiskt aktivt arbete.';

  @override
  String get adaptivePriorActivityHelpVeryHighLine =>
      'Mycket hög: mycket rörelserik vardag/yrke med genomgående hög daglig aktivitet.';

  @override
  String get adaptiveExtraCardioLabel =>
      'Extra konditionsträning utanför appen';

  @override
  String get adaptiveExtraCardioOption0 => '0 h/vecka';

  @override
  String get adaptiveExtraCardioOption1 => '1 h/vecka';

  @override
  String get adaptiveExtraCardioOption2 => '2 h/vecka';

  @override
  String get adaptiveExtraCardioOption3 => '3 h/vecka';

  @override
  String get adaptiveExtraCardioOption5 => '5 h/vecka';

  @override
  String get adaptiveExtraCardioOption7Plus => '7+ h/vecka';

  @override
  String get adaptiveExtraCardioHelp =>
      'Inkludera jogging, löpning, cykling, simning eller andra konditionspass som inte loggas som pass i Train Libre.';

  @override
  String get onboardingAdaptiveGoalTitle => 'Adaptiv näringsrekommendation';

  @override
  String get onboardingAdaptiveGoalSubtitle =>
      'Ange din riktning och veckotakt. Vi skapar en försiktig startrekommendation och anpassar den efter dina loggar.';

  @override
  String get adaptiveRecommendationGenerating => 'Skapar...';

  @override
  String get adaptiveRecommendationRefresh => 'Uppdatera rekommendation';

  @override
  String get onboardingAdaptiveSummaryEmpty =>
      'Ställ in dina målvärden och tryck på uppdatera för att förhandsgranska din startrekommendation.';

  @override
  String get onboardingAdaptiveSummaryTitle =>
      'Förhandsvisning av rekommendation';

  @override
  String onboardingAdaptiveSummaryCalories(int value) {
    return 'Kalorier: $value kcal';
  }

  @override
  String onboardingAdaptiveSummaryProtein(int value) {
    return 'Protein: $value g';
  }

  @override
  String onboardingAdaptiveSummaryCarbs(int value) {
    return 'Kolhydrater: $value g';
  }

  @override
  String onboardingAdaptiveSummaryFat(int value) {
    return 'Fett: $value g';
  }

  @override
  String onboardingAdaptiveSummaryConfidence(String value) {
    return 'Dataunderlag: $value';
  }

  @override
  String get onboardingAdaptiveSummaryApply => 'Tillämpa på dagliga mål';

  @override
  String get onboardingAdaptiveSummaryApplied => 'Tillämpat på dagliga mål';

  @override
  String get onboardingBodyFatPageTitle => 'Kroppsfett %';

  @override
  String get onboardingBodyFatPageSubtitle =>
      'Valfritt steg: ange en grov uppskattning om du vet den.';

  @override
  String get onboardingBodyFatOptionalLabel => 'Kroppsfett % (valfritt)';

  @override
  String get onboardingBodyFatOptionalHelper =>
      'Valfritt: fyll bara i detta om du ungefär vet ditt värde. Det går bra att lämna tomt. Det hjälper till att anpassa startrekommendationen.';

  @override
  String get onboardingBodyFatHelpAction => 'Hur uppskattar jag detta?';

  @override
  String get bodyFatGuidanceTitle => 'Vägledning för kroppsfett %';

  @override
  String get bodyFatGuidanceIntro =>
      'Kroppsfettprocent kan bara uppskattas grovt utifrån utseende. Detta är endast en riktlinje, inte en exakt diagnos.';

  @override
  String get bodyFatGuidanceDisclaimer =>
      'Utseendet kan variera kraftigt vid samma kroppsfettprocent beroende på muskelmassa, fettfördelning, genetik, vätskeretention, hållning och ljus.';

  @override
  String get bodyFatGuidanceSexLabel => 'Referenskön';

  @override
  String bodyFatGuidancePercent(int percent) {
    return '$percent%';
  }

  @override
  String get bodyFatGuidanceMale10 => 'Mycket definierad, tydlig separation.';

  @override
  String get bodyFatGuidanceMale15 => 'Atletisk, synligt definierad.';

  @override
  String get bodyFatGuidanceMale20 => 'Sportig, något mjukare.';

  @override
  String get bodyFatGuidanceMale25 =>
      'Mindre definition, mer mjukhet runt midja och mage.';

  @override
  String get bodyFatGuidanceMale30 => 'Tydligt mjukare, rundare.';

  @override
  String get bodyFatGuidanceMale35 =>
      'Mycket mjuk, nästan ingen synlig definition.';

  @override
  String get bodyFatGuidanceMale40 =>
      'Betydligt rundare utseende, ingen synlig definition.';

  @override
  String get bodyFatGuidanceFemale15 => 'Mycket mager, mycket definierad.';

  @override
  String get bodyFatGuidanceFemale20 => 'Slank och atletisk.';

  @override
  String get bodyFatGuidanceFemale25 => 'Vältränad, lätt mjuk.';

  @override
  String get bodyFatGuidanceFemale30 =>
      'Mjuk, hälsosamt genomsnitt mellan atletisk och normal.';

  @override
  String get bodyFatGuidanceFemale35 => 'Märkbart mjukare.';

  @override
  String get bodyFatGuidanceFemale40 =>
      'Tydligt mjukare, rundare helhetsintryck.';

  @override
  String get adaptiveRecommendationCardTitle => 'Adaptiv rekommendation';

  @override
  String get adaptiveRecommendationEmptyBody =>
      'Logga vikt och kost i ungefär en vecka för att låsa upp din första veckorekommendation.';

  @override
  String adaptiveRecommendationGoalLine(String goal, String rate) {
    return 'Mål: $goal ($rate)';
  }

  @override
  String adaptiveRecommendationMaintenanceLine(int value) {
    return 'Uppskattat underhållsbehov: $value kcal';
  }

  @override
  String adaptiveRecommendationMaintenanceRangeLine(int lower, int upper) {
    return 'Sannolikt intervall: $lower–$upper kcal';
  }

  @override
  String get adaptiveRecommendationUncertaintyHintNarrow =>
      'Ditt sannolika underhållsintervall är ganska snävt. Små variationer från dag till dag är normala.';

  @override
  String get adaptiveRecommendationUncertaintyHintModerate =>
      'Ditt sannolika underhållsintervall är måttligt just nu. Viss rörelse vecka för vecka är normal.';

  @override
  String get adaptiveRecommendationUncertaintyHintWide =>
      'Ditt sannolika underhållsintervall är fortfarande brett. Det är normalt medan vi samlar in mer stabil data.';

  @override
  String get adaptiveRecommendationStabilizingHint =>
      'Vi anpassar oss fortfarande efter din senaste fas, så den här uppskattningen kan röra sig mer än vanligt.';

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
    return 'Dataunderlag: $value';
  }

  @override
  String adaptiveRecommendationDataBasisLine(
    int windowDays,
    int weightLogs,
    int intakeDays,
  ) {
    return 'Dataunderlag: $windowDays dagar, $weightLogs viktmätningar, $intakeDays intagsdagar';
  }

  @override
  String adaptiveRecommendationActiveCaloriesLine(int value) {
    return 'Aktuella aktiva kalorier: $value kcal';
  }

  @override
  String adaptiveRecommendationCalculatedAtLine(String value) {
    return 'Beräknad: $value';
  }

  @override
  String adaptiveRecommendationNextDueLine(String value) {
    return 'Nästa adaptiva rekommendation: $value';
  }

  @override
  String adaptiveRecommendationNextDueShort(String value) {
    return 'Nästa $value';
  }

  @override
  String get adaptiveRecommendationDueNowLine =>
      'En ny adaptiv rekommendation är aktuell den här veckan.';

  @override
  String get adaptiveRecommendationDueNowShort => 'Aktuell denna vecka';

  @override
  String get adaptiveRecommendationMaintenanceLabel => 'Uppskattat underhåll';

  @override
  String get adaptiveRecommendationWhyTitle => 'Varför denna rekommendation?';

  @override
  String get adaptiveRecommendationWhySubtitle =>
      'Underhållsuppskattning, datakvalitet och beräkningsdetaljer';

  @override
  String get adaptiveRecommendationMaintenanceSourceLabel =>
      'Profilutgångspunkt + senaste loggar';

  @override
  String get adaptiveRecommendationMaintenanceUnit => 'kcal/dag';

  @override
  String get adaptiveRecommendationMacroTargetsLabel => 'Rekommenderade mål';

  @override
  String get adaptiveRecommendationAlreadyActive => 'Redan aktiv';

  @override
  String adaptiveRecommendationTargetChange(String value) {
    return '$value från nuvarande';
  }

  @override
  String get adaptiveRecommendationTargetCaloriesLabel => 'Mål-kcal';

  @override
  String get adaptiveRecommendationDataQualityLabel => 'Datakvalitet';

  @override
  String adaptiveRecommendationTrajectoryCorrectionLine(String value) {
    return 'Förloppsjustering: $value kcal/dag';
  }

  @override
  String get adaptiveRecommendationTrajectoryCorrectionExplanation =>
      'En begränsad justering hjälper till att föra din senaste viktutveckling tillbaka mot ditt mål.';

  @override
  String get adaptiveRecommendationRecalculateNowAction => 'Beräkna om nu';

  @override
  String get adaptiveRecommendationRecalculating => 'Beräknar om...';

  @override
  String get adaptiveRecommendationApplying => 'Tillämpar...';

  @override
  String get adaptiveRecommendationApplyAction => 'Tillämpa rekommendation';

  @override
  String get adaptiveRecommendationWarningCalorieFloor =>
      'Rekommendationen begränsades av en minsta kalorisäkerhetsgräns. Granska profildata och senaste loggar innan du tillämpar.';

  @override
  String get adaptiveRecommendationWarningUnresolvedFood =>
      'Vissa kostposter kunde inte lösas upp fullständigt för kalorier. Kontrollera senaste loggar innan du tillämpar.';

  @override
  String get adaptiveRecommendationWarningLargeAdjustment =>
      'Stor justering upptäckt. Kontrollera hur fullständiga dina senaste loggar är innan du tillämpar.';

  @override
  String get adaptiveRecommendationWarningMacroConstrained =>
      'Makrofördelningen begränsades av kaloribudgeten. Kontrollera om din måltakt är för aggressiv.';

  @override
  String get adaptiveRecommendationWarningConservative =>
      'Granskning rekommenderas: rekommendationen justerades konservativt på grund av variationer i datan.';

  @override
  String get adaptiveRecommendationDataBasisHintDefault =>
      'Bedömningen tar hänsyn till kost- och viktloggar samt uppskattningens stabilitet.';

  @override
  String get adaptiveRecommendationDataBasisHintPriorOnly =>
      'Det finns för närvarande inte tillräckligt med informativ data för en pålitlig bedömning.';

  @override
  String get adaptiveRecommendationDataBasisHintSparseWeight =>
      'De senaste viktloggarna är glesa, så trendkvaliteten är begränsad.';

  @override
  String get adaptiveRecommendationDataBasisHintSparseIntake =>
      'De senaste intagsloggarna är glesa, så uppskattningen av underhållsbehovet är begränsad.';

  @override
  String get adaptiveRecommendationDataBasisHintSparseWeightAndIntake =>
      'De senaste vikt- och intagsloggarna är glesa, så den här rekommendationen är mer konservativ.';

  @override
  String get adaptiveConfidenceNotEnoughData =>
      'Otillräcklig tillförlitlig data';

  @override
  String get adaptiveConfidenceLow => 'Begränsat dataunderlag';

  @override
  String get adaptiveConfidenceMedium => 'Användbara senaste loggar';

  @override
  String get adaptiveConfidenceHigh => 'Starka senaste loggar';

  @override
  String get adaptiveRecommendationRecalculatedSnack =>
      'Rekommendationen har beräknats om.';

  @override
  String get adaptiveRecommendationAppliedToGoalsSnack =>
      'Rekommendationen tillämpades på aktiva mål.';

  @override
  String get adaptiveRecommendationNotAvailableSnack =>
      'Ingen rekommendation tillgänglig att tillämpa.';

  @override
  String get settingsSectionApp => 'App';

  @override
  String get settingsAppearanceSubtitle =>
      'Anpassa tema, visuell stil och haptik';

  @override
  String get settingsShowSugarInDiaryOverviewTitle =>
      'Visa socker i dagboksöversikten';

  @override
  String get settingsShowSugarInDiaryOverviewSubtitle =>
      'Visar socker i den övre dagsöversikten';

  @override
  String get settingsOverviewExtraNutrientTitle =>
      'Extra näringsämne i översikten';

  @override
  String get settingsOverviewExtraNutrientSubtitle =>
      'Lägg till en tredje näringsruta i dagsöversikten';

  @override
  String get settingsSectionHealthTracking => 'Hälsa och spårning';

  @override
  String get healthSettingsTitle => 'Hälsa';

  @override
  String get onboardingHealthSettingsDescription =>
      'Hantera steg, sömn, puls och Apple Hälsa eller Health Connect';

  @override
  String get healthSettingsStepActive => 'Stegspårning är på';

  @override
  String get healthSettingsStepAvailable => 'Stegdata är tillgänglig';

  @override
  String get healthSettingsStepUnavailable => 'Stegdata är ej tillgänglig';

  @override
  String get healthSettingsSyncPulse => 'Synka puls nu';

  @override
  String healthSettingsPulseSyncResult(int count) {
    return 'Läste $count pulsmätningar från det senaste året';
  }

  @override
  String get healthSettingsSyncSteps => 'Synka steg nu';

  @override
  String get healthSettingsSyncExport => 'Exportera nu';

  @override
  String healthSettingsStepsSyncResult(int count) {
    return 'Uppdaterade $count stegsegment';
  }

  @override
  String healthSettingsSleepSyncResult(int count) {
    return 'Importerade $count sömnsessioner';
  }

  @override
  String get settingsStepsSubtitle => 'Spårning, källpolicy och leverantörer';

  @override
  String get settingsSleepSubtitle => 'Import, behörigheter och sömnstatus';

  @override
  String get settingsPulseSubtitle =>
      'Frivillig pulsanalys och hjärtfrekvensåtkomst';

  @override
  String get settingsHealthExportSubtitle =>
      'Hantera export till Apple Hälsa och Health Connect';

  @override
  String get settingsSectionNutritionAndData => 'Kost och data';

  @override
  String get settingsSectionSupportAbout => 'Support / Om';

  @override
  String get settingsHapticFeedbackTitle => 'Haptisk feedback';

  @override
  String get settingsHapticFeedbackSubtitle =>
      'Lätta vibrationer vid bekräftelser och AI-väntan';

  @override
  String get stepsSettingsEnableTrackingTitle => 'Aktivera stegspårning';

  @override
  String get stepsSettingsEnableTrackingSubtitle =>
      'Läs stegdata från Apple Hälsa / Health Connect';

  @override
  String get stepsSettingsSourcePolicyTitle => 'Källpolicy';

  @override
  String get stepsSettingsSourcePolicyAutoDominant =>
      'Auto (dominerande källa)';

  @override
  String get stepsSettingsSourcePolicyAutoDominantSubtitle =>
      'Rekommenderas: använd en källa per dag för att undvika dubbelräkning.';

  @override
  String get stepsSettingsSourcePolicyMaxPerHour => 'Slå ihop (max per timme)';

  @override
  String get stepsSettingsSourcePolicyMaxPerHourSubtitle =>
      'Kombinera källor genom att välja det högsta timvärdet.';

  @override
  String get stepsSettingsProviderFilterTitle => 'Leverantörsfilter';

  @override
  String get pulseTitle => 'Puls';

  @override
  String get pulseChartTitle => 'Puls över tid';

  @override
  String get pulseRangeLabel => 'Intervall';

  @override
  String get pulseAverageLabel => 'Genomsnitt';

  @override
  String get pulseRestingLabel => 'Vilopuls';

  @override
  String get pulseEstimatedRestingLabel => 'Uppskattad vilopuls';

  @override
  String get pulseEstimateLabel => 'Uppskattad';

  @override
  String get pulseInsufficientData =>
      'För få pulsmätningar för ett tillförlitligt diagram.';

  @override
  String get pulseMethodNote =>
      'Train Libre använder vilopuls från Apple Hälsa eller Health Connect när den finns tillgänglig. Annars uppskattas vilopulsen från hjärtfrekvensmätningarna.';

  @override
  String pulseSampleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mätpunkter',
      one: '1 mätpunkt',
      zero: 'Inga mätpunkter',
    );
    return '$_temp0';
  }

  @override
  String get pulseQualityReady => 'Bra täckning';

  @override
  String get pulseQualityLimited => 'Begränsad data';

  @override
  String get pulseQualityInsufficient => 'Mycket gles data';

  @override
  String get pulseQualityNoData => 'Ingen data';

  @override
  String get pulseNoDataDisabled =>
      'Pulsanalys är inaktiverad i Inställningar.';

  @override
  String get pulseNoDataPermissionDenied =>
      'Behörighet till puls krävs för att visa pulsanalys.';

  @override
  String get pulseNoDataUnavailable =>
      'Pulsdata är för närvarande inte tillgänglig på den här enheten.';

  @override
  String get pulseNoDataQueryFailed => 'Det gick inte att läsa pulsdata.';

  @override
  String get pulseNoDataDefault =>
      'Inga pulsmätningar hittades för denna period.';

  @override
  String get pulseSettingsEnableTitle => 'Aktivera pulsanalys';

  @override
  String get pulseSettingsEnableSubtitle =>
      'Läser pulsdata för pulsvyn först när du aktiverar detta.';

  @override
  String get pulseSettingsPermissionTitle => 'Tillåt pulsåtkomst';

  @override
  String get pulseSettingsPermissionSubtitle =>
      'Tillåt åtkomst till puls och vilopuls i Health Connect.';

  @override
  String get pulseSettingsAnalysisSubtitle =>
      'Visar pulsintervall, genomsnitt och vilopuls.';

  @override
  String get pulseSettingsPermissionGranted => 'Pulsåtkomst är redo.';

  @override
  String get pulseSettingsPermissionFailed => 'Pulsåtkomst beviljades inte.';

  @override
  String get pulseOptInChip => 'Frivillig';

  @override
  String get statisticsPulseDescription =>
      'Intervall, tidsviktat snitt och vilopuls för valda perioder.';

  @override
  String get statisticsPulseOpenCaption => 'Öppnar pulsanalys';

  @override
  String get healthExportTitle => 'Hälsoexport';

  @override
  String get healthExportAppleHealthTitle => 'Apple Hälsa-export';

  @override
  String get healthExportHealthConnectTitle => 'Health Connect-export';

  @override
  String get healthExportDomainNutritionHydration => 'Kost och vätska';

  @override
  String get healthNutritionImportTitle => 'Importera kost';

  @override
  String get healthNutritionImportSubtitle =>
      'Importera dagssummor från Apple Hälsa eller Health Connect till din dagbok.';

  @override
  String get healthNutritionImportPolicy =>
      'Manuella poster förblir separata. Importerade dagar skrivs inte över efter lokala ändringar och återskapas inte efter borttagning.';

  @override
  String get healthExportDomainWorkouts => 'Träningspass';

  @override
  String get healthExportStateIdle => 'Viloläge';

  @override
  String get healthExportStateExporting => 'Exporterar';

  @override
  String get healthExportStateSuccess => 'Lyckades';

  @override
  String get healthExportStateFailed => 'Misslyckades';

  @override
  String get healthExportStatePermissionRequired => 'Behörighet krävs';

  @override
  String get healthExportStateDisabled => 'Inaktiverad';

  @override
  String get healthExportResultComplete => 'Export slutförd';

  @override
  String get healthExportResultFailed => 'Export misslyckades';

  @override
  String get healthExportAppleHealthSubtitle =>
      'Envägsexport till Apple Hälsa. Train Libre läser endast sina egna exporterade poster så att ändringar säkert kan ersätta dem.';

  @override
  String get healthExportHealthConnectSubtitle =>
      'Envägsexport från Train Libre till Health Connect';

  @override
  String get healthExportAppleHealthStatusTitle =>
      'Exportstatus för Apple Hälsa';

  @override
  String get healthExportHealthConnectStatusTitle =>
      'Exportstatus för Health Connect';

  @override
  String get healthConnectWeightImportTitle =>
      'Importera kroppsmått från Health Connect';

  @override
  String get healthConnectWeightImportSubtitle =>
      'Importera vikt- och kroppsfettvärden från vågar och andra appar. Poster från Train Libre ignoreras.';

  @override
  String get appleHealthWeightImportTitle =>
      'Importera kroppsmått från Apple Hälsa';

  @override
  String get appleHealthWeightImportSubtitle =>
      'Importera vikt, kroppsfett och midjemått från Apple Hälsa. Poster från Train Libre ignoreras.';

  @override
  String get healthConnectWeightImportReady =>
      'Fullständig historikåtkomst aktiverad';

  @override
  String get healthConnectWeightImportLimited =>
      'Begränsad till tillgänglig senare historik';

  @override
  String get healthConnectWeightImportUnavailable =>
      'Health Connect är inte tillgängligt';

  @override
  String get healthConnectWeightImportNow => 'Importera nu';

  @override
  String healthConnectWeightImportResult(int imported, int updated) {
    return '$imported importerade, $updated uppdaterade';
  }

  @override
  String get settingsBaseFoodLanguageTitle => 'Visningsspråk för baslivsmedel';

  @override
  String get settingsBaseFoodLanguageSubtitle =>
      'Välj vilket språk som ska användas för baslivsmedlens namn.';

  @override
  String get settingsBaseFoodLanguageFollowApp => 'Följ appens språk';

  @override
  String get settingsBaseFoodLanguageEnglish => 'Engelska';

  @override
  String get settingsBaseFoodLanguageGerman => 'Tyska';

  @override
  String get settingsBaseFoodLanguageFrench => 'Franska';

  @override
  String get settingsBaseFoodLanguageItalian => 'Italienska';

  @override
  String get settingsBaseFoodLanguageJapanese => 'Japanska';

  @override
  String get settingsBaseFoodLanguageSpanish => 'Spanska';

  @override
  String get settingsBaseFoodLanguageDutch => 'Nederländska';

  @override
  String get settingsBaseFoodLanguageSwedish => 'Svenska';

  @override
  String get aiModelLabel => 'Modell';

  @override
  String get aiModelListFallbackTitle => 'Visar den inbyggda modellistan';

  @override
  String get aiModelListRetry => 'Ladda om modeller';

  @override
  String get aiModelListErrorMissingKey =>
      'Spara din API-nyckel för att hämta aktuella modeller från leverantören.';

  @override
  String get aiModelListErrorNetwork =>
      'Leverantören kunde inte nås. Kontrollera din internetanslutning.';

  @override
  String get aiModelListErrorTimeout =>
      'Leverantören svarade inte inom den inställda tidsgränsen.';

  @override
  String aiModelListErrorAuth(Object status) {
    return 'Leverantören avvisade din API-nyckel (HTTP $status). Kontrollera nyckeln och dess behörigheter.';
  }

  @override
  String aiModelListErrorRateLimit(Object status) {
    return 'Leverantören begränsar anropen eller så är kvoten slut (HTTP $status). Försök igen om en stund.';
  }

  @override
  String aiModelListErrorHttp(Object status) {
    return 'Leverantören svarade med HTTP $status.';
  }

  @override
  String get aiModelListErrorResponse =>
      'Leverantörens modellista kunde inte läsas.';

  @override
  String get autoBackupStoragePickerUnavailable =>
      'Lagringsväljaren är inte tillgänglig. Starta om eller installera om appen helt efter uppdatering.';

  @override
  String autoBackupFolderPickerFailed(Object error) {
    return 'Kunde inte välja mapp: $error';
  }

  @override
  String get healthExportPermissionDenied => 'Behörighet nekad';

  @override
  String get healthExportAdapterUnavailable => 'Adapter ej tillgänglig';

  @override
  String get healthExportPlatformUnavailable => 'Plattform ej tillgänglig';

  @override
  String get healthExportPlatformNotInstalled => 'Plattform ej installerad';

  @override
  String get healthExportExportDisabled => 'Export inaktiverad';

  @override
  String get onboardingMacrosStepTitle => 'Makronäringsämnen';

  @override
  String get onboardingMacrosStepSubtitle => 'Hur är din kost sammansatt?';

  @override
  String get statisticsProviderAppleHealth => 'Apple Hälsa';

  @override
  String get statisticsProviderHealthConnect => 'Health Connect';

  @override
  String get statisticsProviderWithings => 'Withings';

  @override
  String get statisticsProviderGarmin => 'Garmin';

  @override
  String get statisticsProviderFitbit => 'Fitbit';

  @override
  String get statisticsProviderLocal => 'Lokalt';

  @override
  String get unit_milliliters => 'ml';

  @override
  String get unit_kilograms => 'kg';

  @override
  String get mealEditorHintExample => 't.ex. Kycklingbowl';

  @override
  String get mealEditorNoIngredientsYet => 'Inga ännu – kommer senare';

  @override
  String get foodDetailSavedBaseDb => 'Sparad (basdatabas)';

  @override
  String foodDetailExportError(Object error) {
    return 'Exportfel: $error';
  }

  @override
  String get stepsModulePrevious => 'Föregående';

  @override
  String get stepsModuleNext => 'Nästa';

  @override
  String get stepsModuleTotalSteps => 'Totalt antal steg';

  @override
  String get stepsModuleThisWeek => 'Denna vecka';

  @override
  String get stepsModuleThisMonth => 'Denna månad';

  @override
  String stepsModuleUpdated(String time) {
    return 'Uppdaterad $time';
  }

  @override
  String get stepsModuleScopeSwitcherSemantics => 'Växla stegvy';

  @override
  String get stepsModuleDay => 'Dag';

  @override
  String get stepsModuleWeek => 'Vecka';

  @override
  String get stepsModuleMonth => 'Månad';

  @override
  String get stepsModuleHourlyTimeline => 'Tidslinje per timme';

  @override
  String get stepsModuleTotal => 'Totalt';

  @override
  String get stepsModuleActiveHours => 'Aktiva timmar';

  @override
  String get stepsModulePeakHour => 'Topptimme';

  @override
  String get stepsModuleAvgPerDay => 'Snitt / dag';

  @override
  String get stepsModuleGoalHit => 'Mål uppnått';

  @override
  String get stepsModuleGoalDays => 'Måldagar';

  @override
  String get diarySyncingSteps => 'Synkar steg...';

  @override
  String get diaryLoadingSleep => 'Läser in sömn...';

  @override
  String get unit_milligrams => 'mg';

  @override
  String get scannerPermissionRequired =>
      'Kameraåtkomst krävs för att skanna streckkoder.';

  @override
  String get scannerPermissionPermanentlyDenied =>
      'Kameraåtkomst är permanent nekad. Aktivera den i inställningarna för att skanna streckkoder.';

  @override
  String get scannerOpenSettings => 'Öppna inställningar';

  @override
  String get scannerGrantPermission => 'Fortsätt';

  @override
  String get scannerAlignInstruction =>
      'Rikta in streckkoden horisontellt längs den röda laserlinjen';

  @override
  String get scannerToggleFlash => 'Växla ficklampa';

  @override
  String get about_train_libre => 'Om Train Libre';

  @override
  String get legal_notice => 'Juridisk information';

  @override
  String get privacy_policy => 'Integritetspolicy';

  @override
  String get terms_of_service => 'Användarvillkor';

  @override
  String get view_in_browser => 'Visa i webbläsare';

  @override
  String get legal_document_version => 'Version';

  @override
  String get legal_document_last_updated => 'Senast uppdaterad';

  @override
  String get used_libraries => 'Använda bibliotek';

  @override
  String get licensing_info => 'Licensinformation';

  @override
  String get project_website => 'Projektets webbplats';

  @override
  String get github_repository => 'GitHub-repository';

  @override
  String get appleHealthOnboardingPermissions =>
      'Välj de funktioner du vill använda. Apple Hälsa ber sedan om alla behörigheter samtidigt. Importerade data kan ingå i säkerhetskopior eller delas med AI när du använder den. Du kan ändra åtkomsten i enhetens inställningar.';

  @override
  String get health_permission_dialog_title => 'Hälsodata och integritet';

  @override
  String get health_permission_dialog_body =>
      'Train Libre använder stegdata för daglig och veckovis statistik. Importerad data kan också ingå i säkerhetskopior eller delas med AI när du använder den funktionen. Hantera hälsoåtkomst i enhetens inställningar.';

  @override
  String get health_permission_continue => 'Fortsätt';

  @override
  String get health_permission_not_now => 'Inte nu';

  @override
  String get welcome_privacy_title => 'Välkommen och integritet';

  @override
  String get welcome_privacy_body =>
      'För att tillhandahålla träningsspårning och träningsinsikter behandlar vi dina tränings- och aktivitetsdata enligt beskrivningen i vår integritetspolicy.';

  @override
  String get i_agree_to_privacy_policy =>
      'Jag samtycker uttryckligen till behandlingen av mina tränings- och hälsodata för träningsspårning och träningsinsikter, enligt beskrivningen i integritetspolicyn. Vid frågor om att återkalla mitt samtycke kan jag kontakta feedback@schotte.me.';

  @override
  String get i_agree_to_optional_telemetry =>
      '(Valfritt) Jag vill dela pseudonymiserad användningsstatistik. Händelser kan innehålla tekniska identifierare och användningsmått som kan vara person- eller hälsorelaterade även utan mitt namn.';

  @override
  String get welcome_back_updated_legal_title =>
      'Välkommen tillbaka och uppdaterade riktlinjer';

  @override
  String legal_update_body(String version) {
    return 'Vi har uppdaterat vår integritetspolicy och våra användarvillkor (version $version). Bekräfta de uppdaterade villkoren för att fortsätta använda Train Libre. All din befintliga data ligger säkert kvar på din enhet.';
  }

  @override
  String i_agree_to_updated_privacy_policy(String version) {
    return 'Jag samtycker uttryckligen till den uppdaterade integritetspolicyn (v$version) och behandlingen av mina tränings- och hälsodata.';
  }

  @override
  String get accept_and_continue => 'Godkänn och fortsätt';

  @override
  String get by_tapping_accept_continue =>
      'Genom att trycka på \"Godkänn och fortsätt\" godkänner du de uppdaterade';

  @override
  String get acceptTermsPrompt => 'Jag godkänner användarvillkoren';

  @override
  String get viewTermsInline => 'Användarvillkor';

  @override
  String get accept_and_get_started => 'Godkänn och kom igång';

  @override
  String get by_tapping_accept =>
      'Genom att trycka på \"Godkänn och kom igång\" godkänner du våra';

  @override
  String get and_acknowledge => 'och tar del av vår';

  @override
  String get about_section => 'Om';

  @override
  String get legal_section => 'Juridiskt';

  @override
  String get aiSettingsInstructionTitle => 'Så fungerar AI-funktionerna';

  @override
  String get aiSettingsInstructionBody =>
      'AI-funktioner omfattar chatt och måltidsigenkänning. Meddelanden, bilder och kontext skickas till modellen som hanterar förfrågan. Chatten kan använda en reservleverantör. Lagrade poster kräver godkännande om inte automatiskt godkännande är aktiverat.';

  @override
  String get aiSettingsSetupGuideTitle => 'Installationsguide';

  @override
  String get aiSettingsSetupGuideBody =>
      'För att använda den här funktionen behöver du en API-nyckel från en AI-leverantör. Google Gemini används som huvudexempel eftersom de för närvarande erbjuder en kostnadsfri nivå för utvecklare och användare.';

  @override
  String get aiSettingsGetApiKeyButton => 'Visa installationsguide';

  @override
  String get legal_document_version_value => '1.2';

  @override
  String get legal_document_last_updated_value => '20 maj 2026';

  @override
  String get muscleChest => 'Bröst';

  @override
  String get muscleBack => 'Rygg';

  @override
  String get muscleShoulders => 'Axlar';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleQuads => 'Framsida lår';

  @override
  String get muscleHamstrings => 'Baksida lår';

  @override
  String get muscleLegs => 'Ben';

  @override
  String get muscleArms => 'Armar';

  @override
  String get muscleGlutes => 'Säte';

  @override
  String get muscleCalves => 'Vader';

  @override
  String get muscleLowerBack => 'Ländrygg';

  @override
  String get muscleAbs => 'Mage';

  @override
  String get muscleAdductors => 'Adduktorer';

  @override
  String get muscleForearms => 'Underarmar';

  @override
  String get sleepDetailAnalysisHeader => 'Detaljerad analys';

  @override
  String get sleepMetricDurationLabel => 'Sömnlängd';

  @override
  String get sleepMetricContinuityLabel => 'Kontinuitet (WASO/SE)';

  @override
  String get sleepMetricDepthLabel => 'Sömnstadiedjup';

  @override
  String get sleepMetricTimingLabel => 'Cirkadisk timing';

  @override
  String get sleepMetricRegularityLabel => 'Regelbundenhet';

  @override
  String get sleepBannerTstBottleneck =>
      'Avdrag för sömnlängd aktivt: Din totala sömnmängd låg under det återhämtande optimat på 6,5 timmar, vilket begränsar frisättningen av anabola hormoner.';

  @override
  String get sleepBannerRemBottleneck =>
      'Avdrag för REM-sömnbrist: Din REM-sömn låg under 60 minuter. Detta försämrar den neurala återhämtningen och den mentala skärpan.';

  @override
  String get sleepBannerN3Bottleneck =>
      'Avdrag för djupsömnbrist: Kritisk brist på N3-djupsömn (<70 min). Den fysiska reparationen av muskelvävnad är suboptimal.';

  @override
  String get sleepBannerTimingBottleneck =>
      'Avdrag för cirkadisk fasförskjutning: Din sömnmitt låg efter kl. 05:30. Att sova mot den inre klockan försämrar sömnkvaliteten och insulinkänsligheten.';

  @override
  String get sleepBannerDefaultPenalty =>
      'Klinisk skyddsbroms aktiv: Din sömnvolym var suboptimal (<6 h) eller så var den cirkadiska timingen (insomnandet) kraftigt förskjuten. Totalpoängen har begränsats.';

  @override
  String get infoTdeeTitle => 'Adaptiv kalorie- och TDEE-beräkning';

  @override
  String get infoTdeeExplanation =>
      'Uppskattar din totala dagliga energiförbrukning (TDEE) baserat på din profil, loggade måltider och förändringar i kroppsvikt.';

  @override
  String get infoTdeeKeyPoints =>
      '• Använder de senaste 14 dagarnas vikt- och intagsloggar för att uppskatta underhållsbehovet.\n• Behandlar tidiga viktsvängningar efter ett fasbyte som extra osäkerhet.\n• Använder en separat begränsad justering när din takt ihållande avviker från målet.';

  @override
  String get infoTdeeTechnicalTitle =>
      'Bayesiansk rekursiv filtrering och metabolisk utjämning';

  @override
  String get infoTdeeTechnicalExplanation =>
      'Train Libre uppskattar underhållsbehovet som ett dynamiskt dolt tillstånd med ett rekursivt Kalman-filter. Veckovis processosäkerhet låter uppskattningen följa verkliga metaboliska förändringar, medan observationsosäkerhet begränsar reaktioner på vätskevikt och ofullständiga loggar. En separat begränsad förloppsregulator kan justera kalorimålet efter två konsekventa taktavvikelser utan att ändra underhållsuppskattningen.';

  @override
  String get infoRecoveryTitle => 'Muskelåterhämtningsberäkning';

  @override
  String get infoRecoveryExplanation =>
      'Uppskattar muskelspecifik beredskap och återhämtningskurvor baserat på träningsvolym, intensitet och närhet till utmattning.';

  @override
  String get infoRecoveryKeyPoints =>
      '• Tar hänsyn till överlappande muskelbelastning (t.ex. räknas bänkpress för bröst, triceps och axlar).\n• Skalar återhämtningshastigheten efter RIR/RPE och förlänger fönstret för set som körs till utmattning.\n• Kalibrerar basåterhämtningsfönster utifrån muskelgruppens storlek och metaboliska egenskaper.';

  @override
  String get infoRecoveryTechnicalTitle =>
      'Ekvivalent set-trötthet och styckvis avklingningsmodell';

  @override
  String get infoRecoveryTechnicalExplanation =>
      'Beräknar dynamisk beredskap via icke-linjära avklingningskurvor. Volymspårningen fördelar automatiskt belastningen mellan primära och sekundära muskelgrupper. Återhämtningshastigheten skalas utifrån närhet till utmattning (RIR) och lägger till en strikt förlängning av tidslinjen för set som körs till absolut utmattning.';

  @override
  String get infoScientificReferencesButton =>
      'Visa vetenskapliga referenser och källor';

  @override
  String get infoScientificDisclaimer =>
      'Den här funktionen bygger på etablerad idrottsvetenskaplig och metabolisk modelleringslitteratur. Den fullständiga listan över granskade källor finns på vår webbplats.';

  @override
  String get infoAiMealTitle => 'AI-måltidsregistrering';

  @override
  String get infoAiMealExplanation =>
      'I katalogläget matchas AI-förslag mot lokal livsmedelsdata. I direktuppskattningsläget kan AI-genererade näringsuppskattningar användas. Granska resultaten innan du sparar.';

  @override
  String get infoAiMealKeyPoints =>
      'I katalogläget matchas AI-förslag mot lokal livsmedelsdata. I direktuppskattningsläget kan AI-genererade näringsuppskattningar användas. Granska resultaten innan du sparar.';

  @override
  String get infoAiMealTechnicalTitle =>
      'Hybrid BYOK AI och Jaro-Winkler-matchning';

  @override
  String get infoAiMealTechnicalExplanation =>
      'I katalogläget matchas AI-förslag mot lokal livsmedelsdata. I direktuppskattningsläget kan AI-genererade näringsuppskattningar användas. Granska resultaten innan du sparar.';

  @override
  String get infoSleepTitle => 'Sömnpoäng';

  @override
  String get infoSleepExplanation =>
      'En uppskattning baserad på tillgänglig data.';

  @override
  String get infoSleepKeyPoints =>
      'Längd, kontinuitet, djupsömn, REM och regelbundenhet bidrar.\nSaknade delar utesluts.\nStadieuppskattningar är ungefärliga.';

  @override
  String get infoSleepTechnicalTitle => 'Så beräknas den';

  @override
  String get infoSleepTechnicalExplanation =>
      'Längd 45 %, kontinuitet 25 %, djupsömn 10 %, REM 10 %, regelbundenhet 10 %. Kort längd kan begränsa totalpoängen. Detta är ingen klinisk mätning.';

  @override
  String get tdeeRecalculationNotificationTitle => 'TDEE omberäknat';

  @override
  String tdeeRecalculationNotificationBody(
    int calories,
    int protein,
    int carbs,
    int fat,
  ) {
    return 'Nya dagliga mål: $calories kcal | $protein g protein | $carbs g kolhydrater | $fat g fett';
  }

  @override
  String recommendationBannerText(String delta) {
    return 'Nya mål tillgängliga ($delta kcal).';
  }

  @override
  String get recommendationBannerApply => 'Tillämpa';

  @override
  String get cancelingAndRollingBack => 'Avbryter och återställer säkert...';

  @override
  String get sleepSyncTitle => 'Synkar sömnhistorik...';

  @override
  String get backupExportTitle => 'Exporterar säkerhetskopia...';

  @override
  String get backupImportTitle => 'Importerar säkerhetskopia...';

  @override
  String progressImportingNight(int index, int total) {
    return 'Importerar natt $index/$total...';
  }

  @override
  String progressExportingTable(String table) {
    return 'Exporterar $table...';
  }

  @override
  String progressImportingTable(String table) {
    return 'Återställer $table...';
  }

  @override
  String get shareDailyLogTitle => 'Dagslogg';

  @override
  String get shareSleepStartTime => 'Starttid';

  @override
  String get shareSleepEndTime => 'Sluttid';

  @override
  String get shareSleepDeep => 'Djupsömn';

  @override
  String get shareSleepLight => 'Lätt sömn';

  @override
  String get shareSleepRem => 'REM-sömn';

  @override
  String get shareSleepAwake => 'Vaken/Avbrott';

  @override
  String get shareTotalWater => 'Totalt vatten/vätska';

  @override
  String get shareNutritionSummary => 'Total näringssammanfattning';

  @override
  String get shareSleepEfficiency => 'Effektivitet';

  @override
  String get shareSleepRestingHeartRate => 'Vilopuls';

  @override
  String get shareAsTextOrCopy => 'Dela / kopiera som text';

  @override
  String get editExercise => 'Redigera övning';

  @override
  String exerciseCopyCreated(String exerciseName) {
    return 'Kopia av \"$exerciseName\" skapad.';
  }

  @override
  String get copySystemExerciseTitle => 'Kopiera systemövning';

  @override
  String get copySystemExerciseBody =>
      'Den här övningen tillhandahålls av systemet och kan inte redigeras direkt. Vill du skapa en egen kopia att redigera?';

  @override
  String get createCopyAndEdit => 'Skapa kopia och redigera';

  @override
  String get profileEdit => 'Redigera profil';

  @override
  String get selectBirthday => 'Välj födelsedatum';

  @override
  String get exerciseNoteTitle => 'Övningsanteckning';

  @override
  String get exerciseNoteHint => 'Ange anteckningar eller tips...';

  @override
  String get editExerciseNotes => 'Lägg till/redigera anteckning';

  @override
  String get workoutNoteAddHint => 'Lägg till en anteckning här...';

  @override
  String get noteTypeTitle => 'Anteckningstyp';

  @override
  String get pinnedExerciseNoteTitle => 'Fäst övningsanteckning';

  @override
  String get pinnedExerciseNoteDescription =>
      'Förifylls varje gång du loggar den här övningen.';

  @override
  String get pinnedRoutineNoteTitle => 'Fäst rutinanteckning';

  @override
  String get pinnedRoutineNoteDescription =>
      'Förifylls bara för den här övningen i den här rutinen.';

  @override
  String get workoutExerciseNotesLimit =>
      'Anteckningarna för övningen är för långa. Korta en anteckning och försök igen.';

  @override
  String get workoutExerciseNoteTitle => 'Passanteckning';

  @override
  String get workoutExerciseNoteDescription =>
      'Gäller bara den här övningen i det här träningspasset.';

  @override
  String get deleteNoteTooltip => 'Ta bort anteckning';

  @override
  String get emptyStateAddFirstExerciseSubtitle =>
      'Lägg till en övning för att börja logga.';

  @override
  String get syncRoutineTitle => 'Uppdatera rutin?';

  @override
  String get syncRoutineSubtitle =>
      'Ändringar i struktur eller ordning upptäcktes.';

  @override
  String syncRoutineBody(String routineName) {
    return 'Vill du uppdatera rutinen \"$routineName\" med aktuella passdata (övningar, ordning, set)?';
  }

  @override
  String get discard => 'Kassera';

  @override
  String get updateNow => 'Uppdatera nu';

  @override
  String get syncRoutineSuccess => 'Rutinen har uppdaterats!';

  @override
  String syncRoutineError(String error) {
    return 'Fel vid uppdatering av rutin: $error';
  }

  @override
  String createRoutineError(String error) {
    return 'Fel vid skapande av rutin: $error';
  }

  @override
  String nutritionPerQuantity(String quantity) {
    return 'Näring per $quantity g';
  }

  @override
  String get settingsLocalModelName => 'Lokalt modellnamn';

  @override
  String get settingsCustomBaseUrl => 'Anpassad bas-URL';

  @override
  String get settingsCustomModelName => 'Anpassat modellnamn';

  @override
  String get settingsAiFoodNameLanguage => 'Språk för AI-livsmedelsnamn';

  @override
  String get settingsRequestTimeout => 'Tidsgräns för förfrågan';

  @override
  String settingsSeconds(int seconds) {
    return '$seconds sekunder';
  }

  @override
  String get semanticsApplyRecommendation => 'Tillämpa rekommendation';

  @override
  String get semanticsDismissBanner => 'Stäng banderoll';

  @override
  String get importedWorkout => 'Importerat pass';

  @override
  String get unknownExercise => 'Okänd övning';

  @override
  String get devExportBaseDb => 'Exportera basdatabas';

  @override
  String get initCheckingExercises => 'Kontrollerar övningar...';

  @override
  String get initLoadingRemoteManifest => 'Läser in fjärrmanifest...';

  @override
  String get initExercisesUpToDate => 'Övningar uppdaterade';

  @override
  String get initNoDownloadRequired => 'Ingen fjärrnedladdning krävs.';

  @override
  String get initLoadingExercises => 'Läser in övningar...';

  @override
  String initDownloadingRemoteCatalog(String version) {
    return 'Laddar ner fjärrövningskatalog $version...';
  }

  @override
  String get initPreparingImport => 'Förbereder nedladdning för import...';

  @override
  String get initExercisesReady => 'Övningar redo';

  @override
  String initImportingRemoteCatalog(String version) {
    return 'Importerar fjärrövningskatalog $version...';
  }

  @override
  String initCheckingProductDatabase(String country) {
    return 'Kontrollerar produktdatabas ($country)...';
  }

  @override
  String get initProductDatabaseUpToDate => 'Produktdatabas uppdaterad';

  @override
  String get initLoadingProductDatabase => 'Läser in produktdatabas...';

  @override
  String initDownloadingProductBundle(String version) {
    return 'Laddar ner fjärrproduktpaket $version...';
  }

  @override
  String get initProductDatabaseReady => 'Produktdatabas redo';

  @override
  String initImportingProductBundle(String version) {
    return 'Importerar fjärrproduktpaket $version...';
  }

  @override
  String get initNoOffBundle =>
      'Inget OFF-paket/fjärrkälla tillgängligt. Befintlig lokal OFF-data behålls oförändrad.';

  @override
  String initEntriesProgress(String processed, String totalCount) {
    return '$processed / $totalCount poster';
  }

  @override
  String initUpdateTask(String task) {
    return 'Uppdaterar $task';
  }

  @override
  String initCheckingTask(String task) {
    return 'Kontrollerar $task...';
  }

  @override
  String initTaskUpToDate(String task) {
    return '$task uppdaterad';
  }

  @override
  String get initInitializing => 'Initierar...';

  @override
  String get initPreparation => 'Förbereder...';

  @override
  String get initReady => 'Redo';

  @override
  String yearsOld(int age) {
    return '$age år';
  }

  @override
  String get customFoodsTitle => 'Egna livsmedel';

  @override
  String get deleteFoodConfirmTitle => 'Ta bort livsmedel';

  @override
  String get deleteFoodConfirmBody =>
      'Är du säker på att du vill ta bort det här egna livsmedlet? Historiska loggar påverkas inte.';

  @override
  String get foodItemDeleted => 'Livsmedel borttaget';

  @override
  String get copySystemFoodTitle => 'Kopiera systemlivsmedel';

  @override
  String get copySystemFoodBody =>
      'Systemlivsmedel kan inte redigeras direkt. Vill du skapa en egen kopia och redigera den?';

  @override
  String foodCopyCreated(String name) {
    return 'Kopia skapad: $name';
  }

  @override
  String get nutritionPer100g => 'Näring per 100 g';

  @override
  String nutritionPerPortion(int grams) {
    return 'Näring per portion ($grams g)';
  }

  @override
  String get workoutConflictTitle => 'Pågående träningspass';

  @override
  String get workoutConflictContent =>
      'Du har redan ett aktivt träningspass. Vill du återuppta det eller kassera det för att starta ett nytt?';

  @override
  String get resumeWorkoutButton => 'Återuppta pass';

  @override
  String get discardAndStartButton => 'Kassera och starta nytt';

  @override
  String get profileTapToSetUp => 'Tryck för att konfigurera';

  @override
  String get customLabel => 'Egen';

  @override
  String get noData => 'Ingen data';

  @override
  String get languageAuto => 'Automatisk';

  @override
  String aiValidationCostEstimation(num tokenCount) {
    return 'Kostnad: ~$tokenCount token';
  }

  @override
  String showAllWithCount(num count) {
    return 'Visa alla ($count)';
  }

  @override
  String repsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reps',
      one: '1 rep',
    );
    return '$_temp0';
  }

  @override
  String get offDownloadTitle => 'Ladda ner databaskataloger';

  @override
  String get offDownloadBody =>
      'Ladda ner de lokala katalogerna för att använda baslivsmedel offline, söka förpackade produkter, skanna streckkoder, slå upp övningar och matcha måltider med AI. Ingredienskatalogen BLS 4.0 är cirka 25,6 MB; produkt- och övningskataloger hämtas separat.';

  @override
  String get offDownloadConfirm => 'Ladda ner nu';

  @override
  String get offDownloadCancel => 'Inte nu';

  @override
  String get offDownloadCTA => 'Ladda ner databas';

  @override
  String get offPlaceholderText =>
      'Kostfunktioner kräver den lokala databaskatalogen.';

  @override
  String get backupImportLockedTitle => 'Databaskatalog krävs';

  @override
  String get backupImportLockedBody =>
      'Innan du importerar en säkerhetskopia måste både övningskatalogen och kostkatalogen vara helt nedladdade och initierade för att förhindra datainkonsekvens. Ladda ner de nödvändiga databaserna först.';

  @override
  String get wgerPlaceholderText =>
      'Övningskatalogens funktioner kräver den lokala databaskatalogen.';

  @override
  String get onboardingRegionTitle => 'Välj region';

  @override
  String get onboardingRegionExplanation =>
      'Välj det land där du handlar dina matvaror. Detta säkerställer att vi laddar ner rätt Open Food Facts-databas för dina lokala produkter.';

  @override
  String get onboardingRegionSettingsHint =>
      'Du kan ändra detta när som helst senare under Inställningar → Kost → Databasregion.';

  @override
  String get clearSearch => 'Rensa sökning';

  @override
  String rollingDaysLabel(int days) {
    return 'Senaste $days dagarna (rullande)';
  }

  @override
  String get muscleTraps => 'Trapezius';

  @override
  String get muscleObliques => 'Sneda magmuskler';

  @override
  String get icloudSyncErrorTitle => 'iCloud-synk misslyckades';

  @override
  String get icloudSyncErrorHelp =>
      'Kontrollera att iCloud Drive är aktiverat i dina iOS-systeminställningar under Inställningar -> [Ditt namn] -> iCloud -> iCloud Drive.';

  @override
  String get icloudSyncErrorCopyLog => 'Kopiera teknisk fellogg';

  @override
  String get icloudSyncErrorClose => 'Stäng';

  @override
  String get icloudSyncErrorCopied => 'Felloggen kopierades till urklipp!';

  @override
  String icloudLastSynced(String date) {
    return 'Senast synkad: $date';
  }

  @override
  String get icloudNeverSynced => 'Aldrig synkad';

  @override
  String get emptyStateDiaryColdStartTitle => 'Välkommen till din dagbok!';

  @override
  String get emptyStateDiaryColdStartSubtitle =>
      'Håll koll på din kost och ditt vätskeintag här.';

  @override
  String get emptyStateActiveGapOverlay =>
      'Ingen data tillgänglig för denna period';

  @override
  String get emptyStateDiaryColdStartCallToAction =>
      'Logga din första post här';

  @override
  String get statisticsColdStartTitle => 'Välkommen till din statistik!';

  @override
  String get statisticsColdStartSubtitle =>
      'Dina framsteg visualiseras här så snart du loggar dina första träningspass, måltider eller spårar dina steg och din sömn.';

  @override
  String get statisticsActiveGapTitle => 'Ingen data tillgänglig';

  @override
  String get reviewPromptTitle => 'Gillar du Train Libre?';

  @override
  String get reviewPromptSubtitle =>
      'Din feedback hjälper oss att kontinuerligt förbättra appen utan annonser eller spårare.';

  @override
  String get reviewPromptYes => 'Ja, jag gillar den';

  @override
  String get reviewPromptNo => 'Nej, inte riktigt';

  @override
  String get reviewPromptLater => 'Påminn mig senare';

  @override
  String get updateAvailableTitle => 'Uppdatering tillgänglig';

  @override
  String get statusReady => 'Redo';

  @override
  String get statusRequired => 'Krävs';

  @override
  String get updatesAvailableBody =>
      'Nya uppdateringar finns tillgängliga för dina lokala kataloger. Vill du uppdatera nu?';

  @override
  String get exerciseCatalogWger => 'Övningskatalog (OpenExerciseDB)';

  @override
  String get nutritionCatalogOff => 'Kostkatalog (OFF)';

  @override
  String get workoutImportZeroNew =>
      '0 nya träningspass importerades (alla fanns redan).';

  @override
  String get telemetryDeleteDialogTitle => 'Radera telemetridata?';

  @override
  String get telemetryDeleteDialogBody =>
      'Train Libre kommer att försöka återställa lokala telemetriidentifierare och räknare samt begära radering från PostHog. Begäran kan misslyckas, bekräftar inte radering på serversidan och kanske inte omfattar äldre identifierare eller säkerhetskopior.';

  @override
  String get telemetryDeleteConfirmButton => 'Radera data nu';

  @override
  String get telemetryConsentTitle => 'Hjälp till att förbättra Train Libre?';

  @override
  String get telemetryConsentBody =>
      'Train Libre byggs oberoende av en enskild utvecklare, utan konton och utan reklam. Om du vill kan du dela pseudonymiserad användningsstatistik. Den hjälper mig att förstå vilka funktioner som används och var appen kan förbättras.';

  @override
  String get telemetryConsentPointAnonymous =>
      'Pseudonymiserat: Händelser kan inkludera tekniska identifierare, app- och enhetskontext, skärm- och funktionsanvändning, exakta passantal och tider, antal kostposter, status för AI-anrop samt mätvärden härledda från kost- eller viktrelaterade funktioner. Dessa kan vara person- eller hälsorelaterade även utan ditt namn.';

  @override
  String get telemetryConsentPointNotSold =>
      'Ingen reklam i appen: Train Libre visar inga annonser. Användningshändelser skickas för appstatistik; bearbetning och lagring beror på tjänstens konfiguration.';

  @override
  String get telemetryConsentPointRevocable =>
      'Frivilligt: Du kan stänga av framtida överföringar i Inställningar. Raderingsreglaget återställer lokala identifierare och räknare och försöker skicka en raderingsbegäran; det bekräftar inte radering på serversidan.';

  @override
  String get telemetryConsentAccept => 'Ja, dela användningsdata';

  @override
  String get telemetryConsentDecline => 'Nej tack';

  @override
  String get settingsTelemetryToggleTitle =>
      'Dela pseudonymiserad användningsstatistik';

  @override
  String get settingsTelemetryToggleSubtitle =>
      'Valfri användningsstatistik kan inkludera tekniska identifierare och mätvärden som kan vara person- eller hälsorelaterade även utan ditt namn.';

  @override
  String get settingsTelemetryDeleteTitle => 'Radera telemetridata';

  @override
  String get settingsTelemetryDeleteSubtitle =>
      'Återställer lokala identifierare och försöker skicka en raderingsbegäran; radering på serversidan bekräftas inte.';

  @override
  String liveActivitySetPosition(int index, int total) {
    return 'Set $index av $total';
  }

  @override
  String get liveActivityOverdueLabel => 'försenat med';

  @override
  String get liveActivityRirLabel => 'RIR';

  @override
  String get liveActivityRpeLabel => 'RPE';

  @override
  String get liveActivityAddExercise => 'Lägg till övning';

  @override
  String get liveActivityOpenApp => 'Öppna app';

  @override
  String get unit_pounds => 'lbs';

  @override
  String get unit_kilometers => 'km';

  @override
  String get unit_miles => 'mi';

  @override
  String get liveActivitySkipShort => 'Hoppa över';

  @override
  String get whatsNewTitle => 'Nyheter';

  @override
  String get whatsNewSubtitle =>
      'Här är vad som ändrats sedan din senaste uppdatering.';

  @override
  String whatsNewVersionHeader(String version) {
    return 'Version $version';
  }

  @override
  String get whatsNewCta => 'Nu kör vi';

  @override
  String get whatsNewAboutRow => 'Nyheter';

  @override
  String get whatsNewAboutRowSubtitle =>
      'Höjdpunkter från denna och tidigare versioner';

  @override
  String get mealAnalysisPreparing => 'Förbereder registreringen';

  @override
  String get mealAnalysisAnalyzing => 'Analyserar måltiden';

  @override
  String get mealAnalysisMatching => 'Matchar ingredienserna';

  @override
  String get mealAnalysisRepairing => 'Förfinar resultatet';

  @override
  String get mealAnalysisFailed => 'Det fungerade inte';

  @override
  String get mealAnalysisProcessingTag => 'AI VISION-BEARBETNING';

  @override
  String get aiScannerTitle => 'AI-skanner';

  @override
  String get aiCaptureAnalyzing => 'Analyserar…';

  @override
  String aiCaptureAnalyzeMeal(int count) {
    return 'Analysera måltid ($count)';
  }

  @override
  String get aiCaptureAnalyzeText => 'Analysera text';

  @override
  String get aiCaptureDescribeHint =>
      'Beskriv måltiden (t.ex. 2 ägg med rostat bröd)…';

  @override
  String get aiCaptureBarcodeDetected => 'Streckkod upptäckt';

  @override
  String get aiCaptureLogBarcode => 'Logga';

  @override
  String aiCaptureBarcodeFallback(String code) {
    return 'Streckkod $code';
  }

  @override
  String get aiCaptureMoveCloser => 'Flytta lite närmare';

  @override
  String get aiCaptureMoveAway => 'Flytta lite längre bort';

  @override
  String get aiCaptureOpenSettings => 'Öppna inställningar';

  @override
  String get voiceDictationTitle => 'Diktera måltiden';

  @override
  String get voiceHoldToTalk => 'Håll in för att tala';

  @override
  String get voiceSpeakNow => 'Tala nu — släpp för att avsluta';

  @override
  String get voiceExampleStandalone =>
      't.ex. ”En vegetarisk kebab med tunnbröd och vitlökssås”';

  @override
  String get voiceExampleWithPhoto =>
      'Lägg till det som inte syns på fotot — t.ex. ”stekt i två matskedar olivolja”';

  @override
  String get voiceNetworkNotice =>
      'Den här enheten kan inte känna igen tal lokalt. Inspelningen skickas till systemets taligenkänning för transkribering.';

  @override
  String get voiceTapToRecord => 'Tryck för att spela in';

  @override
  String get voiceTapToFinish => 'Lyssnar — tryck för att avsluta';

  @override
  String get aiChatAddImage => 'Lägg till bild';

  @override
  String get aiChatTakePhoto => 'Ta foto';

  @override
  String get aiChatChoosePhoto => 'Välj från bibliotek';

  @override
  String get aiChatRemoveImage => 'Ta bort bild';

  @override
  String get aiChatCameraUnavailable =>
      'Kameran är inte tillgänglig på den här enheten.';

  @override
  String get aiChatCameraPermission =>
      'Tillåt kameraåtkomst för att ta ett foto.';

  @override
  String get aiChatCapture => 'Ta foto';

  @override
  String get aiChatCameraOptions => 'Kameraalternativ';

  @override
  String get aiChatFlash => 'Blixt';

  @override
  String get aiChatSwitchCamera => 'Byt kamera';

  @override
  String get aiChatImageLimit => 'Du kan bifoga upp till 4 bilder.';

  @override
  String get aiChatImageQuestion =>
      'Om den här bilden visar mat eller dryck, uppskatta näringsvärdena och förbered en dagbokspost som jag kan granska. Beskriv annars kortfattat vad som visas.';

  @override
  String get aiChatImageUnsupported =>
      'Den valda AI-modellen stöder inte bilder. Ditt utkast ligger kvar i inmatningsfältet.';

  @override
  String get voiceStarting => 'Förbereder…';

  @override
  String get voiceTidyingUp => 'Ordnar upp dina ord…';

  @override
  String get voiceNothingHeard =>
      'Inget uppfattades. Försök igen eller skriv texten istället.';

  @override
  String get voiceLanguage => 'Språk';

  @override
  String get voiceLanguageTitle => 'Dikteringsspråk';

  @override
  String get voiceLanguageSystem => 'Följ enheten';

  @override
  String get voiceLanguageHint =>
      'Välj det språk du talar, inte språket i appen.';

  @override
  String get voiceCleanedNotice => 'Fyllnadsord borttagna';

  @override
  String get voiceRetake => 'Spela in igen';

  @override
  String voiceTidiedIn(String seconds) {
    return 'Uppordnat av AI på $seconds s';
  }

  @override
  String get aiDepthImageTitle => 'Skicka djupkartan också';

  @override
  String get aiDepthImageSubtitle =>
      'Bifogar måltidens falskfärgsrelief som en andra bild så att modellen kan bedöma höjd utöver konturer. Kostar en extra bild per analys.';

  @override
  String get aiVoiceTidyTitle => 'Städa upp diktering med AI';

  @override
  String get aiVoiceTidySubtitle =>
      'När du har pratat klart korrigeras transkriberingen och delas upp i punktlista. Kostar ett anrop och några sekunder.';

  @override
  String get voicePermissionTitle => 'Mikrofon och taligenkänning';

  @override
  String get voicePermissionBody =>
      'För att diktera en måltid behöver Train Libre mikrofonen medan du håller in knappen samt taligenkänning för att omvandla det du sagt till text. Igenkänningen körs på din enhet när det är möjligt. Inget spelas in eller sparas.';

  @override
  String get voicePermissionContinue => 'Fortsätt';

  @override
  String get voiceApplyText => 'Använd denna text';

  @override
  String get voiceTranscriptHint => 'Igenkänd text — kan redigeras här';

  @override
  String get voiceUnavailablePermission =>
      'Diktering kräver åtkomst till mikrofon och taligenkänning. Du kan fortfarande skriva texten.';

  @override
  String get voiceUnavailableUnsupported =>
      'Den här enheten har ingen taligenkänning. Du kan skriva texten istället.';

  @override
  String get voiceUnavailableFailed =>
      'Taligenkänningen kunde inte startas. Du kan skriva texten istället.';

  @override
  String get mealFallbackTitle => 'Måltid';

  @override
  String mealIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredienser',
      one: '1 ingrediens',
    );
    return '$_temp0';
  }

  @override
  String get mealDetailOptions => 'Alternativ';

  @override
  String get mealDetailViewMode => 'Vy';

  @override
  String get mealDetailAddIngredient => 'Lägg till ingrediens';

  @override
  String get mealDetailSaveAsTemplate => 'Spara som mall';

  @override
  String get mealDetailSavedAsTemplate => 'Sparad som måltidsmall.';

  @override
  String get mealDetailChangeMealType => 'Byt måltidstyp';

  @override
  String get mealDetailSelectMealType => 'Välj måltidstyp';

  @override
  String get mealDetailAmountInGrams => 'Mängd i gram';

  @override
  String get mealDetailApply => 'Tillämpa';

  @override
  String get mealDeleteQuestion => 'Vad ska hända med den här måltiden?';

  @override
  String get mealDeleteUngroupTitle => 'Ta bara bort grupperingen';

  @override
  String mealDeleteUngroupBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Fotot och grupperingen tas bort. De $count posterna ligger kvar var för sig i dagboken — dina dagssummor ändras inte.',
      one: 'Fotot och grupperingen tas bort. Posten ligger kvar ensam i dagboken — dina dagssummor ändras inte.',
    );
    return '$_temp0';
  }

  @override
  String get mealDeleteAllTitle => 'Ta bort måltiden och dess poster';

  @override
  String mealDeleteAllBody(int count, int kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Fotot, grupperingen och alla $count poster försvinner från dagboken. $kcal kcal tas bort från din dag.',
      one:
          'Fotot, grupperingen och posten försvinner från dagboken. $kcal kcal tas bort från din dag.',
    );
    return '$_temp0';
  }

  @override
  String get reanalysisTitle => 'Nytt resultat';

  @override
  String get reanalysisSubtitle => 'Du bestämmer vad som sparas.';

  @override
  String get reanalysisPrevious => 'NUVARANDE';

  @override
  String get reanalysisNew => 'NYTT';

  @override
  String get reanalysisKeepPrevious => 'Behåll nuvarande';

  @override
  String get reanalysisApplyNew => 'Använd det nya';

  @override
  String get reanalysisDiffHint => 'Markerad = skiljer sig från det sparade';

  @override
  String get aiReviewDiscardTitle => 'Kassera den här måltiden?';

  @override
  String get aiReviewDiscardBody =>
      'Analysen har inte sparats och kommer att gå förlorad.';

  @override
  String get aiLidarScaleTitle => 'Skicka LiDAR-skala';

  @override
  String get aiLidarScaleSubtitle =>
      'Mäter avstånd och bildram i centimeter och skickar dem till AI:n. Stäng av för att jämföra om uppskattningen faktiskt blir bättre.';

  @override
  String get mealPhotoStorageSection => 'Måltidsfoton (lagring)';

  @override
  String get mealPhotoRetentionTitle => 'Lagringstid';

  @override
  String get mealPhotoRetentionBody =>
      'Foton raderas automatiskt när perioden är slut. Näringsposterna i dagboken finns kvar.';

  @override
  String mealPhotoRetentionDays(int days) {
    return '$days dagar';
  }

  @override
  String get mealPhotoRetentionDefaultSuffix => '(standard)';

  @override
  String get mealPhotoRetentionUnlimited => 'Obegränsad';

  @override
  String get mealPhotoRetentionSaved => 'Lagringstid sparad.';

  @override
  String get mealPhotoDeleteAll => 'Radera alla lokala foton';

  @override
  String get mealPhotoDeleteAllTitle => 'Radera alla måltidsfoton?';

  @override
  String get mealPhotoDeleteAllBody =>
      'Endast bildfilerna tas bort från enheten. Dina poster och kalorier i dagboken förblir precis som de är.';

  @override
  String get mealPhotoDeleted => 'Foton raderade.';

  @override
  String get speechSectionTitle => 'Röstinmatning och diktering';

  @override
  String get speechOnDeviceActive => 'Taligenkänning på enheten aktiv';

  @override
  String get speechOnDeviceBody =>
      'Talade måltider (”2 ägg med rostat bröd och kaffe”) omvandlas till text direkt på din enhet och förblir privata.';

  @override
  String get aiCaptureTourStepShutterTitle => 'Ta foton på måltiden';

  @override
  String get aiCaptureTourStepShutterDesc =>
      'Ta upp till 4 foton av din måltid från olika vinklar med avtryckaren. På enheter som stöder det registrerar LiDAR automatiskt djupdata för ännu mer exakta portionsuppskattningar.';

  @override
  String get aiCaptureTourStepBarcodeTitle => 'Automatisk streckkodsläsning';

  @override
  String get aiCaptureTourStepBarcodeDesc =>
      'Håll förpackade livsmedel framför kameran – streckkoder känns igen automatiskt i realtid. Använd den här knappen för att slå på eller av liveskannern när som helst.';

  @override
  String get aiCaptureTourBarcodeDemoProduct => 'Ekologiska havregryn 500 g';

  @override
  String get aiCaptureTourBarcodeDemoHint =>
      'Så här ser det ut när du skannar en streckkod!';

  @override
  String get aiCaptureTourStepGalleryTitle => 'Välj från bibliotek';

  @override
  String get aiCaptureTourStepGalleryDesc =>
      'Har du redan fotat din måltid? Välj upp till 4 bilder direkt från ditt fotobibliotek.';

  @override
  String get aiCaptureTourStepVoiceTitle => 'Röstdiktering';

  @override
  String get aiCaptureTourStepVoiceDesc =>
      'Tryck på mikrofonen och säg ingredienser och mängder. Tryck på Stopp för att granska texten före analysen.';

  @override
  String get aiCaptureTourStepTextTitle => 'Text och anteckningar';

  @override
  String get aiCaptureTourStepTextDesc =>
      'Lägg till skriftliga anteckningar eller beskriv din måltid helt med text om du inte vill ta något foto.';

  @override
  String get aiCaptureTourStepAnalyzeTitle => 'Smart AI-analys';

  @override
  String get aiCaptureTourStepAnalyzeDesc =>
      'När ett foto, rösttranskript eller text är redo trycker du på Analysera. AI identifierar livsmedel, uppskattar portioner och matchar allt mot dina näringsmål.';

  @override
  String get aiCaptureTourReplayTooltip => 'Spela upp registreringsguide igen';

  @override
  String get workoutPhotoAdd => 'Lägg till foto';

  @override
  String get workoutPhotoTake => 'Ta foto';

  @override
  String get workoutPhotoFromLibrary => 'Välj från bibliotek';

  @override
  String get workoutPhotoRemove => 'Ta bort foto';

  @override
  String get workoutPhotoRemoveConfirm =>
      'Är du säker på att du vill ta bort det här fotot?';

  @override
  String get workoutPhotoLimitReached => 'Högst 4 foton uppnådda';

  @override
  String workoutPhotoPagination(int current, int total) {
    return '$current av $total';
  }

  @override
  String get catalogFilterTitle => 'Filter';

  @override
  String get catalogFilterBodyRegion => 'Kroppsregion';

  @override
  String get catalogFilterEquipment => 'Utrustning';

  @override
  String get catalogFilterUsage => 'Syfte';

  @override
  String get catalogFilterReset => 'Återställ';

  @override
  String get catalogFilterCombineHint =>
      'Flera val i samma sektion breddar resultaten; val över flera sektioner begränsar dem.';

  @override
  String get catalogFilterDifficulty => 'Svårighetsgrad';

  @override
  String get catalogFilterMechanic => 'Mekanik';

  @override
  String get catalogFilterLaterality => 'Sidor';

  @override
  String get catalogFilterAlreadyDone => 'Tidigare utförda';

  @override
  String get catalogTrainedBadge => 'Tränad';

  @override
  String get catalogLastTrainedToday => 'Tränad idag';

  @override
  String get catalogLastTrainedYesterday => 'Tränad igår';

  @override
  String catalogLastTrainedDaysAgo(int days) {
    return 'För $days d sedan';
  }

  @override
  String catalogLastTrainedOn(String date) {
    return 'Tränad $date';
  }

  @override
  String get noTrainedExercisesFound =>
      'Inga tidigare utförda övningar hittades.';

  @override
  String get exerciseDifficultyBeginner => 'Nybörjare';

  @override
  String get exerciseDifficultyIntermediate => 'Medel';

  @override
  String get exerciseDifficultyAdvanced => 'Avancerad';

  @override
  String get exerciseMechanicCompound => 'Basövning';

  @override
  String get exerciseMechanicIsolation => 'Isolering';

  @override
  String get exerciseLateralityBilateral => 'Båda sidor';

  @override
  String get exerciseLateralityUnilateral => 'En sida';

  @override
  String get exerciseLateralityAlternating => 'Växelvis';

  @override
  String get exerciseClassificationTitle => 'Klassificering';

  @override
  String get exerciseMovementPatternLabel => 'Rörelsemönster';

  @override
  String get exerciseForceVectorLabel => 'Kraftriktning';

  @override
  String get exerciseMechanicLabel => 'Övningstyp';

  @override
  String get exerciseLateralityLabel => 'Lateralitet';

  @override
  String get exerciseDifficultyLabel => 'Svårighetsgrad';

  @override
  String get exerciseClassificationNotSpecified => 'Ej angivet';

  @override
  String get exercisePatternOther => 'Övrigt';

  @override
  String get exerciseUsageWarmup => 'Uppvärmning';

  @override
  String get exerciseUsageActivation => 'Aktivering';

  @override
  String get exerciseUsageMainLift => 'Huvudlyft';

  @override
  String get exerciseUsageAccessory => 'Komplementövning';

  @override
  String get exerciseUsageConditioning => 'Kondition';

  @override
  String get exerciseUsageFinisher => 'Avslutare';

  @override
  String get exerciseUsageCooldown => 'Nedvarvning';

  @override
  String get exerciseUsagePrehab => 'Prehab';

  @override
  String get exerciseForcePush => 'Press';

  @override
  String get exerciseForcePull => 'Drag';

  @override
  String get exerciseForceStatic => 'Statisk';

  @override
  String get exercisePatternHorizontalPush => 'Horisontell press';

  @override
  String get exercisePatternHorizontalPull => 'Horisontellt drag';

  @override
  String get exercisePatternVerticalPush => 'Vertikal press';

  @override
  String get exercisePatternVerticalPull => 'Vertikalt drag';

  @override
  String get exercisePatternSquat => 'Knäböj';

  @override
  String get exercisePatternHinge => 'Höftfällning';

  @override
  String get exercisePatternLunge => 'Utfall';

  @override
  String get exercisePatternGait => 'Gång och löpning';

  @override
  String get exercisePatternCarry => 'Bärande';

  @override
  String get exercisePatternRotation => 'Rotation';

  @override
  String get exercisePatternAntiRotation => 'Antirotation';

  @override
  String get exercisePatternAntiExtension => 'Antiextension';

  @override
  String get exercisePatternAntiFlexion => 'Antiflexion';

  @override
  String get exercisePatternAntiLateralFlexion => 'Antilateralflexion';

  @override
  String get exercisePatternSpinalFlexion => 'Ryggradens flexion';

  @override
  String get exercisePatternSpinalExtension => 'Ryggradens extension';

  @override
  String get exercisePatternElbowFlexion => 'Armbågsflexion';

  @override
  String get exercisePatternElbowExtension => 'Armbågsextension';

  @override
  String get exercisePatternShoulderFlexion => 'Axelflexion';

  @override
  String get exercisePatternShoulderAbduction => 'Axelabduktion';

  @override
  String get exercisePatternScapularElevation => 'Skulderhöjning';

  @override
  String get exercisePatternHipExtension => 'Höftextension';

  @override
  String get exercisePatternHipAbduction => 'Höftabduktion';

  @override
  String get exercisePatternHipAdduction => 'Höftadduktion';

  @override
  String get exercisePatternKneeFlexion => 'Knäflexion';

  @override
  String get exercisePatternKneeExtension => 'Knäextension';

  @override
  String get exercisePatternPlantarFlexion => 'Plantarflexion';

  @override
  String get exercisePatternDorsiflexion => 'Dorsalflexion';

  @override
  String get exercisePatternWristFlexion => 'Handledsflexion';

  @override
  String get exercisePatternWristExtension => 'Handledsextension';

  @override
  String get settingsDeveloperTitle => 'Utvecklare';

  @override
  String get settingsDeveloperSubtitle =>
      'Diagnostik och experimentella alternativ';

  @override
  String get developerLabExperienceSection => 'Erfarenhetsnivå';

  @override
  String get developerLabExperienceLabel => 'Erfarenhetsnivå';

  @override
  String get developerLabExperienceHint =>
      'Endast för testning — nivån frågas inte efter i introduktionen ännu.';

  @override
  String get experienceLevelBeginner => 'Nybörjare';

  @override
  String get experienceLevelAdvanced => 'Van';

  @override
  String get experienceLevelPro => 'Proffs';

  @override
  String get experienceLevelBeginnerDescription =>
      'Bäst när du precis har börjat: fokuserar på det väsentliga med vikt och repetitioner. Använder enkla vardagliga muskelnamn som ”Axlar”.';

  @override
  String get experienceLevelAdvancedDescription =>
      'För regelbundna gymbesökare: detaljerade anatomiska muskeluppdelningar i katalogen och passen (t.ex. främre, mellersta och bakre axel).';

  @override
  String get experienceLevelProDescription =>
      'Rekommenderas endast för erfarna lyftare som kan bedöma ansträngning tillförlitligt: lägger till RPE-intensitetsloggning och pulszoner för kondition.';

  @override
  String get diaryWeightLabel => 'Vikt';

  @override
  String get diaryWeightPitch =>
      'Ditt kalorimål blir mer träffsäkert med en vikthistorik';

  @override
  String get diaryWeightStaleNudge =>
      'Det var ett tag sedan – regelbundna registreringar håller ditt kalorimål exakt';

  @override
  String get diaryWeightLog => 'Logga';

  @override
  String get diaryWeightLogLong => 'Logga vikt';

  @override
  String diaryWeightDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'för $days dagar sedan',
      one: 'för 1 dag sedan',
    );
    return '$_temp0';
  }

  @override
  String get diaryWeightToday => 'idag';

  @override
  String get diaryWeightRange => 'Utanför det vanliga intervallet';

  @override
  String get diaryWeightLoadError => 'Kunde inte läsa in vikten.';

  @override
  String get diaryWeightSaveError => 'Kunde inte spara vikten. Försök igen.';

  @override
  String get diaryWeightRetry => 'Försök igen';

  @override
  String get settingsTrainingExperienceTitle => 'Träningserfarenhet';

  @override
  String get settingsTrainingExperienceSubtitle =>
      'Detaljnivå för muskelterminologi och intensitetskolumner';

  @override
  String get settingsTrainingProgressionTitle => 'Träningsprogression';

  @override
  String get settingsTrainingProgressionSubtitle =>
      'Viktförslag baserade på din historik';

  @override
  String get progressionPromptTitle => 'Aktivera progressiv motor?';

  @override
  String get progressionPromptDescription =>
      'Train Libre hittade tidigare träningsdata för din träning. Den progressiva motorn kan automatiskt föreslå lämplig vikt för ditt nästa set och anpassa din progression stegvis.';

  @override
  String get progressionPromptFeatureSmartWeights =>
      'Automatiska viktförslag baserade på dina senaste set';

  @override
  String get progressionPromptFeatureStayInControl =>
      'Du behåller alltid full kontroll och kan skriva över valfritt värde när som helst';

  @override
  String get progressionPromptEnableAction => 'Aktivera förslag';

  @override
  String get progressionPromptDismissAction => 'Inte nu';

  @override
  String get trainingProgressionOff => 'Av';

  @override
  String get trainingProgressionSuggest => 'Föreslå';

  @override
  String get progressionTogether => 'Utveckla set tillsammans';

  @override
  String get progressionIndividually => 'Utveckla set individuellt';

  @override
  String get progressionPolicy => 'Setprogression';

  @override
  String get progressionToggleEnabled => 'Automatisk progression på';

  @override
  String get progressionToggleDisabled => 'Automatisk progression av';

  @override
  String get workoutKeyboardNextField => 'Gå till nästa fält';

  @override
  String get workoutKeyboardClose => 'Stäng tangentbord';

  @override
  String get progressionSetOutcome => 'Räkna set som';

  @override
  String get progressionDetails => 'Progression och utrustning';

  @override
  String get progressionLargeStep =>
      'Nästa tillgängliga vikt är ett stort steg. Testa den först efter bekräftelse eller behåll nuvarande vikt.';

  @override
  String get progressionBridge =>
      'Valfritt tillfälligt mål: två repetitioner över intervallets tak. Ditt inställda intervall förblir oförändrat. När du når detta mål erbjuds det verkliga viktsteget igen.';

  @override
  String get progressionUnavailable =>
      'Inget nästa steg finns tillgängligt. Håll vikten, korrigera tillgängliga vikter för mikrolastning eller välj en ny utgångspunkt.';

  @override
  String get progressionOvershoot =>
      'Den här loggen är minst tre repetitioner över taket. Bekräfta posten och välj sedan nästa tillgängliga steg eller ange uttryckligen en ny utgångspunkt.';

  @override
  String get progressionStall =>
      'Den här positionen låg under sitt intervall i tre jämförbara pass. Du kan välja den föreslagna lättare vikten, behålla planen eller redigera ditt intervall. Inget ändras automatiskt.';

  @override
  String get progressionBoundary =>
      'Nytt mått och ny utgångspunkt. Bekräfta övergången för den här övningen; assistans, kroppsvikt och extravikt är separata mått.';

  @override
  String get progressionAccept => 'Bekräfta mål';

  @override
  String get progressionDecline => 'Behåll nuvarande vikt';

  @override
  String get progressionDismiss => 'Stäng granskning';

  @override
  String get progressionRecalibrate => 'Välj ny utgångspunkt';

  @override
  String get progressionConfirmLog => 'Bekräfta logg och granska nästa steg';

  @override
  String get progressionLoads => 'Tillgängliga vikter (separera med semikolon)';

  @override
  String get progressionEquipment => 'Utrustnings-ID (valfritt)';

  @override
  String get progressionContext => 'Kontext eller tillfällig orsak (valfritt)';

  @override
  String get progressionCompleted => 'Slutfört normalt';

  @override
  String get progressionAbandoned => 'Avslutat i förtid';

  @override
  String get progressionPain => 'Avbrutet på grund av smärta';

  @override
  String get progressionEquipmentInterrupted =>
      'Utrustning eller upplägg störde';

  @override
  String get progressionPainGuidance =>
      'Avbryt detta set. Överväg lämplig bedömning innan du fortsätter; ingen viktrekommendation erbjuds.';

  @override
  String get progressionUserLadder => 'Dina tillgängliga vikter';

  @override
  String get progressionEquipmentLadder => 'Utrustningens viktstege';

  @override
  String get progressionFallback => 'Reservsteg för utrustning';

  @override
  String get progressionHold =>
      'Håll vikten; repetitioner följer den här positionens intervall och historik.';

  @override
  String get progressionOrdinary =>
      'Övre gräns nådd: nästa tillgängliga vikt, repetitioner börjar om på intervallets minimum.';

  @override
  String get progressionAnchor =>
      'Länkade positioner behåller dagens viktskillnad från föregående pass.';

  @override
  String get progressionNewPosition =>
      'Ny position: preliminär utgångspunkt från dagens avslutade arbetsset, inte historiskt progressionsunderlag.';

  @override
  String get progressionWithheld =>
      'Inget jämförbart underlag för ett förslag.';

  @override
  String get progressionOffered => 'Erbjuden';

  @override
  String get progressionAccepted => 'Accepterad';

  @override
  String get progressionRejected => 'Avböjd';

  @override
  String get progressionInvalidLoads =>
      'Ange icke-negativa vikter; minst ett tillgängligt värde krävs.';

  @override
  String get progressionBodyweight => 'Kroppsvikt';

  @override
  String get progressionWeighted => 'Kroppsvikt med extra vikt';

  @override
  String get progressionAssisted => 'Assistans';

  @override
  String get createGoalTitle => 'Ställ in nytt mål';

  @override
  String get goalConfirmCreateButton => 'Aktivera mål';

  @override
  String get goalStep1Question => 'Vad vill du uppnå?';

  @override
  String get goalStep1Description =>
      'Välj en riktning eller beskriv din milstolpe med egna ord.';

  @override
  String goalStepProgress(int current, int total) {
    return 'Steg $current av $total';
  }

  @override
  String get goalStartingPointAndTargetTitle =>
      'Din startpunkt och destination';

  @override
  String get goalStartingPointAndTargetDescription =>
      'Bekräfta var du börjar och välj sedan ett mål som matchar din riktning.';

  @override
  String get goalTargetDirectionLoseError =>
      'För ett viktminskningsmål, välj ett mål under din startvikt.';

  @override
  String get goalTargetDirectionGainError =>
      'För ett viktökningsmål, välj ett mål över din startvikt.';

  @override
  String get goalDriverSettingDescription =>
      'Train Libre använder detta mål för att anpassa dina dagliga kalori- och makromål.';

  @override
  String get goalPresetLoseWeight => 'Gå ner i vikt';

  @override
  String get goalPresetLoseWeightDescription =>
      'Minska kroppsfett och målvikt på ett kontrollerat sätt.';

  @override
  String get goalPresetGainWeight => 'Gå upp i vikt';

  @override
  String get goalPresetGainWeightDescription =>
      'Bygg muskelmassa och kroppsvikt stadigt.';

  @override
  String get goalPresetMaintainWeight => 'Behålla vikten';

  @override
  String get goalPresetMaintainWeightDescription =>
      'Stabilisera kroppsvikten inom ett balanserat intervall.';

  @override
  String get goalPresetRecomposition => 'Kroppsomkomposition';

  @override
  String get goalPresetRecompositionDescription =>
      'Minska fett samtidigt som du bygger muskler.';

  @override
  String get goalPresetCustom => 'Eget mål';

  @override
  String get goalPresetCustomDescription =>
      'Definiera en öppen milstolpe med egna ord.';

  @override
  String get goalCustomTitleLabel => 'Titel på ditt mål';

  @override
  String get goalCustomTitleHint =>
      't.ex. Sommarform eller halvmaratonförberedelse';

  @override
  String get goalStep2Question => 'Hur vill du mäta framsteg?';

  @override
  String get goalStep2Description =>
      'Välj det primära måttet för att följa ditt mål.';

  @override
  String get goalMetricWeightTitle => 'Kroppsvikt';

  @override
  String get goalMetricWeightSubtitle =>
      'Följ vikten i kg eller lbs via regelbundna vägningar.';

  @override
  String get goalMetricBodyFatTitle => 'Kroppsfettprocent';

  @override
  String get goalMetricBodyFatSubtitle => 'Följ kroppsfettprocent över tid.';

  @override
  String get goalMetricCircumferenceTitle => 'Kroppsmått / omkrets';

  @override
  String get goalMetricCircumferenceSubtitle =>
      'Följ midje- eller andra kroppsmått.';

  @override
  String get goalMetricDirectionalOnlyTitle => 'Endast riktning';

  @override
  String get goalMetricDirectionalOnlySubtitle =>
      'Följ processen utan en fast målsiffra.';

  @override
  String get goalStep3Question => 'Tempo och parametrar';

  @override
  String get goalStep3Description =>
      'Ange valfritt ett målvärde och en veckotakt.';

  @override
  String get goalCustomDirectionPrompt =>
      'Ska det här målet styra dina kostmål?';

  @override
  String get goalCustomDirectionNone => 'Endast dokumentation';

  @override
  String get goalTargetValueOptionalLabel => 'Målvärde (valfritt)';

  @override
  String get goalWeeklyRateLabel => 'Planerad veckotakt';

  @override
  String get goalStep4Question => 'Finns det ett måldatum?';

  @override
  String get goalStep4Description =>
      'Ett måldatum är helt valfritt. Train Libre sätter dig aldrig under press.';

  @override
  String get goalNoDeadlineOption => 'Inget måldatum';

  @override
  String get goalSelectDatePrompt => 'Välj datum';

  @override
  String get goalRemoveDeadlineChip => 'Ta bort måldatum';

  @override
  String get goalStep5Question => 'Startdatum och utgångsläge';

  @override
  String get goalStep5Description =>
      'När börjar eller började detta mål? Train Libre letar automatiskt upp startmätningen.';

  @override
  String get goalStartDateLabel => 'Startdatum';

  @override
  String get goalBaselineFoundTitle => 'Startmätning hittad';

  @override
  String get goalBaselineNotFoundTitle => 'Ingen startmätning hittad';

  @override
  String get goalBaselineNotFoundDescription =>
      'Målet startar i statusen ”Väntar på mätning” tills din första vägning.';

  @override
  String get goalStep6Question => 'Varför är detta viktigt för dig?';

  @override
  String get goalStep6Description =>
      'Din personliga motivation hjälper dig att behålla fokus. Lagras enbart lokalt.';

  @override
  String get goalStepBaselineQuestion => 'Startdatum och startvikt';

  @override
  String get goalStepBaselineDescription =>
      'När börjar det här målet? Train Libre använder din vikt detta datum som utgångspunkt.';

  @override
  String get goalStepTargetWeightQuestion => 'Vad är din målvikt?';

  @override
  String get goalStepTargetWeightDescription => 'Ange din önskade målvikt.';

  @override
  String get goalStepTrajectoryQuestion => 'Planera tempo och måldatum';

  @override
  String get goalStepTrajectoryDescription =>
      'Välj ett måldatum eller en veckotakt – det andra beräknas interaktivt i realtid.';

  @override
  String goalEnterBaselineWeightPrompt(String unit) {
    return 'Ange startvikt ($unit)';
  }

  @override
  String goalTargetWeightLabel(String unit) {
    return 'Målvikt ($unit)';
  }

  @override
  String get goalWeightDifferenceLabel => 'Planerad förändring';

  @override
  String get goalPlanByDate => 'Planera efter måldatum';

  @override
  String get goalPlanByRate => 'Planera efter veckotakt';

  @override
  String get goalEstimatedDailyDelta => 'Daglig kalorijustering';

  @override
  String goalEstimatedDuration(int weeks) {
    return 'Varaktighet: $weeks veckor';
  }

  @override
  String get goalRateGentle => 'Varsam (0,25 kg/v)';

  @override
  String get goalRateModerate => 'Måttlig (0,50 kg/v)';

  @override
  String get goalRateAthletic => 'Atletisk (0,75 kg/v)';

  @override
  String get goalRateAggressive => 'Aggressiv (1,00 kg/v)';

  @override
  String get goalRateCustom => 'Anpassat tempo (reglage)';

  @override
  String get goalDurationCustom => 'Anpassat måldatum...';

  @override
  String get goalPaceFeedbackSafe =>
      'Rekommenderat, hållbart tempo (0,5 % - 1,0 % kroppsvikt/vecka).';

  @override
  String get goalPaceFeedbackAggressive =>
      'Aggressivt tempo. Var noga med tillräckligt protein och återhämtning.';

  @override
  String get goalPaceFeedbackGentle =>
      'Mycket varsamt tempo, mycket lätt att hålla på lång sikt.';

  @override
  String get goalPaceFeedbackMaintain =>
      'Behåll vikten med ett balanserat energiintag.';

  @override
  String get goalReasonSuggestionHealth => 'Hälsa och vitalitet';

  @override
  String get goalReasonSuggestionFitness => 'Kondition och prestation';

  @override
  String get goalReasonSuggestionShape => 'Trivselvikt och estetik';

  @override
  String get goalReasonSuggestionEvent => 'Idrottstävling eller lopp';

  @override
  String get goalReasonSuggestionEnergy => 'Mer energi i vardagen';

  @override
  String get goalReasonSuggestionStrength => 'Styrka och muskeluppbyggnad';

  @override
  String get goalReasonSuggestionConfidence =>
      'Självförtroende och välbefinnande';

  @override
  String get goalReasonSuggestionLongevity =>
      'Lång livslängd och förebyggande hälsa';

  @override
  String get goalReasonSuggestionHabits => 'Hälsosamma rutiner och disciplin';

  @override
  String get goalReasonSuggestionClothing => 'Kläder som sitter bra';

  @override
  String get goalReasonPlaceholder =>
      't.ex. Jag vill känna mig piggare och rörligare igen...';

  @override
  String get goalReasonPrivacyNotice =>
      'Din anteckning lagras i appen och kan ingå i säkerhetskopior eller i en godkänd AI-förfrågan.';

  @override
  String get goalStep7Question => 'Granska och aktivera';

  @override
  String get goalStep7Description =>
      'Granska dina parametrar innan du aktiverar målet.';

  @override
  String get goalAreaLabel => 'Målområde';

  @override
  String get goalStartLabel => 'Utgångsläge';

  @override
  String get goalWaitingForMeasurementShort => 'Väntar på mätning';

  @override
  String get goalTargetLabel => 'Mål';

  @override
  String get goalDirectionalOnly => 'Processstyrt';

  @override
  String get goalTargetDateLabel => 'Måldatum';

  @override
  String get goalDriverSettingLabel => 'Styr kosten';

  @override
  String get noActiveGoalTitle => 'Inget aktivt mål';

  @override
  String get noActiveGoalSubtitle =>
      'Train Libre fungerar helt utan förinställda mål.';

  @override
  String get noActiveGoalDescription =>
      'Du kan när som helst sätta upp ett mål för kroppsvikt, kroppsfett eller en egen milstolpe för att aktivera förloppsspårning och veckogenomgångar.';

  @override
  String get createGoalButton => 'Ställ in ett mål';

  @override
  String get goalWaitingForBaselineLabel => 'Väntar på mätning';

  @override
  String get goalBaselineHeader => 'Start (utgångsläge)';

  @override
  String get goalCurrentHeader => 'Nuvarande';

  @override
  String get goalTargetHeader => 'Mål';

  @override
  String get goalProgressSectionTitle => 'Framsteg';

  @override
  String goalRemainingDistanceLabel(String distance) {
    return '$distance kvar';
  }

  @override
  String get weekShort => 'vecka';

  @override
  String get goalNoTargetDateShort => 'Inget måldatum';

  @override
  String get reviewStatusOnTrack => 'På rätt spår';

  @override
  String get reviewStatusSlower => 'Långsammare än planerat';

  @override
  String get reviewStatusFaster => 'Snabbare än planerat';

  @override
  String get reviewStatusCalibrating => 'Kalibrerar';

  @override
  String get reviewStatusBehind => 'Efter plan';

  @override
  String get reviewStatusAhead => 'Före plan';

  @override
  String get reviewStatusTargetReached => 'Målet nått';

  @override
  String get reviewStatusTargetDateNeedsReview => 'Måldatumet behöver granskas';

  @override
  String reviewOverallSummary(String overall, String momentum) {
    return 'Totalt: $overall. Senaste 7 dagarna: $momentum.';
  }

  @override
  String get reviewMomentumMatchingPlan => 'följer planen';

  @override
  String get reviewMomentumCatchingUp => 'du tar igen';

  @override
  String get reviewMomentumFallingBehind => 'hamnar längre efter';

  @override
  String get reviewMomentumMovingFaster => 'går snabbare';

  @override
  String get reviewMomentumMovingSlower => 'går långsammare';

  @override
  String get reviewMomentumUnclear => 'ännu inte tydligt';

  @override
  String reviewNextAnalysisScheduled(String date) {
    return 'Nästa adaptiva analys den $date (minst 3 vägningar och 4 kaloridagar)';
  }

  @override
  String get weeklyReviewCardHeaderBadge => 'Veckogenomgång';

  @override
  String get weeklyReviewCardOverallLabel => 'Övergripande framsteg';

  @override
  String get weeklyReviewCardRecentLabel => 'Senaste 7 dagarna';

  @override
  String get weeklyReviewPendingDefaultExplanation =>
      'Den adaptiva motorn jämför din 7-dagarstrend med din målbana.';

  @override
  String get weeklyReviewNutritionSectionTitle => 'Näringsrekommendation';

  @override
  String get weeklyReviewCaloriesTitle => 'Dagligt kalorimål';

  @override
  String get weeklyReviewCaloriesCurrent => 'Nuvarande';

  @override
  String get weeklyReviewCaloriesRecommended => 'Rekommenderat';

  @override
  String weeklyReviewCaloriesChange(String change) {
    return '$change kcal/dag';
  }

  @override
  String weeklyReviewCaloriesComparison(
    String current,
    String recommended,
    String change,
  ) {
    return '$current → $recommended kcal/dag ($change)';
  }

  @override
  String get weeklyReviewWeightProgressTitle => 'Viktmålsutveckling';

  @override
  String get weeklyReviewWeightPlannedLabel => 'Planerat hittills';

  @override
  String get weeklyReviewWeightTrendLabel => 'Senaste trend';

  @override
  String get weeklyReviewAdjustPlanTitle => 'Justera din målplan';

  @override
  String get weeklyReviewAdjustRate => 'Justera veckotakt';

  @override
  String get weeklyReviewAdjustDate => 'Ändra måldatum';

  @override
  String get weeklyReviewDetailsTitle => 'Utvecklingsdetaljer';

  @override
  String get weeklyReviewDecisionTitle => 'Ditt nästa steg';

  @override
  String get weeklyReviewContinueLogging => 'Fortsätt logga';

  @override
  String get weeklyReviewPreviewNoChanges =>
      'Sandlådeförhandsvisning: inga ändringar sparades.';

  @override
  String get reviewOpenDetailsButton => 'Visa genomgång';

  @override
  String get applyRecommendationButton => 'Tillämpa rekommendation';

  @override
  String get weeklyReviewScreenTitle => 'Veckogenomgång av mål';

  @override
  String get reviewSufficiencyGateTitle => 'Dataunderlag (senaste 7 dagarna)';

  @override
  String get reviewWeighInsCountLabel => 'Vägningar';

  @override
  String get reviewLoggedDaysCountLabel => 'Loggade kostdagar';

  @override
  String get reviewTrajectoryComparisonTitle => 'Utvecklingsjämförelse';

  @override
  String get reviewPlanVsRealityTitle => 'Plan kontra utfall';

  @override
  String get reviewExpectedByNowLabel => 'Förväntat hittills';

  @override
  String get reviewSmoothedCurrentLabel => 'Utjämnad nuvarande';

  @override
  String get reviewTrajectoryGapLabel => 'Avvikelse från plan';

  @override
  String get reviewRequiredRateLabel => 'Krävs från och med nu';

  @override
  String get reviewProjectedDateLabel => 'Beräknat måldatum';

  @override
  String get reviewNutritionAdjustTargets =>
      'Din vikttrend skiljer sig från den planerade takten. Dina loggade dagar ger tillräckligt underlag för att rekommendera en ändring av dina dagliga mål.';

  @override
  String get reviewNutritionKeepTargetsIntakeDiffers =>
      'Dina nuvarande mål passar fortfarande. Ditt loggade intag avviker från dem, så en ändring av planen skulle inte lösa huvudorsaken.';

  @override
  String get reviewNutritionKeepTargets =>
      'Ingen ändring av dina dagliga mål rekommenderas den här veckan.';

  @override
  String get reviewNutritionTrajectoryChangeNeeded =>
      'Den takt som krävs för att hålla nuvarande datum är inte en rimlig kostjustering. Ändra mål, takt eller datum i stället.';

  @override
  String get reviewNutritionInsufficientData =>
      'Fortsätt logga som vanligt. Det finns ännu inte tillräckligt med färska data för en tillförlitlig kostjustering.';

  @override
  String get reviewObservedRateLabel => 'Observerad trend';

  @override
  String get reviewTargetRateLabel => 'Planerad takt';

  @override
  String get reviewEstimatedTDEELabel => 'Uppskattat underhåll (TDEE)';

  @override
  String get reviewRecommendationTitle => 'Rekommenderade dagliga mål';

  @override
  String get reviewActionApplyRecommendation =>
      'Tillämpa rekommenderade dagliga mål';

  @override
  String get weeklyReviewApplyTargetsAction => 'Tillämpa mål';

  @override
  String get weeklyReviewDateExtensionTitle => 'Måldatum förlängt';

  @override
  String weeklyReviewDateExtensionContent(String rate, String date) {
    return 'Den takt som krävs för att nå ditt nuvarande måldatum skulle vara fysiologiskt ohälsosam. Din veckotakt har begränsats till $rate och ditt måldatum har flyttats till $date för att värna om din hälsa.';
  }

  @override
  String get weeklyReviewRateTitle => 'Veckotakt';

  @override
  String get weeklyReviewDateTitle => 'Måldatum';

  @override
  String get weeklyReviewRateNoChange => 'Oförändrad';

  @override
  String get weeklyReviewDateOnTrack => 'Enligt plan';

  @override
  String weeklyReviewDateDaysChange(String days) {
    return '$days dagar';
  }

  @override
  String get weeklyReviewPlanUpdatedSnack => 'Mål och målbana har uppdaterats.';

  @override
  String get reviewActionAdjustTrajectory => 'Justera mål & målbana';

  @override
  String get weeklyReviewKeepGoalAction => 'Behåll mål';

  @override
  String get reviewDismissedSnack =>
      'Genomgång stängd. Nuvarande mål förblir aktiva.';

  @override
  String get adjustGoalTitle => 'Justera mål';

  @override
  String get adjustGoalDescription =>
      'Justera målvikt, datum eller veckotakt. Övriga variabler räknas om synkront.';

  @override
  String get adjustGoalFixOptionKeepDate => 'Fast datum';

  @override
  String get adjustGoalFixOptionKeepRate => 'Fast takt';

  @override
  String get adjustGoalExtremeRateWarning =>
      'Obs! Denna takt avviker kraftigt från gängse fysiologiska rekommendationer.';

  @override
  String get adjustGoalApplyAsSuccessorButton => 'Tillämpa som uppföljande mål';

  @override
  String get adjustGoalConfirmTitle => 'Uppdatera plan?';

  @override
  String get adjustGoalConfirmContent =>
      'Dina befintliga framsteg och alla mätvärden bevaras. Den uppdaterade målbanan börjar i dag.';

  @override
  String get adjustGoalUpdatePlanButton => 'Uppdatera plan';

  @override
  String get adjustGoalAcceptRecommendationAndUpdatePlan =>
      'Godkänn rekommendation och uppdatera plan';

  @override
  String get adjustGoalRecommendedTitle => 'Rekommenderad justering';

  @override
  String adjustGoalRecommendedPlan(String date, String rate) {
    return 'Behåll en realistisk takt och flytta måldatumet till $date ($rate).';
  }

  @override
  String adjustGoalRecommendedKeepDatePlan(String date, String rate) {
    return 'Behåll måldatumet $date och justera takten till $rate.';
  }

  @override
  String get adjustGoalSelectRecommendedPlan => 'Välj rekommendation';

  @override
  String get adjustGoalConfirmButton => 'Tillämpa';

  @override
  String get adjustGoalTargetWeightLabel => 'Målvikt';

  @override
  String get adjustGoalTargetDateLabel => 'Måldatum';

  @override
  String get adjustGoalWeeklyRateLabel => 'Planerad veckotakt';

  @override
  String get goalDetailScreenTitle => 'Måldetaljer';

  @override
  String get retireGoalDialogTitle => 'Avsluta mål?';

  @override
  String get retireGoalDialogContent =>
      'Målet arkiveras och styr inte längre adaptiv kost. Du kan återaktivera det när som helst.';

  @override
  String get retireGoalConfirmButton => 'Avsluta mål';

  @override
  String get goalRetiredSuccessSnack => 'Målet har avslutats och arkiverats.';

  @override
  String get resumeGoalDialogTitle => 'Återaktivera mål?';

  @override
  String get resumeGoalDialogContent =>
      'Detta mål blir ditt aktiva mål igen och styr adaptiv kost.';

  @override
  String get resumeGoalConfirmButton => 'Återaktivera';

  @override
  String get goalResumedSuccessSnack => 'Målet har återaktiverats.';

  @override
  String get goalStatusActive => 'Aktivt';

  @override
  String get goalStatusRetired => 'Avslutat';

  @override
  String get goalStatusSuperseded => 'Ersatt';

  @override
  String goalStartedOnLabel(String date) {
    return 'Startat $date';
  }

  @override
  String get goalDrivesNutritionBadge => 'Styr kosten';

  @override
  String get goalDocumentationOnlyBadge => 'Endast dokumentation';

  @override
  String get goalWaitingForBaselineCalloutTitle => 'Startmätning krävs';

  @override
  String get goalWaitingForBaselineCalloutDescription =>
      'Det finns ingen mätning på eller före startdatumet för detta mål. Logga din första vägning för att beräkna framsteg och målbana.';

  @override
  String get recordFirstMeasurementButton => 'Logga första mätningen';

  @override
  String get goalWeightHistoryChartTitle => 'Vikttrend & mållinje';

  @override
  String get goalPersonalMotivationTitle => 'Din motivation';

  @override
  String get retireGoalButton => 'Avsluta mål';

  @override
  String get resumeGoalButton => 'Återaktivera mål';

  @override
  String get myGoalsOperativeTargetsBanner =>
      'Gå till dagliga operativa mål (kalorier, makron & vatten)';

  @override
  String get myGoalsActiveGoalSectionHeader => 'Aktivt mål';

  @override
  String get myGoalsHistorySectionHeader => 'Målhistorik';

  @override
  String get goalsScreenToMyGoalsBannerTitle =>
      'Letar du efter långsiktiga mål?';

  @override
  String get goalsScreenToMyGoalsBannerSubtitle =>
      'Hantera dina viktmålbanor och veckogenomgångar i \"Mina mål\".';

  @override
  String get dailyOperatingTargetsTitle => 'Dagliga mål';

  @override
  String get dailyOperatingTargetsSubtitle =>
      'Kalorier, makronäringsämnen & vatten';

  @override
  String get adjustDailyTargetsButton => 'Justera dagliga mål';

  @override
  String get targetCaloriesLabel => 'Dagligt mål';

  @override
  String get goalNotificationSettingsTitle => 'Mål- & genomgångsaviseringar';

  @override
  String get goalNotificationWeeklyReviewTitle => 'Veckogenomgång klar';

  @override
  String get goalNotificationWeeklyReviewSubtitle =>
      'Meddelar dig så snart en 7-dagarsgenomgång är tillgänglig.';

  @override
  String get goalNotificationAdaptiveDueTitle => 'Adaptiv rekommendation redo';

  @override
  String get goalNotificationAdaptiveDueSubtitle =>
      'Informerar dig när justeringar av dagliga mål är tillgängliga.';

  @override
  String get goalNotificationTargetDateTitle => 'Vägledning för måldatum';

  @override
  String get goalNotificationTargetDateSubtitle =>
      'Varsam påminnelse när ditt måldatum närmar sig (utan press).';

  @override
  String get goalNotificationPrivacyNotice =>
      'Alla aviseringar hanteras helt lokalt på din enhet. Privata vikt- eller kalorivärden visas aldrig på låsskärmen.';

  @override
  String get goalMaintainCorridor => '± 1,0 kg (Vikthållning)';

  @override
  String get goalNeedsFirstMeasurementPrompt =>
      'Logga din första vägning för att se framsteg och trend.';

  @override
  String goalRemainingDistanceText(String distance) {
    return '$distance kvar';
  }

  @override
  String get goalMaintenanceStable => 'Stabil i målintervallet';

  @override
  String get goalMaintenanceDrifting => 'Lätt avvikelse från intervallet';

  @override
  String get goalJourneyInProgress => 'Ditt mål är i rörelse';

  @override
  String get goalExtendAction => 'Förläng mål';

  @override
  String get goalTapToContinue => 'Tryck för att fortsätta';

  @override
  String get goalJourneyTargetReached => 'Du nådde ditt mål';

  @override
  String get goalNotifyWeeklyReviewTitle => 'Veckogenomgång klar';

  @override
  String get goalNotifyWeeklyReviewSubtitle =>
      'Meddelar dig så snart en 7-dagarsgenomgång är tillgänglig.';

  @override
  String get goalNotifyRecommendationDueTitle => 'Adaptiv rekommendation redo';

  @override
  String get goalNotifyRecommendationDueSubtitle =>
      'Informerar dig när justeringar av dagliga mål är tillgängliga.';

  @override
  String get goalNotifyTargetDateTitle => 'Vägledning för måldatum';

  @override
  String get goalNotifyTargetDateSubtitle =>
      'Varsam påminnelse när ditt måldatum närmar sig (utan press).';

  @override
  String get goalNotifyPrivacyTitle => 'Integritet & lokal hantering';

  @override
  String get goalNotifyPrivacyBody =>
      'Mål- och genomgångsaviseringar hanteras lokalt och kan innehålla användbara mål-, vikt- eller kaloridetaljer. Använd operativsystemets inställningar för att styra förhandsvisningar på låsskärmen och tysta timmar.';

  @override
  String get goalNotificationSettingsSubtitle =>
      'Lokala aviseringar för genomgångar och måldatum';

  @override
  String get notificationSettingsTitle => 'Aviseringar';

  @override
  String get notificationSettingsSubtitle => 'Träning, dagbok och mål';

  @override
  String get notificationExactAlarmTitle => 'Tillåt exakta timers';

  @override
  String get notificationExactAlarmSubtitle =>
      'Tillåt alarm och påminnelser i Android-inställningarna så att viloljud kan spelas i tid i bakgrunden.';

  @override
  String get notificationLiveWorkoutSectionTitle => 'Livepass';

  @override
  String get notificationRestTimerTitle => 'Vilotimer-aviseringar';

  @override
  String get notificationRestTimerSubtitle =>
      'Visa en systemavisering när en vilotimer tar slut.';

  @override
  String get notificationIgnoreSilentTitle => 'Ignorera tyst läge';

  @override
  String get notificationIgnoreSilentSubtitle =>
      'Spela vilotimerns ljud i appen även i tyst läge. Bakgrundsaviseringar följer systeminställningarna.';

  @override
  String get notificationWorkoutSectionTitle => 'Träningsplan';

  @override
  String get notificationGoalsSectionTitle => 'Mål & genomgångar';

  @override
  String get workoutPlanNotifyTitle => 'Påminn mig på träningsdagar';

  @override
  String get workoutPlanNotifySubtitle =>
      'Endast på planerade träningsdagar. Inga påminnelser om att ta igen missade pass eller skapa skuld.';

  @override
  String get workoutPlanNotifyTimeTitle => 'Påminnelsetid';

  @override
  String get workoutPlanNotifyNoActivePlan =>
      'Påminnelser aktiveras när en träningsplan är aktiv.';

  @override
  String get notificationPermissionDenied =>
      'Aviseringar är inaktiverade i systeminställningarna.';

  @override
  String get notificationPrivacyTitle => 'Lokalt och under din kontroll';

  @override
  String get notificationPrivacyBody =>
      'Påminnelser schemaläggs lokalt och uppdateras när du öppnar appen eller ändrar dagboken.';

  @override
  String get workoutPlanReminderTitle => 'Ditt träningspass är planerat';

  @override
  String workoutPlanReminderBody(String routineName, String planName) {
    return '$routineName står på tur i $planName.';
  }

  @override
  String get weeklyGoalReviewNotificationTitle => 'Veckogenomgång klar';

  @override
  String get weeklyGoalReviewNotificationBody =>
      'Din nya 7-dagarsgenomgång finns i Kosthubben.';

  @override
  String weeklyGoalReviewNotificationDetailedBody(
    String goalTitle,
    int calories,
  ) {
    return '$goalTitle: din uppdaterade rekommendation är $calories kcal per dag. Öppna genomgången för hela motiveringen.';
  }

  @override
  String get goalTargetDateReminderTitle => 'Måldatum';

  @override
  String goalTargetDateReachedBody(String goalTitle) {
    return 'Ditt måldatum för \"$goalTitle\" är i dag.';
  }

  @override
  String goalTargetDateApproachingBody(String goalTitle) {
    return 'Ditt måldatum för \"$goalTitle\" närmar sig.';
  }

  @override
  String get back => 'Tillbaka';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nej';

  @override
  String get retry => 'Försök igen';

  @override
  String get saving => 'Sparar...';

  @override
  String get emptyStateMeasurements => 'Inga mätningar registrerade ännu.';

  @override
  String get goalTrackingModeTitle => 'Hur vill du planera?';

  @override
  String get goalTrackingModeDescription =>
      'Välj vad som ska styra ditt kostmål.';

  @override
  String get goalTrackingModeOpen => 'Öppet mål';

  @override
  String get goalTrackingModeOpenDescription =>
      'Utan målvikt, datum eller anpassad veckotakt.';

  @override
  String get goalTrackingModeWeeklyRate => 'Veckotakt';

  @override
  String get goalTrackingModeWeeklyRateDescription =>
      'Ange hur mycket vikt du vill förändra per vecka.';

  @override
  String get goalTrackingModeTargetWeight => 'Målvikt';

  @override
  String get goalTrackingModeTargetWeightDescription =>
      'Ange en målvikt, med ett valfritt datum.';

  @override
  String goalTrackingModeDefaultRateInfo(String rate) {
    return 'Den säkra standardtakten på $rate används och visas i rekommendationer.';
  }

  @override
  String get goalTrackingOpenReady =>
      'Ditt öppna mål är klart. Rekommendationer använder den säkra standarden för denna riktning.';

  @override
  String get goalTargetDateOptional => 'Måldatum (valfritt)';

  @override
  String get goalReplaceActiveTitle => 'Ersätt aktivt kostmål?';

  @override
  String get goalReplaceActiveBody =>
      'Ditt nuvarande kostmål avslutas och ersätts. Dagliga mål ändras inte förrän en rekommendation tillämpas.';

  @override
  String get goalReplaceActiveConfirm => 'Ersätt mål';

  @override
  String goalCreateError(String error) {
    return 'Målet kunde inte sparas: $error';
  }

  @override
  String goalAdjustError(String error) {
    return 'Målet kunde inte justeras: $error';
  }

  @override
  String reviewActionError(String error) {
    return 'Genomgångsåtgärden misslyckades: $error';
  }

  @override
  String get calculationBasisTitle => 'Beräkningsgrund';

  @override
  String get calculationBasisSubtitle =>
      'Vardagsaktivitet och extra konditionsträning';

  @override
  String get estimatedOneRepMaxInfoTitle =>
      'Uppskattat 1-rep max (Brzyckis formel)';

  @override
  String get estimatedOneRepMaxInfoExplanation =>
      'Uppskattar styrka från ett avslutat set som stöd för att följa framsteg.';

  @override
  String get estimatedOneRepMaxInfoPoints =>
      '1RM ≈ effektiv belastning × (36 / (37 − reps)), för 1–12 repetitioner.\nDetta är en uppskattning från ett avslutat set, inte ett direkt maxtest.\nKroppsviktsövningar och assisterade övningar använder effektiv belastning, inklusive kroppsvikt och assistans.';

  @override
  String get estimatedOneRepMaxInfoDetailsTitle =>
      'Detaljer om Brzyckis formel';

  @override
  String get estimatedOneRepMaxInfoDetails =>
      'Train Libre uppskattar enrepetitionsmaximum (1RM) från effektiv setbelastning med Brzyckis formel: 1RM = effektiv belastning × (36 / (37 − repetitioner)). Set med fler än 12 repetitioner används inte. Detta förblir en uppskattning; individuell teknik och dagsform kan skilja sig från beräkningen.';

  @override
  String get setTimerStart => 'Starta timer';

  @override
  String get setTimerRunning => 'Timer körs';

  @override
  String get setTimerStop => 'Stoppa timer';

  @override
  String get aiScanLogsTitle => 'AI-måltidsskanningsloggar';

  @override
  String get aiScanLogsPrivacy =>
      'Lagras endast på denna enhet. Inga måltidstexter, foton eller nycklar. Upp till 20 skanningar.';

  @override
  String get aiScanLogsEmpty => 'Inga AI-måltidsskanningar loggade ännu.';

  @override
  String aiScanLogsCount(int count) {
    return '$count skanningar';
  }

  @override
  String get aiScanLogsCopyAll => 'Kopiera alla';

  @override
  String get aiScanLogsClear => 'Rensa loggar';

  @override
  String get aiScanLogsCopy => 'Kopiera logg';

  @override
  String get aiScanLogsCopied => 'Logg kopierad till urklipp';

  @override
  String get aiScanLogsPhotos => 'Foton';

  @override
  String get aiScanLogsFirstPass => 'Första valideringen godkänd';

  @override
  String get aiScanLogsValidations => 'Valideringar valda / totalt';

  @override
  String get aiScanLogsRepairs => 'Automatiska reparationer';

  @override
  String get aiScanLogsHedge => 'Parallell förfrågan';

  @override
  String get aiScanLogsTokens => 'Tokens totalt (in / ut)';

  @override
  String get aiScanLogsUnknown => 'Okänd';

  @override
  String get aiScanLogsCalls => 'Leverantörsförfrågningar';

  @override
  String get aiScanLogsReview => 'Granskningsresultat';

  @override
  String get aiScanLogsCorrections => 'Användarens AI-korrigeringar';

  @override
  String get aiScanLogsTimeline => 'Tidslinje';

  @override
  String get aiScanLogsInputText => 'Text';

  @override
  String get aiScanLogsInputPhoto => 'Foto';

  @override
  String get aiScanLogsInputMixed => 'Foto + text';

  @override
  String get aiScanLogsRunning => 'Körs';

  @override
  String get aiScanLogsAccepted => 'Godkänd';

  @override
  String get aiScanLogsNeedsRepair => 'Kräver reparation';

  @override
  String get aiScanLogsFailed => 'Misslyckades';

  @override
  String get aiScanLogsCancelled => 'Avbruten';

  @override
  String get aiScanLogsSavedUnchanged => 'Sparad oförändrad';

  @override
  String get aiScanLogsSavedEdited => 'Sparad efter redigering';

  @override
  String get aiScanLogsSavedCorrected => 'Sparad efter AI-korrigering';

  @override
  String get aiScanLogsDiscarded => 'Kasserad';

  @override
  String get aiScanLogsStageRequested => 'Skanning startad';

  @override
  String get aiScanLogsStagePrepared => 'Förberedelse klar';

  @override
  String get aiScanLogsStagePrimary => 'Första AI-förfrågan startad';

  @override
  String get aiScanLogsStageHedge => 'Parallell AI-förfrågan startad';

  @override
  String get aiScanLogsStageProvider => 'AI-svar mottaget';

  @override
  String get aiScanLogsStageValidation => 'Lokal validering klar';

  @override
  String get aiScanLogsStageRepairStart => 'AI-reparation startad';

  @override
  String get aiScanLogsStageRepairEnd => 'AI-reparationssvar mottaget';

  @override
  String get aiScanLogsStageReview => 'Granskning synlig';

  @override
  String get aiScanLogsStagePreliminaryNutrition =>
      'Första näringsuppskattning klar';

  @override
  String get aiScanLogsStageReviewReady => 'Granskning redo att sparas';

  @override
  String get aiScanLogsStageCorrectionStart => 'Användarkorrigering startad';

  @override
  String get aiScanLogsStageCorrectionEnd => 'Användarkorrigering klar';

  @override
  String get aiScanLogsClearConfirm =>
      'Radera alla lokalt sparade AI-skanningsloggar?';

  @override
  String get aiScanLogsStageSelected => 'Kandidat vald';

  @override
  String get aiScanLogsCandidatePrimary => 'Första förfrågan';

  @override
  String get aiScanLogsCandidateHedge => 'Parallell förfrågan';

  @override
  String get aiScanLogsScore => 'Poäng';

  @override
  String get aiScanLogsIssueSemantic => 'Katalogval';

  @override
  String get aiScanLogsIssueCatalog => 'Katalogträff';

  @override
  String get aiScanLogsIssueQuantity => 'Mängd';

  @override
  String get aiScanLogsIssueNutrition => 'Näringsankare';

  @override
  String get aiScanLogsIssuePreparation => 'Tillagningsform';

  @override
  String get aiScanLogsIssueConfidence => 'Säkerhet';

  @override
  String get aiScanLogsIssueOther => 'Annan validering';

  @override
  String get aiScanLogsStageUsage => 'Leverantörsanvändning rapporterad';

  @override
  String get aiScanLogsCall => 'Anrop';

  @override
  String get blsModificationsDetail =>
      'Tillägg från Train Libre: översättningar, sökalias och kategorier.';

  @override
  String get nutritionCatalogBls => 'Baslivsmedelskatalog (BLS)';

  @override
  String get blsCatalogManagementDescription =>
      'Hämta och uppdatera offlinekatalogen BLS 4.0 med råvaror (25,6 MB).';

  @override
  String get blsCatalogRefresh => 'Sök efter kataloguppdateringar';

  @override
  String get blsCatalogUpdated => 'BLS-katalogen uppdaterades.';

  @override
  String get blsCatalogCurrent => 'BLS-katalogen är uppdaterad.';

  @override
  String get blsCatalogRefreshFailed =>
      'Kunde inte uppdatera BLS-katalogen. Försök igen senare.';

  @override
  String get blsCompleteNutrientProfile => 'Fullständig näringsprofil (BLS)';

  @override
  String blsNutrientCount(int count) {
    return '$count näringsvärden per 100 g';
  }

  @override
  String get blsNutrientsUnavailable =>
      'Näringsdetaljer är inte tillgängliga förrän BLS-katalogen har installerats.';

  @override
  String get blsNutrientDetails => 'Detaljer';

  @override
  String get blsNutrientOrigin => 'Mätning eller beräkning';

  @override
  String get blsNutrientReference => 'Referens';

  @override
  String get blsFoodSourceLabel => 'Källa och licens';

  @override
  String get blsFoodSource =>
      'Bundeslebensmittelschlüssel (BLS) 4.0 — Max Rubner-Institut';

  @override
  String get blsFoodLicense => 'BLS-data: CC BY 4.0';

  @override
  String get blsFoodModifications =>
      'Översättningar och kategorier från Train Libre';

  @override
  String get developerAiOverlayDemoTitle => 'AI-överlägg';

  @override
  String get developerAiOverlayDemoSubtitle =>
      'Scrollningsbar UI-förhandsvisning med exempelkort';

  @override
  String get aiOverlayDemoGlobalEnabledTitle =>
      'Visa AI-assistent i hela appen';

  @override
  String get aiOverlayDemoGlobalEnabledSubtitle =>
      'Visa det flytande AI-molnet på varje skärm.';

  @override
  String get aiOverlayDemoScreenTitle => 'AI-överlägg · UI-demo';

  @override
  String get aiOverlayDemoIntroTitle => 'En förhandsvisning av assistenten';

  @override
  String get aiOverlayDemoIntroBody =>
      'Scrolla igenom exempelinnehåll i appens stil och prova åtkomstförhandsvisningen.';

  @override
  String get aiOverlayDemoPreviewNote =>
      'Endast exempeldata. Inga AI-anrop och ingen åtkomst till riktiga tränings- eller kostdata.';

  @override
  String get aiOverlayDemoTodaySection => 'Din dag';

  @override
  String get aiOverlayDemoNutritionSection => 'Kost';

  @override
  String get aiOverlayDemoActivitySection => 'Aktivitet';

  @override
  String get aiOverlayDemoWorkoutTitle => 'Styrketräning';

  @override
  String get aiOverlayDemoWorkoutSubtitle => 'Överkropp A · för 2 timmar sedan';

  @override
  String get aiOverlayDemoWorkoutMeta => '47 min · 6 övningar · 12 set';

  @override
  String get aiOverlayDemoExerciseOne => 'Bänkpress';

  @override
  String get aiOverlayDemoExerciseTwo => 'Sittande kabelrodd';

  @override
  String get aiOverlayDemoStepsValue => '7 842 av 10 000 steg';

  @override
  String get aiOverlayDemoWaterValue => '1,6 av 2,5 l';

  @override
  String get aiOverlayDemoAssistantSection => 'Åtgärd med godkännande';

  @override
  String get aiOverlayNewChat => 'Ny chatt';

  @override
  String get aiOverlayChatHistory => 'Chatthistorik';

  @override
  String get aiOverlayAutoApprove => 'Godkänn dataförfrågningar automatiskt';

  @override
  String get aiOverlayDemoAssistantMessage =>
      'Du tränade tre gånger den här veckan. Vill du att jag jämför din träningsbelastning?';

  @override
  String get aiOverlayDemoRequestLabel => 'Data som behövs';

  @override
  String get aiOverlayDemoScope => 'Träningspass från de senaste 7 dagarna';

  @override
  String get aiOverlayDemoScopeDetails => 'Passlängd och volym';

  @override
  String get aiOverlayDemoPurpose => 'Syfte: jämföra träningsbelastning';

  @override
  String get aiOverlayDemoDeny => 'Neka';

  @override
  String get aiOverlayDemoAllowOnce => 'Tillåt en gång';

  @override
  String get aiOverlayDemoApprovedFeedback =>
      'Godkännande simulerades i denna demo.';

  @override
  String get aiOverlayDemoDeniedFeedback => 'Förfrågan nekades i denna demo.';

  @override
  String get aiOverlayDemoCloudHint =>
      'Dra horisontellt för att flytta molnet. Positionen sparas.';

  @override
  String get aiOverlayDemoAssistantHint => 'Öppna AI-assistent';

  @override
  String get aiOverlayDemoColorSectionTitle => 'Svart och vitt';

  @override
  String get aiOverlayDemoColorWhite => 'Vitt';

  @override
  String get aiOverlayDemoColorBlack => 'Svart';

  @override
  String get aiOverlayDemoLivelinessTitle => 'Molnets livlighet';

  @override
  String get aiOverlayDemoLivelinessDescription =>
      'Styr rörelsen hos det utökade AI-molnet.';

  @override
  String get aiOverlayDemoSafeSpaceTitle => 'Visa punkter för säkert område';

  @override
  String get aiOverlayDemoSafeSpaceSubtitle =>
      'Visa hörnen som används för att ändra områdets storlek';

  @override
  String get aiOverlayDemoFullscreenTitle => 'Öppna direkt i helskärm';

  @override
  String get aiOverlayDemoFullscreenSubtitle =>
      'Hoppa över mellanvyn när molnet öppnas';

  @override
  String get developerNutritionLabSubtitle =>
      'Granska kostlogik och adaptiva rekommendationer';

  @override
  String get appleFoundationReadyTitle => 'Tillgänglig på den här enheten';

  @override
  String get appleFoundationEnableTitle => 'Aktivera i iOS Inställningar';

  @override
  String get appleFoundationNoTransferSubtitle =>
      'Ingen dataöverföring och inga API-kostnader.';

  @override
  String get telemetryDeleteSuccess =>
      'Återställning av telemetri försöktes. Radering på servern har inte bekräftats.';

  @override
  String aiAssistantAskModelHint(String model) {
    return 'Fråga $model';
  }

  @override
  String get aiStarterCheckNutritionTitle => 'Kontrollera dagens kost';

  @override
  String get aiStarterCheckNutritionPrompt =>
      'Hur ser min kost- och makrosummering ut för i dag? Visa mina intagna kalorier, protein, kolhydrater och fett jämfört med mina dagliga mål och vad som återstår.';

  @override
  String get aiStarterCheckRecoveryTitle => 'Kontrollera återhämtningsstatus';

  @override
  String get aiStarterCheckRecoveryPrompt =>
      'Vad är min nuvarande återhämtningsstatus? Vilka muskelgrupper är helt återhämtade och vilka muskler behöver fortfarande vila före nästa träningspass?';

  @override
  String get aiStarterSuggestMealTitle =>
      'Föreslå måltid utifrån återstående makron';

  @override
  String get aiStarterSuggestMealPrompt =>
      'Kontrollera min matdagbok för i dag och mina återstående makron: Vilka måltider har jag redan loggat i dag och vad kan jag äta till nästa måltid för att bäst nå mina återstående kalori- och näringsmål?';

  @override
  String get aiAssistantThinking => 'Tänker…';

  @override
  String get aiAssistantProcessingData => 'Analyserar godkända data…';

  @override
  String get macroEntryButton => 'Makron';

  @override
  String get macroEntryTitle => 'Logga makron';

  @override
  String get macroEntryName => 'Namn (valfritt)';

  @override
  String get macroEntryAmount => 'Mängd (valfritt)';

  @override
  String get macroEntryAmountTotalHint =>
      'Lämna tomt för att ange värden för hela posten.';

  @override
  String get macroEntryAmountPer100GramHint =>
      'Med angiven mängd gäller näringsvärdena per 100 g.';

  @override
  String get macroEntryAmountPer100MlHint =>
      'Med angiven mängd gäller näringsvärdena per 100 ml.';

  @override
  String get macroEntryCalculate => 'Beräkna automatiskt';

  @override
  String get macroEntryInvalidValues =>
      'Dessa värden ger inget giltigt makrovärde.';

  @override
  String get macroEntryLogAsFluid => 'Logga även som dryck';

  @override
  String get macroEntryFluidAmountRequired =>
      'Ange en mängd i ml för att logga en dryck.';

  @override
  String get macroEntryExtraNutrients => 'Lägg till fler näringsämnen';

  @override
  String get macroEntrySugar => 'Socker';

  @override
  String get macroEntryFiber => 'Fibrer';

  @override
  String get macroEntrySalt => 'Salt';

  @override
  String get macroEntryCaffeine => 'Koffein';

  @override
  String get macroEntryPer100 => 'Per 100';

  @override
  String get macroEntryPortion => 'Portion';

  @override
  String get macroEntrySaved => 'Makron loggade.';

  @override
  String get macroEntryDefaultName => 'Makropost';

  @override
  String get macroEntryDetailTitle => 'Näringsvärden';

  @override
  String get macroEntryFillThreeValues =>
      'Ange exakt tre av de fyra makrovärdena.';

  @override
  String get macroEntryDeleteConfirm =>
      'Denna dryck är kopplad till en makropost. Om du tar bort den tas även makroposten bort.';

  @override
  String get recoveryMixedReadyZoneTitle => 'Blandat / Redo';

  @override
  String get feedbackReportDirectRequiresTelemetry =>
      'Direktsändning kräver att pseudonymiserad användningsstatistik är aktiverad. Aktivera den i Inställningar eller använd e-post eller delning i stället.';

  @override
  String get feedbackReportDirectSent =>
      'PostHog har tagit emot rapporten. Tack!';

  @override
  String get feedbackReportConfirmTitle => 'Skicka diagnosrapport?';

  @override
  String get feedbackReportConfirmBody =>
      'Hela förhandsgranskningen kan innehålla personuppgifter och hälsodata. Med ditt samtycke skickas den via PostHog till utvecklaren för att undersöka problemet. Granska innehållet och undvik namn, adresser, kontaktuppgifter och andra personuppgifter i din anteckning. Det är frivilligt att skicka.';

  @override
  String get feedbackReportConfirmSend => 'Jag samtycker och skickar';

  @override
  String get feedbackReportDirectFailed =>
      'Mottagandet kunde inte bekräftas. Rapporten finns kvar. Kontrollera anslutningen eller använd kopiera, spara, dela eller e-post. Mycket stora rapporter kan inte skickas direkt.';

  @override
  String get feedbackReportPolicyDisclosure =>
      'En diagnosrapport kan frivilligt skickas i sin helhet till utvecklaren via PostHog, endast efter uttrycklig bekräftelse vid varje sändning. Förhandsgranskningen, inklusive en valfri anteckning, kan innehålla personuppgifter och hälsodata och används för att undersöka problem. Du kan granska det valda innehållet eller avbryta före sändning.';

  @override
  String get feedbackReportDirectSend => 'Skicka direkt till utvecklaren';

  @override
  String get aiAssistantUpdateIntroTitle => 'Upptäck AI-chatten';

  @override
  String get aiAssistantUpdateIntroBody =>
      'Fråga om träning och kost eller förbered utkast. Ditt meddelande och dina bilder skickas till modellen när du skickar dem. Åtkomst till lagrade poster kräver godkännande om inte automatiskt godkännande är aktiverat. Mottagaren kan ändras vid reservväxling.';

  @override
  String get aiAssistantUpdateIntroDemoLabel => 'Exempelchatt';

  @override
  String get aiAssistantUpdateIntroExampleQuestion =>
      'Vad kan den nya AI-chatten göra i Train Libre?';

  @override
  String get aiAssistantUpdateIntroExampleAnswer =>
      'Assistenten kan förbereda rutiner, planer och recept som utkast. Granska förslag och måltidsposter innan du tillämpar eller sparar dem.';

  @override
  String get aiAssistantUpdateIntroAiEnabled => 'Aktivera AI-funktioner';

  @override
  String get aiAssistantUpdateIntroAiEnabledHint =>
      'Styr AI-chatten och övriga AI-funktioner.';

  @override
  String get aiAssistantUpdateIntroLauncherEnabled =>
      'Visa den flytande AI-chatten';

  @override
  String get aiAssistantUpdateIntroLauncherEnabledHint =>
      'Visa eller dölj chattmolnet. Du kan fortfarande öppna chatten från Lägg till-menyn.';

  @override
  String get aiAssistantIntroAboutRow => 'Prova AI-chatten';

  @override
  String get aiAssistantIntroAboutRowSubtitle =>
      'Öppna förhandsvisningen av den nya AI-chatten igen när som helst.';

  @override
  String get aiFailureTitle => 'Analysen misslyckades';

  @override
  String get aiFailureEmptyTitle => 'Inga livsmedel kändes igen';

  @override
  String get aiFailureTimeoutTitle => 'Förfrågan tog för lång tid';

  @override
  String get aiFailureUnavailableTitle => 'AI inte tillgänglig';

  @override
  String get aiFailureNetworkTitle => 'Anslutningen misslyckades';

  @override
  String get aiFailureSetupTitle => 'AI-konfiguration krävs';

  @override
  String get aiFailureRateTitle => 'Gränsen för förfrågningar nådd';

  @override
  String get aiFailureGenericBody =>
      'AI-svaret kunde inte bearbetas. Försök igen eller välj en annan modell.';

  @override
  String get aiFailureEmptyBody =>
      'Inga livsmedel returnerades. Bilden eller beskrivningen kanske inte visar maten tydligt, eller så gjorde modellen ett misstag.';

  @override
  String get aiFailureTimeoutBody =>
      'Den inställda väntetiden har nåtts. Öka den i AI-inställningarna eller prova en annan modell.';

  @override
  String get aiFailureNetworkBody =>
      'Det gick inte att nå AI-leverantören. Kontrollera din anslutning eller server.';

  @override
  String get aiFailureSetupBody =>
      'Kontrollera din AI-leverantör och dina inloggningsuppgifter i AI-inställningarna.';

  @override
  String get aiFailureRateBody => 'Vänta en stund och försök igen.';

  @override
  String get aiFailureUnavailableBody =>
      'Kontrollera om Apple Intelligence är aktiverat och tillgängligt, eller välj en annan leverantör.';

  @override
  String get aiFailureAppleHint =>
      'Apple Intelligence känner kanske inte igen måltider eller deras detaljer tillförlitligt. En annan AI-modell kan ge ett bättre resultat.';

  @override
  String get aiFailureEdit => 'Redigera inmatning';

  @override
  String get aiFailureSettings => 'Öppna AI-inställningar';

  @override
  String get aiFailureSlowHint =>
      'Detta kan ta lite längre tid beroende på enhet och modell.';

  @override
  String get aiFailureUnsupportedImage =>
      'Apple Intelligence kan inte använda foton på denna enhet eller iOS-version. Beskriv måltiden i text eller välj en annan leverantör.';

  @override
  String get aiFailureAppleTimeoutBody =>
      'Den inställda väntetiden har nåtts. Öka den i AI-inställningarna eller välj en annan leverantör.';

  @override
  String get glassCustomizationTitle => 'Glasutseende';

  @override
  String get glassTint => 'Glastoning';

  @override
  String get glassTintClear => 'Klart';

  @override
  String get glassTintTinted => 'Tonat';

  @override
  String get glassBlur => 'Oskärpa';

  @override
  String get glassBlurOff => 'Av';

  @override
  String get glassOpacity => 'Opacitet';

  @override
  String get glassOpacityClear => '0 % (Klart)';

  @override
  String get glassReset => 'Återställ';

  @override
  String get glassCustomizationDescription =>
      'Justera glasutseendet från klart till tonat.';

  @override
  String get sessionMusclesTitle => 'Vad detta pass tränar';

  @override
  String get sessionMusclesWorked => 'Redan tränade';

  @override
  String get sessionMusclesRemaining => 'Återstår';

  @override
  String get discardWorkoutAction => 'Kassera träningspass';

  @override
  String get sleepDashboardScore => 'Sömnpoäng';

  @override
  String get sleepDashboardGoal => 'Sömnmål';

  @override
  String get sleepDashboardGoalEight => '8 h mål';

  @override
  String sleepDashboardSevenDays(int count) {
    return 'Senaste $count dagarna';
  }

  @override
  String get sleepDashboardRecordedNights => 'Registrerade nätter';

  @override
  String get sleepDashboardStageEstimate => 'Sömnstadier är uppskattningar.';

  @override
  String get sleepDashboardStageHint =>
      'Tryck på diagrammet för att granska ett stadium.';

  @override
  String get sleepDashboardEfficiency => 'Effektivitet';

  @override
  String get sleepDashboardStart => 'Start';

  @override
  String get sleepDashboardEnd => 'Slut';

  @override
  String get sleepDashboardEmpty => 'Inga sömndata för denna dag.';

  @override
  String get sleepDashboardNightHeartRate => 'Puls under sömn';

  @override
  String get sleepDashboardNightHrv => 'HRV under sömn';

  @override
  String get sleepDashboardSamples => 'Tillgängliga mätningar';

  @override
  String get sleepDashboardContributors => 'Delbidrag till poängen';

  @override
  String get sleepDashboardInsufficient => 'Otillräckliga data';

  @override
  String get sleepDashboardAsleep => 'Sovtid';

  @override
  String get hrvTitle => 'Hjärtfrekvensvariabilitet';

  @override
  String get hrvUnavailable => 'Inga HRV-data tillgängliga';

  @override
  String get hrvMethodNote =>
      'Medelvärde av tillgängliga SDNN-mätningar från Apple Health i millisekunder.';

  @override
  String get hrvNoData => 'Inga HRV-data tillgängliga';

  @override
  String get sleepDashboardDebtNote =>
      'Endast observerade nätter; inte ett fysiologiskt mått på sömnskuld.';

  @override
  String get sleepDashboardEstimate => 'Uppskattning · begränsade data';

  @override
  String get sleepDashboardDurationCap => 'Längden begränsar poängen';

  @override
  String get sleepDashboardHrvError => 'Kunde inte läsa in HRV-mätningar.';

  @override
  String get pulseSettingsEnableSubtitleIos =>
      'Läser puls, vilopuls och HRV från Apple Health när pulsanalys är aktiverad.';

  @override
  String get pulseSettingsPermissionSubtitleIos =>
      'Tillåt åtkomst till puls, vilopuls och HRV i Apple Health.';

  @override
  String get pulseHealthStatusIos =>
      'Apple Health visar inte om läsbehörighet har getts. Kontrollera åtkomsten i Hälsa om värden saknas.';

  @override
  String get sleepDashboardTonightDelta => 'Inatt jämfört med mål';

  @override
  String get sleepDashboardMinimum => 'Minimum';

  @override
  String get sleepDashboardAverage => 'Medel';

  @override
  String get sleepDashboardPersonalBaseline =>
      'Personlig baslinje (föregående 30 dagar)';

  @override
  String get sleepDashboardBaselineUnavailable =>
      'Inte tillräckligt många jämförbara nätter för en baslinje';

  @override
  String get hrvQueryFailed => 'Kunde inte läsa in HRV. Försök igen.';

  @override
  String get statisticsOverviewTitle => 'Översikt';

  @override
  String get statisticsOverviewWorkouts => 'Träningspass';

  @override
  String get statisticsOverviewAllTime => 'Totalt';

  @override
  String get statisticsOverview30Days => 'Senaste 30 dagarna';

  @override
  String get statisticsOverviewWeightChange => 'Viktförändring';

  @override
  String get statisticsOverviewVolume => 'Volym';

  @override
  String get statisticsOverviewSets => 'set';

  @override
  String get statisticsOverviewCalories => 'Kalorier / dag';

  @override
  String get statisticsOverviewProtein => 'Protein / dag';

  @override
  String get statisticsOverviewTrackedDays => '30 dagar · loggade dagar';

  @override
  String statisticsOverviewSince(String date) {
    return 'Sedan $date';
  }

  @override
  String get statisticsEmptySteps =>
      'Inga steg registrerade de senaste 7 dagarna.';

  @override
  String get statisticsEmptySleep =>
      'Ingen sömn registrerad de senaste 7 dagarna.';

  @override
  String get statisticsEmptyPulse =>
      'Inga pulsdata registrerade de senaste 7 dagarna.';

  @override
  String get statisticsEmptyTraining =>
      'Slutför ett träningspass för att se din träningsrytm.';

  @override
  String get statisticsEmptyRecords =>
      'Inga nya personbästa de senaste 30 dagarna.';

  @override
  String get statisticsEmptyMuscles =>
      'Slutför styrkeset för att se dina muskelgrupper.';

  @override
  String get statisticsEmptyBody =>
      'Logga vikt eller kost för att se dina trender.';

  @override
  String get statisticsEmptyNutrition =>
      'Ingen kost loggad de senaste 7 dagarna.';

  @override
  String get analyticsDailyBreakdown => 'Daglig fördelning';

  @override
  String get analyticsCarbsShort => 'Kolh.';

  @override
  String get analyticsCalorieTargetLine => 'Kalorimål';

  @override
  String get analyticsWeightSlopePerWeek => 'Vikttakt';

  @override
  String analyticsSlopePerWeekUnit(String value, String unit) {
    return '$value $unit/v.';
  }

  @override
  String analyticsThisWeekSummary(int count) {
    return 'Denna vecka: $count';
  }

  @override
  String analyticsTrainingDaysCompact(String days) {
    return 'Aktiva dagar: $days/v.';
  }

  @override
  String get analyticsAtLeast2PerWeekCompact => '≥ 2 pass / v.';

  @override
  String get analyticsConsecutiveWeeks => 'Veckor i rad';

  @override
  String get analyticsSelectWorkout => 'Välj träningspass';

  @override
  String get analyticsNoWorkoutsOnDay => 'Inga träningspass denna dag';

  @override
  String get analyticsPrImprovementsWindowHint =>
      'Förbättring jämfört med tidigare personbästa';

  @override
  String get analyticsAllTimeBadge => 'Hela tiden';

  @override
  String get stepsModuleGoalProgress => 'Måluppfyllnad';

  @override
  String get analyticsWaterTargetLabel => 'Dagligt mål';

  @override
  String get analyticsWaterLoggedDays => 'Loggade dagar';

  @override
  String get statisticsOverviewTotalWorkouts => 'Totalt antal pass';

  @override
  String get statisticsOverviewWorkouts30d => 'Pass (30d)';

  @override
  String sleepHubNightsLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count loggade nätter',
      one: '1 loggad natt',
    );
    return '$_temp0';
  }

  @override
  String statisticsMicronutrientsHubSummary(int days, int count) {
    return '$days loggade dagar · $count näringsämnen';
  }

  @override
  String get statisticsResetDefaults => 'Återställ standard';

  @override
  String statisticsBestPerformancesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nya PB',
      one: '1 nytt PB',
      zero: 'Inga nya PB',
    );
    return '$_temp0';
  }

  @override
  String get diaryNutritionDayOptions => 'Alternativ för kostdag';

  @override
  String get diaryMarkNutritionDayIncomplete => 'Markera som ofullständig';

  @override
  String get diaryIncludeNutritionDay => 'Inkludera i statistik igen';

  @override
  String get diaryIncompleteDayTitle => 'Ofullständig dag';

  @override
  String get diaryIncompleteDayDetail => 'Utesluten ur koststatistiken';

  @override
  String get diaryNutritionDayIncompleteStatus =>
      'Ofullständig · Utesluten ur koststatistiken';

  @override
  String nutritionStatisticsDayCoverage(int included, int incomplete) {
    String _temp0 = intl.Intl.pluralLogic(
      included,
      locale: localeName,
      other: '$included dagar analyserade',
      one: '1 dag analyserad',
    );
    return '$_temp0 · $incomplete ofullständiga';
  }

  @override
  String get rpeEffortTitle => 'Upplevd ansträngning';

  @override
  String get rpeQuestion => 'Hur tungt var detta set?';

  @override
  String get rpeNoReps => 'Inga repetitioner kvar';

  @override
  String rpeRepsLeft(Object count) {
    return 'Ungefär $count repetitioner kvar';
  }

  @override
  String get rpeFourPlus => '4 eller fler repetitioner kvar';

  @override
  String get rpeClear => 'Rensa';

  @override
  String get rpeSave => 'Spara';

  @override
  String get rpeHelpTitle => 'Vad är RPE?';

  @override
  String get rpeHelpBody =>
      'RPE beskriver hur tungt ett set kändes. Uppskatta hur många repetitioner du fortfarande hade kunnat göra.';

  @override
  String get rpeInvalid => 'Ange ett RPE från 6 till 10 i steg om 0,5.';

  @override
  String get rpeMaximumEffort => 'Maximal ansträngning';

  @override
  String get rpeHardEffort => 'Tungt';

  @override
  String get rpeModerateEffort => 'Måttligt';

  @override
  String get wbTitle => 'Välbefinnande';

  @override
  String get wbAdd => 'Lägg till post';

  @override
  String get wbEdit => 'Redigera post';

  @override
  String get wbSave => 'Spara';

  @override
  String get wbDelete => 'Ta bort';

  @override
  String get wbKind => 'Vad vill du registrera?';

  @override
  String get wbComplaint => 'Besvär';

  @override
  String get wbBowel => 'Tarmtömning';

  @override
  String get wbAppetite => 'Hunger & mättnad';

  @override
  String get wbEnergy => 'Energi';

  @override
  String get wbSleep => 'Sömnkänsla';

  @override
  String get wbSymptom => 'Vilket besvär?';

  @override
  String get wbCustom => 'Eget besvär';

  @override
  String get wbMore => 'Fler besvär';

  @override
  String get wbStrength => 'Svårighetsgrad';

  @override
  String get wbUnknown => 'Ej angivet';

  @override
  String get wbMild => 'Lätt';

  @override
  String get wbModerate => 'Måttlig';

  @override
  String get wbSevere => 'Kraftig';

  @override
  String get wbStart => 'Start';

  @override
  String get wbStatus => 'Status';

  @override
  String get wbOngoing => 'Pågår fortfarande';

  @override
  String get wbEnded => 'Avslutad';

  @override
  String get wbDetails => 'Fler uppgifter';

  @override
  String get wbNote => 'Anteckning';

  @override
  String get wbDuration => 'Varaktighet i minuter';

  @override
  String get wbEnd => 'Slut';

  @override
  String get wbConsistency => 'Konsistens';

  @override
  String get wbUrgent => 'Brådskande';

  @override
  String get wbStraining => 'Krystning';

  @override
  String get wbExact => 'Exakt';

  @override
  String get wbApproximate => 'Ungefärlig';

  @override
  String get wbPartOfDay => 'Tid på dygnet';

  @override
  String get wbDateOnly => 'Endast datum';

  @override
  String get wbMorning => 'Morgon';

  @override
  String get wbNoon => 'Mitt på dagen';

  @override
  String get wbAfternoon => 'Eftermiddag';

  @override
  String get wbEvening => 'Kväll';

  @override
  String get wbNight => 'Natt';

  @override
  String get wbHunger => 'Hunger';

  @override
  String get wbFullness => 'Mättnad';

  @override
  String get wbNoHunger => 'Ingen hunger';

  @override
  String get wbLittle => 'Låg';

  @override
  String get wbHigh => 'Hög';

  @override
  String get wbVeryHigh => 'Mycket hög';

  @override
  String get wbVeryLow => 'Mycket låg';

  @override
  String get wbNotRested => 'Inte utvilad';

  @override
  String get wbSlightlyRested => 'Lite utvilad';

  @override
  String get wbPartlyRested => 'Delvis utvilad';

  @override
  String get wbWellRested => 'Väl utvilad';

  @override
  String get wbVeryRested => 'Mycket utvilad';

  @override
  String get wbHard => 'Hård';

  @override
  String get wbFormed => 'Formad';

  @override
  String get wbSoft => 'Mjuk';

  @override
  String get wbLiquid => 'Flytande';

  @override
  String get wbBloating => 'Uppblåsthet';

  @override
  String get wbAbdominalPain => 'Magsmärta';

  @override
  String get wbDiscomfort => 'Mättnadsobehag';

  @override
  String get wbNausea => 'Illamående';

  @override
  String get wbHeartburn => 'Halsbränna';

  @override
  String get wbDiarrhea => 'Diarré';

  @override
  String get wbConstipation => 'Förstoppning';

  @override
  String get wbHeadache => 'Huvudvärk';

  @override
  String get wbError => 'Kunde inte spara posten';

  @override
  String get wbRequired => 'Välj ett värde';

  @override
  String get wbInvalidEnd => 'Slutet måste ligga efter starten';

  @override
  String get wellbeingTitle => 'Välbefinnande';

  @override
  String get wellbeingActiveTitle => 'Pågående besvär';

  @override
  String get wellbeingAdd => 'Lägg till post';

  @override
  String get wellbeingHistory => 'Visa historik';

  @override
  String get wellbeingEmpty => 'Inga poster';

  @override
  String get wellbeingOngoing => 'Pågår fortfarande';

  @override
  String get wellbeingEnded => 'Avslutad';

  @override
  String get wellbeingEndNow => 'Avsluta nu';

  @override
  String get wellbeingUndo => 'Ångra';

  @override
  String get wellbeingEdit => 'Redigera';

  @override
  String get wellbeingAll => 'Alla';

  @override
  String get wellbeingPeriod => 'Period';

  @override
  String get wellbeingType => 'Posttyp';

  @override
  String get wellbeingAllTime => 'Hela tiden';

  @override
  String get wellbeingNoResults => 'Inga poster för detta urval';

  @override
  String wellbeingSince(String date) {
    return 'Sedan $date';
  }

  @override
  String wellbeingFinishSuccess(String name) {
    return '$name avslutad';
  }

  @override
  String get wellbeingLoadError =>
      'Kunde inte läsa in poster för välbefinnande.';

  @override
  String get wellbeingSaveError => 'Kunde inte spara posten';

  @override
  String get wellbeingDelete => 'Ta bort';

  @override
  String get wbSleepAlreadyExists =>
      'Det finns redan en post för sömnkänsla för denna dag. Redigera den befintliga posten.';

  @override
  String get wbEditConflict => 'Denna post har ändrats. Öppna den igen.';

  @override
  String get wbFutureDate => 'Välj en tidpunkt i det förflutna eller just nu.';

  @override
  String get wbLogTitle => 'Logga välbefinnande';

  @override
  String get wbNow => 'Nu';

  @override
  String get wbTime => 'Tid';

  @override
  String get wbWholeDay => 'Hela dagen';

  @override
  String get wbQuestionHunger => 'Hur hungrig är du?';

  @override
  String get wbQuestionSatiety => 'Hur mätt känner du dig?';

  @override
  String get wbQuestionEnergy => 'Hur är din energi?';

  @override
  String get wbQuestionSleep => 'Hur utvilad vaknade du?';

  @override
  String get wbSelectRating => 'Välj en nivå';

  @override
  String get wbWhenBowel => 'När var din tarmtömning?';

  @override
  String get wbWhenFeeling => 'När kände du så här?';

  @override
  String get wbWhenSleep => 'När vaknade du?';

  @override
  String get wbTapToChange => 'Tryck för att ändra';

  @override
  String get wbQuestionWhen => 'När började det?';

  @override
  String wbQuestionWhenItem(String name) {
    return 'När började $name?';
  }

  @override
  String get wbQuestionSeverity => 'Hur kraftigt är ditt besvär?';

  @override
  String get wbQuestionStatus => 'Pågår ditt besvär fortfarande?';

  @override
  String get wbQuestionBowel => 'Vilken konsistens hade din tarmtömning?';

  @override
  String get wbQuestionKind => 'Vad vill du registrera om hur du mår?';

  @override
  String get wbRecent => 'Senaste';

  @override
  String get wbSearchSymptom => 'Sök eller ange eget…';

  @override
  String wbCreateSymptom(String name) {
    return '+ Skapa ”$name”';
  }

  @override
  String get wbNone => 'Inga';

  @override
  String get wbAssociatedFeatures => 'Associerade drag';

  @override
  String get wbRating => 'Betyg';

  @override
  String get wbAddNote => 'Lägg till anteckning…';

  @override
  String get wbPartShort => 'Dygnstid';

  @override
  String get wbApply => 'Klar';

  @override
  String get wbApproximateShort => 'ca';

  @override
  String get exerciseDetailTabSummary => 'Sammanfattning';

  @override
  String get exerciseDetailTabHistory => 'Historik';

  @override
  String get exerciseDetailTabHowTo => 'Så gör du';

  @override
  String get repModeReps => 'Repetitioner';

  @override
  String get repModeRange => 'Repetitionsintervall';

  @override
  String get repRangeShortLabel => 'Intervall';

  @override
  String get repRangeSeparator => 'till';

  @override
  String get repRangeInvalidError =>
      'Minsta antal repetitioner får inte överstiga högsta.';

  @override
  String get curatedFilterType => 'Typ';

  @override
  String get curatedDiscover => 'Upptäck mallar';

  @override
  String get curatedPlans => 'Träningsplaner';

  @override
  String get curatedRoutines => 'Rutiner';

  @override
  String curatedBy(String author) {
    return 'Utvald av $author';
  }

  @override
  String get curatedSavePlan => 'Spara plan';

  @override
  String get curatedSaveRoutine => 'Spara rutin';

  @override
  String get curatedOpenPlan => 'Öppna sparad plan';

  @override
  String get curatedOpenRoutine => 'Öppna sparad rutin';

  @override
  String get curatedPlanSaved => 'Sparad bland dina träningsplaner.';

  @override
  String get curatedRoutineSaved => 'Sparad bland dina rutiner.';

  @override
  String get curatedSaveError => 'Mallen kunde inte sparas. Försök igen.';

  @override
  String get curatedEmpty => 'Inga mallar tillgängliga.';

  @override
  String get curatedCopySaved => 'Kopia sparad';

  @override
  String get curatedSaveAnother => 'Spara en kopia till';

  @override
  String get curatedPlanInactive =>
      'Planen sparas som inaktiv. Du kan redigera och aktivera den bland dina planer.';

  @override
  String get curatedEquipment => 'Utrustning';

  @override
  String get curatedSource => 'Källa';

  @override
  String get curatedSchedule => 'Schema';

  @override
  String get curatedExercises => 'Övningar';

  @override
  String get curatedUpdateAvailable =>
      'En ny utgåva finns tillgänglig. Du kan spara den som en ny kopia.';

  @override
  String get curatedActivatePlanTitle => 'Aktivera träningsplan?';

  @override
  String get curatedActivatePlanBody =>
      'Planen har sparats. Vill du ställa in den som din aktiva träningsplan nu?';

  @override
  String curatedActivatePlanReplaceBody(String planName) {
    return 'Planen har sparats. Om du aktiverar den nu pausas din nuvarande plan ”$planName”.';
  }

  @override
  String get curatedActivateNow => 'Aktivera nu';

  @override
  String get curatedNotNow => 'Inte nu';

  @override
  String get curatedPlanActivated => 'Träningsplanen har aktiverats.';

  @override
  String get workoutMyRoutines => 'Mina rutiner';

  @override
  String get workoutNewFolder => 'Ny mapp';

  @override
  String get workoutCreateFolderTitle => 'Skapa ny mapp';

  @override
  String get workoutRenameFolderTitle => 'Byt namn på mapp';

  @override
  String get workoutNewFolderHint => 'Ny mapp';

  @override
  String get workoutFolderNameExists =>
      'En mapp med det här namnet finns redan.';

  @override
  String get workoutFolderAddRoutine => 'Lägg till rutin';

  @override
  String get workoutRenameFolder => 'Byt namn på mapp';

  @override
  String get workoutDeleteFolder => 'Ta bort mapp';

  @override
  String get workoutDeleteFolderTitle => 'Ta bort mapp';

  @override
  String get workoutDeleteFolderConfirmContent =>
      'Om du tar bort den här mappen flyttas alla rutiner till \"Mina rutiner\".';

  @override
  String get suppSchedule => 'Schema';

  @override
  String get suppScheduleDaily => 'Varje dag';

  @override
  String get suppScheduleWeekdays => 'Valda veckodagar';

  @override
  String get suppScheduleInterval => 'Var N:e dag';

  @override
  String get suppScheduleAsNeeded => 'Vid behov';

  @override
  String get suppScheduleEveryDays => 'Upprepa var (dagar)';

  @override
  String get suppScheduleStartDate => 'Startdatum';

  @override
  String get suppScheduleSelectDay => 'Välj minst en veckodag';

  @override
  String get suppSchedulePositiveInteger => 'Ange ett heltal större än noll';

  @override
  String get suppRecommendationUnverified =>
      'Den juridiska statusen eller medicinska lämpligheten har inte kontrollerats för din plats. Ta inte utan medicinsk rådgivning. Ingen automatisk dosrekommendation finns.';

  @override
  String get suppCreatineCalculate => 'Calculate creatine dose (0.1 g/kg)';

  @override
  String get suppCreatineNoWeight =>
      'Please record your body weight in measurements first.';

  @override
  String get suppMedicalAdvice =>
      'Använd ämnet endast efter medicinsk rådgivning och under medicinsk uppföljning. Ingen automatisk dosering finns.';

  @override
  String get suppAdviceUnknown =>
      'Det finns inte tillräcklig information för att klassificera ämnet. Rådgör med vården före användning.';

  @override
  String get suppExtraSettings => 'Ytterligare inställningar';

  @override
  String get suppOverviewGoal => 'Dagsmål';

  @override
  String get suppOverviewLimit => 'Dagsgräns';

  @override
  String get suppRecommendationRegion => 'Select country';

  @override
  String get suppRecommendationRegionHelp =>
      'Which country should the recommendation apply to? Your location is not detected automatically.';

  @override
  String get suppRecommendationAdult => 'I confirm that I am an adult.';

  @override
  String get suppBasisConfirmTitle => 'Confirm quantity basis';

  @override
  String get suppBasisConfirmHelp =>
      'Were your existing amounts and goals recorded on the same basis? Existing values will not be converted. If not, cancel.';

  @override
  String get suppStack => 'Min stack';

  @override
  String get suppAllCatalog => 'Alla kosttillskott';

  @override
  String get suppAddStack => 'Lägg till i stacken';

  @override
  String get suppRemoveConfirm =>
      'Ta bort detta tillskott från din stack? Dina tidigare registreringar behålls.';

  @override
  String get liveReplaceExercise => 'Byt övning';

  @override
  String get checkWeightTitle => 'Kontrollera vikten';

  @override
  String checkWeightMessage(String previous, String current) {
    return 'Tidigare vikt $previous, ny vikt $current. Vill du spara det här värdet?';
  }

  @override
  String get reminderTest => 'Skicka testnotis';

  @override
  String get reminderTestBody => 'Notiser är aktiverade.';

  @override
  String get reminderQuiet => 'Tysta timmar';

  @override
  String get reminderQuietHint =>
      'Hoppa över påminnelser under dessa timmar. Vilotimern är fortfarande aktiv.';

  @override
  String get reminderQuietConflict => 'Infaller under tysta timmar';

  @override
  String get reminderFrom => 'Från';

  @override
  String get reminderUntil => 'Till';

  @override
  String get reminderSpacing => 'Minsta intervall';

  @override
  String reminderMinutes(int count) {
    return '$count min';
  }

  @override
  String get reminderWindowError => 'Kontrollera start- och sluttiden.';

  @override
  String get reminderWater => 'Vattenpåminnelser';

  @override
  String get reminderWaterHint =>
      'Bara om du ligger minst ett glas efter målet för den här tiden.';

  @override
  String get reminderWaterBody => 'Dags för ett glas vatten?';

  @override
  String get reminderFood => 'Kvällspåminnelse';

  @override
  String get reminderFoodHint => 'Bara dagar utan registrerad mat.';

  @override
  String get reminderFoodBody => 'Vill du registrera dagens mat?';

  @override
  String get reminderWeight => 'Morgonvägning';

  @override
  String get reminderWeightHint =>
      'Bara om du inte har registrerat dagens vikt än.';

  @override
  String get reminderWeightBody => 'Vill du registrera din vikt?';

  @override
  String get reminderProtein => 'Proteinkoll på kvällen';

  @override
  String get reminderProteinHint =>
      'Bara om du registrerat mat och ligger långt under ditt proteinmål.';

  @override
  String get reminderProteinBody =>
      'Se hur mycket protein du registrerat i dag.';

  @override
  String get drinkSparkling => 'Kolsyrat';

  @override
  String get drinkTea => 'Te';

  @override
  String get drinkCoffee => 'Kaffe';

  @override
  String get drinkSoda => 'Läsk';

  @override
  String get drinkZero => 'Zero';

  @override
  String get drinkJuice => 'Juice';

  @override
  String get drinkEnergy => 'Energi';

  @override
  String get drinkBeer => 'Öl';

  @override
  String get drinkWine => 'Vin';

  @override
  String get drinkSpirits => 'Sprit';

  @override
  String get drinkCustom => 'Egen';

  @override
  String get drinkAlcohol => 'Alkohol';

  @override
  String get drinkEstimate => 'Uppskattade värden';

  @override
  String drinkLogAmount(String amount) {
    return 'Logga $amount';
  }

  @override
  String get drinkEdit => 'Redigera dryck';

  @override
  String drinkInvalidVolume(String amount) {
    return 'Ange en mängd upp till $amount.';
  }

  @override
  String get aiFailureServerOverloadedTitle =>
      'AI-leverantören är tillfälligt överbelastad';

  @override
  String get aiFailureServerOverloadedBody =>
      'AI-leverantören är för närvarande överbelastad eller otillgänglig. Vänta en stund och försök igen, eller välj en annan modell.';

  @override
  String get aiFailureProviderUnsupportedImage =>
      'Den valda AI-leverantören stöder inte fotoanalys. Beskriv måltiden i text eller välj en annan leverantör.';

  @override
  String get developerInternalDeviceTitle => 'Intern testenhet';

  @override
  String get developerInternalDeviceSubtitle =>
      'Markerar alla telemetrihändelser från den här enheten som interna så att de kan filtreras bort i analyser.';

  @override
  String get feedbackReportDirectAlreadySent => 'Rapport skickad';

  @override
  String get statisticsStrengthTitle => 'Styrka';

  @override
  String get bigThreeActual => 'Lyft';

  @override
  String get bigThreeSquat => 'Knäböj';

  @override
  String get bigThreeBench => 'Bänkpress';

  @override
  String get bigThreeDeadlift => 'Marklyft';

  @override
  String get bigThreePair => 'Vikt per hand (×2)';

  @override
  String get bigThreeInvalid =>
      'Välj en annan övning med vikt och repetitioner.';

  @override
  String get bigThreeInfo =>
      'Dina bästa arbetsset från alla pass. e1RM uppskattar ditt max från 1–12 repetitioner med Brzycki. DOTS använder den senast registrerade kroppsvikten för varje datum. Diagrammet för varje övning visar det bästa setet per träningsdag.';

  @override
  String get bigThreeMissing =>
      'DOTS kräver alla tre lyft, din kroppsvikt och att du valt man eller kvinna i profilen.';

  @override
  String get bigThreeSelection => 'Eget urval';

  @override
  String get bigThreeCustom => 'Eget urval · Jämför bara samma övningar.';

  @override
  String get bigThreeBest => 'Bästa';

  @override
  String get anyChartTitle => 'Any-Chart';

  @override
  String get anyChartCategoryExplore => 'Utforska';

  @override
  String get anyChartEmptyStateHint =>
      'Logga data för de valda mätvärdena för att jämföra dem här.';

  @override
  String get anyChartAddSecondMetric => 'Lägg till 2:a mätvärde';

  @override
  String get anyChartRemoveSecondMetric => 'Visa endast 1 mätvärde';

  @override
  String get anyChartSwapMetrics => 'Byt plats på mätvärden';

  @override
  String get anyChartPrimaryMetric => 'Mätvärde 1';

  @override
  String get anyChartSecondaryMetric => 'Mätvärde 2';

  @override
  String get anyChartSelectMetricTitle => 'Välj mätvärde';

  @override
  String get anyChartSearchMetricsHint => 'Sök mätvärden...';

  @override
  String get anyChartCategoryAll => 'Alla';

  @override
  String get anyChartCategorySleep => 'Sömn';

  @override
  String get anyChartCategoryPulse => 'Puls & HRV';

  @override
  String get anyChartCategoryNutrition => 'Kost';

  @override
  String get anyChartCategoryBody => 'Kropp';

  @override
  String get anyChartCategoryActivity => 'Aktivitet';

  @override
  String get anyChartCategoryTraining => 'Träning';

  @override
  String get anyChartCategoryWellbeing => 'Välbefinnande';

  @override
  String get anyChartCategorySupplements => 'Kosttillskott';

  @override
  String get anyChartCategoryMicronutrients => 'Mikronäringsämnen';

  @override
  String get anyChartOnlyWithData => 'Endast med data';

  @override
  String get anyChartNoMatchingMetrics => 'Inga matchande mätvärden hittades.';

  @override
  String get anyChartProfilesTitle => 'Profiler';

  @override
  String anyChartProfileDefaultName(int number) {
    return 'Profil $number';
  }

  @override
  String get anyChartPresetRecovery => 'Återhämtning';

  @override
  String get anyChartPresetBodyNutrition => 'Kropp & Kost';

  @override
  String get anyChartPresetActivitySleep => 'Aktivitet & Sömn';

  @override
  String get anyChartNewProfile => 'Ny profil';

  @override
  String get anyChartRenameProfile => 'Byt namn på profil';

  @override
  String get anyChartDeleteProfile => 'Ta bort profil';

  @override
  String get anyChartProfileNameHint => 'Profilnamn';

  @override
  String get anyChartResetProfiles => 'Återställ standardprofiler';

  @override
  String get anyChartOptionsTitle => 'Diagramalternativ';

  @override
  String get anyChartTimeline => 'Utveckling';

  @override
  String get anyChartAreaHint => 'Yta färglägger området under linjen.';

  @override
  String get anyChartModeLabel => 'Diagramtyp';

  @override
  String get anyChartModeAuto => 'Auto';

  @override
  String get anyChartModeLine => 'Linje';

  @override
  String get anyChartModeBar => 'Staplar';

  @override
  String get anyChartModeScatter => 'Korrelation';

  @override
  String get anyChartSeriesStyleLabel => 'Visning per mätvärde';

  @override
  String get anyChartStyleArea => 'Yta';

  @override
  String get anyChartSmoothingTitle => 'Jämna ut trend';

  @override
  String get anyChartSmoothingSubtitle =>
      '7-dagars glidande medelvärde eller EWMA-trend';

  @override
  String get anyChartShowPointsTitle => 'Visa datapunkter';

  @override
  String get anyChartLagTitle => 'Förskjut 2:a mätvärde';

  @override
  String anyChartLagSubtitle(String offset) {
    return 'Jämför dag T för mätvärde 1 med dag T$offset för mätvärde 2';
  }

  @override
  String anyChartLagChip(String offset) {
    return 'Förskjutning ${offset}d';
  }

  @override
  String get anyChartSmoothedChip => 'Utjämnad';

  @override
  String get anyChartCorrelationSection => 'Samband';

  @override
  String get anyChartSummarySection => 'Sammanfattning';

  @override
  String anyChartOverlapDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count överlappande dagar',
      one: '1 överlappande dag',
    );
    return '$_temp0';
  }

  @override
  String get anyChartCorrelationInsufficient =>
      'Minst 7 överlappande dagar krävs för att bedöma ett samband.';

  @override
  String get anyChartCorrelationStrongPositive => 'Starkt positivt samband';

  @override
  String get anyChartCorrelationModeratePositive => 'Måttligt positivt samband';

  @override
  String get anyChartCorrelationWeakPositive => 'Svagt positivt samband';

  @override
  String get anyChartCorrelationNeutral => 'Inget tydligt samband';

  @override
  String get anyChartCorrelationWeakNegative => 'Svagt negativt samband';

  @override
  String get anyChartCorrelationModerateNegative => 'Måttligt negativt samband';

  @override
  String get anyChartCorrelationStrongNegative => 'Starkt negativt samband';

  @override
  String anyChartSplitInsight(
    String threshold,
    String metricA,
    String metricB,
    String highValue,
    String lowValue,
  ) {
    return 'När $metricA var minst $threshold var snittet för $metricB $highValue, jämfört med $lowValue under gränsen.';
  }

  @override
  String anyChartIncompleteDaysExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ofullständiga kostdagar exkluderade',
      one: '1 ofullständig kostdag exkluderad',
    );
    return '$_temp0';
  }

  @override
  String get anyChartAvgLabel => 'Genomsnitt';

  @override
  String get anyChartLatestLabel => 'Senaste';

  @override
  String get anyChartRangeLabel => 'Min – Max';

  @override
  String get anyChartTrackedDaysLabel => 'Loggade dagar';

  @override
  String get anyChartScatterNeedsTwoMetrics =>
      'Välj ett andra mätvärde för att visa korrelationsdiagrammet.';

  @override
  String get anyChartScatterInsufficientPoints =>
      'Minst 2 överlappande dagar krävs för spridningsdiagrammet.';

  @override
  String get anyChartMetricSleepScore => 'Sömnpoäng';

  @override
  String get anyChartMetricSleepDuration => 'Sömntid';

  @override
  String get anyChartMetricSleepEfficiency => 'Sömneffektivitet';

  @override
  String get anyChartMetricSleepRegularity => 'Sömnregelbundenhet';

  @override
  String get anyChartMetricSleepDeep => 'Djupsömn';

  @override
  String get anyChartMetricSleepRem => 'REM-sömn';

  @override
  String get anyChartMetricSleepLight => 'Lätt sömn';

  @override
  String get anyChartMetricSleepAwake => 'Vaken tid (sömn)';

  @override
  String get anyChartMetricSleepInterruptions => 'Sömnavbrott';

  @override
  String get anyChartMetricSleepRestingHr => 'Vilopuls (sömn)';

  @override
  String get anyChartMetricPulseResting => 'Vilopuls';

  @override
  String get anyChartMetricPulseAvg => 'Medelpuls';

  @override
  String get anyChartMetricPulseMin => 'Lägsta puls';

  @override
  String get anyChartMetricPulseMax => 'Maxpuls';

  @override
  String get anyChartMetricPulseHrv => 'HRV (SDNN)';

  @override
  String get anyChartMetricCalories => 'Kalorier';

  @override
  String get anyChartMetricProtein => 'Protein';

  @override
  String get anyChartMetricCarbs => 'Kolhydrater';

  @override
  String get anyChartMetricFat => 'Fett';

  @override
  String get anyChartMetricWater => 'Vätska';

  @override
  String get anyChartMetricCaffeine => 'Koffein';

  @override
  String get anyChartMetricSugar => 'Socker';

  @override
  String get anyChartMetricFiber => 'Fiber';

  @override
  String get anyChartMetricSalt => 'Salt';

  @override
  String get anyChartMetricCalorieDelta => 'Kalorier mot mål';

  @override
  String get anyChartMetricWeight => 'Kroppsvikt';

  @override
  String get anyChartMetricWeightTrend => 'Vikttrend';

  @override
  String get anyChartMetricBodyFat => 'Kroppsfett';

  @override
  String get anyChartMetricSteps => 'Steg';

  @override
  String get anyChartMetricCardioDuration => 'Konditionstid';

  @override
  String get anyChartMetricCardioDistance => 'Konditionsdistans';

  @override
  String get anyChartMetricCardioCalories => 'Konditionskalorier';

  @override
  String get anyChartMetricTrainingVolume => 'Träningsvolym';

  @override
  String get anyChartMetricTrainingSets => 'Slutförda set';

  @override
  String get anyChartMetricTrainingReps => 'Totala repetitioner';

  @override
  String get anyChartMetricTrainingDuration => 'Träningstid';

  @override
  String get anyChartMetricTrainingWorkouts => 'Träningspass';

  @override
  String get anyChartMetricTrainingRpe => 'Snitt-RPE';

  @override
  String get anyChartMetricTrainingRir => 'Snitt-RIR';

  @override
  String get anyChartMetricTrainingMaxE1rm => 'Högsta dags-e1RM';

  @override
  String get anyChartMetricWellbeingEnergy => 'Energinivå';

  @override
  String get anyChartMetricWellbeingSleep => 'Utviladhet';

  @override
  String get anyChartMetricWellbeingHunger => 'Hunger';

  @override
  String get anyChartMetricWellbeingSatiety => 'Mättnad';

  @override
  String get anyChartMetricWellbeingComplaints => 'Besvär';

  @override
  String get anyChartMetricWellbeingSeverity => 'Besvärsgrad';

  @override
  String get anyChartMetricWellbeingBowel => 'Tarmtömning';

  @override
  String get anyChartMetricSupplementsLogs => 'Tillskottsintag';

  @override
  String get surveyTitle => 'Din feedback';

  @override
  String get surveyInvite => 'Vad vill du se härnäst?';

  @override
  String get surveyLetter =>
      'Tack för att du använder Train Libre! Vad hjälper dig i vardagen och vad saknar du? Jag läser alla svar själv och använder dina idéer för att välja vad jag ska utveckla härnäst.';

  @override
  String get surveyTime => 'Cirka 2 minuter';

  @override
  String get surveyStart => 'Ge feedback';

  @override
  String get surveyLater => 'Senare';

  @override
  String get surveyNo => 'Nej tack';

  @override
  String get surveyUses => 'Vad använder du Train Libre till?';

  @override
  String get surveyMultiple => 'Välj allt som passar.';

  @override
  String get surveyPrimary => 'Vad är viktigast för dig?';

  @override
  String get surveyUseOptions =>
      'Träning · Kost · Viktnedgång · Muskelbygge · Styrka · Statistik · Sömn och återhämtning · Hälsa · Kosttillskott · AI-assistent · Träningsplanering · Vanor · Annat';

  @override
  String get surveyLayout => 'Vad ska stå i fokus?';

  @override
  String get surveyLayoutHint =>
      'Tänk dig att du öppnar Train Libre imorgon. Vad vill du se?';

  @override
  String get surveyLayoutOptions =>
      'Bara träning · Bara kost · Allt tillsammans · Egen layout';

  @override
  String get surveyLayoutDetail =>
      'Pass, program och styrka · Måltider, näring och mål · Träning och kost sida vid sida · Jag väljer vilka delar som syns';

  @override
  String get surveyPriorities => 'Vad ska jag utveckla härnäst?';

  @override
  String get surveyRankHint =>
      'Välj så många du vill i prioritetsordning. Tryck på siffran för att flytta upp eller på raden för att ta bort.';

  @override
  String get surveyFeatures =>
      'App för smartklocka · Övningsanimationer · Vänner och gemenskap · Offentliga träningsprogram · Mer statistik · Jämföra styrka · Egen layout · App för surfplatta · Måltidsplanering · AI utan API-nyckel · Privat synk och säkerhetskopiering · Sviter och prestationer · Genvägar och automatisering · Förbättra befintliga funktioner';

  @override
  String get surveyWatch => 'Skulle du använda Train Libre på handleden?';

  @override
  String get surveyWatchOptions =>
      'Apple Watch · Wear OS · Garmin · Annan smartklocka · Kanske senare · Nej';

  @override
  String get surveyWatchActions => 'Vad vill du göra på klockan?';

  @override
  String get surveyWatchTasks =>
      'Logga set · Ändra vikt och repetitioner · Ta tid på vilan · Se pulsen · Träna utan telefon · Logga mat och vatten';

  @override
  String get surveySocial => 'Hur viktig är gemenskapen?';

  @override
  String get surveySocialItems =>
      'Följa vänner · Dela framsteg · Upptäcka träningsprogram · Upptäcka personer';

  @override
  String get surveyImportance => 'Inte alls · Lite · Viktigt · Mycket';

  @override
  String get surveyPublish => 'Skulle du dela dina program?';

  @override
  String get surveyPublishing =>
      'Offentligt · Bara med vänner · Kanske · Bara titta · Inte intresserad';

  @override
  String get surveyAi => 'Hur vill du använda AI?';

  @override
  String get surveyAiHint =>
      'Inbyggd AI utan egen nyckel skulle ge mig löpande kostnader. Bara det alternativet skulle kosta pengar. Grundfunktionerna förblir gratis.';

  @override
  String get surveyAiOptions =>
      'Behålla min API-nyckel · Betala för inbyggd AI · Bara om det är gratis · Helst lokal AI · Jag använder inte AI · Jag förstod inte inställningarna';

  @override
  String get surveyPrice => 'Vilket månadspris känns rimligt?';

  @override
  String get surveyPrices => 'Upp till 2 € · 3–5 € · 6–8 € · Från 9 €';

  @override
  String get surveyStyle => 'Hur ska Train Libre kännas?';

  @override
  String get surveyStats => 'Mängden statistik';

  @override
  String get surveyStatsOptions => 'Mindre · Lagom · Mer';

  @override
  String get surveyDesign => 'Utseende';

  @override
  String get surveyDesignOptions =>
      'Minimalistiskt och datadrivet · Personligare och mer motiverande · Lekfullt med animationer · Anpassa själv';

  @override
  String get surveyMotivation => 'Vad skulle motivera dig?';

  @override
  String get surveyRewards =>
      'Sviter · Märken · Veckorapporter · Årsöversikt · Färger och teman · Behåll som det är';

  @override
  String get surveyRating => 'Hur nöjd är du med Train Libre?';

  @override
  String get surveyLow => 'Missnöjd';

  @override
  String get surveyHigh => 'Mycket nöjd';

  @override
  String get surveyWrite => 'Om du fick ändra en sak, vad skulle det vara?';

  @override
  String get surveyHint => 'Vad saknas? Vad ska vara kvar?';

  @override
  String get surveyPrivate => 'Undvik personliga och medicinska uppgifter.';

  @override
  String get surveyOnce =>
      'Bara dina svar skickas till PostHog EU med ett slumpmässigt engångs-ID. Ingen profil, träningslogg eller enhetsidentifierare. Användningsanalys förblir avstängd.';

  @override
  String get surveySend => 'Skicka feedback';

  @override
  String get surveySendOnce => 'Skicka en gång';

  @override
  String get surveyDecline => 'Skicka inte feedback';

  @override
  String get surveySure => 'Är du säker?';

  @override
  String get surveyHelp => 'Din feedback skulle hjälpa mig mycket.';

  @override
  String get surveyOnceShort =>
      'Skickas en gång till PostHog EU. Analys förblir avstängd.';

  @override
  String get surveySendInstead => 'Nej, skicka feedback';

  @override
  String get surveyDiscard => 'Kasta dina svar?';

  @override
  String get surveyConfirm =>
      'Dina svar skickas med ett engångs-ID utan profil eller träningslogg. Inställningen för användningsanalys ändras inte.';

  @override
  String get surveyStay => 'Ja, kasta';

  @override
  String get surveyReassure => 'Fortsätt redigera';

  @override
  String get surveyThanks => 'Tack för hjälpen!';

  @override
  String get surveySent =>
      'Jag har fått din feedback. Jag läser den själv när jag planerar nästa steg för Train Libre.';

  @override
  String get surveyError =>
      'Kunde inte bekräfta leveransen. Dina svar finns kvar. Försök igen.';

  @override
  String get surveyOptional => 'Alla frågor är frivilliga.';

  @override
  String get surveySkip => 'Hoppa över';

  @override
  String get surveyEmpty =>
      'Välj ett svar eller skriv en kommentar för att skicka.';
}
