// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String goalDistanceToTarget(String distance, String target) {
    return 'Mancano $distance per arrivare a $target';
  }

  @override
  String get goalTrendLegend => 'Andamento del peso';

  @override
  String get goalTargetLegend => 'Linea obiettivo';

  @override
  String get goalNewAction => 'Nuovo obiettivo';

  @override
  String get goalPrevious => 'Obiettivi precedenti';

  @override
  String get suppRemovedItems => 'Integratori rimossi';

  @override
  String get suppRemove => 'Rimuovi dai miei integratori';

  @override
  String get suppRemoved => 'Rimosso dai miei integratori';

  @override
  String get suppRestore => 'Aggiungi di nuovo';

  @override
  String get suppNotListedNote =>
      'L’assenza di una sostanza dall’elenco non significa che sia consentita.';

  @override
  String get suppInformation => 'Informazioni';

  @override
  String get suppFuture => 'Futuro';

  @override
  String get suppExpired => 'Scaduto';

  @override
  String get suppCurrent => 'Attuale';

  @override
  String get suppExplorerTitle => 'Aggiungi integratore';

  @override
  String get suppSearch => 'Cerca integratori';

  @override
  String get suppFilters => 'Filtri';

  @override
  String get suppCategory => 'Categoria';

  @override
  String get suppAll => 'Tutti';

  @override
  String get suppMyFilter => 'I miei integratori';

  @override
  String get suppAdded => 'Aggiunto';

  @override
  String get suppNotAdded => 'Non aggiunto';

  @override
  String get suppAuthority => 'Ente sportivo';

  @override
  String get suppSportStatus => 'Stato in ambito sportivo';

  @override
  String get suppUnknown => 'Sconosciuto';

  @override
  String get suppApply => 'Applica';

  @override
  String get suppReset => 'Reimposta';

  @override
  String get suppCreateCustom => 'Crea integratore personalizzato';

  @override
  String get suppMySupplement => 'Il mio integratore';

  @override
  String get suppAddMine => 'Aggiungi';

  @override
  String get suppAbout => 'Informazioni generali';

  @override
  String get suppEffects => 'Effetti ed evidenze scientifiche';

  @override
  String get suppMedicalUse => 'Uso medico';

  @override
  String get suppAmounts => 'Quantità studiate';

  @override
  String get suppSafety => 'Sicurezza';

  @override
  String get suppEvidence => 'Qualità delle evidenze e fonti';

  @override
  String get suppLegal => 'Regolamenti sportivi e stato giuridico';

  @override
  String get suppRelated => 'Sostanze correlate';

  @override
  String get suppEvidenceCertainty => 'Grado di certezza delle evidenze';

  @override
  String get suppPopulation => 'Popolazione studiata';

  @override
  String get suppLastReviewed => 'Ultima revisione';

  @override
  String get suppSourceList => 'Fonti';

  @override
  String get suppOpenSource => 'Apri fonte';

  @override
  String get suppReviewAi => 'Generato dall’IA · Senza revisione umana';

  @override
  String get suppNoMedicalAdvice =>
      'Solo a scopo informativo. Non sostituisce il parere medico.';

  @override
  String get suppLinkExisting => 'Collega un integratore esistente';

  @override
  String get suppAlreadyLinked => 'Questa voce del catalogo è già collegata.';

  @override
  String get suppNoCandidates =>
      'Non ci sono integratori disponibili da collegare.';

  @override
  String get suppLinked => 'Integratore collegato.';

  @override
  String get suppLinkError => 'Impossibile collegare l’integratore.';

  @override
  String get suppNoResults => 'Nessun risultato';

  @override
  String get suppCatalogError => 'Impossibile aprire il catalogo.';

  @override
  String get suppNoValue => 'Non impostato';

  @override
  String get suppOn => 'Attivo';

  @override
  String get suppOff => 'Disattivato';

  @override
  String get suppLastChecked => 'Ultima verifica';

  @override
  String get suppEffective => 'In vigore';

  @override
  String get suppConditions => 'Condizioni';

  @override
  String get suppContentLanguage => 'Lingua dei contenuti';

  @override
  String get suppAllSources => 'Tutte le fonti';

  @override
  String get suppSourceUnavailable => 'Dettagli della fonte non disponibili';

  @override
  String get suppOther => 'Altre informazioni';

  @override
  String get suppFormulations => 'Sostanze correlate';

  @override
  String get suppAddedAction => 'Integratore aggiunto';

  @override
  String get settingsWorkoutDisplay => 'Visualizzazione allenamento';

  @override
  String get settingsShowWorkoutE1rm => 'Mostra il massimale stimato';

  @override
  String get settingsShowWorkoutE1rmSubtitle =>
      'Mostra il massimale stimato per serie e il confronto tra sessioni.';

  @override
  String get selectDateTitle => 'Seleziona Data';

  @override
  String get selectTimeTitle => 'Seleziona Ora';

  @override
  String get selectDateTimeTitle => 'Seleziona data e ora';

  @override
  String get mealDetailChangeDateTime => 'Modifica data e ora';

  @override
  String mealMovedToDate(String date) {
    return 'Pasto spostato al $date';
  }

  @override
  String get removeTimer => 'Rimuovi timer';

  @override
  String get connectSuperset => 'Collega come superset';

  @override
  String get disconnectSuperset => 'Sciogli superset';

  @override
  String get connectSupersetShort => 'Superset';

  @override
  String get disconnectSupersetShort => 'Scollega';

  @override
  String get noTimerLabel => 'Nessun timer';

  @override
  String get appTitle => 'Train Libre';

  @override
  String get bannerText => 'Raccomandazione/Allenamento attuale';

  @override
  String get calories => 'Calorie';

  @override
  String get water => 'Acqua';

  @override
  String get protein => 'Proteine';

  @override
  String get carbs => 'Carboidrati';

  @override
  String get fat => 'Grassi';

  @override
  String get steps => 'Passi';

  @override
  String get daily => 'Quotidiano';

  @override
  String get nowLabel => 'Now';

  @override
  String get today => 'Oggi';

  @override
  String get workoutSection => 'Sezione allenamento - non ancora implementata';

  @override
  String get addMenuTitle => 'Cosa vuoi aggiungere?';

  @override
  String get addFoodOption => 'aggiungere cibo';

  @override
  String get addLiquidOption => 'aggiungere liquido';

  @override
  String get searchHintText => 'Ricerca...';

  @override
  String get mealtypeBreakfast => 'Colazione';

  @override
  String get mealtypeLunch => 'Pranzo';

  @override
  String get mealtypeDinner => 'Cena';

  @override
  String get mealtypeSnack => 'Spuntino';

  @override
  String get waterHeader => 'Acqua e bevande';

  @override
  String get openFoodFactsSource => 'Dati da Open Food Facts';

  @override
  String get tabRecent => 'Rilevanza';

  @override
  String get tabSearch => 'Ricerca';

  @override
  String get tabFavorites => 'Preferiti';

  @override
  String get fabCreateOwnFood => 'Cibo personalizzato';

  @override
  String get recentEmptyState =>
      'Qui vedrai gli alimenti pertinenti del diario.';

  @override
  String get favoritesEmptyState =>
      'Non hai ancora nessun preferito.\nContrassegna un alimento con l\'icona del cuore per vederlo qui.';

  @override
  String get searchInitialHint => 'Inserisci un termine di ricerca.';

  @override
  String get searchNoResults => 'Nessun risultato trovato';

  @override
  String get createFoodScreenTitle => 'Crea cibo personalizzato';

  @override
  String get formFieldName => 'Nome del cibo';

  @override
  String get formFieldBrand => 'Marchio (facoltativo)';

  @override
  String get formSectionMainNutrients => 'Principali nutrienti (per 100 g)';

  @override
  String get formFieldCalories => 'Calorie (kcal)';

  @override
  String get formFieldProtein => 'Proteine ​​(g)';

  @override
  String get formFieldCarbs => 'Carboidrati (g)';

  @override
  String get formFieldFat => 'Grassi (g)';

  @override
  String get formSectionOptionalNutrients =>
      'Nutrienti aggiuntivi (facoltativi, per 100 g)';

  @override
  String get formFieldSugar => 'Di cui zuccheri (g)';

  @override
  String get formFieldFiber => 'Fibra (g)';

  @override
  String get formFieldKj => 'Kilojoule (kJ)';

  @override
  String get formFieldSalt => 'Sale (g)';

  @override
  String get formFieldSodium => 'Sodio (mg)';

  @override
  String get formFieldCalcium => 'Calcio (mg)';

  @override
  String get buttonSave => 'Salva';

  @override
  String get validatorPleaseEnterName => 'Inserisci un nome.';

  @override
  String get validatorPleaseEnterNumber => 'Inserisci un numero valido.';

  @override
  String snackbarSaveSuccess(String foodName) {
    return '$foodName è stato salvato correttamente.';
  }

  @override
  String get foodDetailSegmentPortion => 'Porzione';

  @override
  String get foodDetailSegment100g => '100 g';

  @override
  String get foodDetailEnergyGroup => 'Energia';

  @override
  String get foodDetailMacronutrientsGroup => 'Macronutrienti';

  @override
  String get foodDetailOtherNutrientsGroup => 'Altri nutrienti';

  @override
  String get sugar => 'Zucchero';

  @override
  String get fiber => 'Fibra';

  @override
  String get salt => 'Sale';

  @override
  String get caffeine => 'Caffeina';

  @override
  String get nutritionScreenTitle => 'Analisi nutrizionale';

  @override
  String get entriesForDateRangeLabel => 'Voci per';

  @override
  String get noEntriesForPeriod => 'Nessuna voce per questo periodo ancora.';

  @override
  String get waterEntryTitle => 'Acqua';

  @override
  String get profileScreenTitle => 'Profilo';

  @override
  String get profileDailyGoals => 'Obiettivi giornalieri';

  @override
  String get profileDailyGoalsCL => 'OBIETTIVI GIORNALIERI';

  @override
  String get snackbarGoalsSaved => 'Gol salvati con successo!';

  @override
  String get measurementsScreenTitle => 'Misure';

  @override
  String get measurementsEmptyState =>
      'Nessuna misurazione ancora registrata.\nInizia con il pulsante \"+\".';

  @override
  String get addMeasurementDialogTitle => 'Aggiungi nuova misurazione';

  @override
  String get formFieldMeasurementType => 'Tipo di misurazione';

  @override
  String formFieldMeasurementValue(Object unit) {
    return 'Valore ($unit)';
  }

  @override
  String get validatorPleaseEnterValue => 'Inserisci un valore';

  @override
  String get measurementWeight => 'Peso corporeo';

  @override
  String get measurementFatPercent => 'Grasso corporeo';

  @override
  String get measurementNeck => 'Collo';

  @override
  String get measurementShoulder => 'Spalla';

  @override
  String get measurementChest => 'Petto';

  @override
  String get measurementLeftBicep => 'Bicipite sinistro';

  @override
  String get measurementRightBicep => 'Bicipite destro';

  @override
  String get measurementLeftForearm => 'Avambraccio sinistro';

  @override
  String get measurementRightForearm => 'Avambraccio destro';

  @override
  String get measurementAbdomen => 'Addome';

  @override
  String get measurementWaist => 'Vita';

  @override
  String get measurementHips => 'Fianchi';

  @override
  String get measurementLeftThigh => 'Coscia sinistra';

  @override
  String get measurementRightThigh => 'Coscia destra';

  @override
  String get measurementLeftCalf => 'Vitello sinistro';

  @override
  String get measurementRightCalf => 'Vitello destro';

  @override
  String get drawerMenuTitle => 'Menù Treno Libero';

  @override
  String get drawerDashboard => 'Pannello di controllo';

  @override
  String get drawerDataManagement => 'Backup dei dati';

  @override
  String get drawerMeasurements => 'Misure';

  @override
  String get dataManagementTitle => 'Backup dei dati';

  @override
  String get exportCardTitle => 'Esporta dati';

  @override
  String get exportCardDescription =>
      'Salva tutte le voci del diario, i preferiti e gli alimenti personalizzati in un unico file di backup.';

  @override
  String get exportCardButton => 'Crea backup';

  @override
  String get importCardTitle => 'Importa dati';

  @override
  String get importCardDescription =>
      'Ripristina i tuoi dati da un file di backup creato in precedenza. ATTENZIONE: tutti i dati attualmente memorizzati nell\'app verranno sovrascritti!';

  @override
  String get importCardButton => 'Ripristina backup';

  @override
  String get recommendationDefault => 'Tieni traccia del tuo primo pasto!';

  @override
  String recommendationOverTarget(Object count, Object difference) {
    return 'Ultimi $count giorni: +$difference kcal rispetto al target';
  }

  @override
  String recommendationUnderTarget(Object count, Object difference) {
    return 'Ultimi $count giorni: $difference kcal sotto il target';
  }

  @override
  String recommendationOnTarget(Object count) {
    return 'Ultimi $count giorni: obiettivo raggiunto ✅';
  }

  @override
  String get recommendationFirstEntry =>
      'Ottimo, il tuo primo ingresso è stato registrato!';

  @override
  String get dialogConfirmTitle => 'Conferma richiesta';

  @override
  String get dialogConfirmImportContent =>
      'Vuoi davvero ripristinare i dati da questo backup?\n\nATTENZIONE: tutte le voci correnti, i preferiti e gli alimenti personalizzati verranno eliminati e sostituiti in modo permanente.';

  @override
  String get dialogButtonCancel => 'Cancellare';

  @override
  String get dialogButtonOverwrite => 'Sì, sovrascrivi tutto';

  @override
  String get snackbarNoFileSelected => 'Nessun file selezionato.';

  @override
  String get snackbarImportSuccessTitle => 'Importazione riuscita!';

  @override
  String get snackbarImportSuccessContent =>
      'I tuoi dati sono stati ripristinati. Si consiglia di riavviare l\'app per una corretta visualizzazione.';

  @override
  String get snackbarButtonOK => 'OK';

  @override
  String get snackbarImportError => 'Errore durante l\'importazione dei dati.';

  @override
  String get snackbarExportSuccess =>
      'Il file di backup è stato passato al sistema. Scegli una posizione in cui salvare.';

  @override
  String get snackbarExportFailed => 'Esportazione annullata o non riuscita.';

  @override
  String get profileUserHeight => 'Altezza (cm)';

  @override
  String get workoutRoutinesTitle => 'Routine';

  @override
  String get workoutHistoryTitle => 'Cronologia degli allenamenti';

  @override
  String get workoutHistoryButton => 'Storia';

  @override
  String get emptyRoutinesTitle => 'Nessuna routine trovata';

  @override
  String get emptyRoutinesSubtitle =>
      'Crea la tua prima routine o inizia un allenamento vuoto.';

  @override
  String get createFirstRoutineButton => 'Crea la prima routine';

  @override
  String get startEmptyWorkoutButton => 'Allenamento gratuito';

  @override
  String get editRoutineSubtitle =>
      'Tocca per modificare o avviare l\'allenamento.';

  @override
  String get startButton => 'Inizio';

  @override
  String get addRoutineButton => 'Nuova routine';

  @override
  String get freeWorkoutTitle => 'Allenamento gratuito';

  @override
  String get finishWorkoutButton => 'Fine';

  @override
  String get addSetButton => 'Aggiungi insieme';

  @override
  String get addExerciseToWorkoutButton =>
      'Aggiungi esercizio all\'allenamento';

  @override
  String get lastTimeLabel => 'L\'ultima volta';

  @override
  String get setLabel => 'Impostato';

  @override
  String kgLabel(String unit) {
    return 'Weight ($unit)';
  }

  @override
  String get repsLabel => 'Rappresentanti';

  @override
  String cardioDistanceLabel(String unit) {
    return 'Distanza ($unit)';
  }

  @override
  String get cardioTimeLabel => 'Tempo';

  @override
  String get cardioIntensityLabel => 'Intensi.';

  @override
  String get cardioIntensityShortLabel => 'interno';

  @override
  String get restTimerLabel => 'Riposo';

  @override
  String get pauseTimerLabel => 'Timer di riposo';

  @override
  String get timerOffLabel => 'Disattivato';

  @override
  String get skipButton => 'Saltare';

  @override
  String get appInitStarting => 'Avvio dell\'app...';

  @override
  String get appInitFailed =>
      'Train Libre non è riuscita ad avviarsi. I dati salvati non sono stati eliminati. Riprova.';

  @override
  String get appInitInitializing => 'Inizializzazione...';

  @override
  String get appInitFinalizing => 'Finalizzazione';

  @override
  String get appInitCheckingBackups => 'Controllo dei backup...';

  @override
  String get appInitSkipDownload => 'Salta il download';

  @override
  String get appInitSkippingRemoteDownload => 'Salto download remoto...';

  @override
  String get emptyHistory => 'Nessun allenamento ancora completato.';

  @override
  String get workoutDetailsTitle => 'Dettagli allenamento';

  @override
  String get workoutHeartRateSectionTitle => 'Frequenza cardiaca';

  @override
  String get workoutHeartRateAverageLabel => 'Media';

  @override
  String get workoutHeartRateMaxLabel => 'Massimo';

  @override
  String get workoutHeartRateMinLabel => 'minimo';

  @override
  String get workoutHeartRateQualityReady => 'Buona copertura';

  @override
  String get workoutHeartRateQualityLimited => 'Dati limitati';

  @override
  String get workoutHeartRateQualityInsufficient => 'Molto scarso';

  @override
  String get workoutHeartRateQualityNoData => 'Nessun dato';

  @override
  String get workoutHeartRateNoDataGeneral =>
      'Nessun campione di frequenza cardiaca trovato per questa finestra di allenamento.';

  @override
  String get workoutHeartRateNoDataPermission =>
      'Per visualizzare la frequenza cardiaca dell\'allenamento è necessaria l\'autorizzazione relativa alla frequenza cardiaca.';

  @override
  String get workoutHeartRateNoDataUnavailable =>
      'I dati sulla frequenza cardiaca non sono attualmente disponibili su questo dispositivo.';

  @override
  String get workoutHeartRateNoDataWorkoutNotFinished =>
      'Il riepilogo della frequenza cardiaca viene visualizzato al termine dell\'allenamento.';

  @override
  String get workoutHeartRateNoDataInvalidWindow =>
      'La finestra temporale dell\'allenamento non è valida, quindi la FC non può essere analizzata.';

  @override
  String get workoutHeartRateNoDataQueryFailed =>
      'Impossibile leggere i dati sulla frequenza cardiaca per questo allenamento.';

  @override
  String get workoutHeartRateLimitedChartHint =>
      'Campioni coerenti non sufficienti per un grafico affidabile.';

  @override
  String workoutHeartRateSampleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count campioni',
      one: '1 campione',
      zero: 'Nessun campione',
    );
    return '$_temp0';
  }

  @override
  String get workoutNotFound => 'Allenamento non trovato.';

  @override
  String get totalVolumeLabel => 'Volume totale';

  @override
  String get notesLabel => 'Note';

  @override
  String get workoutImportTitle => 'Importazione di allenamenti esterni';

  @override
  String get workoutImportDescription =>
      'Importa la cronologia dei tuoi allenamenti da un file di esportazione CSV o Excel.';

  @override
  String workoutImportPreviewSummary(int workouts, int sets, int duplicates) {
    return '$workouts allenamenti e $sets serie sono pronti. $duplicates allenamenti già presenti verranno ignorati.';
  }

  @override
  String get workoutImportHevyInstructions =>
      'Rilevato export Hevy. Esportalo da Profilo > Impostazioni > Export & Import Data > Export Data > Export Workouts.';

  @override
  String get workoutImportStrongInstructions =>
      'Rilevato export Strong. In Impostazioni scegli Export Strong Data su iOS o Export Data su Android.';

  @override
  String get workoutImportGenericInstructions =>
      'Rilevato file CSV o Excel. Controlla l’unità di peso prima dell’importazione.';

  @override
  String workoutImportPreviewInvalidRows(int count) {
    return 'Verranno ignorate $count righe senza una data valida.';
  }

  @override
  String get onboardingWorkoutImportHint =>
      'Registri già gli allenamenti in un’altra app? Importa la cronologia al prossimo passaggio oppure in seguito da Impostazioni > Dati e backup.';

  @override
  String get onboardingWorkoutImportTitle =>
      'Vuoi portare con te la cronologia degli allenamenti?';

  @override
  String get onboardingWorkoutImportDescription =>
      'Importa la cronologia da Hevy, Strong o da un file CSV. Potrai controllare un’anteprima prima di aggiungere i dati.';

  @override
  String get onboardingWorkoutImportButton => 'Scegli file di esportazione';

  @override
  String get onboardingWorkoutImportLater => 'Lo farò più tardi';

  @override
  String get onboardingWorkoutImportPrivacy =>
      'Il file viene elaborato su questo dispositivo. Se le statistiche d’uso pseudonime sono attive, può essere registrato lo stato dell’importazione; i dettagli dell’allenamento non vengono inclusi.';

  @override
  String get workoutImportButton => 'Importa dati di allenamento';

  @override
  String workoutImportSuccess(Object count) {
    return '$count allenamenti importati con successo!';
  }

  @override
  String get workoutImportFailed =>
      'Importazione non riuscita. Si prega di controllare il file.';

  @override
  String get importUnitSelectionTitle => 'Unità di importazione';

  @override
  String get importUnitSelectionDescription =>
      'In quale unità vengono forniti i dati nel file?';

  @override
  String get unitMetricLabel => 'Metrico (kg)';

  @override
  String get unitImperialLabel => 'Imperiale (libbre)';

  @override
  String get excelExportButton => 'Esportazione completa dei dati (.xlsx)';

  @override
  String get exportWorkoutHistory => 'Cronologia degli allenamenti';

  @override
  String get exportNutritionDiary => 'Diario nutrizionale';

  @override
  String get exportMeasurements => 'Misure';

  @override
  String get startWorkout => 'Inizia l\'allenamento';

  @override
  String get addMeasurement => 'Aggiungi misurazione';

  @override
  String get filterToday => 'Oggi';

  @override
  String get filter7Days => '7 giorni';

  @override
  String get filter30Days => '30 giorni';

  @override
  String get filter30DaysShort => '30G';

  @override
  String get filter90DaysShort => '90G';

  @override
  String get filter180DaysShort => '180G';

  @override
  String get filter1DayShort => '1G';

  @override
  String get filter7DaysShort => '7G';

  @override
  String get filter1MonthShort => '1M';

  @override
  String get filter3MonthsShort => '3M';

  @override
  String get filter6MonthsShort => '6M';

  @override
  String get filter1YearShort => '1A';

  @override
  String get filterMax => 'MAX';

  @override
  String get filterAll => 'Tutto';

  @override
  String get showLess => 'Mostra meno';

  @override
  String get showMoreDetails => 'Mostra più dettagli';

  @override
  String get deleteConfirmTitle => 'Conferma l\'eliminazione';

  @override
  String get deleteConfirmContent => 'Vuoi davvero eliminare questa voce?';

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String get save => 'Salva';

  @override
  String get unsavedChangesTitle => 'Modifiche non salvate';

  @override
  String get unsavedChangesContent =>
      'Sono presenti modifiche non salvate. Vuoi salvarli prima di partire?';

  @override
  String get share => 'Condividere';

  @override
  String get shareWorkout => 'Condividi allenamento';

  @override
  String get shareRoutine => 'Condividi la routine';

  @override
  String get shareAsImage => 'Condividi come immagine';

  @override
  String get shareAsText => 'Condividi come testo';

  @override
  String get shareWebLink => 'Condividi link web';

  @override
  String get shareFormattedText => 'Condividi come testo formattato';

  @override
  String get sharePortableJson => 'Esporta come JSON / dati';

  @override
  String get shareCopyJson => 'Copia JSON';

  @override
  String get shareJsonCopied => 'JSON copiato negli appunti';

  @override
  String get shareJsonFile => 'Condividi file JSON';

  @override
  String get shareImportFile => 'Importa file JSON condiviso';

  @override
  String get shareImportSectionTitle => 'Importa contenuti condivisi';

  @override
  String get shareImportSectionDescription =>
      'Importa routine, piani di allenamento, ricette o allenamenti da un file JSON, oppure incolla testo JSON, ad esempio da una risposta dell’IA. Controlla il contenuto prima dell’importazione.';

  @override
  String get shareImportPasteButton => 'Incolla testo JSON';

  @override
  String get shareImportPasteTitle => 'Importa testo JSON';

  @override
  String get shareImportPasteDescription =>
      'Incolla qui il contenuto JSON completo di Train Libre. Puoi controllarlo prima di salvarlo.';

  @override
  String get shareImportPasteHint => 'Incolla qui il JSON';

  @override
  String get shareImportReplaceWarning =>
      'Il contenuto attualmente aperto verrà sostituito completamente. Gli allenamenti completati e le revisioni precedenti del piano saranno conservati.';

  @override
  String get shareImportAddWarning =>
      'Questo contenuto verrà importato come nuovo elemento. Routine, piani, ricette e allenamenti esistenti resteranno invariati.';

  @override
  String get shareImportPreview => 'Importa elemento condiviso';

  @override
  String get shareImportConfirm => 'Importa in Train Libre';

  @override
  String get shareImportSuccess => 'Importazione riuscita';

  @override
  String get shareImportInvalid =>
      'Impossibile importare questo elemento condiviso.';

  @override
  String get shareImportRetry => 'Riprova';

  @override
  String get sharePlanWeekly => 'Piano settimanale';

  @override
  String get sharePlanSequence => 'Sequenza di allenamento';

  @override
  String get shareRestDay => 'Giorno di riposo';

  @override
  String get shareDay => 'Giorno';

  @override
  String get shareDays => 'giorni';

  @override
  String get sharePortions => 'Porzioni';

  @override
  String get shareIngredients => 'Ingredienti';

  @override
  String get shareRestSeconds => 'Recupero (secondi)';

  @override
  String get shareTargetMuscles => 'Muscoli interessati';

  @override
  String get shareTotal => 'Totale';

  @override
  String get sharedFromTrainLibre => 'Condiviso da Train Libre';

  @override
  String get sharedWithTrainLibre => 'Condiviso con Train Libre';

  @override
  String get shareImageSummary => 'Riepilogo';

  @override
  String get shareImageExercises => 'Esercizi';

  @override
  String get shareImageMuscleFocus => 'Concentrazione muscolare';

  @override
  String get shareImageMinimal => 'Minimo';

  @override
  String get volume => 'Volume';

  @override
  String moreExercises(int count) {
    return '+ $count altri esercizi';
  }

  @override
  String shareSetNumber(int number) {
    return 'Imposta $number';
  }

  @override
  String get repsShort => 'ripetizioni';

  @override
  String get shareFailed => 'Condivisione non riuscita';

  @override
  String get workoutShareTitle => 'Allenamento';

  @override
  String get routineShareTitle => 'Routine';

  @override
  String get setTypeWarmup => 'Riscaldamento';

  @override
  String get setTypeWork => 'Set di lavoro';

  @override
  String get setTypeFailure => 'Fallimento';

  @override
  String get setTypeDropset => 'Dropset';

  @override
  String get setTypeSuperset => 'Superinsieme';

  @override
  String get setTypeOther => 'Altro';

  @override
  String get setTypeWarmupSuffix => 'Riscaldamento';

  @override
  String get setTypeFailureSuffix => 'Fallimento';

  @override
  String get setTypeDropsetSuffix => 'Dropset';

  @override
  String get setTypeSupersetSuffix => 'Superinsieme';

  @override
  String get setTypeOtherSuffix => 'Altro';

  @override
  String warmupSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serie di riscaldamento',
      one: '1 set di riscaldamento',
    );
    return '$_temp0';
  }

  @override
  String workSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count set di lavoro',
      one: '1 set da lavoro',
    );
    return '$_temp0';
  }

  @override
  String failureSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count set di errori',
      one: '1 set di errori',
    );
    return '$_temp0';
  }

  @override
  String dropsetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dropset',
      one: '1 set di gocce',
    );
    return '$_temp0';
  }

  @override
  String supersetSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count superset',
      one: '1 superserie',
    );
    return '$_temp0';
  }

  @override
  String otherSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count altri set',
      one: '1 altro set',
    );
    return '$_temp0';
  }

  @override
  String warmupCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count riscaldamento',
      one: '1 riscaldamento',
    );
    return '$_temp0';
  }

  @override
  String workCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lavoro',
      one: '1 opera',
    );
    return '$_temp0';
  }

  @override
  String failureCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errore',
      one: '1 fallimento',
    );
    return '$_temp0';
  }

  @override
  String dropsetCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dropset',
      one: '1 set di gocce',
    );
    return '$_temp0';
  }

  @override
  String supersetCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count superset',
      one: '1 superserie',
    );
    return '$_temp0';
  }

  @override
  String otherCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count altro',
      one: '1 altro',
    );
    return '$_temp0';
  }

  @override
  String get shareExercisesLabel => 'esercizi';

  @override
  String get shareSetsLabel => 'insiemi';

  @override
  String get shareSetLabel => 'impostato';

  @override
  String get tabBaseFoods => 'Alimenti base';

  @override
  String get baseFoodsEmptyState =>
      'Questa sezione sarà presto riempita con un elenco curato di alimenti base come frutta, verdura e altro ancora.';

  @override
  String get noBrand => 'Nessun marchio';

  @override
  String get unknown => 'Sconosciuto';

  @override
  String backupFileSubject(String timestamp) {
    return 'Backup dell\'app Train Libre - $timestamp';
  }

  @override
  String foodItemSubtitle(String brand, int calories) {
    return '$brand - $calories kcal / 100 g';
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
  String get exerciseCatalogTitle => 'Catalogo degli esercizi';

  @override
  String get filterByMuscle => 'Filtra per gruppo muscolare';

  @override
  String get noExercisesFound => 'Nessun esercizio trovato.';

  @override
  String get noDescriptionAvailable => 'Nessuna descrizione disponibile.';

  @override
  String get filterByCategory => 'Filtra per categoria';

  @override
  String get edit => 'Modificare';

  @override
  String get repsLabelShort => 'ripetizioni';

  @override
  String get titleNewRoutine => 'Nuova routine';

  @override
  String get titleEditRoutine => 'Modifica routine';

  @override
  String get editRoutine => 'Modifica routine';

  @override
  String get validatorPleaseEnterRoutineName =>
      'Inserisci un nome per la routine.';

  @override
  String get snackbarRoutineCreated =>
      'Routine creata. Ora aggiungi alcuni esercizi.';

  @override
  String get snackbarRoutineSaved => 'Routine salvata.';

  @override
  String get saveAsRoutineButton => 'Salva come routine';

  @override
  String get saveAsRoutineTitle => 'Salva come routine';

  @override
  String get saveAsRoutinePrompt => 'Inserisci un nome per la nuova routine:';

  @override
  String get saveAsRoutineSuccess => 'Routine creata!';

  @override
  String get snackbarRoutineSavedAction => 'Visualizzazione';

  @override
  String get formFieldRoutineName => 'Nome della routine';

  @override
  String get emptyStateAddFirstExercise => 'Aggiungi il tuo primo esercizio.';

  @override
  String setCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imposta',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String get fabAddExercise => 'Aggiungi esercizio';

  @override
  String get drawerExerciseCatalog => 'Catalogo degli esercizi';

  @override
  String get lastWorkoutTitle => 'Ultimo allenamento';

  @override
  String get repeatButton => 'Ripetere';

  @override
  String get weightHistoryTitle => 'Cronologia del peso';

  @override
  String get hideSummary => 'Nascondi riepilogo';

  @override
  String get showSummary => 'Mostra riepilogo';

  @override
  String get exerciseDataAttribution => 'Dati degli esercizi da OpenExerciseDB';

  @override
  String get exerciseDataLicense => 'Licenza dei dati degli esercizi';

  @override
  String get exerciseDataUpstream => 'Derivato in parte da wger';

  @override
  String get duplicate => 'Duplicato';

  @override
  String deleteRoutineConfirmContent(String routineName) {
    return 'Vuoi eliminare definitivamente la routine \"$routineName\"?';
  }

  @override
  String get editPauseTimeTitle => 'Modifica la durata della pausa';

  @override
  String get pauseInSeconds => 'Pausa in pochi secondi';

  @override
  String get editPauseTime => 'Modifica pausa';

  @override
  String pauseDuration(int seconds) {
    return '$seconds seconda pausa';
  }

  @override
  String maxPauseDuration(int seconds) {
    return 'Pausa fino a $seconds s';
  }

  @override
  String get deleteWorkoutConfirmContent =>
      'Sei sicuro di voler eliminare definitivamente questo registro degli allenamenti?';

  @override
  String get removeExercise => 'Rimuovi esercizio';

  @override
  String get deleteExerciseConfirmTitle => 'Rimuovere l\'esercizio?';

  @override
  String deleteExerciseConfirmContent(String exerciseName) {
    return 'Sei sicuro di voler rimuovere \"$exerciseName\" da questa routine?';
  }

  @override
  String get doneButtonLabel => 'Fatto';

  @override
  String get setRestTimeButton => 'Imposta il tempo di riposo';

  @override
  String get deleteExerciseButton => 'Elimina esercizio';

  @override
  String get deleteCustomExerciseTitle => 'Elimina esercizio personalizzato';

  @override
  String deleteCustomExerciseBody(String name) {
    return '\'$name\' verrà eliminato definitivamente. Questa azione è irreversibile.';
  }

  @override
  String get deleteCustomExerciseWithLogsWarning =>
      'Questo esercizio è presente nella cronologia degli allenamenti. Le voci del diario verranno mantenute, ma il collegamento all\'esercizio verrà rimosso.';

  @override
  String get deleteCustomExerciseWithRoutinesWarning =>
      'Questo esercizio è utilizzato in una o più routine. Verrà rimosso da quelle routine.';

  @override
  String get deleteCustomExerciseSuccess => 'Esercizio eliminato.';

  @override
  String get restOverLabel => 'La pausa è finita';

  @override
  String get workoutRunningLabel => 'L’allenamento è attivo…';

  @override
  String get continueButton => 'Continuare';

  @override
  String get discardButton => 'Scartare';

  @override
  String get workoutStatsTitle => 'Formazione (7 giorni)';

  @override
  String get workoutsLabel => 'Allenamenti';

  @override
  String get durationLabel => 'Durata';

  @override
  String get clearDuration => 'Cancella durata';

  @override
  String get volumeLabel => 'Volume';

  @override
  String get setsLabel => 'Imposta';

  @override
  String get muscleSplitLabel => 'Divisione muscolare';

  @override
  String get snackbar_could_not_open_open_link =>
      'Impossibile aprire il collegamento';

  @override
  String get chart_no_data_for_period =>
      'Nessun dato grafico per questo periodo';

  @override
  String get amount_in_milliliters => 'Quantità';

  @override
  String get amount_in_grams => 'Quantità in grammi';

  @override
  String get meal_label => 'Pasto';

  @override
  String get add_to_water_intake => 'Aggiungere all\'assunzione di acqua';

  @override
  String get create_exercise_screen_title => 'Crea esercizio personalizzato';

  @override
  String get exercise_name_label => 'Nome dell\'esercizio';

  @override
  String get category_label => 'Categoria';

  @override
  String get description_optional_label => 'Descrizione (facoltativa)';

  @override
  String get primary_muscles_label => 'Muscoli primari';

  @override
  String get primary_muscles_hint => 'per esempio. Petto, Tricipiti';

  @override
  String get secondary_muscles_label => 'Muscoli secondari (facoltativo)';

  @override
  String get secondary_muscles_hint => 'per esempio. Spalle';

  @override
  String get fluidNameLabel => 'Nome';

  @override
  String get sugarPer100mlLabel => 'Zucchero (g/100ml)';

  @override
  String get set_type_normal => 'Normale';

  @override
  String get set_type_warmup => 'Riscaldamento';

  @override
  String get set_type_failure => 'Fallimento';

  @override
  String get set_type_dropset => 'Dropset';

  @override
  String get set_type_info => 'Info e spiegazioni';

  @override
  String get set_type_normal_help =>
      'Una normale serie di lavoro. Dopo il riscaldamento, la prima è di solito la serie pesante principale; conta per la progressione.';

  @override
  String get set_type_warmup_help =>
      'Riscaldati aumentando gradualmente il carico. Non conta per la progressione.';

  @override
  String get set_type_failure_help =>
      'Una serie di lavoro fino a quando non sono possibili altre ripetizioni pulite. Conta per la progressione.';

  @override
  String get set_type_dropset_help =>
      'Riduci il carico subito dopo una serie di lavoro e continua. Non conta per la progressione.';

  @override
  String get set_reps_hint => '8-12';

  @override
  String get data_export_button => 'Esportare';

  @override
  String get data_import_button => 'Importare';

  @override
  String get snackbar_button_ok => 'OK';

  @override
  String get measurement_session_detail_view =>
      'Visualizzazione dettagliata della sessione di misurazione';

  @override
  String get unit_grams => 'G';

  @override
  String get unit_kcal => 'kcal';

  @override
  String get delete_profile_picture_button => 'Elimina l\'immagine del profilo';

  @override
  String get attribution_title => 'Attribuzione';

  @override
  String get add_liquid_title => 'Registra bevanda';

  @override
  String get add_button => 'Aggiungere';

  @override
  String get discard_button => 'Scartare';

  @override
  String get continue_workout_button => 'Continuare';

  @override
  String get minimizeWorkoutButton => 'Riduci';

  @override
  String get soon_available_snackbar =>
      'Questa schermata sarà presto disponibile';

  @override
  String get start_button => 'Inizio';

  @override
  String get today_overview_text => 'A COLPO D\'OCCHIO';

  @override
  String get quick_add_text => 'AGGIUNTA VELOCE';

  @override
  String get scann_barcode_capslock => 'Scansiona il codice a barre';

  @override
  String get protocol_today_capslock => 'PROTOCOLLO';

  @override
  String get my_plans_capslock => 'I MIEI PIANI';

  @override
  String get overview_capslock => 'PANORAMICA';

  @override
  String get manage_all_plans => 'Gestisci tutti i piani';

  @override
  String get workoutSectionStart => 'Inizio';

  @override
  String get workoutSectionMyPlans => 'I miei piani';

  @override
  String get emptyStateWorkoutRoutinesCallout =>
      'Crea la tua prima scheda per tracciare i tuoi allenamenti in palestra in modo strutturato.';

  @override
  String get workoutSectionHistoryLibrary => 'Storia e biblioteca';

  @override
  String get workoutAllRoutines => 'Tutte le routine';

  @override
  String get workoutEntryWorkouts => 'Allenamenti';

  @override
  String get free_training => 'formazione gratuita';

  @override
  String get my_consistency => 'LA MIA COERENZA';

  @override
  String get calendar_currently_not_available =>
      'La visualizzazione del calendario sarà presto disponibile.';

  @override
  String get datePickerCalendar => 'Vista calendario';

  @override
  String get datePickerWheel => 'Vista a rotella';

  @override
  String get in_depth_analysis => 'ANALISI APPROFONDITA';

  @override
  String get body_measurements => 'Misure del corpo';

  @override
  String get measurements_description =>
      'Analizzare il peso, la percentuale di grasso corporeo e la circonferenza.';

  @override
  String get nutrition_description => 'Valuta macro, calorie e tendenze.';

  @override
  String get training_analysis => 'Analisi della formazione';

  @override
  String get training_analysis_description =>
      'Tieni traccia del volume, della forza e della progressione.';

  @override
  String get load_dots => 'caricamento...';

  @override
  String get profile_capslock => 'PROFILO';

  @override
  String get settings_capslock => 'IMPOSTAZIONI';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsUpdateFoodDatabase => 'Aggiorna i database';

  @override
  String get settingsUpdateFoodDatabaseSubtitle =>
      'Verifica manualmente gli aggiornamenti dei database di alimenti ed esercizi.';

  @override
  String get settingsUpdateFoodDatabaseSuccess =>
      'Database aggiornati con successo.';

  @override
  String settingsUpdateFoodDatabaseError(String error) {
    return 'Errore durante l\'aggiornamento dei database: $error';
  }

  @override
  String get settingsGuidedTourSectionTitle => 'Visita guidata';

  @override
  String get settingsRestartAppTourTitle => 'Riavvia il tour dell\'app';

  @override
  String get settingsRestartAppTourSubtitle =>
      'Esegui nuovamente la breve procedura dettagliata in-app.';

  @override
  String get my_goals => 'I miei obiettivi';

  @override
  String get my_goals_description => 'Regola calorie, macronutrienti e acqua.';

  @override
  String get backup_and_import => 'Backup e importazione dei dati';

  @override
  String get backup_and_import_description =>
      'Crea backup, ripristina e importa dati.';

  @override
  String get feedbackReportSettingsSectionTitle => 'Supporto';

  @override
  String get feedbackReportSettingsEntryTitle => 'Invia feedback';

  @override
  String get feedbackReportSettingsEntrySubtitle =>
      'Crea un report diagnostico locale e scegli come condividerlo.';

  @override
  String get about_and_legal_capslock => 'INFORMAZIONI E LEGALE';

  @override
  String get feedbackReportScreenTitle => 'Rapporto di feedback';

  @override
  String get feedbackReportPrivacyTitle => 'La privacy prima di tutto';

  @override
  String get feedbackReportPrivacyBody =>
      'Questo report viene generato localmente sul tuo dispositivo. Niente viene inviato automaticamente. Solo ciò che vedi nell\'anteprima viene incluso quando scegli di copiare, salvare, condividere o inviare tramite email. L\'e-mail apre una bozza a feedback@schotte.me in modo che tu possa rivedere, modificare o annullare prima dell\'invio.';

  @override
  String get feedbackReportOptionalNoteTitle => 'Nota facoltativa';

  @override
  String get feedbackReportOptionalNoteLabel => 'La tua nota (facoltativo)';

  @override
  String get feedbackReportOptionalNoteHint =>
      'Descrivi cosa è successo, il comportamento previsto e i passaggi da riprodurre.';

  @override
  String get feedbackReportIncludeSectionTitle => 'Includi nel rapporto';

  @override
  String get feedbackReportIncludeAdaptiveNutrition =>
      'Diagnostica nutrizionale adattiva';

  @override
  String get feedbackReportIncludeBackupRestore =>
      'Backup/ripristino diagnostica';

  @override
  String get feedbackReportIncludePerformance =>
      'Log prestazioni (tempi dei frame)';

  @override
  String get settingsPerformanceLogTitle => 'Log prestazioni';

  @override
  String get settingsPerformanceLogSubtitle =>
      'Mostra su quali schermate vengono persi frame';

  @override
  String get performanceLogIntro =>
      'Registra la frequenza di aggiornamento e gli scatti direttamente su questo dispositivo. Funziona in background e lascia il dispositivo solo se condividi il log.';

  @override
  String get performanceLogDeviceLabel => 'Dispositivo';

  @override
  String get performanceLogDisplayLabel => 'Display';

  @override
  String get performanceLogFramesLabel => 'Frame';

  @override
  String get performanceLogJankLabel => 'Scatti';

  @override
  String get performanceLogStallsLabel => 'Blocchi';

  @override
  String get performanceLogCopyButton => 'Copia';

  @override
  String get performanceLogShareButton => 'Condividi';

  @override
  String get performanceLogCopiedSnack => 'Log prestazioni copiato.';

  @override
  String get performanceLogScreensSection => 'Schermate';

  @override
  String get performanceLogEmpty => 'Nessun frame registrato finora.';

  @override
  String get performanceLogStallsSection => 'Blocchi (thread UI bloccato)';

  @override
  String get performanceLogStartupSection => 'Avvio e ripresa';

  @override
  String get performanceLogStartupEmpty => 'Nessun avvio ancora misurato.';

  @override
  String get performanceLogStartupCold => 'Avvio a freddo';

  @override
  String get performanceLogStartupResume => 'Ripresa';

  @override
  String get performanceLogStartupUnattributed => 'Framework e primo rendering';

  @override
  String get performanceLogSevereLabel => 'gravi';

  @override
  String get performanceLogPauseTitle => 'Sospendi misurazione';

  @override
  String get performanceLogResetTitle => 'Azzera misurazioni';

  @override
  String get performanceLogResetDialogBody =>
      'Tutte le statistiche dei frame e i blocchi registrati verranno eliminati. La misurazione ripartirà da zero.';

  @override
  String get performanceLogResetConfirm => 'Azzera';

  @override
  String get performanceLogResetDoneSnack => 'Misurazioni azzerate.';

  @override
  String get feedbackReportIncludeUserNote => 'Nota per l\'utente';

  @override
  String get feedbackReportGeneratePreview => 'Mostra anteprima';

  @override
  String get feedbackReportHidePreview => 'Nascondi anteprima';

  @override
  String get feedbackReportPreviewTitle => 'Anteprima';

  @override
  String get feedbackReportActionCopy => 'Copia';

  @override
  String get feedbackReportActionSave => 'Salva';

  @override
  String get feedbackReportActionShare => 'Condividere';

  @override
  String get feedbackReportActionEmail => 'E-mail';

  @override
  String get feedbackReportCopied => 'Rapporto copiato negli appunti.';

  @override
  String get feedbackReportSavedToTemporaryFile =>
      'Salvato in un file di rapporto temporaneo.';

  @override
  String get feedbackReportShareCompleted => 'Foglio di condivisione aperto.';

  @override
  String get feedbackReportShareCanceled => 'Condivisione annullata.';

  @override
  String get feedbackReportEmailOpenFailed =>
      'Impossibile aprire l\'app di posta elettronica.';

  @override
  String get feedbackReportEmailSubject =>
      'Rapporto di feedback di Train Libre';

  @override
  String get feedbackReportReportTitle => 'Rapporto di feedback di Train Libre';

  @override
  String get feedbackReportReportGeneratedAt => 'Generato';

  @override
  String get feedbackReportReportAppVersion => 'Versione dell\'app';

  @override
  String get feedbackReportReportBuildNumber => 'Numero di costruzione';

  @override
  String get feedbackReportReportPlatform => 'Piattaforma';

  @override
  String get feedbackReportReportOsVersion => 'Versione del sistema operativo';

  @override
  String get feedbackReportUnavailable => 'non disponibile';

  @override
  String get feedbackReportSectionUserNote => 'Nota per l\'utente';

  @override
  String get feedbackReportSectionAdaptiveNutrition =>
      'Diagnostica nutrizionale adattiva';

  @override
  String get feedbackReportSectionBackupRestore =>
      'Backup/ripristino diagnostica';

  @override
  String get attribution_and_license => 'Attribuzione e licenze';

  @override
  String get data_from_off_and_wger =>
      'Dati provenienti da Open Food Facts e wger.';

  @override
  String get app_version => 'Versione dell\'app';

  @override
  String get all_measurements => 'TUTTE LE MISURE';

  @override
  String get all_measurements_no_cap => 'Tutte le misurazioni';

  @override
  String get date_and_time_of_measurement => 'Data e ora della misurazione';

  @override
  String get onbWelcomeTitle => 'Benvenuti su Train Libre';

  @override
  String get onbWelcomeBody =>
      'Iniziamo definendo obiettivi personali per guidare l’allenamento e l’alimentazione.';

  @override
  String get onbTrackTitle => 'Tieni traccia di tutto';

  @override
  String get onbTrackBody =>
      'Registra nutrizione, allenamenti e misurazioni, tutto in un unico posto.';

  @override
  String get onbPrivacyTitle => 'Prima offline e privacy';

  @override
  String get onbPrivacyBody =>
      'Train Libre conserva i dati principalmente sul dispositivo. Le funzioni facoltative possono inviarli o copiarli all’esterno.';

  @override
  String get onbFinishTitle => 'Tutto pronto';

  @override
  String get onbFinishBody =>
      'Sei pronto per esplorare l\'app. Puoi modificare le impostazioni in qualsiasi momento.';

  @override
  String get onbFinishCta => 'Andiamo!';

  @override
  String get onbShowTutorialAgain => 'Mostra di nuovo l\'onboarding';

  @override
  String get appTourOfferTitle => 'Vuoi fare un breve tour dell\'app?';

  @override
  String get appTourOfferBody =>
      'Ottieni una breve panoramica delle principali aree dell\'app. Puoi saltare ora e riavviare più tardi in Impostazioni.';

  @override
  String get appTourOfferStart => 'Inizia il giro';

  @override
  String get appTourOfferSkip => 'Forse più tardi';

  @override
  String get appTourSkip => 'Saltare';

  @override
  String get appTourNext => 'Prossimo';

  @override
  String get appTourDone => 'Fatto';

  @override
  String get appTourStepNavigationTitle => 'Navigazione principale';

  @override
  String get appTourStepNavigationBody =>
      'Utilizza le schede in basso per spostarti tra Diario, Allenamento, Statistiche e Nutrizione.';

  @override
  String get appTourStepQuickActionsTitle => 'Azioni rapide';

  @override
  String get appTourStepQuickActionsBody =>
      'Tocca il pulsante più per aggiungere rapidamente cibo, liquidi, misurazioni, allenamenti e altro ancora.';

  @override
  String get appTourStepDiaryTitle => 'Diario';

  @override
  String get appTourStepDiaryBody =>
      'Il diario è la tua panoramica quotidiana. Tieni traccia dei pasti, dell\'idratazione, degli integratori e della tua giornata a colpo d\'occhio.';

  @override
  String get appTourStepWorkoutTitle => 'Allenamento';

  @override
  String get appTourStepWorkoutBody =>
      'Allenamento è il luogo in cui inizi le sessioni, gestisci le routine e rivedi la cronologia degli allenamenti.';

  @override
  String get appTourStepNutritionTitle => 'Nutrizione';

  @override
  String get appTourStepNutritionBody =>
      'La nutrizione ti aiuta a pianificare i pasti, rivedere gli obiettivi e accedere a strumenti come i modelli di pasto.';

  @override
  String get appTourStepStatisticsTitle => 'Statistiche';

  @override
  String get appTourStepStatisticsBody =>
      'Le statistiche mostrano tendenze e progressi in modo che tu possa capire come cambiano i tuoi dati nel tempo.';

  @override
  String get appTourRestartTitle => 'Guarda il tour dell\'app';

  @override
  String get appTourRestartSubtitle =>
      'Rivedi l\'introduzione e le funzioni principali';

  @override
  String get onbSetGoalsCta => 'Stabilisci obiettivi';

  @override
  String get onbHeaderTitle => 'Esercitazione';

  @override
  String get onbHeaderSkip => 'Saltare';

  @override
  String get onbBack => 'Indietro';

  @override
  String get onbNext => 'Prossimo';

  @override
  String get onbGuideTitle => 'Come funziona questo tutorial';

  @override
  String get onbGuideBody =>
      'Scorri tra le diapositive o utilizza Successivo. Tocca i pulsanti su ciascuna diapositiva per provare le funzionalità. Puoi terminare in qualsiasi momento con Salta.';

  @override
  String get onbCtaOpenNutrition => 'Nutrizione aperta';

  @override
  String get onbCtaLearnMore => 'Saperne di più';

  @override
  String get onbBadgeDone => 'Fatto';

  @override
  String get onbTipSetGoals => 'Suggerimento: modifica prima gli obiettivi';

  @override
  String get onbTipAddEntry => 'Suggerimento: aggiungi una voce oggi';

  @override
  String get onbTipLocalControl => 'Puoi controllare tutti i dati localmente';

  @override
  String get onbTrackHowBody =>
      'Come registrare la nutrizione:\n• Aprire la scheda Cibo.\n• Tocca il pulsante +.\n• Cerca prodotti o scansiona un codice a barre.\n• Modificare porzione e tempo.\n• Salva sul tuo diario.';

  @override
  String get onbMeasureTitle => 'Tieni traccia delle misurazioni';

  @override
  String get onbMeasureBody =>
      'Come aggiungere misure:\n• Aprire la scheda Statistiche.\n• Tocca il pulsante +.\n• Scegli un parametro (ad esempio peso, vita, grasso corporeo).\n• Immettere valore e ora.\n• Salva nella tua cronologia.';

  @override
  String get onbTipMeasureToday =>
      'Suggerimento: aggiungi il peso di oggi per iniziare il grafico';

  @override
  String get onbTrainTitle => 'Allenati con routine';

  @override
  String get onbTrainBody =>
      'Crea una routine e inizia un allenamento:\n• Apri la scheda Treno.\n• Tocca Crea routine per aggiungere esercizi e serie.\n• Salvare la routine.\n• Tocca Avvia per iniziare oppure utilizza “Inizia allenamento a vuoto”.';

  @override
  String get onbTipStartWorkout =>
      'Suggerimento: avvia un allenamento vuoto per registrare una sessione veloce';

  @override
  String get unitsSection => 'Unità';

  @override
  String get weightUnit => 'Unità di peso';

  @override
  String get lengthUnit => 'unità di lunghezza';

  @override
  String get comingSoon => 'Prossimamente';

  @override
  String get noFavorites => 'Nessun preferito';

  @override
  String get nothingTrackedYet => 'Niente ancora tracciato';

  @override
  String snackbarBarcodeNotFound(String barcode) {
    return 'Nessun prodotto trovato per il codice a barre \"$barcode\".';
  }

  @override
  String get categoryHint => 'per esempio. Petto, schiena, gambe...';

  @override
  String get validatorPleaseEnterCategory => 'Inserisci una categoria.';

  @override
  String get dialogEnterPasswordImport =>
      'Inserisci la password per importare il backup';

  @override
  String get dataManagementBackupTitle => 'Backup dei dati di Train Libre';

  @override
  String get dataManagementBackupDescription =>
      'Esegui il backup o ripristina i dati Train Libre e le immagini di anteprima. Le foto originali restano su questo dispositivo.';

  @override
  String get exportEncrypted => 'Esporta crittografato';

  @override
  String get dialogPasswordForExport =>
      'Password per l\'esportazione crittografata';

  @override
  String get snackbarEncryptedBackupShared => 'Backup crittografato condiviso.';

  @override
  String get exportFailed => 'Esportazione non riuscita.';

  @override
  String get csvExportTitle => 'Esportazione dati';

  @override
  String get csvExportDescription =>
      'Esporta dati selezionati in file CSV oppure tutti i dati personali tabellari in una cartella di lavoro Excel. Per ripristinare i dati, usa un backup.';

  @override
  String get snackbarSharingNutrition => 'Condivido il diario nutrizionale...';

  @override
  String get snackbarExportFailedNoEntries =>
      'Esportazione non riuscita. Potrebbero non esserci ancora voci.';

  @override
  String get snackbarSharingMeasurements => 'Condivisione delle misurazioni...';

  @override
  String get snackbarSharingWorkouts =>
      'Condivisione della cronologia degli allenamenti...';

  @override
  String get mapExercisesTitle => 'Esercizi sulla mappa';

  @override
  String get mapExercisesDescription =>
      'Mappa i nomi sconosciuti dai log agli esercizi wger.';

  @override
  String get mapExercisesButton => 'Inizia la mappatura';

  @override
  String get autoBackupTitle => 'Backup automatici';

  @override
  String get autoBackupDescription =>
      'Salva periodicamente un backup nella cartella. Cartella corrente:';

  @override
  String get autoBackupDefaultFolder =>
      'Documenti/backup dell\'app (impostazione predefinita)';

  @override
  String get autoBackupChooseFolder => 'Scegli Cartella';

  @override
  String get autoBackupCopyPath => 'Copia percorso';

  @override
  String get autoBackupRunNow => 'Verifica ed esegui il backup auto ora';

  @override
  String get icloudAutoBackupTitle => 'Backup automatico iCloud';

  @override
  String get icloudAutoBackupDescription =>
      'Sincronizza automaticamente il tuo database su iCloud Drive ogni volta che l\'app va in background. I tuoi dati possono essere ripristinati su un nuovo dispositivo o dopo una reinstallazione.';

  @override
  String get icloudBackupNow => 'Esegui il backup su iCloud ora';

  @override
  String get icloudBackupUploading => 'Caricamento in corso…';

  @override
  String get icloudBackupSuccess => 'Backup caricato con successo.';

  @override
  String get icloudBackupFailed =>
      'Backup non riuscito. Controlla la tua connessione iCloud.';

  @override
  String get autoBackupRequestAccessSubtitle =>
      'Per eseguire il backup automatico dei tuoi dati, Train Libre necessita dell\'accesso a una cartella di tua scelta. I tuoi backup verranno archiviati lì.';

  @override
  String get snackbarAutoBackupSuccess => 'Backup automatico completato.';

  @override
  String get snackbarAutoBackupFailed =>
      'Il backup automatico non è riuscito o è stato annullato.';

  @override
  String get localDataDeletionCardTitle => 'Dati dell\'app locale';

  @override
  String get localDataDeletionCardDescription =>
      'Elimina voci, allegati, impostazioni e promemoria da questo dispositivo.';

  @override
  String get deleteAllLocalAppData => 'Elimina tutti i dati dell\'app locale';

  @override
  String get localDataDeletionConfirmTitle =>
      'Eliminare tutti i dati dell\'app locale?';

  @override
  String get localDataDeletionConfirmBody =>
      'Le voci locali, le foto, gli allegati, le impostazioni e le chiavi API salvate verranno eliminati definitivamente. I promemoria verranno annullati. I backup salvati, i file esportati e i dati presso piattaforme sanitarie o altri fornitori verranno conservati.';

  @override
  String get localDataDeletionTypeDeleteLabel =>
      'Digita CANCELLA per confermare';

  @override
  String get localDataDeletionSuccessTitle => 'Dati locali cancellati';

  @override
  String get localDataDeletionSuccessBody =>
      'Train Libre tornerà al suo stato di configurazione iniziale.';

  @override
  String get localDataDeletionFailed =>
      'Impossibile eliminare i dati locali. Per favore riprova.';

  @override
  String get noUnknownExercisesFound => 'Nessun esercizio sconosciuto trovato';

  @override
  String snackbarAutoBackupFolderSet(String path) {
    return 'Impostazione cartelle per il backup automatico:\n$path';
  }

  @override
  String get snackbarPathCopied => 'Percorso copiato';

  @override
  String get passwordLabel => 'Password';

  @override
  String get descriptionLabel => 'Descrizione';

  @override
  String get involvedMuscles => 'Muscoli coinvolti';

  @override
  String get primaryLabel => 'Primario:';

  @override
  String get secondaryLabel => 'Secondario:';

  @override
  String get noMusclesSpecified => 'Nessun muscolo specificato.';

  @override
  String get frontLabel => 'Fronte';

  @override
  String get backLabel => 'Indietro';

  @override
  String get noSelection => 'Nessuna selezione';

  @override
  String get selectButton => 'Selezionare';

  @override
  String get applyingChanges => 'Applicazione delle modifiche...';

  @override
  String get applyMapping => 'Applica la mappatura';

  @override
  String get mappingSuggestions => 'Suggerimenti';

  @override
  String get mappingSuggestionsEmpty =>
      'Nessun esercizio corrispondente trovato';

  @override
  String get personalData => 'Dati personali';

  @override
  String get personalDataCL => 'DATI PERSONALI';

  @override
  String get macroDistribution => 'Distribuzione dei macronutrienti';

  @override
  String get dialogFinishWorkoutBody =>
      'Sei sicuro di voler finire questo allenamento?';

  @override
  String get attributionText =>
      'Questa app utilizza dati provenienti da fonti esterne:\n\n● Dati degli esercizi da OpenExerciseDB (github.com/rfivesix/OpenExerciseDB), concessi in licenza CC BY-SA 4.0, derivati in parte dal progetto wger (wger.de).\n\n● Database alimentare di Open Food Facts (openfoodfacts.org), disponibile sotto la licenza Open Database License (ODbL).\n\n● Dati nutrizionali degli alimenti di base dal Bundeslebensmittelschlüssel (BLS) 4.0, pubblicato dal Max Rubner-Institut, DOI 10.25826/Data20251217-134202-0, con licenza CC BY 4.0. Train Libre aggiunge traduzioni, alias di ricerca e categorie.';

  @override
  String get errorRoutineNotFound => 'Routine non trovata';

  @override
  String get workoutHistoryEmptyTitle => 'La tua cronologia è vuota';

  @override
  String get workoutSummaryTitle => 'Allenamento completato';

  @override
  String get workoutSummaryExerciseOverview => 'Panoramica degli esercizi';

  @override
  String get nutritionDiary => 'Diario';

  @override
  String get detailedNutrientGoals => 'Nutrienti dettagliati';

  @override
  String get detailedNutrientGoalsCL => 'NUTRIENTI DETTAGLIATI';

  @override
  String get supplementTrackerTitle => 'Monitoraggio degli integratori';

  @override
  String get supplementTrackerDescription =>
      'Tieni traccia di obiettivi, limiti e assunzione.';

  @override
  String get createSupplementTitle => 'Crea supplemento';

  @override
  String get supplementNameLabel => 'Nome del supplemento';

  @override
  String get defaultDoseLabel => 'Dose predefinita';

  @override
  String get unitLabel => 'Unità';

  @override
  String get dailyGoalLabel => 'Obiettivo giornaliero (facoltativo)';

  @override
  String get dailyLimitLabel => 'Limite giornaliero (facoltativo)';

  @override
  String get dailyProgressTitle => 'Progresso quotidiano';

  @override
  String get todaysLogTitle => 'Il diario di oggi';

  @override
  String get logIntakeTitle => 'Registra l\'assunzione';

  @override
  String get emptySupplementGoals =>
      'Imposta obiettivi o limiti per gli integratori per vedere i tuoi progressi qui.';

  @override
  String get emptySupplementLogs =>
      'Ancora nessuna assunzione registrata per oggi.';

  @override
  String get doseLabel => 'Dose';

  @override
  String get settingsDescription => 'Tema, unità, dati e altro ancora';

  @override
  String get settingsAppearance => 'Aspetto';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Leggero';

  @override
  String get themeDark => 'Buio';

  @override
  String get caffeinePrompt => 'Caffeina (facoltativa)';

  @override
  String get caffeineUnit => 'mg per 100 ml';

  @override
  String get profile => 'Profilo';

  @override
  String get measurementWeightCapslock => 'PESO CORPOREO';

  @override
  String get diary => 'Diario';

  @override
  String get analysis => 'Analisi';

  @override
  String get yesterday => 'Ieri';

  @override
  String get dayBeforeYesterday => 'Due giorni fa';

  @override
  String get statistics => 'Statistiche';

  @override
  String get workout => 'Allenamento';

  @override
  String get addFoodTitle => 'aggiungere cibo';

  @override
  String get nutritionExplorerTitle => 'Esploratore della nutrizione';

  @override
  String get myMeals => 'Le mie ricette';

  @override
  String get myMealsCL => 'LE MIE RICETTE';

  @override
  String get nutritionSectionTodayInFocus => 'Oggi in primo piano';

  @override
  String get nutritionSectionMyMeals => 'Le mie ricette';

  @override
  String get emptyStateNutritionRecipesCallout =>
      'Crea la tua prima ricetta per registrare rapidamente i tuoi pasti frequenti.';

  @override
  String get nutritionSectionToolsAndLibrary => 'Strumenti e libreria';

  @override
  String get supplement_caffeine => 'Caffeina';

  @override
  String get supplement_creatine_monohydrate => 'Creatina monoidrato';

  @override
  String get manageSupplementsTitle => 'Gestire gli integratori';

  @override
  String get deleted => 'cancellato';

  @override
  String get operationNotAllowed => 'Questa operazione non è consentita';

  @override
  String get emptySupplements => 'Nessun supplemento disponibile';

  @override
  String get undo => 'Disfare';

  @override
  String get deleteSupplementConfirm =>
      'Sei sicuro di voler eliminare questo supplemento? Tutti i dati storici andranno persi.\n\nSuggerimento: puoi semplicemente annullarne la traccia modificando il supplemento.';

  @override
  String get editSupplementLogTitle => 'Modifica voce';

  @override
  String get deleteSupplementLogConfirm =>
      'Sei sicuro di voler eliminare questa voce?';

  @override
  String get fieldRequired => 'Necessario';

  @override
  String get unitNotSupported => 'Unità non supportata.';

  @override
  String get caffeineUnitLocked => 'Per la caffeina l\'unità è fissa: mg.';

  @override
  String get caffeineMustBeMg => 'La caffeina deve essere registrata in mg.';

  @override
  String get tabCatalogSearch => 'Catalogare';

  @override
  String get tabMeals => 'Ricette';

  @override
  String get emptyCategory => 'Nessuna voce';

  @override
  String get searchSectionBase => 'Alimenti base';

  @override
  String get searchSectionOther => 'Altri risultati';

  @override
  String get mealsComingSoonTitle => 'Ricette (disponibili a breve)';

  @override
  String get mealsComingSoonBody =>
      'Presto sarai in grado di creare le tue ricette da più cibi.';

  @override
  String get mealsEmptyTitle => 'Nessun modello di ricetta salvato';

  @override
  String get mealsEmptyBody =>
      'Crea ricette per registrare rapidamente più alimenti contemporaneamente.';

  @override
  String get mealsEmptyBodyWithShortcut =>
      'Nel diario, utilizza l\'opzione \"Salva come ricetta\" sotto la colazione o la cena per salvare le combinazioni alimentari comuni come modello rapido.';

  @override
  String get mealsCreateManually => 'Crea ricetta manualmente';

  @override
  String get saveMealTemplateShortcut => 'Salva come ricetta';

  @override
  String get mealsCreate => 'Crea ricetta';

  @override
  String get mealsEdit => 'Modifica ricetta';

  @override
  String get mealsDelete => 'Elimina ricetta';

  @override
  String get mealsAddToDiary => 'Aggiungi cibo';

  @override
  String get mealNameLabel => 'Nome della ricetta';

  @override
  String get mealNotesLabel => 'Note';

  @override
  String get mealIngredientsTitle => 'Ingredienti';

  @override
  String get mealAddIngredient => 'Aggiungi ingrediente';

  @override
  String get mealIngredientAmountLabel => 'Quantità';

  @override
  String get mealTotalAmountLabel => 'Quantità totale della ricetta';

  @override
  String get aiMealRawEquivalent => 'Equivalente crudo';

  @override
  String get aiMealServed => 'Servito';

  @override
  String get mealWeightBasisLabel => 'Stato';

  @override
  String get mealWeightBasisRaw => 'Crudo';

  @override
  String get mealWeightBasisCooked => 'Cotto';

  @override
  String get mealPreviewBasisLabel => 'Modifica anteprima tramite';

  @override
  String get mealTotalNutrientsLabel => 'in totale';

  @override
  String mealTotalAmountHint(int grams) {
    return 'Ricetta completa: $grams g. Gli ingredienti vengono ridimensionati proporzionalmente.';
  }

  @override
  String get mealServingCountLabel => 'Porzioni nella ricetta';

  @override
  String get mealServingCountHint => 'Numero di porzioni dell\'intera ricetta.';

  @override
  String get mealCookedWeightLabel => 'Peso finale dopo la cottura';

  @override
  String get mealCookedWeightHint =>
      'Facoltativo: pesa la ricetta cotta per ridimensionare con precisione le porzioni in grammi.';

  @override
  String mealServingsSummary(String count) {
    return '$count porzioni';
  }

  @override
  String mealCookedWeightSummary(String weight) {
    return '$weight g cotti';
  }

  @override
  String get mealPortionAmountLabel => 'Porzioni consumate';

  @override
  String get mealDecreasePortion => 'Riduci di 0,5 porzioni';

  @override
  String get mealIncreasePortion => 'Aumenta di 0,5 porzioni';

  @override
  String mealPortionAmountHint(int count) {
    return 'Ricetta salvata: $count porzioni';
  }

  @override
  String get mealDuplicate => 'Duplica ricetta';

  @override
  String get mealCopySuffix => '(copia)';

  @override
  String get mealDeleteConfirmTitle => 'Elimina ricetta';

  @override
  String mealDeleteConfirmBody(Object name) {
    return 'Sei sicuro di voler eliminare la ricetta \'$name\'? Verranno rimossi anche tutti i suoi ingredienti.';
  }

  @override
  String mealAddedToDiary(Object name) {
    return 'La ricetta \'$name\' è stata aggiunta al tuo diario.';
  }

  @override
  String get mealSaved => 'Ricetta salvata.';

  @override
  String get mealDeleted => 'Ricetta eliminata.';

  @override
  String get confirm => 'Confermare';

  @override
  String get addMealToDiaryTitle => 'Aggiungi al diario';

  @override
  String get mealTypeLabel => 'Ricetta';

  @override
  String get amountLabel => 'Quantità';

  @override
  String get mealAddedToDiarySuccess => 'Ricetta aggiunta al diario';

  @override
  String get error => 'Errore';

  @override
  String get mealsViewTitle => 'Ricette';

  @override
  String get noNotes => 'Nessuna nota';

  @override
  String get ingredientsCapsLock => 'INGREDIENTI';

  @override
  String get nutritionSectionLabel => 'FATTI NUTRIZIONALI';

  @override
  String get nutritionCalculatedForCurrentAmounts => 'per le quantità attuali';

  @override
  String get startCapsLock => 'INIZIO';

  @override
  String get nutritionHubSubtitle =>
      'Scopri approfondimenti, monitora i pasti e pianifica la tua alimentazione qui presto.';

  @override
  String get nutritionHubTitle => 'Nutrizione';

  @override
  String get nutrition => 'Nutrizione';

  @override
  String get changeSetTypTitle => 'Cambia tipo di set';

  @override
  String get settingsVisualStyleTitle => 'Stile visivo';

  @override
  String get settingsVisualStyleStandard => 'Vetro smerigliato';

  @override
  String get settingsVisualStyleLiquid => 'Vetro liquido (fluido)';

  @override
  String get settingsVisualStyleLiquidDesc =>
      'Elementi dell\'interfaccia utente arrotondati e mobili';

  @override
  String get settingsMaterialColorsTitle => 'Colori dei materiali';

  @override
  String get settingsMaterialColorsSubtitle =>
      'Utilizza i colori dinamici di sistema (Material You) invece dell\'accento del marchio Train Libre';

  @override
  String get settingsAppColorTitle => 'Colore dell’app';

  @override
  String get settingsAppColorSubtitle =>
      'Scegli un colore d’accento adattato alla modalità chiara e scura.';

  @override
  String get appColorPresetTrainLibre => 'Train Libre';

  @override
  String get appColorPresetMonochrome => 'Bianco e nero';

  @override
  String get appColorPresetBlue => 'Blu';

  @override
  String get appColorPresetTeal => 'Turchese';

  @override
  String get appColorPresetPurple => 'Viola';

  @override
  String get appColorPresetOrange => 'Arancione';

  @override
  String get appColorPresetRose => 'Rosa';

  @override
  String get appColorPresetCustom => 'Personalizzato';

  @override
  String get appColorPresetSystem => 'Colori di sistema';

  @override
  String get appColorCustomDialogTitle => 'Scegli un colore';

  @override
  String get appColorHexLabel => 'Colore esadecimale';

  @override
  String get appColorHexInvalid =>
      'Inserisci un colore esadecimale di 6 cifre.';

  @override
  String get appColorHexOutOfRange =>
      'Scegli un colore con luminosità tra il 40% e l’82%.';

  @override
  String get appColorHueLabel => 'Tonalità';

  @override
  String get appColorSaturationLabel => 'Saturazione';

  @override
  String get appColorBrightnessLabel => 'Luminosità';

  @override
  String get appColorCancel => 'Annulla';

  @override
  String get appColorApply => 'Applica';

  @override
  String get settingsAppIconSectionTitle => 'Icona dell\'app';

  @override
  String get settingsAppIconSyncTitle => 'Sincronizza con il colore dell\'app';

  @override
  String get settingsAppIconSyncSubtitle =>
      'Abbina automaticamente l\'icona al colore selezionato.';

  @override
  String get settingsAppIconChooseTitle => 'Scegli icona dell\'app';

  @override
  String get settingsAppIconPickerTitle => 'Scegli icona dell\'app';

  @override
  String get settingsAppIconDefaultBadge => 'Predefinita';

  @override
  String get settingsAppIconSwitchFailed =>
      'Impossibile aggiornare l\'icona dell\'app. Riprova.';

  @override
  String get appIconVariantWhite => 'Bianco';

  @override
  String get appIconVariantRed => 'Rosso';

  @override
  String get appIconVariantGold => 'Oro';

  @override
  String get appIconVariantGray => 'Grigio';

  @override
  String get settingsFoodDbSectionTitle => 'Banca dati alimentare';

  @override
  String get settingsFoodDbRegionTitle => 'Regione del database';

  @override
  String get settingsFoodDbRegionSubtitle =>
      'Seleziona la regione del catalogo prodotti Open Food Facts utilizzata.';

  @override
  String get settingsFoodDbRegionCurrent => 'Regione attuale';

  @override
  String get settingsFoodDbRegionDialogTitle =>
      'Scegli la regione del database';

  @override
  String get settingsFoodDbRegionDialogSubtitle =>
      'Questo cambia la sorgente del catalogo Open Food Facts per la ricerca.';

  @override
  String get settingsFoodDbRegionSearchPlaceholder => 'Cerca regione...';

  @override
  String get settingsFoodDbRegionNoResults => 'Nessuna regione trovata';

  @override
  String get settingsFoodDbRegionIssueHint =>
      'Se il tuo Paese non è ancora nell\'elenco, non esitare ad aprire un problema su GitHub e richiedere supporto.';

  @override
  String get settingsFoodDbRegionGermany => 'Germania (DE)';

  @override
  String get settingsFoodDbRegionSwitzerland => 'Svizzera (CH)';

  @override
  String get settingsFoodDbRegionUnitedStates => 'Stati Uniti (US)';

  @override
  String get settingsFoodDbRegionFrance => 'Francia (FR)';

  @override
  String get settingsFoodDbRegionItaly => 'Italia (IT)';

  @override
  String get settingsFoodDbRegionJapan => 'Giappone (JP)';

  @override
  String get settingsFoodDbRegionAustria => 'Austria (AT)';

  @override
  String get settingsFoodDbRegionNetherlands => 'Paesi Bassi (NL)';

  @override
  String get settingsFoodDbRegionSpain => 'Spagna (ES)';

  @override
  String get settingsFoodDbRegionAustralia => 'Australia (AU)';

  @override
  String get settingsFoodDbRegionSweden => 'Svezia (SE)';

  @override
  String get settingsColorfulMacroBadgesTitle => 'Distintivi macro colorati';

  @override
  String get settingsColorfulMacroBadgesSubtitle =>
      'Utilizza anche il design del badge con codice colore della verifica AI nel diario.';

  @override
  String get settingsFoodDbRegionUnitedKingdom => 'Regno Unito (UK)';

  @override
  String settingsFoodDbRegionChanged(String region) {
    return 'Regione del database impostata su $region. Le modifiche verranno applicate al prossimo ciclo di importazione.';
  }

  @override
  String get searchBaseFoodHint => 'Cerca alimenti di base';

  @override
  String get searchNoHits => 'Nessun successo.';

  @override
  String get onbSubtitleWelcome =>
      'Il tuo strumento centrale per fitness, nutrizione e progresso.';

  @override
  String get onbBodyWelcome =>
      'Ti aiutiamo a definire e monitorare i tuoi obiettivi. Registra in modo efficiente allenamenti, alimentazione, integratori e misurazioni del corpo.';

  @override
  String get onbBodyNutritionVisual =>
      'Registra i pasti con pochi clic. Tieni d\'occhio calorie, macronutrienti e acqua per monitorare facilmente il tuo obiettivo.';

  @override
  String get onbBodyMeasurementsVisual =>
      'Visualizza i tuoi progressi. La tabella del peso e della circonferenza rende visibile il tuo successo e ti mantiene motivato.';

  @override
  String get onbBodyWorkoutVisual =>
      'Crea routine e inizia il tuo allenamento in pochi secondi. Set di tronchi, pesi e pause per la massima progressione.';

  @override
  String get onbTitleAppLayout => 'Navigazione e aggiunta rapida';

  @override
  String get onbBodyAppLayout =>
      'La barra inferiore consente il passaggio rapido da un\'area all\'altra. Utilizza il pulsante grande [+] per registrare tutto all\'istante.';

  @override
  String get dataHubTitle => 'Hub dati';

  @override
  String get resumeButton => 'Riprendere';

  @override
  String get onboardingWelcomeTitle => 'Benvenuti su Train Libre';

  @override
  String get onboardingWelcomeSubtitle =>
      'Impostiamo il tuo profilo per ottenere i migliori risultati.';

  @override
  String get onboardingMissionTitle => 'La Nostra Missione';

  @override
  String get onboardingMissionBody =>
      'Train Libre è per i bodybuilder naturali dedicati che richiedono progressi basati sulla scienza e sui dati.';

  @override
  String get onboardingFeatureWorkoutTitle => 'Tracker allenamenti';

  @override
  String get onboardingFeatureWorkoutBody =>
      'Registra le serie (RPE) e segui il recupero muscolare.';

  @override
  String get onboardingFeatureTdeeTitle => 'TDEE adattivo';

  @override
  String get onboardingFeatureTdeeBody =>
      'Un filtro di Kalman integrato calcola il tuo reale consumo calorico.';

  @override
  String get onboardingFeatureNutritionTitle => 'Nutrizione e acqua';

  @override
  String get onboardingFeatureNutritionBody =>
      'Traccia macro, acqua e usa il riconoscimento immagini IA opzionale.';

  @override
  String get onboardingFeaturePrivacyTitle => 'Dati locali e privacy';

  @override
  String get onboardingFeaturePrivacyBody =>
      'Nessun account, nessun cloud obbligatorio. I tuoi dati appartengono a te.';

  @override
  String get onboardingSettingsHint =>
      'Tutte le impostazioni possono essere modificate in seguito in qualsiasi momento nelle Impostazioni.';

  @override
  String get adaptiveRatePerWeekLabel => 'Tasso target settimanale';

  @override
  String get customTargetRateOption => 'Personalizzato';

  @override
  String get customTargetRateDialogTitle => 'Imposta obiettivo personalizzato';

  @override
  String get onboardingNameTitle => 'Come ti chiami?';

  @override
  String get onboardingNameLabel => 'Il tuo nome';

  @override
  String get onboardingProfilePhotoSubtitle =>
      'Aggiungi facoltativamente una foto profilo per rendere il profilo subito tuo.';

  @override
  String get onboardingProfilePhotoAdd => 'Aggiungi foto profilo';

  @override
  String get onboardingNameError => 'Per favore inserisci il tuo nome';

  @override
  String get onboardingDobTitle => 'Quando sei nato?';

  @override
  String get onboardingAgeTitle => 'Quanti anni hai?';

  @override
  String get onboardingDobLabel => 'Data di nascita';

  @override
  String get onboardingDobPlaceholder => 'Seleziona la data di nascita';

  @override
  String get onboardingDobError => 'Seleziona la tua data di nascita';

  @override
  String get onboardingDobUnderageError =>
      'Devi avere almeno 16 anni per utilizzare Train Libre.';

  @override
  String get onboardingWeightTitle => 'Peso attuale';

  @override
  String get onboardingWeightLabel => 'Peso';

  @override
  String get onboardingWeightError => 'Inserisci un peso valido';

  @override
  String get onboardingGoalsTitle => 'I tuoi obiettivi nutrizionali';

  @override
  String get onboardingGoalsSubtitle =>
      'Puoi modificarli in seguito nelle impostazioni.';

  @override
  String get onboardingGoalCalories => 'Calorie giornaliere (kcal)';

  @override
  String get onboardingGoalProtein => 'Proteine ​​(g)';

  @override
  String get onboardingGoalCarbs => 'Carboidrati (g)';

  @override
  String get onboardingGoalFat => 'Grassi (g)';

  @override
  String get onboardingGoalWater => 'Acqua';

  @override
  String get onboardingExperienceLevelTitle =>
      'Quanta esperienza di allenamento hai?';

  @override
  String get onboardingExperienceLevelSubtitle =>
      'Adattiamo i termini e le opzioni dell\'allenamento al tuo livello di preparazione.';

  @override
  String get onboardingNext => 'Prossimo';

  @override
  String get onboardingBack => 'Indietro';

  @override
  String get onboardingFinish => 'Inizia il monitoraggio';

  @override
  String get onboardingAiHealthTitle => 'IA e salute';

  @override
  String get onboardingAiHealthSubtitle =>
      'Configurazione facoltativa: configura il riconoscimento pasti tramite IA con BYOK (Bring Your Own Key) e scegli quali dati sanitari Train Libre può leggere.';

  @override
  String get onboardingOpenSettings => 'Apri';

  @override
  String get onboardingUnitSystemTitle => 'Scegli il tuo sistema di unità';

  @override
  String get onboardingUnitSystemSubtitle =>
      'Puoi modificarlo in seguito in Impostazioni.';

  @override
  String get onboardingUnitMetric => 'Metrico';

  @override
  String get onboardingUnitMetricSubtitle => 'chilogrammi, centimetri, ml';

  @override
  String get onboardingUnitImperial => 'Imperiale';

  @override
  String get onboardingUnitImperialSubtitle => 'libbre, pollici, fl oz';

  @override
  String get onboardingHeightLabel => 'Altezza';

  @override
  String get onboardingHeightTitle => 'Quanto sei alto?';

  @override
  String get onboardingHeightSubtitle =>
      'Trascina il righello verso l\'alto o il basso per impostare la tua altezza.';

  @override
  String get onboardingGenderLabel => 'Genere';

  @override
  String get onboardingBioDataInfo =>
      'La tua età e il sesso biologico determinano le finestre di recupero di base del modello di recupero muscolare e alimentano gli algoritmi della tua Sleep Health Engine.';

  @override
  String get onboardingFieldCannotBeEmpty =>
      'Questo campo non può essere vuoto.';

  @override
  String get onboardingPhysiologicalRangeWarning =>
      'Attenzione: Questo valore è al di fuori dell\'intervallo fisiologico previsto. Le nostre analisi in scienze dello sport e i motori euristici non sono calibrati per metriche estreme. Se questo valore è intenzionale, fai di nuovo clic su \'Avanti\' per procedere comunque.';

  @override
  String get onboardingMeasurementsTitle => 'Misure e baseline';

  @override
  String get onboardingMeasurementsSubtitle =>
      'Imposta la tua baseline attuale per la raccomandazione adattiva.';

  @override
  String get onboardingMeasurementsDisclaimer =>
      'Puoi inserire e registrare peso, grasso corporeo e altre misure in qualsiasi momento nella dashboard.';

  @override
  String get onboardingActivityTitle => 'Quanto sei attivo attualmente?';

  @override
  String get onboardingActivitySubtitle =>
      'La tua attività quotidiana e il cardio esistente aiutano a stimare il tuo dispendio energetico di base. Gli allenamenti futuri non sono inclusi qui.';

  @override
  String get onboardingGoalDecisionTitle =>
      'Vuoi impostare un obiettivo nutrizionale personale?';

  @override
  String get onboardingGoalDecisionSubtitle =>
      'Definisci direzione, peso obiettivo e ritmo. Puoi anche saltare questo passaggio e mantenere il tuo peso attuale.';

  @override
  String get onboardingGoalDecisionSetupNow => 'Imposta ora';

  @override
  String get onboardingGoalDecisionSetupLater => 'Imposta più tardi';

  @override
  String onboardingWaterNeedLabel(String unit) {
    return 'Fabbisogno d\'acqua ($unit)';
  }

  @override
  String get genderMale => 'Maschio';

  @override
  String get genderFemale => 'Femmina';

  @override
  String get genderDiverse => 'Diverso';

  @override
  String get vegan => 'Vegano';

  @override
  String get vegetarian => 'Vegetariano';

  @override
  String get ingredients => 'Ingredienti';

  @override
  String get aiSettingsTitle => 'Funzioni IA';

  @override
  String get aiSettingsDescription =>
      'Configura le funzioni IA come chat e riconoscimento dei pasti.';

  @override
  String get aiProviderSection => 'Fornitore di intelligenza artificiale';

  @override
  String get aiProviderLabel => 'Fornitore';

  @override
  String get aiApiKeySection => 'Chiave API';

  @override
  String get aiApiKeyLabel => 'Chiave API';

  @override
  String get aiApiKeyHint => 'Incolla qui la tua chiave API';

  @override
  String get aiSaveKey => 'Salva chiave';

  @override
  String get aiTestConnection => 'Test';

  @override
  String get aiTestSuccess => 'Connessione riuscita!';

  @override
  String get aiStoredKeyHint => 'Salvata. Lascia vuoto per mantenerla.';

  @override
  String get foodOftenPaired => 'Spesso con';

  @override
  String get foodViewSuggestion => 'Vedi';

  @override
  String get aiKeySaved => 'Chiave API salvata in modo sicuro.';

  @override
  String get aiPrivacySection => 'Privacy AI';

  @override
  String get aiPrivacyDisclosure =>
      'Le funzioni IA possono inviare testo, immagini e contesto al modello utilizzato. La chat può passare a un altro fornitore configurato. L’accesso ai dati salvati richiede un’autorizzazione, salvo approvazione automatica attiva. Consulta i termini del fornitore; le chiavi API usano l’archivio protetto della piattaforma.';

  @override
  String get aiMealCapture => 'Pasto AI';

  @override
  String get aiChatAction => 'Chat AI';

  @override
  String get aiCaptureTitle => 'Cattura pasto AI';

  @override
  String get aiCaptureTabPhoto => 'Foto';

  @override
  String get aiCaptureTabText => 'Testo';

  @override
  String get aiCapturePhotoHint =>
      'Scatta o seleziona fino a 4 foto del tuo pasto.';

  @override
  String get aiCaptureTextHint =>
      'Descrivi il tuo pasto (es. \"Pollo alla griglia con riso e insalata\")...';

  @override
  String get aiAnalyzeButton => 'Analizzare';

  @override
  String get aiAnalyzing => 'Analizzando il tuo pasto...';

  @override
  String get aiReviewTitle => 'Suggerimenti per la revisione';

  @override
  String aiReviewFoundItems(int count) {
    return 'L\'intelligenza artificiale ha trovato $count elementi';
  }

  @override
  String get aiReviewNoMatch => 'Nessuna corrispondenza: tocca per cercare';

  @override
  String get aiValidationCandidateSelectionRequired =>
      'Controlla e modifica gli ingredienti prima di salvare.';

  @override
  String aiReviewUncertain(int percent) {
    return 'Incerto ($percent%)';
  }

  @override
  String get aiReviewConfidence => 'Fiducia';

  @override
  String get aiReviewAddItem => 'Aggiungi l\'articolo manualmente';

  @override
  String get aiReviewReplaceItem => 'Sostituisci l\'articolo';

  @override
  String get aiReviewSaveToDiary => 'Salva nel diario';

  @override
  String aiReviewTokensUsed(int count) {
    return '$count token';
  }

  @override
  String get aiReviewTokensPending => 'aggiornamento…';

  @override
  String get aiReviewTokensUnknown => 'Utilizzo IA: non disponibile';

  @override
  String get aiReviewPreliminaryNutrition =>
      'Valori nutrizionali provvisori – verifica in corso.';

  @override
  String get aiReviewScanFailed =>
      'La scansione non è stata completata. Torna indietro e riprova.';

  @override
  String get aiReviewScanTimedOut =>
      'La richiesta IA ha impiegato troppo tempo. La scansione è stata interrotta. Torna indietro e riprova.';

  @override
  String get aiReviewAdjustPortions => 'Modifica stima';

  @override
  String get aiReviewPortionsLarger => 'Porzioni più grandi';

  @override
  String get aiReviewPortionsSmaller => 'Porzioni più piccole';

  @override
  String get aiReviewFeedbackHint =>
      'Descrivi cosa ha sbagliato l\'intelligenza artificiale...';

  @override
  String get aiReviewRetryButton => 'Riprova con feedback';

  @override
  String get aiReviewFeedbackSection => 'Correzione';

  @override
  String get aiErrorNoKey =>
      'Nessuna chiave API configurata. Impostane una in Impostazioni → Funzioni IA.';

  @override
  String get aiErrorNetwork =>
      'Errore di rete. Controlla la connessione e riprova.';

  @override
  String get aiErrorAuth =>
      'Autenticazione non riuscita. Controlla la tua chiave API.';

  @override
  String get aiErrorParse =>
      'Impossibile comprendere la risposta dell\'IA. Per favore riprova.';

  @override
  String get aiErrorRateLimit =>
      'Troppe richieste. Per favore aspetta un momento.';

  @override
  String get aiEnableTitle => 'Abilita funzionalità AI';

  @override
  String get aiEnableSubtitle =>
      'Attiva le funzioni IA come chat e riconoscimento dei pasti. Disattivandola, tutti i punti di accesso all’IA vengono nascosti.';

  @override
  String get aiNutritionEngineLabel => 'Metodo di stima nutrizionale';

  @override
  String get aiNutritionEngineSubtitle =>
      'La stima diretta salva i nutrienti senza cercare nel database degli alimenti. La modalità catalogo continua a usare il catalogo locale.';

  @override
  String get aiNutritionEngineEstimate => 'Stima diretta AI';

  @override
  String get aiNutritionEngineCatalog => 'Catalogo alimentare locale';

  @override
  String get aiDirectEstimateLabel => 'Stima AI';

  @override
  String get aiFloatingAssistantTitle => 'Mostra l’assistente IA flottante';

  @override
  String get aiFloatingAssistantSubtitle =>
      'Mostra la nuvola IA sopra l’app. La chat IA resta disponibile dal menu Aggiungi quando la nuvola è nascosta.';

  @override
  String get aiStatusAndFeaturesSectionTitle => 'Stato e funzionalità';

  @override
  String get aiProviderSectionTitle => 'Modello IA e fornitore';

  @override
  String get aiAdvancedOptionsTitle => 'Opzioni avanzate';

  @override
  String get aiCustomInstructionsTitle =>
      'Istruzioni globali sull\'intelligenza artificiale';

  @override
  String get aiCustomInstructionsSubtitle =>
      'Fornisci all\'IA regole fisse (ad esempio allergie, cibi vietati come \"niente ciotole\" o intolleranze) da seguire ad ogni cattura.';

  @override
  String get aiValidationNoMatchedItemsSaveYet =>
      'Nessun elemento corrispondente può ancora essere salvato.';

  @override
  String get aiValidationNoMatchedIngredientsSaveYet =>
      'Nessun ingrediente abbinato può ancora essere salvato.';

  @override
  String get aiValidationSomeItemsNeedReviewTitle =>
      'Alcuni articoli necessitano di revisione';

  @override
  String get aiValidationSomeIngredientsNeedReviewTitle =>
      'Alcuni ingredienti necessitano di revisione';

  @override
  String get aiValidationSaveMatchedItemsButton =>
      'Salva gli elementi abbinati';

  @override
  String get aiValidationSaveMatchedIngredientsButton =>
      'Salva gli ingredienti abbinati';

  @override
  String get aiValidationValidationPassedTitle => 'Convalida superata';

  @override
  String get aiValidationReviewSuggestedTitle => 'Recensione suggerita';

  @override
  String get aiValidationMacroFitValidatedTitle =>
      'Adattamento macro convalidato';

  @override
  String get aiValidationNeedsReviewTitle => 'Necessita di revisione';

  @override
  String get aiValidationRepairLimitReachedReview =>
      'Limite di riparazione automatica raggiunto. Si prega di rivedere prima di salvare.';

  @override
  String get aiValidationRecentMealContextIncluded =>
      'È stato incluso il contesto del pasto recente.';

  @override
  String get aiValidationGeneratedWithoutRecentMealHistory =>
      'Generato senza cronologia recente dei pasti.';

  @override
  String get aiValidationApiKeyRequiredTitle => 'Chiave API obbligatoria';

  @override
  String aiValidationScoreLabel(int score) {
    return 'Punteggio $score/100';
  }

  @override
  String aiValidationDeltaSummary(
    int kcalDelta,
    int proteinDelta,
    int carbsDelta,
    int fatDelta,
  ) {
    return 'Delta: $kcalDelta kcal · ${proteinDelta}g Proteine ​​· ${carbsDelta}g Carboidrati · ${fatDelta}g Grassi';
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
          'Gli elementi $unmatchedCount non hanno una corrispondenza nel database locale e non verranno salvati.',
      one: '1 elemento non ha una corrispondenza nel database locale e non verra salvato.',
    );
    return '$_temp0';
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
          'Gli ingredienti $unmatchedCount non hanno una corrispondenza nel database locale e non verranno salvati.',
      one: '1 ingrediente non ha una corrispondenza nel database locale e non verra salvato.',
    );
    return '$_temp0';
  }

  @override
  String get aiValidationEmptyItemName =>
      'Un articolo non ha un nome alimentare.';

  @override
  String aiValidationDuplicateItemMerged(String name) {
    return 'Le voci \"$name\" duplicate sono state unite prima della convalida.';
  }

  @override
  String get aiValidationInvalidQuantity =>
      'La quantità deve essere maggiore di 0 g.';

  @override
  String get aiValidationTinyQuantity =>
      'La quantità è molto piccola; rivedere la quantità in grammi.';

  @override
  String get aiValidationExtremeQuantity =>
      'La quantità è incredibilmente alta per un pasto.';

  @override
  String get aiValidationLargeQuantity =>
      'La quantità è insolitamente grande; rivedere la quantità in grammi.';

  @override
  String get aiValidationLowAiConfidence =>
      'La fiducia dell\'IA è bassa per questo elemento.';

  @override
  String get aiValidationUnmatchedItem =>
      'Non è stata trovata alcuna corrispondenza nel database locale.';

  @override
  String get aiValidationWeakDbMatch =>
      'La corrispondenza del database locale è debole.';

  @override
  String get aiValidationPartialDbMatch =>
      'La corrispondenza del database locale è parziale.';

  @override
  String get aiValidationAmbiguousDbMatch =>
      'Diverse corrispondenze di database locali sembrano altrettanto plausibili.';

  @override
  String get aiValidationStateMismatch =>
      'Lo stato dell\'elemento AI potrebbe non corrispondere alla voce del database.';

  @override
  String get aiValidationZeroNutritionMatch =>
      'La voce del database corrispondente non contiene dati nutrizionali utilizzabili.';

  @override
  String get aiValidationImplausibleFoodDensity =>
      'Il cibo abbinato ha kcal insolitamente elevate per 100 g.';

  @override
  String get aiValidationMacroEnergyMismatch =>
      'I macronutrienti alimentari abbinati non si allineano bene con le kcal.';

  @override
  String get aiValidationImplausibleItemNutrition =>
      'La nutrizione per questa quantità è insolitamente alta.';

  @override
  String get aiValidationEmptyMeal => 'L\'IA non ha restituito alcun pasto.';

  @override
  String get aiValidationAllItemsUnmatched =>
      'Nessun articolo può essere abbinato al database alimentare locale.';

  @override
  String aiValidationPartialUnmatchedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Gli elementi $count non possono essere salvati finché non vengono abbinati.',
      one: '1 elemento non puo essere salvato finche non viene abbinato.',
    );
    return '$_temp0';
  }

  @override
  String get aiValidationZeroTotalKcal =>
      'Gli articoli abbinati producono 0 kcal.';

  @override
  String get aiValidationCaptureTotalKcalExtreme =>
      'Le kcal totali sono incredibilmente alte per un pasto catturato.';

  @override
  String get aiValidationCaptureTotalKcalHigh =>
      'Le kcal totali sono insolitamente alte; rivedere porzioni.';

  @override
  String get aiValidationMacroTotalExtreme =>
      'I macro totali sono incredibilmente alti.';

  @override
  String get aiValidationMacroTotalHigh =>
      'I macro totali sono insolitamente alti; rivedere porzioni.';

  @override
  String aiValidationTargetKcalMismatch(int delta) {
    return 'Le calorie mancano l\'obiettivo di $delta kcal.';
  }

  @override
  String aiValidationTargetProteinMismatch(int delta) {
    return 'Le proteine ​​mancano il bersaglio di ${delta}g.';
  }

  @override
  String aiValidationTargetCarbsMismatch(int delta) {
    return 'I carboidrati mancano l\'obiettivo di ${delta}g.';
  }

  @override
  String aiValidationTargetFatMismatch(int delta) {
    return 'Fat manca il bersaglio di ${delta}g.';
  }

  @override
  String aiValidationUnknownIssue(String code) {
    return 'Problema di convalida: $code';
  }

  @override
  String get currentlyTracking => 'Attualmente';

  @override
  String get currentlyTrackingDesc =>
      'Mostra nell\'hub di monitoraggio giornaliero';

  @override
  String get filter3Months => '3 mesi';

  @override
  String get filter6Months => '6 mesi';

  @override
  String get sectionConsistency => 'Coerenza e frequenza';

  @override
  String get metricsWorkoutsWeek => 'Allenamenti (settimana)';

  @override
  String get metricsCurrentStreak => 'Serie attuale';

  @override
  String get metricsActiveWeeks => 'settimane attive';

  @override
  String get placeholderCalendarHeatmap =>
      'Visualizzazione della mappa termica del calendario';

  @override
  String get consistencyTrackerTitle => 'Ritmo di allenamento';

  @override
  String get consistencyTrackerComingSoon =>
      'Monitoraggio della coerenza e delle abitudini (disponibile a breve)';

  @override
  String get sectionMuscleVolume => 'Gruppi muscolari e volume';

  @override
  String get metricsTopTrained => 'I più preparati';

  @override
  String get metricsMostNeglected => 'I più trascurati';

  @override
  String get placeholderMuscleHeatmap => 'Mappa termica muscolare visiva';

  @override
  String get muscleAnalyticsTitle => 'Analisi dei gruppi muscolari';

  @override
  String get muscleAnalyticsComingSoon =>
      'Volume muscolare e mappe di calore (disponibile a breve)';

  @override
  String get sectionPerformance => 'Prestazioni e PR';

  @override
  String get metricsRecentPrs => 'PR recenti';

  @override
  String get metricsVolumeLifted => 'Volume';

  @override
  String get metricsMostImproved => 'Molto migliorato';

  @override
  String get exerciseAnalyticsTitle => 'Analisi degli esercizi';

  @override
  String get exerciseAnalyticsSubtitle => 'Cerca e analizza esercizi specifici';

  @override
  String get prDashboardTitle => 'Cruscotto PR';

  @override
  String get prDashboardComingSoon =>
      'Record e progressi (disponibile a breve)';

  @override
  String get exerciseAnalyticsComingSoon =>
      'Ricerca degli esercizi e tendenze specifiche (disponibile a breve)';

  @override
  String get sectionRecovery => 'Recupero';

  @override
  String get metricsMuscleReadiness => 'Prontezza muscolare';

  @override
  String get recoveryTrackerTitle => 'Monitoraggio del recupero';

  @override
  String get recoveryTrackerComingSoon =>
      'Prontezza muscolare e affaticamento (disponibile a breve)';

  @override
  String get recoveryOverallInsufficientData =>
      'Dati insufficienti per informazioni dettagliate sul recupero';

  @override
  String recoveryHubCountsSummary(int recovering, int ready, int fresh) {
    return 'In recupero: $recovering Pronto: $ready Fresco: $fresh';
  }

  @override
  String get recoveryHubNoDataSummary =>
      'Continua a registrare gli allenamenti per sbloccare informazioni dettagliate sul recupero.';

  @override
  String get recoveryByMuscleTitle => 'Recupero muscolare';

  @override
  String get recoveryStateRecovering => 'Recupero';

  @override
  String get recoveryStateReady => 'Pronto';

  @override
  String get recoveryStateFresh => 'Fresco';

  @override
  String get recoveryStateUnknown => 'Sconosciuto';

  @override
  String recoveryReadyInHours(int hours) {
    return 'Pronto tra circa $hours h';
  }

  @override
  String recoveryFreshInHours(int hours) {
    return 'Completamente recuperato tra circa $hours h';
  }

  @override
  String get recoveryStillRecovering => 'Ancora in recupero';

  @override
  String get recoveryReadyForNormalTraining =>
      'Pronto per un allenamento normale';

  @override
  String get recoveryFreshForFullTraining =>
      'Fresco · pronto per un carico completo';

  @override
  String get recoveryDetailLastSession => 'Ultima sessione';

  @override
  String get recoveryNoRecentLoad => 'Nessun carico significativo registrato';

  @override
  String get recoveryDetailEquivalentSets => 'serie equivalenti';

  @override
  String get recoveryDataConfidence => 'Affidabilità dei dati';

  @override
  String get recoveryDetailEligibleSets => 'serie incluse';

  @override
  String get recoveryDetailResidualLoad => 'carico residuo';

  @override
  String get recoveryDetailDirectLoad => 'carico diretto';

  @override
  String get recoveryDetailIndirectLoad => 'carico indiretto';

  @override
  String get recoveryDetailAverageRir => 'RIR medio';

  @override
  String get recoveryDetailAverageRpe => 'RPE medio';

  @override
  String get recoveryMovementPatterns => 'Schemi di movimento';

  @override
  String get recoveryDetailForecast => 'Previsione';

  @override
  String get recoveryDetailRirData => 'Dati RPE';

  @override
  String recoveryCompactHours(int hours) {
    return '≈ $hours h';
  }

  @override
  String recoverySessionLoadAndAge(String load, int hours) {
    return '$load unità di carico · $hours h fa';
  }

  @override
  String recoveryLastSessionDetails(String load, int hours) {
    return 'Ultima sessione: $load unità di carico · $hours h fa';
  }

  @override
  String recoveryRirCoverage(int covered, int total) {
    return 'RPE registrato per $covered serie su $total';
  }

  @override
  String recoveryLastLoadedHours(int hours) {
    return 'Ultimo caricamento significativo: $hours h fa';
  }

  @override
  String get recoveryFatigueContextHigh =>
      'Contesto di affaticamento: affaticamento elevato della sessione';

  @override
  String get recoveryFatigueContextBaseline =>
      'Contesto della fatica: fatica della sessione di base';

  @override
  String recoveryExplanationWithHighFatigue(String muscle, int hours) {
    return '$muscle: ultimo carico significativo $hours h fa, con affaticamento elevato durante la sessione.';
  }

  @override
  String recoveryExplanationBasic(String muscle, int hours) {
    return '$muscle: l\'ultimo carico significativo $hours h fa.';
  }

  @override
  String get recoveryHeuristicDisclaimer =>
      'Si tratta di un\'euristica conservativa basata sul recente caricamento significativo e sullo sforzo della sessione. Non è una misurazione del recupero medico.';

  @override
  String get recoveryReadinessLabel => 'Prontezza';

  @override
  String recoveryRecentLoad(String sets) {
    return 'Ultimo caricamento: $sets set equivalenti';
  }

  @override
  String recoveryLastLoadPressure(String level) {
    return 'Ultima pressione di carico: $level';
  }

  @override
  String get recoveryPressureLow => 'Basso';

  @override
  String get recoveryPressureModerate => 'moderare';

  @override
  String get recoveryPressureHigh => 'alto';

  @override
  String get recoveryPressureVeryHigh => 'molto alto';

  @override
  String recoveryCurrentWindow(int recoveringUpper, int readyUpper) {
    return 'Finestra corrente: recupero fino alle $recoveringUpper h circa, pronto fino alle $readyUpper h circa.';
  }

  @override
  String recoveryWindowHeuristic(int from, int to) {
    return 'Finestra attuale: recupero fino alle $from h circa, pronto fino alle $to h circa.';
  }

  @override
  String get recoveryRadarHeuristicCaption =>
      'Panoramica radar della prontezza attuale per muscolo. I badge di stato rimangono il segnale principale.';

  @override
  String get recoveryNoDataBody =>
      'Non è stato ancora registrato un carico di allenamento significativo sufficiente per stimare il recupero muscolare.';

  @override
  String get sectionBodyNutrition => 'Corpo e nutrizione';

  @override
  String get statisticsSectionTraining => 'Formazione';

  @override
  String get statisticsSectionBody => 'Corpo';

  @override
  String get statisticsEditCardsTitle => 'Modifica statistiche';

  @override
  String get statisticsPinnedTitle => 'In evidenza';

  @override
  String get statisticsAddCardsTitle => 'Altre statistiche';

  @override
  String get statisticsMicronutrientsTitle => 'Micronutrienti';

  @override
  String get statisticsMicronutrientsCoverage =>
      'Solo per gli alimenti BLS registrati';

  @override
  String get statisticsMicronutrientsPreviewSubtitle =>
      'Vitamine, minerali e altri nutrienti';

  @override
  String get statisticsMicronutrientsNoData => 'Nessun alimento BLS registrato';

  @override
  String get statisticsAveragePerLoggedDay => 'Media per giorno registrato';

  @override
  String get statisticsMicronutrientsLoggedDays => 'giorni registrati';

  @override
  String statisticsMicronutrientsNutrientCoverage(int count) {
    return 'Valore registrato in $count giorni';
  }

  @override
  String get diaryMicronutrientsAction =>
      'Vedi i micronutrienti di questo giorno';

  @override
  String get statisticsWaterDailyAverage => 'Media giornaliera';

  @override
  String get statisticsWaterNoData => 'Nessuna bevanda registrata';

  @override
  String statisticsWaterGoalProgress(int percent) {
    return '$percent% dell’obiettivo giornaliero';
  }

  @override
  String get statisticsActivityCategory => 'Attività';

  @override
  String get statisticsPinnedEmptyHint =>
      'Aggiungi qui sotto le statistiche da visualizzare.';

  @override
  String get statisticsAllDataTitle => 'Tutti i dati';

  @override
  String get statisticsAllDataAction => 'Mostra tutti i dati';

  @override
  String get statisticsRemoveCard => 'Rimuovi statistica';

  @override
  String get statisticsEnableStepTrackingHint =>
      'Abilita il monitoraggio dei passi nelle Impostazioni';

  @override
  String get statisticsNoStepDataYet => 'Nessun dato sui passi ancora';

  @override
  String get statisticsTotalSteps => 'Passi totali';

  @override
  String get statisticsLast7Days => 'Ultimi 7 giorni';

  @override
  String get statisticsLast30Days => 'Ultimi 30 giorni';

  @override
  String get statisticsLast3Months => 'Ultimi 3 mesi';

  @override
  String get statisticsLast6Months => 'Ultimi 6 mesi';

  @override
  String get metricsCurrentWeight => 'Peso attuale';

  @override
  String get metricsAvgCalories => 'Media Calorie';

  @override
  String get placeholderWeightTrend =>
      'Grafico della linea di tendenza del peso';

  @override
  String get exerciseAnalyticsPrsLabel => 'DOCUMENTI PERSONALI';

  @override
  String get exerciseAnalyticsTrendsLabel => 'TENDENZE';

  @override
  String get exerciseAnalyticsNoData =>
      'Nessun dato di tracciamento per questo esercizio.';

  @override
  String get exerciseAnalyticsNotEnoughData => 'Dati insufficienti';

  @override
  String get exerciseAnalyticsChartWeight => 'Peso nel tempo (kg)';

  @override
  String get exerciseAnalyticsChartVolume => 'Volume nel tempo (kg)';

  @override
  String get exerciseAnalyticsChartSets => 'Imposta nel tempo';

  @override
  String get exerciseMetricMaxWeight => 'Peso massimo';

  @override
  String get exerciseMetricVolume => 'Volume';

  @override
  String get exerciseMetricEst1RM => '1RM Stimato';

  @override
  String get exerciseMetricDistance => 'Distanza';

  @override
  String get exerciseMetricDuration => 'Durata';

  @override
  String get exerciseMetricPace => 'Ritmo';

  @override
  String get prBannerBestMaxWeight => 'Miglior peso massimo';

  @override
  String get prBannerBestVolumeSet => 'Miglior set di volumi';

  @override
  String get prBannerBest1RM => 'Miglior 1 ripetizione max';

  @override
  String get newPersonalRecordLabel => 'Nuovo record personale';

  @override
  String get prBadgeTooltip => 'Nuovo record personale!';

  @override
  String get workoutSummaryNewRecordsTitle => 'Nuovi record';

  @override
  String get workoutRecordsTitle => 'Record';

  @override
  String get allTimeRecordsLabel => 'Record di tutti i tempi';

  @override
  String get recentActivityLabel => 'Attività recente';

  @override
  String get prsByRepRangeLabel => 'Miglior set per intervallo di ripetizioni';

  @override
  String get volumeAnalyticsTitle => 'Analisi del volume';

  @override
  String get weeklyTonnageLabel => 'Tonnellaggio settimanale';

  @override
  String get volumeByMuscleLabel => 'Per gruppo muscolare';

  @override
  String get topExercisesLabel => 'I migliori esercizi';

  @override
  String get thisWeekLabel => 'Questa settimana';

  @override
  String get avgPerWeekLabel => 'Media/settimana';

  @override
  String get streakLabel => 'Strisciante';

  @override
  String get trainingCalendarLabel => 'Calendario della formazione';

  @override
  String get workoutsPerWeekLabel => 'Allenamenti a settimana';

  @override
  String get totalWorkoutsLabel => 'Totale';

  @override
  String get weeksLabel => 'Settimane';

  @override
  String get tonnageKgLabel => 'Tonnellaggio (kg)';

  @override
  String get noWorkoutDataLabel =>
      'Nessun dato di allenamento ancora. Inizia la registrazione per vedere le statistiche.';

  @override
  String get analyticsSectionVolumeMuscles => 'Gruppi di volume e muscoli';

  @override
  String get analyticsSectionPerformanceRecords => 'Prestazioni e record';

  @override
  String get analyticsTopVolume => 'I più preparati';

  @override
  String get analyticsLowestVolume => 'Volume più basso';

  @override
  String get analyticsRecentRecords => 'Record recenti';

  @override
  String get analyticsNewBestPerformances => 'Nuovi record personali';

  @override
  String get analyticsTop => 'Top';

  @override
  String analyticsLastWeeks(int weeks) {
    return 'Ultime $weeks settimane';
  }

  @override
  String get analyticsMuscleGroups => 'Gruppi muscolari';

  @override
  String get analyticsStrongestBreakthrough => 'Miglior progresso';

  @override
  String get analyticsRecordOverview => 'Panoramica record';

  @override
  String get analyticsRecentlySet => 'Stabiliti di recente';

  @override
  String get analyticsByRepetitionRange => 'Per ripetizioni';

  @override
  String analyticsPerfWithReps(String weight, int reps, Object unit) {
    return '$weight $unit x $reps';
  }

  @override
  String get analyticsKgThisWeek => 'kg (questa settimana)';

  @override
  String get analyticsRecoverySummary => '3 in convalescenza, 8 pronti';

  @override
  String get analyticsViewDetails => 'Visualizza i dettagli';

  @override
  String get analyticsRepRangeSuffix => 'ripetizioni';

  @override
  String get analyticsNoRecordYet => 'Nessun record ancora';

  @override
  String get analyticsNoRecordsInPeriod => 'Nessun record in questo periodo';

  @override
  String get analyticsNotableImprovements => 'Miglioramenti notevoli';

  @override
  String get analyticsNoPrTrendInWindow =>
      'Non esiste ancora una chiara tendenza delle PR in questa finestra.';

  @override
  String analyticsE1rmProgress(String previous, String recent, Object unit) {
    return 'e1RM $previous -> $recent $unit';
  }

  @override
  String get analyticsUnitKg => 'kg';

  @override
  String get analyticsUnitSets => 'insiemi';

  @override
  String get analyticsViewLabel => 'Visualizzazione';

  @override
  String get analyticsViewChart => 'Grafico';

  @override
  String get analyticsViewOverview => 'Panoramica';

  @override
  String get analyticsVolumeWeeklyAverage => 'Media settimanale';

  @override
  String get analyticsVolumeTotal => 'Totale';

  @override
  String get analyticsSwitchToChart => 'Mostra il grafico';

  @override
  String get analyticsSwitchToOverview => 'Mostra panoramica';

  @override
  String get analyticsViewWeek => 'Settimana';

  @override
  String get analyticsViewMonth => 'Mese';

  @override
  String get analyticsViewByExercise => 'Per esercizio';

  @override
  String get analyticsViewByMuscle => 'Per gruppo muscolare';

  @override
  String get analyticsMetricLabel => 'Metrico';

  @override
  String get analyticsMovedWeightKg => 'Peso spostato (kg)';

  @override
  String get analyticsWorkSets => 'Set di lavoro';

  @override
  String get analyticsVolumeContextWithSets =>
      'Peso spostato = peso x ripetizioni. Passa ai set di lavoro per il carico basato sul conteggio.';

  @override
  String get analyticsVolumeContextTonnageOnly =>
      'Questa visualizzazione utilizza il peso spostato (peso x ripetizioni).';

  @override
  String get analyticsKpisHeader => 'KPI';

  @override
  String get analyticsTrainingDaysPerWeek => 'Giorni/settimana di allenamento';

  @override
  String get analyticsLast4Weeks => 'ultime 4 settimane';

  @override
  String get analyticsRhythm => 'Ritmo';

  @override
  String get analyticsVsPrior4Weeks => 'rispetto alle 4 settimane precedenti';

  @override
  String get analyticsRollingConsistency => 'Consistenza del rotolamento';

  @override
  String get analyticsWeeksAtLeast2Workouts =>
      'settimane con almeno 2 sessioni';

  @override
  String get analyticsInTimeframe => 'Nel periodo';

  @override
  String get analyticsVsPriorPeriod => 'rispetto al periodo precedente';

  @override
  String get analyticsCalendarExplainer =>
      'Il colore indica le sessioni giornaliere.';

  @override
  String get analyticsSelectDayPrompt =>
      'Seleziona un giorno per controllare il conteggio delle sessioni.';

  @override
  String analyticsSelectedDayWorkouts(String date, int count) {
    return '$date: $count sessioni';
  }

  @override
  String get analyticsTotalSessions => 'Sessioni totali';

  @override
  String get analyticsPlaceholderWeightValue => '82,5';

  @override
  String get analyticsPlaceholderWeightTrend => 'chilogrammo (-0,5)';

  @override
  String get analyticsPlaceholderCaloriesValue => '2.450';

  @override
  String get analyticsPlaceholderCaloriesUnit => 'kcal/giorno';

  @override
  String get analyticsMuscleWeeklySets => 'Set settimanali';

  @override
  String get analyticsMuscleTopFrequency => 'Frequenza massima';

  @override
  String get analyticsPerWeekAbbrev => 'sett';

  @override
  String get analyticsKeepTrackingUnlockInsights =>
      'Continua a monitorare per sbloccare approfondimenti.';

  @override
  String get analyticsGuidanceNoClearWeakPoint =>
      'Guida: nessun chiaro punto debole in questo periodo.';

  @override
  String analyticsGuidanceLowerEmphasis(String muscles) {
    return 'Guida: ridurre l\'enfasi recente sui $muscles.';
  }

  @override
  String get analyticsPeriodLabel => 'Periodo';

  @override
  String get analyticsCoverageMuscles => 'Muscoli';

  @override
  String get analyticsCoverageMovementPatterns => 'Schemi di movimento';

  @override
  String get analyticsWorkingSetsByMuscle => 'Serie di lavoro per muscolo';

  @override
  String get analyticsWorkingSetsByPattern =>
      'Serie di lavoro per schema di movimento';

  @override
  String get analyticsPrimaryMuscleCoverageCaption =>
      'Mostra solo le serie normali e a cedimento completate per i muscoli primari.';

  @override
  String get analyticsMovementPatternCoverageCaption =>
      'Mostra le serie normali e a cedimento completate per schema di movimento.';

  @override
  String get analyticsUnclassified => 'Non classificato';

  @override
  String get analyticsPatternOther => 'Altro';

  @override
  String analyticsAverageWorkingSetsPerWeek(String value) {
    return 'Ø $value serie di lavoro a settimana';
  }

  @override
  String get analyticsFrequencyWorkingSetFooter =>
      'La frequenza conta i giorni con almeno una serie di lavoro per quel muscolo.';

  @override
  String analyticsAverageFrequencyPerWeek(String value) {
    return 'Frequenza media: $value / sett.';
  }

  @override
  String analyticsTotalWorkingSets(String value) {
    return '$value serie di lavoro';
  }

  @override
  String get analyticsEquivalentSetsExplainer =>
      'I set hard equivalenti utilizzano la ponderazione primaria x1.0 e secondaria x0.3. La frequenza conta solo i giorni che raggiungono >= 1,0 set equivalenti.';

  @override
  String get analyticsWeeklySetsByMuscle => 'Ø Serie settimanali per muscolo';

  @override
  String get analyticsFrequencyByMuscle => 'Frequenza per muscolo';

  @override
  String get analyticsRecentDistributionHeatmap =>
      'Mappa termica della distribuzione recente';

  @override
  String get analyticsRadarOverviewTitle => 'Panoramica del radar';

  @override
  String get analyticsRadarVolumeCaption =>
      'Mostra la distribuzione relativa del volume tra i muscoli per un rapido riepilogo a colpo d\'occhio.';

  @override
  String get analyticsGuidanceTitle => 'Guida';

  @override
  String get analyticsGuidanceDirectionalDisclaimer =>
      'Questa è una guida direzionale basata sulla recente distribuzione del set, non una diagnosi assoluta.';

  @override
  String get analyticsGuidanceSoftenedDisclaimer =>
      'Gli approfondimenti vengono intenzionalmente attenuati finché non sono disponibili dati sufficienti.';

  @override
  String analyticsWeekTotalEquivalentSets(String value) {
    return 'Ø $value serie equivalenti a settimana';
  }

  @override
  String get analyticsFrequencyRuleFooter =>
      'La frequenza conta solo i giorni in cui il muscolo ha raggiunto >= 1,0 serie equivalenti.';

  @override
  String liveWorkoutE1rmCurrentSet(String value, Object unit) {
    return 'e1RM $value $unit';
  }

  @override
  String liveWorkoutE1rmBestSession(String value, Object unit) {
    return 'Miglior e1RM di questa sessione: $value $unit';
  }

  @override
  String liveWorkoutE1rmVsLastSession(String delta, Object unit) {
    return 'rispetto all\'ultima sessione: $delta $unit';
  }

  @override
  String get bodyNutritionCorrelationTitle =>
      'Tendenze corporee e nutrizionali';

  @override
  String get metricsWeightChange => 'Variazione di peso';

  @override
  String get analyticsKcalPerDay => 'kcal/giorno';

  @override
  String get analyticsDaysWithWeightData => 'giorni con peso';

  @override
  String get analyticsDayUnitLabel => 'giorni';

  @override
  String get analyticsPerDayLabel => 'al giorno';

  @override
  String get analyticsEffectiveRangeLabel => 'Portata effettiva';

  @override
  String get analyticsAxisXLabel => 'X';

  @override
  String get analyticsAxisYLabel => 'Y';

  @override
  String get analyticsHighConfidenceLabel =>
      'Modello con confidenza più elevata';

  @override
  String get analyticsLowConfidenceLabel => 'Modello di fiducia inferiore';

  @override
  String get analyticsObservedPatternLabel => 'Modello osservato';

  @override
  String get analyticsBodyNutritionTrendContext => 'Peso e calorie nel tempo';

  @override
  String analyticsBodyNutritionTrendContextHint(Object unit) {
    return 'Il grafico ridimensiona ciascuna serie per adattarla allo stesso spazio; i suggerimenti mostrano i valori grezzi di $unit e kcal.';
  }

  @override
  String analyticsBodyNutritionNormalizedHint(Object unit) {
    return 'Il grafico ridimensiona peso e calorie per adattarli allo stesso spazio; i suggerimenti mostrano i valori grezzi di $unit e kcal.';
  }

  @override
  String analyticsBodyNutritionTotalWeightLabel(Object unit) {
    return 'Peso totale ($unit)';
  }

  @override
  String get analyticsBodyNutritionTotalCaloriesLabel =>
      'Calorie totali (kcal)';

  @override
  String analyticsWeightTrendLabel(String unit) {
    return 'Peso ($unit)';
  }

  @override
  String get analyticsCaloriesTrendLabel => 'Calorie (kcal)';

  @override
  String get analyticsInterpretationTitle => 'Interpretazione';

  @override
  String get analyticsBodyNutritionConfidenceHighHint =>
      'La copertura dei dati in questo intervallo è sufficientemente forte per una lettura del modello più affidabile.';

  @override
  String get analyticsBodyNutritionConfidenceModerateHint =>
      'La copertura dei dati è moderata. Le tendenze rappresentano un contesto utile, ma continua a registrarle per una maggiore sicurezza.';

  @override
  String get analyticsBodyNutritionConfidenceLowHint =>
      'La copertura dei dati in questo intervallo è ancora limitata, quindi consideralo come un contesto iniziale.';

  @override
  String get analyticsBodyNutritionLowConfidenceNudge =>
      'Continua a registrare regolarmente peso e calorie per aumentare la sicurezza.';

  @override
  String get analyticsBodyNutritionInterpretationConfidenceHigh =>
      'Fiducia nell\'interpretazione: più alta. Usalo come contesto di tendenza, non come dichiarazione di causa diretta.';

  @override
  String get analyticsBodyNutritionInterpretationConfidenceLow =>
      'Fiducia nell\'interpretazione: inferiore. Usalo come segnale di pattern iniziale e continua a monitorarlo.';

  @override
  String get analyticsCorrelationDisclaimer =>
      'Questa visualizzazione fornisce il contesto della tendenza. Ciò non dimostra che i cambiamenti calorici abbiano causato direttamente cambiamenti di peso.';

  @override
  String get analyticsInsightStableWeightCaloriesUp =>
      'L’andamento del peso è stabile mentre le calorie medie sono in aumento.';

  @override
  String get analyticsInsightWeightUpCaloriesUp =>
      'Il peso tende ad aumentare insieme ad un apporto calorico medio più elevato.';

  @override
  String get analyticsInsightCaloriesDownWeightStable =>
      'La recente riduzione delle calorie non ha ancora cambiato nettamente l’andamento del peso.';

  @override
  String get analyticsInsightWeightDownCaloriesDown =>
      'Il peso tende al ribasso insieme ad un apporto calorico medio inferiore.';

  @override
  String get analyticsInsightMixedPattern =>
      'Gli andamenti del peso e delle calorie sono contrastanti senza ancora una relazione chiara.';

  @override
  String get analyticsInsightNotEnoughData =>
      'Dati coerenti non ancora sufficienti per una lettura significativa della tendenza.';

  @override
  String get analyticsModerateConfidenceLabel => 'Modello di fiducia moderata';

  @override
  String get analyticsInsufficientConfidenceLabel =>
      'Confidenza dei dati insufficiente';

  @override
  String get analyticsTrendRising => 'In aumento';

  @override
  String get analyticsTrendFalling => 'Cadente';

  @override
  String get analyticsTrendStable => 'Stabile';

  @override
  String get analyticsTrendUnclear => 'Non chiaro';

  @override
  String get analyticsRelationshipAlignedCut =>
      'Il basso apporto e la diminuzione del peso corporeo sono allineati.';

  @override
  String get analyticsRelationshipAlignedBulk =>
      'Un apporto maggiore e l’aumento del peso corporeo sono allineati.';

  @override
  String get analyticsRelationshipStableMaintenance =>
      'Il peso e l\'assunzione sembrano sostanzialmente stabili.';

  @override
  String get analyticsRelationshipMixed =>
      'I segnali sono mescolati o ritardati.';

  @override
  String get analyticsRelationshipInsufficient =>
      'La sovrapposizione coerente non è ancora sufficiente per classificare il modello.';

  @override
  String analyticsBasedOnDataCoverage(int weightDays, int calorieDays) {
    return 'Basato su $weightDays pesate e $calorieDays giorni di calorie';
  }

  @override
  String get restTimerNotificationTitle => 'Resto finito';

  @override
  String get restTimerNotificationBody =>
      'Il timer della pausa è scaduto. Pronti per il prossimo set.';

  @override
  String get onboardingContinueSetup => 'Imposta profilo';

  @override
  String get onboardingRestoreFromBackup => 'Ripristina dal backup';

  @override
  String get onboardingRestoreImporting => 'Importazione backup...';

  @override
  String get onboardingRestoreSuccess => 'Backup ripristinato con successo!';

  @override
  String get onboardingRestoreFailed =>
      'Importazione non riuscita. Controlla il file e riprova.';

  @override
  String get onboardingRestoreFromICloud => 'Ripristina da iCloud';

  @override
  String get onboardingRestoreICloudSuccess =>
      'Backup iCloud ripristinato con successo!';

  @override
  String get onboardingRestoreICloudFailed =>
      'Ripristino da iCloud non riuscito. Controlla la connessione e riprova.';

  @override
  String get finishWorkoutTitleLabel => 'Titolo dell\'allenamento';

  @override
  String get finishWorkoutNotesLabel => 'Note (facoltativo)';

  @override
  String get finishWorkoutNotesHint => 'Com\'è andato l\'allenamento?';

  @override
  String get sleepSectionTitle => 'Sonno';

  @override
  String get sleepSectionSubtitleDayEntry =>
      'Panoramica giornaliera e approfondimenti dettagliati';

  @override
  String get sleepSectionSubtitleAllEntry =>
      'Da questa voce sono disponibili le visualizzazioni del giorno, della settimana e del mese del sonno';

  @override
  String get sleepScopeDay => 'Giorno';

  @override
  String get sleepScopeWeek => 'Settimana';

  @override
  String get sleepScopeMonth => 'Mese';

  @override
  String get sleepWeekSummaryTitle => 'Riepilogo della settimana';

  @override
  String get sleepMonthSummaryTitle => 'Riepilogo del mese';

  @override
  String get sleepSleepWindowTitle => 'Finestra per dormire';

  @override
  String get sleepDailyScoreTitle => 'Punteggio giornaliero';

  @override
  String get sleepMonthDailyScoreStatesTitle =>
      'Stati del punteggio giornaliero';

  @override
  String sleepMeanScoreLabel(String value) {
    return 'Punteggio medio: $value';
  }

  @override
  String get sleepHubScoreLabel => 'Punteggio del sonno';

  @override
  String get sleepHubAverageLabel => 'Media';

  @override
  String get sleepHubBedtimeLabel => 'Ora di andare a dormire';

  @override
  String get sleepHubInterruptionsLabel => 'Interruzioni';

  @override
  String sleepHubInterruptionsSummary(int count, String duration) {
    return '$count risvegli, $duration totale';
  }

  @override
  String sleepWeekdayAvgDurationLabel(String value) {
    return 'Durata media del giorno feriale: $value';
  }

  @override
  String sleepWeekendAvgDurationLabel(String value) {
    return 'Durata media del fine settimana: $value';
  }

  @override
  String get sleepWeekNoScoredNights =>
      'Non sono ancora disponibili notti di sonno conteggiate in questa settimana.';

  @override
  String get sleepMonthNoScoredNights =>
      'Non sono ancora disponibili notti di sonno conteggiate questo mese.';

  @override
  String get sleepSettingsSectionTitle => 'Sonno';

  @override
  String get sleepEnableTrackingTitle => 'Abilita il monitoraggio del sonno';

  @override
  String get sleepEnableTrackingSubtitle =>
      'Leggi il sonno e la frequenza cardiaca notturna da Health Connect / HealthKit';

  @override
  String get sleepHealthConnectionStatusTitle =>
      'Stato della connessione sanitaria';

  @override
  String get sleepRequestAccessTitle => 'Richiedi l\'accesso';

  @override
  String get sleepRequestAccessSubtitle =>
      'Richiedere o richiedere nuovamente le autorizzazioni relative al sonno/frequenza cardiaca';

  @override
  String get sleepImportNowTitle => 'Importa ora i dati del sonno';

  @override
  String get sleepImportNowSubtitle =>
      'Importa tutti i dati sul sonno disponibili (tutto il tempo)';

  @override
  String get sleepRawImportsTitle =>
      'Visualizza le importazioni del sonno non elaborato';

  @override
  String get sleepRawImportsSubtitle =>
      'Mostra i payload recenti di Health Connect';

  @override
  String get sleepDataStatusTitle => 'Stato dei dati';

  @override
  String get sleepDataStatusSubtitle =>
      'Autorizzazioni concesse. Se non viene ancora visualizzato lo stato di sospensione, esegui un\'importazione manuale di seguito.';

  @override
  String get sleepDataStatusSubtitleIos =>
      'Connessione attiva. Se mancano dei dati (0 sessioni importate), verifica manualmente le autorizzazioni di lettura nell\'app Apple Health.';

  @override
  String get sleepNoPermissionSubtitle =>
      'Per importare i dati del sonno sono necessarie le autorizzazioni relative al sonno e alla frequenza cardiaca.';

  @override
  String get sleepFeatureUnavailableTitle => 'Funzionalità non disponibile';

  @override
  String get sleepFeatureUnavailableSubtitle =>
      'L\'importazione del sonno non è disponibile su questo dispositivo oppure Health Connect non è installato.';

  @override
  String get sleepNoRawImportsFound =>
      'Nessuna importazione di sonno grezzo ancora trovata.';

  @override
  String get sleepRawImportsSheetTitle =>
      'Importazioni del sonno non elaborato (più recenti)';

  @override
  String sleepImportFinishedSessions(int count) {
    return 'Importazione del sonno terminata ($count sessioni).';
  }

  @override
  String get sleepImportUnavailableCheckPermissions =>
      'Importazione del sonno non disponibile. Controlla i permessi.';

  @override
  String get sleepStatusChecking =>
      'Verifica dello stato delle autorizzazioni…';

  @override
  String get sleepStatusReady => 'Pronto';

  @override
  String get sleepStatusDenied => 'Negato';

  @override
  String get sleepStatusPartial => 'Accesso parziale';

  @override
  String get sleepStatusUnavailable => 'Non disponibile su questo dispositivo';

  @override
  String get sleepStatusNotInstalled => 'Connessione Salute non installata';

  @override
  String get sleepStatusTechnicalError => 'Errore tecnico';

  @override
  String get sleepConnectHealthDataTitle => 'Connetti i dati sanitari';

  @override
  String get sleepConnectHealthDataMessage =>
      'Connetti HealthKit o Health Connect per importare i registri del sonno.';

  @override
  String get sleepPermissionDeniedTitle => 'Autorizzazione negata';

  @override
  String get sleepPermissionDeniedMessage =>
      'Le autorizzazioni per il sonno sono negate. Apri le impostazioni per concedere l\'accesso.';

  @override
  String get sleepSourceUnavailableTitle => 'Fonte non disponibile';

  @override
  String get sleepSourceUnavailableMessage =>
      'L\'origine dati del sonno non è disponibile o non è installata su questo dispositivo.';

  @override
  String get sleepEmptyDayNoData =>
      'Nessun dato sul sonno disponibile per questo giorno.';

  @override
  String get sleepEmptyDayConnectMessage =>
      'Connect Health Connect/HealthKit in Impostazioni e importa i dati recenti sul sonno.';

  @override
  String get sleepOpenSettingsButton => 'Apri le impostazioni';

  @override
  String get sleepImportNowButton => 'Importa ora';

  @override
  String get sleepImportFinishedRefreshing =>
      'Importazione del sonno terminata. Rinfrescante...';

  @override
  String get sleepImportUnavailableSettingsHint =>
      'Importazione del sonno non disponibile. Controlla le autorizzazioni in Impostazioni.';

  @override
  String get sleepTimelineTitle => 'Cronologia';

  @override
  String get sleepTimelineUnavailable =>
      'Nessuna cronologia del palco disponibile per questa notte.';

  @override
  String get sleepSessionTypeCore => 'Sonno fondamentale';

  @override
  String get sleepSessionTypeNap => 'Pisolino';

  @override
  String get sleepIntervalsDrawerTitle => 'Intervalli di sonno';

  @override
  String get sleepStageDeepLabel => 'Profondo';

  @override
  String get sleepStageLightLabel => 'Leggero';

  @override
  String get sleepStageRemLabel => 'REM';

  @override
  String get sleepStageAwakeLabel => 'Sveglio';

  @override
  String get sleepScoreCardTitle => 'Qualità del sonno';

  @override
  String get sleepScoreUnavailableForNight =>
      'Punteggio non disponibile per questa notte.';

  @override
  String sleepScoreCompletenessLabel(String value) {
    return 'Completezza del punteggio: $value';
  }

  @override
  String get sleepQualityGood => 'Bene';

  @override
  String get sleepQualityAverage => 'Media';

  @override
  String get sleepQualityPoor => 'Povero';

  @override
  String get sleepQualityUnavailable => 'Non disponibile';

  @override
  String get sleepQualitySubtitleGood =>
      'La ripresa è apparsa forte durante la notte.';

  @override
  String get sleepQualitySubtitleAverage =>
      'Il sonno era ok con margini di miglioramento.';

  @override
  String get sleepQualitySubtitlePoor =>
      'I segnali di ripresa stasera sono stati deboli.';

  @override
  String get sleepQualitySubtitleUnavailable =>
      'Dati insufficienti per segnare questa notte.';

  @override
  String get sleepQualityRegularityNotContributing =>
      'La regolarità non ha contribuito (<5 giorni validi).';

  @override
  String get sleepQualityRegularityPreliminary =>
      'La regolarità è preliminare (5-6 giorni validi).';

  @override
  String sleepQualityRegularityStable(int days) {
    return 'La regolarità è stabile ($days giorni).';
  }

  @override
  String sleepRegularityNightView(int count) {
    return '$count-vista notturna';
  }

  @override
  String get sleepMetricUnavailable => 'Non disponibile';

  @override
  String get sleepMetricDurationTitle => 'Durata';

  @override
  String get sleepMetricHeartRateTitle => 'Frequenza cardiaca';

  @override
  String get sleepMetricRegularityTitle => 'Regolarità';

  @override
  String get sleepMetricDepthTitle => 'Profondità';

  @override
  String get sleepMetricInterruptionsTitle => 'Interruzioni';

  @override
  String get sleepMetricDepthLowConfidence => 'Bassa fiducia';

  @override
  String get sleepMetricDepthStagesAvailable => 'Stage disponibili';

  @override
  String get sleepDurationUnavailable =>
      'I dati sulla durata non sono disponibili.';

  @override
  String get sleepDurationStatusWithinTarget => 'All\'interno dell\'obiettivo';

  @override
  String get sleepDurationStatusBelowTarget => 'Sotto l\'obiettivo';

  @override
  String get sleepDurationSubtitle =>
      'La durata totale del tuo sonno per questa notte.';

  @override
  String get sleepDurationBenchmarkHint =>
      'Gli adulti spesso ottengono risultati migliori con circa 7-9 ore. Questo benchmark ti aiuta a vedere dove si trova la tua notte in quell\'intervallo.';

  @override
  String get sleepDepthUnavailable =>
      'I dati sulla profondità non sono disponibili.';

  @override
  String get sleepDepthConfidenceTooLow =>
      'La confidenza dello stage è troppo bassa per un\'analisi approfondita affidabile.';

  @override
  String get sleepDepthBreakdownUnavailable =>
      'La ripartizione della durata della fase non è disponibile per questa notte.';

  @override
  String get sleepDepthRatingRestorative => 'Restaurativo';

  @override
  String get sleepDepthRatingLightLeaning => 'Leggero';

  @override
  String sleepDepthStageConfidenceLabel(String value) {
    return 'Confidenza della fase: $value';
  }

  @override
  String get sleepDepthSubtitle =>
      'Distribuzione delle fasi basata su segmenti della timeline derivati.';

  @override
  String get sleepInterruptionsUnavailable =>
      'I dati sulle interruzioni non sono disponibili.';

  @override
  String get sleepInterruptionsStatusNoneDetected => 'Nessuno rilevato';

  @override
  String get sleepInterruptionsStatusDetected => 'Rilevato';

  @override
  String get sleepInterruptionsSubtitle =>
      'Interruzioni della scia qualificanti durante la notte.';

  @override
  String get sleepInterruptionsTotalWakeDuration => 'Durata totale della scia';

  @override
  String get sleepInterruptionsFootnote =>
      'Questa visualizzazione include solo le interruzioni qualificanti provenienti dagli output dell\'analisi derivati.';

  @override
  String get sleepRegularityUnavailable =>
      'I dati sulla regolarità non sono disponibili.';

  @override
  String sleepRegularityNightRange(int count) {
    return '$count-intervallo di notti';
  }

  @override
  String get sleepRegularityStatusSufficientTrend =>
      'Dati di tendenza sufficienti';

  @override
  String get sleepRegularityStatusLimitedTrend => 'Dati di tendenza limitati';

  @override
  String get sleepRegularitySubtitle =>
      'Finestre dell\'ora di andare a dormire e di svegliarsi per le notti recenti.';

  @override
  String get sleepRegularityAverageBedtime =>
      'Orario medio di andare a dormire';

  @override
  String get sleepRegularityAverageWake => 'Sveglia media';

  @override
  String get sleepHeartRateUnavailable =>
      'I dati sulla frequenza cardiaca del sonno non sono disponibili.';

  @override
  String get sleepHeartRateStatusNoSampleSeries =>
      'Nessuna serie di campioni per questa notte';

  @override
  String get sleepHeartRateStatusBaselineNotEstablished =>
      'Linea di base non stabilita';

  @override
  String get sleepHeartRateStatusComparisonUnavailable =>
      'Confronto di riferimento non disponibile';

  @override
  String get sleepHeartRateStatusBelowBaseline =>
      'Al di sotto della linea di base';

  @override
  String get sleepHeartRateStatusAboveBaseline => 'Sopra la linea di base';

  @override
  String get sleepHeartRateNoSamplesText =>
      'Per questa notte non sono disponibili campioni di frequenza cardiaca del sonno persistente.';

  @override
  String get sleepHeartRateBaselineNotEstablishedText =>
      'Linea di base non ancora stabilita. Questo è neutrale e previsto nella fase iniziale.';

  @override
  String get sleepHeartRateComparisonUnavailableText =>
      'Il confronto di riferimento non è attualmente disponibile per questa notte.';

  @override
  String sleepHeartRateDeltaText(String direction, String delta, String unit) {
    return 'La tua frequenza cardiaca del sonno è pari al valore basale $direction di $delta $unit.';
  }

  @override
  String get sleepHeartRateDirectionBelow => 'sotto';

  @override
  String get sleepHeartRateDirectionAbove => 'Sopra';

  @override
  String get sleepHeartRateComparedBaselineSubtitle =>
      'Rispetto al valore di riferimento del sonno stabilito.';

  @override
  String get sleepHeartRateNoBaselineSubtitle =>
      'La linea di base non è ancora stata stabilita. Questo è neutro.';

  @override
  String get sleepHeartRateSamplesUnavailable =>
      'Nessun campione di frequenza cardiaca è stato memorizzato per questa notte. Il grafico delle tendenze non è disponibile.';

  @override
  String sleepHeartRateDashedLineHint(String value, String unit) {
    return 'La linea tratteggiata mostra la linea di base ($value $unit).';
  }

  @override
  String get sleepBpmUnit => 'bpm';

  @override
  String get sleepRawImportImportedAt => 'Importato a';

  @override
  String get sleepRawImportStatus => 'Stato';

  @override
  String get sleepRawImportSource => 'Fonte';

  @override
  String get sleepRawImportApp => 'App';

  @override
  String get sleepRawImportConfidence => 'Fiducia';

  @override
  String get sleepRawImportPayload => 'Carico utile';

  @override
  String get adaptiveBodyweightTargetSectionTitle =>
      'Obiettivo di peso corporeo adattivo';

  @override
  String get adaptiveRecommendationSettingsSectionTitle =>
      'Impostazioni dei consigli';

  @override
  String get adaptiveGoalDirectionLabel => 'Direzione dell\'obiettivo';

  @override
  String get adaptiveGoalLose => 'Perdere peso';

  @override
  String get adaptiveGoalMaintain => 'Mantenere il peso';

  @override
  String get adaptiveGoalGain => 'Aumentare di peso';

  @override
  String adaptiveRatePerWeek(String value, Object unit) {
    return '$value $unit/settimana';
  }

  @override
  String get adaptivePriorActivityLabel => 'Attività quotidiana di base';

  @override
  String get adaptivePriorActivityLow => 'Bassa attività';

  @override
  String get adaptivePriorActivityModerate => 'Attività moderata';

  @override
  String get adaptivePriorActivityHigh => 'Alta attività';

  @override
  String get adaptivePriorActivityVeryHigh => 'Attività molto elevata';

  @override
  String get adaptivePriorActivityHelpIntro =>
      'Solo attività quotidiana di base (separata dall\'attività cardio extra):';

  @override
  String get adaptivePriorActivityHelpLowLine =>
      'Basso: per lo più seduto, studente/alunno o routine in ufficio.';

  @override
  String get adaptivePriorActivityHelpModerateLine =>
      'Moderato: misto seduto, camminato e in piedi.';

  @override
  String get adaptivePriorActivityHelpHighLine =>
      'Alto: stare molto in piedi/camminare o fare un lavoro fisicamente attivo.';

  @override
  String get adaptivePriorActivityHelpVeryHighLine =>
      'Molto alto: routine/lavoro molto intenso con attività quotidiana costantemente elevata.';

  @override
  String get adaptiveExtraCardioLabel =>
      'Cardio/resistenza extra fuori dall\'app';

  @override
  String get adaptiveExtraCardioOption0 => '0 ore/settimana';

  @override
  String get adaptiveExtraCardioOption1 => '1 ora/settimana';

  @override
  String get adaptiveExtraCardioOption2 => '2 ore/settimana';

  @override
  String get adaptiveExtraCardioOption3 => '3 ore/settimana';

  @override
  String get adaptiveExtraCardioOption5 => '5 ore/settimana';

  @override
  String get adaptiveExtraCardioOption7Plus => '7+ ore/settimana';

  @override
  String get adaptiveExtraCardioHelp =>
      'Includere sessioni di jogging, corsa, ciclismo, nuoto o altre sessioni di resistenza non registrate come allenamenti Train Libre.';

  @override
  String get onboardingAdaptiveGoalTitle =>
      'Raccomandazione nutrizionale adattiva';

  @override
  String get onboardingAdaptiveGoalSubtitle =>
      'Imposta la direzione e la tariffa settimanale. Creiamo una raccomandazione iniziale conservativa e la adattiamo con i tuoi log.';

  @override
  String get adaptiveRecommendationGenerating => 'Generazione...';

  @override
  String get adaptiveRecommendationRefresh => 'Aggiorna la raccomandazione';

  @override
  String get onboardingAdaptiveSummaryEmpty =>
      'Imposta gli input dell\'obiettivo e tocca Aggiorna per visualizzare in anteprima il tuo consiglio iniziale.';

  @override
  String get onboardingAdaptiveSummaryTitle =>
      'Anteprima della raccomandazione';

  @override
  String onboardingAdaptiveSummaryCalories(int value) {
    return 'Calorie: $value kcal';
  }

  @override
  String onboardingAdaptiveSummaryProtein(int value) {
    return 'Proteine: $value g';
  }

  @override
  String onboardingAdaptiveSummaryCarbs(int value) {
    return 'Carboidrati: $value g';
  }

  @override
  String onboardingAdaptiveSummaryFat(int value) {
    return 'Grassi: $value g';
  }

  @override
  String onboardingAdaptiveSummaryConfidence(String value) {
    return 'Base dati: $value';
  }

  @override
  String get onboardingAdaptiveSummaryApply =>
      'Applicare agli obiettivi giornalieri';

  @override
  String get onboardingAdaptiveSummaryApplied =>
      'Applicato agli obiettivi giornalieri';

  @override
  String get onboardingBodyFatPageTitle => '% di grasso corporeo';

  @override
  String get onboardingBodyFatPageSubtitle =>
      'Passaggio facoltativo: inserisci una stima approssimativa se la conosci.';

  @override
  String get onboardingBodyFatOptionalLabel =>
      '% di grasso corporeo (facoltativo)';

  @override
  String get onboardingBodyFatOptionalHelper =>
      'Facoltativo: inseriscilo solo se conosci approssimativamente il tuo valore. Lasciarlo vuoto va bene. Aiuta a personalizzare la raccomandazione iniziale.';

  @override
  String get onboardingBodyFatHelpAction => 'Come posso stimarlo?';

  @override
  String get bodyFatGuidanceTitle =>
      'Guida alla percentuale di grasso corporeo';

  @override
  String get bodyFatGuidanceIntro =>
      'La percentuale di grasso corporeo può essere stimata solo approssimativamente dall’apparenza. Questo è solo un orientamento, non una diagnosi precisa.';

  @override
  String get bodyFatGuidanceDisclaimer =>
      'L\'aspetto può variare notevolmente allo stesso livello di grasso corporeo a causa della massa muscolare, della distribuzione del grasso, della genetica, della ritenzione idrica, della postura e dell\'illuminazione.';

  @override
  String get bodyFatGuidanceSexLabel => 'Sesso di riferimento';

  @override
  String bodyFatGuidancePercent(int percent) {
    return '$percent%';
  }

  @override
  String get bodyFatGuidanceMale10 => 'Definizione molto snella e chiara.';

  @override
  String get bodyFatGuidanceMale15 => 'Atletico, visibilmente definito.';

  @override
  String get bodyFatGuidanceMale20 => 'Sportivo, leggermente più morbido.';

  @override
  String get bodyFatGuidanceMale25 =>
      'Meno definizione, più morbidezza in vita e ventre.';

  @override
  String get bodyFatGuidanceMale30 => 'Chiaramente più morbido, più rotondo.';

  @override
  String get bodyFatGuidanceMale35 =>
      'Molto morbido, quasi nessuna definizione visibile.';

  @override
  String get bodyFatGuidanceMale40 =>
      'Aspetto fortemente più rotondo, nessuna definizione visibile.';

  @override
  String get bodyFatGuidanceFemale15 => 'Molto magro, molto definito.';

  @override
  String get bodyFatGuidanceFemale20 => 'Magro e atletico.';

  @override
  String get bodyFatGuidanceFemale25 => 'Vestibilità, leggermente morbida.';

  @override
  String get bodyFatGuidanceFemale30 =>
      'Gamma media da atletico a normale morbida e dall\'aspetto sano.';

  @override
  String get bodyFatGuidanceFemale35 => 'Notevolmente più morbido.';

  @override
  String get bodyFatGuidanceFemale40 =>
      'Aspetto generale chiaramente più morbido e rotondo.';

  @override
  String get adaptiveRecommendationCardTitle => 'Raccomandazione adattiva';

  @override
  String get adaptiveRecommendationEmptyBody =>
      'Tieni traccia del peso e dell\'alimentazione per circa una settimana per sbloccare il tuo primo consiglio settimanale.';

  @override
  String adaptiveRecommendationGoalLine(String goal, String rate) {
    return 'Obiettivo: $goal ($rate)';
  }

  @override
  String adaptiveRecommendationMaintenanceLine(int value) {
    return 'Stima di mantenimento: $value kcal';
  }

  @override
  String adaptiveRecommendationMaintenanceRangeLine(int lower, int upper) {
    return 'Intervallo probabile: $lower-$upper kcal';
  }

  @override
  String get adaptiveRecommendationUncertaintyHintNarrow =>
      'Il tuo probabile intervallo di manutenzione è abbastanza ristretto. Piccoli spostamenti giornalieri sono normali.';

  @override
  String get adaptiveRecommendationUncertaintyHintModerate =>
      'Il tuo probabile intervallo di mantenimento è moderato in questo momento. Qualche movimento di settimana in settimana è normale.';

  @override
  String get adaptiveRecommendationUncertaintyHintWide =>
      'Il tuo probabile intervallo di manutenzione è ancora ampio. Questo è normale mentre raccogliamo dati più costanti.';

  @override
  String get adaptiveRecommendationStabilizingHint =>
      'Ci stiamo ancora adattando alla tua fase recente, quindi questa stima può variare più del solito.';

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
    return 'Base dati: $value';
  }

  @override
  String adaptiveRecommendationDataBasisLine(
    int windowDays,
    int weightLogs,
    int intakeDays,
  ) {
    return 'Base dati: $windowDays giorni, $weightLogs registri del peso, $intakeDays giorni di assunzione';
  }

  @override
  String adaptiveRecommendationActiveCaloriesLine(int value) {
    return 'Calorie attive attuali: $value kcal';
  }

  @override
  String adaptiveRecommendationCalculatedAtLine(String value) {
    return 'Calcolato a: $value';
  }

  @override
  String adaptiveRecommendationNextDueLine(String value) {
    return 'Prossimo consiglio adattivo in scadenza: $value';
  }

  @override
  String adaptiveRecommendationNextDueShort(String value) {
    return 'Successivo $value';
  }

  @override
  String get adaptiveRecommendationDueNowLine =>
      'Questa settimana è prevista una nuova raccomandazione adattiva.';

  @override
  String get adaptiveRecommendationDueNowShort =>
      'In scadenza questa settimana';

  @override
  String get adaptiveRecommendationMaintenanceLabel => 'Manutenzione stimata';

  @override
  String get adaptiveRecommendationWhyTitle => 'Perché questa raccomandazione?';

  @override
  String get adaptiveRecommendationWhySubtitle =>
      'Mantenimento stimato, qualità dei dati e dettagli del calcolo';

  @override
  String get adaptiveRecommendationMaintenanceSourceLabel =>
      'Profilo precedenti + registri recenti';

  @override
  String get adaptiveRecommendationMaintenanceUnit => 'kcal/giorno';

  @override
  String get adaptiveRecommendationMacroTargetsLabel => 'Obiettivi consigliati';

  @override
  String get adaptiveRecommendationAlreadyActive => 'Già attivo';

  @override
  String adaptiveRecommendationTargetChange(String value) {
    return '$value rispetto all’attuale';
  }

  @override
  String get adaptiveRecommendationTargetCaloriesLabel => 'Obiettivo kcal';

  @override
  String get adaptiveRecommendationDataQualityLabel => 'Qualità dei dati';

  @override
  String adaptiveRecommendationTrajectoryCorrectionLine(String value) {
    return 'Correzione della traiettoria: $value kcal/giorno';
  }

  @override
  String get adaptiveRecommendationTrajectoryCorrectionExplanation =>
      'Una correzione limitata aiuta a riportare il recente ritmo di variazione del peso verso l\'obiettivo.';

  @override
  String get adaptiveRecommendationRecalculateNowAction => 'Ricalcola ora';

  @override
  String get adaptiveRecommendationRecalculating => 'Ricalcolo in corso...';

  @override
  String get adaptiveRecommendationApplying => 'Applicazione...';

  @override
  String get adaptiveRecommendationApplyAction => 'Applicare il consiglio';

  @override
  String get adaptiveRecommendationWarningCalorieFloor =>
      'Raccomandazione vincolata da un livello minimo di sicurezza calorica. Esamina i dati del profilo e i registri recenti prima di candidarti.';

  @override
  String get adaptiveRecommendationWarningUnresolvedFood =>
      'Non è stato possibile risolvere completamente alcune voci nutrizionali per le calorie. Controlla i registri recenti prima di applicare.';

  @override
  String get adaptiveRecommendationWarningLargeAdjustment =>
      'Rilevata grande regolazione. Si prega di verificare la completezza della registrazione recente prima di presentare domanda.';

  @override
  String get adaptiveRecommendationWarningMacroConstrained =>
      'La macrosuddivisione è stata vincolata dal budget calorico. Controlla se la tua tariffa target è troppo aggressiva.';

  @override
  String get adaptiveRecommendationWarningConservative =>
      'Revisione suggerita: la raccomandazione è stata modificata in modo conservativo a causa della variabilità dei dati.';

  @override
  String get adaptiveRecommendationDataBasisHintDefault =>
      'La valutazione considera i dati alimentari e di peso e la stabilità della stima.';

  @override
  String get adaptiveRecommendationDataBasisHintPriorOnly =>
      'Al momento non ci sono dati sufficienti per una valutazione affidabile.';

  @override
  String get adaptiveRecommendationDataBasisHintSparseWeight =>
      'I registri recenti del peso sono scarsi, quindi la qualità dei trend è limitata.';

  @override
  String get adaptiveRecommendationDataBasisHintSparseIntake =>
      'I registri di assunzione recenti sono scarsi, quindi le deduzioni sulla manutenzione sono limitate.';

  @override
  String get adaptiveRecommendationDataBasisHintSparseWeightAndIntake =>
      'I registri recenti del peso e dell\'assunzione sono scarsi, quindi questa raccomandazione è più conservativa.';

  @override
  String get adaptiveConfidenceNotEnoughData => 'Dati affidabili insufficienti';

  @override
  String get adaptiveConfidenceLow => 'Base di dati limitata';

  @override
  String get adaptiveConfidenceMedium => 'Registri recenti utilizzabili';

  @override
  String get adaptiveConfidenceHigh => 'Registri recenti forti';

  @override
  String get adaptiveRecommendationRecalculatedSnack =>
      'Raccomandazione ricalcolata.';

  @override
  String get adaptiveRecommendationAppliedToGoalsSnack =>
      'Raccomandazione applicata agli obiettivi attivi.';

  @override
  String get adaptiveRecommendationNotAvailableSnack =>
      'Nessuna raccomandazione disponibile per l\'applicazione.';

  @override
  String get settingsSectionApp => 'App';

  @override
  String get settingsAppearanceSubtitle =>
      'Modifica il tema, lo stile visivo e l\'aspetto tattile';

  @override
  String get settingsShowSugarInDiaryOverviewTitle =>
      'Mostra lo zucchero nella panoramica del diario';

  @override
  String get settingsShowSugarInDiaryOverviewSubtitle =>
      'Mostra lo zucchero nella sezione panoramica giornaliera in alto';

  @override
  String get settingsOverviewExtraNutrientTitle =>
      'Nutriente aggiuntivo nella panoramica';

  @override
  String get settingsOverviewExtraNutrientSubtitle =>
      'Aggiungi un terzo nutriente alla panoramica giornaliera';

  @override
  String get settingsSectionHealthTracking => 'Salute e monitoraggio';

  @override
  String get healthSettingsTitle => 'Salute';

  @override
  String get onboardingHealthSettingsDescription =>
      'Gestisci passi, sonno, battito e Apple Salute o Health Connect';

  @override
  String get healthSettingsStepActive => 'Il monitoraggio dei passi è attivo';

  @override
  String get healthSettingsStepAvailable => 'I dati dei passi sono disponibili';

  @override
  String get healthSettingsStepUnavailable =>
      'I dati dei passi non sono disponibili';

  @override
  String get healthSettingsSyncPulse => 'Sincronizza il battito';

  @override
  String healthSettingsPulseSyncResult(int count) {
    return '$count misurazioni del battito lette nell’ultimo anno';
  }

  @override
  String get healthSettingsSyncSteps => 'Sincronizza i passi';

  @override
  String get healthSettingsSyncExport => 'Esporta ora';

  @override
  String healthSettingsStepsSyncResult(int count) {
    return 'Aggiornati $count segmenti di passi';
  }

  @override
  String healthSettingsSleepSyncResult(int count) {
    return 'Importate $count sessioni di sonno';
  }

  @override
  String get settingsStepsSubtitle =>
      'Monitoraggio, policy di origine e fornitori';

  @override
  String get settingsSleepSubtitle =>
      'Importazione, autorizzazioni e stato di sospensione';

  @override
  String get settingsPulseSubtitle =>
      'Attiva l\'analisi del polso e l\'accesso alla frequenza cardiaca';

  @override
  String get settingsHealthExportSubtitle =>
      'Gestisci l\'esportazione di Apple Health e Health Connect';

  @override
  String get settingsSectionNutritionAndData => 'Nutrizione e dati';

  @override
  String get settingsSectionSupportAbout => 'Supporto/Informazioni';

  @override
  String get settingsHapticFeedbackTitle => 'Feedback tattile';

  @override
  String get settingsHapticFeedbackSubtitle =>
      'Vibrazioni leggere per conferme e attesa dell\'IA';

  @override
  String get stepsSettingsEnableTrackingTitle =>
      'Abilita il monitoraggio dei passaggi';

  @override
  String get stepsSettingsEnableTrackingSubtitle =>
      'Leggi i dati sui passi da Apple Health/Health Connect';

  @override
  String get stepsSettingsSourcePolicyTitle => 'Politica delle fonti';

  @override
  String get stepsSettingsSourcePolicyAutoDominant =>
      'Auto (sorgente dominante)';

  @override
  String get stepsSettingsSourcePolicyAutoDominantSubtitle =>
      'Consigliato: utilizzare una fonte al giorno per evitare sovrapposizioni di inflazione.';

  @override
  String get stepsSettingsSourcePolicyMaxPerHour => 'Unisci (massimo all\'ora)';

  @override
  String get stepsSettingsSourcePolicyMaxPerHourSubtitle =>
      'Combina le fonti prendendo il periodo orario più alto.';

  @override
  String get stepsSettingsProviderFilterTitle => 'Filtro fornitore';

  @override
  String get pulseTitle => 'Impulso';

  @override
  String get pulseChartTitle => 'Pulsare nel tempo';

  @override
  String get pulseRangeLabel => 'Allineare';

  @override
  String get pulseAverageLabel => 'Media';

  @override
  String get pulseRestingLabel => 'Riposare';

  @override
  String get pulseEstimatedRestingLabel => 'Frequenza a riposo stimata';

  @override
  String get pulseEstimateLabel => 'Stimata';

  @override
  String get pulseInsufficientData =>
      'Troppi pochi campioni di impulsi per un grafico affidabile.';

  @override
  String get pulseMethodNote =>
      'Train Libre usa la frequenza cardiaca a riposo di Apple Salute o Health Connect, se disponibile. Altrimenti la stima dalle misurazioni della frequenza cardiaca.';

  @override
  String pulseSampleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count campioni',
      one: '1 campione',
      zero: 'Nessun campione',
    );
    return '$_temp0';
  }

  @override
  String get pulseQualityReady => 'Buona copertura';

  @override
  String get pulseQualityLimited => 'Dati limitati';

  @override
  String get pulseQualityInsufficient => 'Molto scarso';

  @override
  String get pulseQualityNoData => 'Nessun dato';

  @override
  String get pulseNoDataDisabled =>
      'L\'analisi del polso è disabilitata nelle Impostazioni.';

  @override
  String get pulseNoDataPermissionDenied =>
      'Per mostrare l\'analisi del polso è necessaria l\'autorizzazione relativa alla frequenza cardiaca.';

  @override
  String get pulseNoDataUnavailable =>
      'I dati sulle pulsazioni non sono al momento disponibili su questo dispositivo.';

  @override
  String get pulseNoDataQueryFailed =>
      'Impossibile leggere i dati sulle pulsazioni.';

  @override
  String get pulseNoDataDefault =>
      'Nessun campione di polso è stato trovato per questo periodo.';

  @override
  String get pulseSettingsEnableTitle => 'Abilita l\'analisi del polso';

  @override
  String get pulseSettingsEnableSubtitle =>
      'Legge i dati sulla frequenza cardiaca per la visualizzazione del polso solo quando la attivi.';

  @override
  String get pulseSettingsPermissionTitle =>
      'Consenti l\'accesso alla frequenza cardiaca';

  @override
  String get pulseSettingsPermissionSubtitle =>
      'Consenti l’accesso alla frequenza cardiaca e alla frequenza cardiaca a riposo in Health Connect.';

  @override
  String get pulseSettingsAnalysisSubtitle =>
      'Mostra l’intervallo, la media e la frequenza cardiaca a riposo.';

  @override
  String get pulseSettingsPermissionGranted =>
      'L\'accesso alla frequenza cardiaca è pronto.';

  @override
  String get pulseSettingsPermissionFailed =>
      'L\'accesso alla frequenza cardiaca non è stato concesso.';

  @override
  String get pulseOptInChip => 'Accettazione';

  @override
  String get statisticsPulseDescription =>
      'Intervallo, media ponderata nel tempo e polso a riposo per periodi selezionati.';

  @override
  String get statisticsPulseOpenCaption => 'Apre l\'analisi del polso';

  @override
  String get healthExportTitle => 'Esportazione della salute';

  @override
  String get healthExportAppleHealthTitle => 'Esportazione di Apple Salute';

  @override
  String get healthExportHealthConnectTitle => 'Esportazione di Health Connect';

  @override
  String get healthExportDomainNutritionHydration => 'Nutrizione e idratazione';

  @override
  String get healthNutritionImportTitle => 'Importa nutrizione';

  @override
  String get healthNutritionImportSubtitle =>
      'Importa nel diario i totali giornalieri da Apple Health o Health Connect.';

  @override
  String get healthNutritionImportPolicy =>
      'Le voci manuali restano separate. I giorni importati non vengono sovrascritti dopo modifiche locali e non vengono ricreati dopo l’eliminazione.';

  @override
  String get healthExportDomainWorkouts => 'Allenamenti';

  @override
  String get healthExportStateIdle => 'Oziare';

  @override
  String get healthExportStateExporting => 'Esportazione';

  @override
  String get healthExportStateSuccess => 'Successo';

  @override
  String get healthExportStateFailed => 'Fallito';

  @override
  String get healthExportStatePermissionRequired => 'Autorizzazione richiesta';

  @override
  String get healthExportStateDisabled => 'Disabilitato';

  @override
  String get healthExportResultComplete => 'Esportazione completata';

  @override
  String get healthExportResultFailed => 'Esportazione non riuscita';

  @override
  String get healthExportAppleHealthSubtitle =>
      'Esportazione unidirezionale verso Apple Salute. Train Libre legge solo i dati esportati dall’app per sostituirli in modo sicuro dopo una modifica.';

  @override
  String get healthExportHealthConnectSubtitle =>
      'Esportazione unidirezionale da Train Libre a Health Connect';

  @override
  String get healthExportAppleHealthStatusTitle =>
      'Stato dell\'esportazione di Apple Health';

  @override
  String get healthExportHealthConnectStatusTitle =>
      'Stato dell\'esportazione di Health Connect';

  @override
  String get healthConnectWeightImportTitle =>
      'Importa le misurazioni corporee da Health Connect';

  @override
  String get healthConnectWeightImportSubtitle =>
      'Importa peso e massa grassa registrati da bilance e altre app. I dati di Train Libre vengono ignorati.';

  @override
  String get appleHealthWeightImportTitle =>
      'Importa le misurazioni corporee da Apple Salute';

  @override
  String get appleHealthWeightImportSubtitle =>
      'Importa peso, massa grassa e girovita da Apple Salute. I dati di Train Libre vengono ignorati.';

  @override
  String get healthConnectWeightImportReady =>
      'Accesso alla cronologia completa attivo';

  @override
  String get healthConnectWeightImportLimited =>
      'Limitato alla cronologia recente disponibile';

  @override
  String get healthConnectWeightImportUnavailable =>
      'Health Connect non è disponibile';

  @override
  String get healthConnectWeightImportNow => 'Importa ora';

  @override
  String healthConnectWeightImportResult(int imported, int updated) {
    return '$imported importati, $updated aggiornati';
  }

  @override
  String get settingsBaseFoodLanguageTitle => 'Lingua di visualizzazione cibo';

  @override
  String get settingsBaseFoodLanguageSubtitle =>
      'Scegli la lingua per i nomi degli alimenti di base.';

  @override
  String get settingsBaseFoodLanguageFollowApp =>
      'Segui la lingua dell\'applicazione';

  @override
  String get settingsBaseFoodLanguageEnglish => 'Inglese';

  @override
  String get settingsBaseFoodLanguageGerman => 'Tedesco';

  @override
  String get settingsBaseFoodLanguageFrench => 'Francese';

  @override
  String get settingsBaseFoodLanguageItalian => 'Italiano';

  @override
  String get settingsBaseFoodLanguageJapanese => 'Giapponese';

  @override
  String get settingsBaseFoodLanguageSpanish => 'Spagnolo';

  @override
  String get settingsBaseFoodLanguageDutch => 'Olandese';

  @override
  String get settingsBaseFoodLanguageSwedish => 'Svedese';

  @override
  String get aiModelLabel => 'Modello';

  @override
  String get aiModelListFallbackTitle =>
      'Viene mostrato l\'elenco di modelli integrato';

  @override
  String get aiModelListRetry => 'Ricarica i modelli';

  @override
  String get aiModelListErrorMissingKey =>
      'Salva la tua chiave API per caricare i modelli attuali dal provider.';

  @override
  String get aiModelListErrorNetwork =>
      'Impossibile raggiungere il provider. Controlla la connessione a Internet.';

  @override
  String get aiModelListErrorTimeout =>
      'Il provider non ha risposto entro il timeout impostato.';

  @override
  String aiModelListErrorAuth(Object status) {
    return 'Il provider ha rifiutato la tua chiave API (HTTP $status). Controlla la chiave e i suoi permessi.';
  }

  @override
  String aiModelListErrorRateLimit(Object status) {
    return 'Il provider sta limitando le richieste o la quota è esaurita (HTTP $status). Riprova tra poco.';
  }

  @override
  String aiModelListErrorHttp(Object status) {
    return 'Il provider ha risposto con HTTP $status.';
  }

  @override
  String get aiModelListErrorResponse =>
      'Non è stato possibile leggere l\'elenco dei modelli del provider.';

  @override
  String get autoBackupStoragePickerUnavailable =>
      'Selettore di archiviazione non disponibile. Riavviare/reinstallare completamente l\'app dopo l\'aggiornamento.';

  @override
  String autoBackupFolderPickerFailed(Object error) {
    return 'Selezione cartella non riuscita: $error';
  }

  @override
  String get healthExportPermissionDenied => 'Autorizzazione negata';

  @override
  String get healthExportAdapterUnavailable => 'Adattatore non disponibile';

  @override
  String get healthExportPlatformUnavailable => 'Piattaforma non disponibile';

  @override
  String get healthExportPlatformNotInstalled => 'Piattaforma non installata';

  @override
  String get healthExportExportDisabled => 'Esportazione disabilitata';

  @override
  String get onboardingMacrosStepTitle => 'Macronutrienti';

  @override
  String get onboardingMacrosStepSubtitle =>
      'Come è composta la tua alimentazione?';

  @override
  String get statisticsProviderAppleHealth => 'Salute delle mele';

  @override
  String get statisticsProviderHealthConnect => 'Connessione sanitaria';

  @override
  String get statisticsProviderWithings => 'Withings';

  @override
  String get statisticsProviderGarmin => 'Garmin';

  @override
  String get statisticsProviderFitbit => 'Fitbit';

  @override
  String get statisticsProviderLocal => 'Locale';

  @override
  String get unit_milliliters => 'ml';

  @override
  String get unit_kilograms => 'kg';

  @override
  String get mealEditorHintExample => 'per esempio. Ciotola di pollo';

  @override
  String get mealEditorNoIngredientsYet => 'Nessuno ancora, in arrivo';

  @override
  String get foodDetailSavedBaseDb => 'Salvato (DB base)';

  @override
  String foodDetailExportError(Object error) {
    return 'Errore di esportazione: $error';
  }

  @override
  String get stepsModulePrevious => 'Precedente';

  @override
  String get stepsModuleNext => 'Prossimo';

  @override
  String get stepsModuleTotalSteps => 'Passi totali';

  @override
  String get stepsModuleThisWeek => 'Questa settimana';

  @override
  String get stepsModuleThisMonth => 'Questo mese';

  @override
  String stepsModuleUpdated(String time) {
    return '$time aggiornato';
  }

  @override
  String get stepsModuleScopeSwitcherSemantics =>
      'Cambia l\'ambito del passaggio';

  @override
  String get stepsModuleDay => 'Giorno';

  @override
  String get stepsModuleWeek => 'Settimana';

  @override
  String get stepsModuleMonth => 'Mese';

  @override
  String get stepsModuleHourlyTimeline => 'Cronologia oraria';

  @override
  String get stepsModuleTotal => 'Totale';

  @override
  String get stepsModuleActiveHours => 'Orari attivi';

  @override
  String get stepsModulePeakHour => 'Ora di punta';

  @override
  String get stepsModuleAvgPerDay => 'Media/Giorno';

  @override
  String get stepsModuleGoalHit => 'Obiettivo colpito';

  @override
  String get stepsModuleGoalDays => 'Giorni di goal';

  @override
  String get diarySyncingSteps => 'Sincronizzazione dei passaggi...';

  @override
  String get diaryLoadingSleep => 'Caricamento sonno...';

  @override
  String get unit_milligrams => 'mg';

  @override
  String get scannerPermissionRequired =>
      'Per eseguire la scansione dei codici a barre è necessario l\'accesso alla fotocamera.';

  @override
  String get scannerPermissionPermanentlyDenied =>
      'L\'accesso alla telecamera è permanentemente negato. Abilitalo nelle impostazioni per scansionare i codici a barre.';

  @override
  String get scannerOpenSettings => 'Apri Impostazioni';

  @override
  String get scannerGrantPermission => 'Continua';

  @override
  String get scannerAlignInstruction =>
      'Allinea il codice a barre orizzontalmente all\'interno della linea laser rossa';

  @override
  String get scannerToggleFlash => 'Attiva/disattiva flash';

  @override
  String get about_train_libre => 'A proposito di Train Libre';

  @override
  String get legal_notice => 'Note legali';

  @override
  String get privacy_policy => 'Informativa sulla privacy';

  @override
  String get terms_of_service => 'Termini di servizio';

  @override
  String get view_in_browser => 'Visualizza nel browser';

  @override
  String get legal_document_version => 'Versione documento';

  @override
  String get legal_document_last_updated => 'Ultimo aggiornamento';

  @override
  String get used_libraries => 'Biblioteche usate';

  @override
  String get licensing_info => 'Informazioni sulla licenza';

  @override
  String get project_website => 'Sito web del progetto';

  @override
  String get github_repository => 'Repository GitHub';

  @override
  String get appleHealthOnboardingPermissions =>
      'Scegli le funzioni che desideri. Salute di Apple richiederà le autorizzazioni necessarie in una sola volta. I dati importati possono essere inclusi nei backup o condivisi con l’IA quando la usi. Puoi modificare l’accesso nelle impostazioni del dispositivo.';

  @override
  String get health_permission_dialog_title => 'Dati sanitari e privacy';

  @override
  String get health_permission_dialog_body =>
      'Train Libre usa i passi per le statistiche giornaliere e settimanali. I dati importati possono essere inclusi nei backup o condivisi con l’IA quando usi tale funzione. Gestisci l’accesso ai dati sanitari nelle impostazioni del dispositivo.';

  @override
  String get health_permission_continue => 'Continuare';

  @override
  String get health_permission_not_now => 'Non adesso';

  @override
  String get welcome_privacy_title => 'Benvenuto e privacy';

  @override
  String get welcome_privacy_body =>
      'Per fornire il monitoraggio degli allenamenti e le statistiche, trattiamo i tuoi dati di fitness e attività come descritto nella nostra Informativa sulla privacy.';

  @override
  String get i_agree_to_privacy_policy =>
      'Acconsento espressamente al trattamento dei miei dati di fitness e salute per il monitoraggio degli allenamenti e le statistiche, come descritto nell’Informativa sulla privacy. Per domande sulla revoca del consenso, posso contattare feedback@schotte.me.';

  @override
  String get i_agree_to_optional_telemetry =>
      '(Opzionale) Desidero condividere statistiche d’uso pseudonime. Gli eventi possono includere identificativi tecnici e misure d’uso che possono essere dati personali o relativi alla salute anche senza il mio nome.';

  @override
  String get welcome_back_updated_legal_title =>
      'Bentornato & Politiche aggiornate';

  @override
  String legal_update_body(String version) {
    return 'Abbiamo aggiornato la nostra Informativa sulla privacy e i Termini di servizio (Versione $version). Per continuare a utilizzare Train Libre, accetta i termini aggiornati. Tutti i tuoi dati rimangono salvati sul tuo dispositivo.';
  }

  @override
  String i_agree_to_updated_privacy_policy(String version) {
    return 'Acconsento espressamente all\'Informativa sulla privacy aggiornata (v$version) e al trattamento dei miei dati di salute.';
  }

  @override
  String get accept_and_continue => 'Accetta e continua';

  @override
  String get by_tapping_accept_continue =>
      'Toccando \"Accetta e continua\", accetti i';

  @override
  String get acceptTermsPrompt => 'Accetto i Termini di servizio';

  @override
  String get viewTermsInline => 'Termini di servizio';

  @override
  String get accept_and_get_started => 'Accetta e inizia';

  @override
  String get by_tapping_accept =>
      'Toccando \"Accetta e inizia\", accetti i nostri';

  @override
  String get and_acknowledge => 'e prendi visione della nostra';

  @override
  String get about_section => 'Di';

  @override
  String get legal_section => 'Informazioni legali e privacy';

  @override
  String get aiSettingsInstructionTitle => 'Come funzionano le funzioni IA';

  @override
  String get aiSettingsInstructionBody =>
      'Le funzioni IA includono chat e riconoscimento pasti. Messaggi, immagini e contesto vengono inviati al modello utilizzato. La chat può usare un fornitore alternativo. I dati salvati richiedono autorizzazione, salvo approvazione automatica attiva.';

  @override
  String get aiSettingsSetupGuideTitle => 'Guida all\'installazione';

  @override
  String get aiSettingsSetupGuideBody =>
      'Per utilizzare questa funzionalità, è necessaria una chiave API di un fornitore di intelligenza artificiale. Google Gemini viene utilizzato come esempio principale perché attualmente offre un livello gratuito per sviluppatori e utenti.';

  @override
  String get aiSettingsGetApiKeyButton =>
      'Visualizza la guida all\'installazione';

  @override
  String get legal_document_version_value => '1.2';

  @override
  String get legal_document_last_updated_value => '20 maggio 2026';

  @override
  String get muscleChest => 'Pettorali';

  @override
  String get muscleBack => 'Schiena';

  @override
  String get muscleShoulders => 'Spalle';

  @override
  String get muscleBiceps => 'Bicipiti';

  @override
  String get muscleTriceps => 'Tricipiti';

  @override
  String get muscleQuads => 'Quadricipiti';

  @override
  String get muscleHamstrings => 'Femorali';

  @override
  String get muscleLegs => 'Gambe';

  @override
  String get muscleArms => 'Braccia';

  @override
  String get muscleGlutes => 'Glutei';

  @override
  String get muscleCalves => 'Polpacci';

  @override
  String get muscleLowerBack => 'Bassa schiena';

  @override
  String get muscleAbs => 'Addominali';

  @override
  String get muscleAdductors => 'Adduttori';

  @override
  String get muscleForearms => 'Avambracci';

  @override
  String get sleepDetailAnalysisHeader => 'Analisi dettagliata';

  @override
  String get sleepMetricDurationLabel => 'Durata del sonno';

  @override
  String get sleepMetricContinuityLabel => 'Continuità (WASO/SE)';

  @override
  String get sleepMetricDepthLabel => 'Profondità della fase del sonno';

  @override
  String get sleepMetricTimingLabel => 'Tempi circadiani';

  @override
  String get sleepMetricRegularityLabel => 'Regolarità';

  @override
  String get sleepBannerTstBottleneck =>
      'Penalità della durata del sonno attiva: il volume totale del sonno era inferiore all\'ottimale rigenerativo di 6,5 ore, il che limita il rilascio dell\'ormone anabolico.';

  @override
  String get sleepBannerRemBottleneck =>
      'Penalità per carenza di sonno REM: il tuo sonno REM è stato inferiore a 60 minuti. Ciò compromette il recupero neuronale e la freschezza mentale.';

  @override
  String get sleepBannerN3Bottleneck =>
      'Penalità per carenza di sonno profondo: mancanza critica di sonno profondo N3 (<70 min). La riparazione fisica del tessuto muscolare non è ottimale.';

  @override
  String get sleepBannerTimingBottleneck =>
      'Penalità di spostamento di fase circadiana: il tuo sonno intermedio è avvenuto dopo le 05:30. Dormire contro l’orologio interno riduce la qualità del sonno e la sensibilità all’insulina.';

  @override
  String get sleepBannerDefaultPenalty =>
      'Freno protettivo clinico attivo: il volume del sonno non era ottimale (<6 ore) o i tempi circadiani (inizio del sonno) erano notevolmente spostati. Il punteggio totale è stato limitato.';

  @override
  String get infoTdeeTitle => 'Stima adattiva delle calorie e del TDEE';

  @override
  String get infoTdeeExplanation =>
      'Stima la tua spesa energetica giornaliera totale (TDEE) in base al tuo profilo, ai pasti registrati e alle variazioni di peso corporeo.';

  @override
  String get infoTdeeKeyPoints =>
      '• Usa gli ultimi 14 giorni di peso e alimentazione per stimare il mantenimento.\n• Tratta le prime fluttuazioni dopo un cambio di fase come incertezza aggiuntiva.\n• Usa una correzione separata e limitata quando il ritmo si discosta in modo persistente dall\'obiettivo.';

  @override
  String get infoTdeeTechnicalTitle =>
      'Filtraggio ricorsivo bayesiano e livellamento metabolico';

  @override
  String get infoTdeeTechnicalExplanation =>
      'Train Libre stima il mantenimento come stato nascosto dinamico con un filtro di Kalman ricorsivo. L\'incertezza settimanale del processo permette di seguire i reali cambiamenti metabolici, mentre l\'incertezza dell\'osservazione limita le reazioni al peso dell\'acqua e ai registri incompleti. Dopo due errori di ritmo coerenti, un controller separato e limitato può correggere l\'obiettivo calorico senza modificare la stima del mantenimento.';

  @override
  String get infoRecoveryTitle => 'Stima del recupero muscolare';

  @override
  String get infoRecoveryExplanation =>
      'Stima le curve di preparazione e recupero specifiche del muscolo in base al volume di allenamento, all\'intensità e alla prossimità al cedimento.';

  @override
  String get infoRecoveryKeyPoints =>
      '• Tiene conto dello stress muscolare sovrapposto (ad esempio, la distensione su panca conta per petto, tricipiti e spalle).\n• Ridimensiona la velocità di recupero in base a RIR/RPE ed estende la finestra per i set portati al fallimento.\n• Calibra le finestre di recupero di base in base alle dimensioni del gruppo muscolare e alle proprietà metaboliche.';

  @override
  String get infoRecoveryTechnicalTitle =>
      'Modello di fatica dell\'insieme equivalente e di decadimento a pezzi';

  @override
  String get infoRecoveryTechnicalExplanation =>
      'Calcola la prontezza dinamica tramite curve di decadimento non lineari. Il monitoraggio del volume distribuisce automaticamente il carico tra i gruppi muscolari primari e secondari. La velocità di recupero scala in base alla prossimità al fallimento (RIR) e applica una rigorosa estensione temporale per i set portati al fallimento assoluto.';

  @override
  String get infoScientificReferencesButton =>
      'Visualizza riferimenti scientifici e fonti';

  @override
  String get infoScientificDisclaimer =>
      'Questa funzionalità si basa su letteratura consolidata di scienze dello sport e modellazione metabolica. L\'elenco completo delle fonti peer-reviewed è disponibile sul nostro sito web.';

  @override
  String get infoAiMealTitle => 'Hub di acquisizione pasti AI';

  @override
  String get infoAiMealExplanation =>
      'In modalità catalogo i suggerimenti IA vengono confrontati con gli alimenti locali. La modalità di stima diretta può usare valori nutrizionali stimati dall’IA. Controlla i risultati prima di salvarli.';

  @override
  String get infoAiMealKeyPoints =>
      'In modalità catalogo i suggerimenti IA vengono confrontati con gli alimenti locali. La modalità di stima diretta può usare valori nutrizionali stimati dall’IA. Controlla i risultati prima di salvarli.';

  @override
  String get infoAiMealTechnicalTitle =>
      'Ibrida BYOK AI e abbinamento Jaro-Winkler';

  @override
  String get infoAiMealTechnicalExplanation =>
      'In modalità catalogo i suggerimenti IA vengono confrontati con gli alimenti locali. La modalità di stima diretta può usare valori nutrizionali stimati dall’IA. Controlla i risultati prima di salvarli.';

  @override
  String get infoSleepTitle => 'Punteggio del sonno';

  @override
  String get infoSleepExplanation => 'Una stima basata sui dati disponibili.';

  @override
  String get infoSleepKeyPoints =>
      'Durata, continuità, sonno profondo, REM e regolarità contribuiscono.\nI componenti mancanti sono esclusi.\nLe fasi sono stime.';

  @override
  String get infoSleepTechnicalTitle => 'Come viene calcolato';

  @override
  String get infoSleepTechnicalExplanation =>
      'Durata 45%, continuità 25%, profondo 10%, REM 10%, regolarità 10%. Una durata breve può limitare il punteggio. Non è una misura clinica.';

  @override
  String get tdeeRecalculationNotificationTitle => 'TDEE ricalcolato';

  @override
  String tdeeRecalculationNotificationBody(
    int calories,
    int protein,
    int carbs,
    int fat,
  ) {
    return 'Nuovi obiettivi giornalieri: $calories kcal | ${protein}g Proteine ​​| ${carbs}g Carboidrati | ${fat}g Grasso';
  }

  @override
  String recommendationBannerText(String delta) {
    return 'Nuovi target disponibili ($delta kcal).';
  }

  @override
  String get recommendationBannerApply => 'Fare domanda a';

  @override
  String get cancelingAndRollingBack => 'Annullamento, rollback sicuro...';

  @override
  String get sleepSyncTitle => 'Sincronizzazione della cronologia del sonno...';

  @override
  String get backupExportTitle => 'Esportazione del backup...';

  @override
  String get backupImportTitle => 'Importazione del backup...';

  @override
  String progressImportingNight(int index, int total) {
    return 'Importazione della notte $index/$total...';
  }

  @override
  String progressExportingTable(String table) {
    return 'Esportazione di $table...';
  }

  @override
  String progressImportingTable(String table) {
    return 'Ripristino di $table...';
  }

  @override
  String get shareDailyLogTitle => 'Registro giornaliero';

  @override
  String get shareSleepStartTime => 'Ora di inizio';

  @override
  String get shareSleepEndTime => 'Ora di fine';

  @override
  String get shareSleepDeep => 'Sonno profondo';

  @override
  String get shareSleepLight => 'Sonno leggero';

  @override
  String get shareSleepRem => 'Sonno REM';

  @override
  String get shareSleepAwake => 'Veglia/Interruzioni';

  @override
  String get shareTotalWater => 'Acqua/fluidi totali';

  @override
  String get shareNutritionSummary => 'Riepilogo nutrizione';

  @override
  String get shareSleepEfficiency => 'Efficienza';

  @override
  String get shareSleepRestingHeartRate => 'Frequenza cardiaca a riposo';

  @override
  String get shareAsTextOrCopy => 'Condividi / copia come testo';

  @override
  String get editExercise => 'Modifica esercizio';

  @override
  String exerciseCopyCreated(String exerciseName) {
    return 'Copia di \'$exerciseName\' creata.';
  }

  @override
  String get copySystemExerciseTitle => 'Copia esercizio di sistema';

  @override
  String get copySystemExerciseBody =>
      'Questo esercizio è fornito dal sistema e non può essere modificato direttamente. Vuoi crearne una copia personalizzata per modificarlo?';

  @override
  String get createCopyAndEdit => 'Crea copia e modifica';

  @override
  String get profileEdit => 'Modifica profilo';

  @override
  String get selectBirthday => 'Seleziona la data di nascita';

  @override
  String get exerciseNoteTitle => 'Nota esercizio';

  @override
  String get exerciseNoteHint => 'Inserisci note o suggerimenti...';

  @override
  String get editExerciseNotes => 'Aggiungi/modifica nota';

  @override
  String get workoutNoteAddHint => 'Aggiungi una nota qui...';

  @override
  String get noteTypeTitle => 'Tipo di nota';

  @override
  String get pinnedExerciseNoteTitle => 'Nota esercizio fissata';

  @override
  String get pinnedExerciseNoteDescription =>
      'Precompilata ogni volta che registri questo esercizio.';

  @override
  String get pinnedRoutineNoteTitle => 'Nota routine fissata';

  @override
  String get pinnedRoutineNoteDescription =>
      'Precompilata solo per questo esercizio in questa routine.';

  @override
  String get workoutExerciseNotesLimit =>
      'Le note per questo esercizio sono troppo lunghe. Accorcia una nota e riprova.';

  @override
  String get workoutExerciseNoteTitle => 'Nota allenamento';

  @override
  String get workoutExerciseNoteDescription =>
      'Si applica solo a questo esercizio in questo allenamento.';

  @override
  String get deleteNoteTooltip => 'Elimina nota';

  @override
  String get emptyStateAddFirstExerciseSubtitle =>
      'Aggiungi un esercizio per iniziare a registrare.';

  @override
  String get syncRoutineTitle => 'Aggiorna routine?';

  @override
  String get syncRoutineSubtitle =>
      'Rilevate modifiche alla struttura o all\'ordine.';

  @override
  String syncRoutineBody(String routineName) {
    return 'Vuoi aggiornare la routine \'$routineName\' con i dati dell\'allenamento corrente (esercizi, ordine, serie)?';
  }

  @override
  String get discard => 'Scarta';

  @override
  String get updateNow => 'Aggiorna ora';

  @override
  String get syncRoutineSuccess => 'Routine aggiornata con successo!';

  @override
  String syncRoutineError(String error) {
    return 'Errore durante l\'aggiornamento della routine: $error';
  }

  @override
  String createRoutineError(String error) {
    return 'Errore durante la creazione della routine: $error';
  }

  @override
  String nutritionPerQuantity(String quantity) {
    return 'Valori nutrizionali per ${quantity}g';
  }

  @override
  String get settingsLocalModelName => 'Nome modello locale';

  @override
  String get settingsCustomBaseUrl => 'URL di base personalizzato';

  @override
  String get settingsCustomModelName => 'Nome modello personalizzato';

  @override
  String get settingsAiFoodNameLanguage => 'Lingua nomi alimenti IA';

  @override
  String get settingsRequestTimeout => 'Timeout richiesta';

  @override
  String settingsSeconds(int seconds) {
    return '$seconds secondi';
  }

  @override
  String get semanticsApplyRecommendation => 'Applica raccomandazione';

  @override
  String get semanticsDismissBanner => 'Chiudi banner';

  @override
  String get importedWorkout => 'Allenamento importato';

  @override
  String get unknownExercise => 'Esercizio sconosciuto';

  @override
  String get devExportBaseDb => 'Esporta database di base';

  @override
  String get initCheckingExercises => 'Verifica degli esercizi...';

  @override
  String get initLoadingRemoteManifest => 'Caricamento del manifesto remoto...';

  @override
  String get initExercisesUpToDate => 'Esercizi aggiornati';

  @override
  String get initNoDownloadRequired => 'Nessun download remoto richiesto.';

  @override
  String get initLoadingExercises => 'Caricamento degli esercizi...';

  @override
  String initDownloadingRemoteCatalog(String version) {
    return 'Download del catalogo degli esercizi remoto $version...';
  }

  @override
  String get initPreparingImport =>
      'Preparazione del download per l\'importazione...';

  @override
  String get initExercisesReady => 'Esercizi pronti';

  @override
  String initImportingRemoteCatalog(String version) {
    return 'Importazione del catalogo degli esercizi remoto $version...';
  }

  @override
  String initCheckingProductDatabase(String country) {
    return 'Verifica del database dei prodotti ($country)...';
  }

  @override
  String get initProductDatabaseUpToDate => 'Database prodotti aggiornato';

  @override
  String get initLoadingProductDatabase =>
      'Caricamento del database dei prodotti...';

  @override
  String initDownloadingProductBundle(String version) {
    return 'Download del pacchetto di prodotti remoto $version...';
  }

  @override
  String get initProductDatabaseReady => 'Database prodotti pronto';

  @override
  String initImportingProductBundle(String version) {
    return 'Importazione del pacchetto di prodotti remoto $version...';
  }

  @override
  String get initNoOffBundle =>
      'Nessun pacchetto OFF/remoto disponibile. I dati OFF locali esistenti rimangono invariati.';

  @override
  String initEntriesProgress(String processed, String totalCount) {
    return '$processed / $totalCount voci';
  }

  @override
  String initUpdateTask(String task) {
    return 'Aggiorna $task';
  }

  @override
  String initCheckingTask(String task) {
    return 'Verifica di $task...';
  }

  @override
  String initTaskUpToDate(String task) {
    return '$task aggiornato';
  }

  @override
  String get initInitializing => 'Inizializzazione...';

  @override
  String get initPreparation => 'Preparazione...';

  @override
  String get initReady => 'Pronto';

  @override
  String yearsOld(int age) {
    return '$age anni';
  }

  @override
  String get customFoodsTitle => 'Alimenti personalizzati';

  @override
  String get deleteFoodConfirmTitle => 'Elimina alimento';

  @override
  String get deleteFoodConfirmBody =>
      'Sei sicuro di voler eliminare questo alimento personalizzato? I registri storici non saranno influenzati.';

  @override
  String get foodItemDeleted => 'Alimento eliminato';

  @override
  String get copySystemFoodTitle => 'Copia alimento di sistema';

  @override
  String get copySystemFoodBody =>
      'Gli alimenti di sistema non possono essere modificati direttamente. Vuoi creare una copia personalizzata e modificarla?';

  @override
  String foodCopyCreated(String name) {
    return 'Copia creata: $name';
  }

  @override
  String get nutritionPer100g => 'Valori nutrizionali per 100g';

  @override
  String nutritionPerPortion(int grams) {
    return 'Valori nutrizionali per porzione (${grams}g)';
  }

  @override
  String get workoutConflictTitle => 'Allenamento in corso';

  @override
  String get workoutConflictContent =>
      'Hai già una sessione di allenamento attiva. Vuoi riprenderla o eliminarla per iniziarne una nuova?';

  @override
  String get resumeWorkoutButton => 'Riprendi allenamento';

  @override
  String get discardAndStartButton => 'Elimina e inizia nuovo';

  @override
  String get profileTapToSetUp => 'Tocca per configurare';

  @override
  String get customLabel => 'Personalizzato';

  @override
  String get noData => 'Nessun dato';

  @override
  String get languageAuto => 'Automatico';

  @override
  String aiValidationCostEstimation(num tokenCount) {
    return 'Costo: ~$tokenCount token';
  }

  @override
  String showAllWithCount(num count) {
    return 'Mostra tutti ($count)';
  }

  @override
  String repsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rip.',
      one: '1 rip.',
    );
    return '$_temp0';
  }

  @override
  String get offDownloadTitle => 'Scarica i cataloghi dei database';

  @override
  String get offDownloadBody =>
      'Scarica i cataloghi locali per usare offline alimenti di base, ricerca prodotti, codici a barre, esercizi e riconoscimento dei pasti con IA. Il catalogo BLS 4.0 è di circa 25,6 MB; i cataloghi dei prodotti e degli esercizi vengono scaricati separatamente.';

  @override
  String get offDownloadConfirm => 'Scarica ora';

  @override
  String get offDownloadCancel => 'Non ora';

  @override
  String get offDownloadCTA => 'Scarica il database';

  @override
  String get offPlaceholderText =>
      'Le funzioni nutrizionali richiedono il catalogo del database locale.';

  @override
  String get backupImportLockedTitle => 'Catalogo database richiesto';

  @override
  String get backupImportLockedBody =>
      'Prima di importare un backup, sia il catalogo degli esercizi che quello nutrizionale devono essere completamente scaricati e inizializzati per evitare incongruenze nei dati. Si prega di scaricare prima i database richiesti.';

  @override
  String get wgerPlaceholderText =>
      'Il catalogo degli esercizi richiede il caricamento del database locale.';

  @override
  String get onboardingRegionTitle => 'Seleziona regione';

  @override
  String get onboardingRegionExplanation =>
      'Seleziona il paese in cui acquisti la spesa. Ciò garantisce il download del database Open Food Facts corretto per i tuoi prodotti locali.';

  @override
  String get onboardingRegionSettingsHint =>
      'Puoi modificarlo in qualsiasi momento in Impostazioni → Nutrizione → Regione del database.';

  @override
  String get clearSearch => 'Cancella ricerca';

  @override
  String rollingDaysLabel(int days) {
    return 'Ultimi $days giorni (mobile)';
  }

  @override
  String get muscleTraps => 'Trapezi';

  @override
  String get muscleObliques => 'Obliqui';

  @override
  String get icloudSyncErrorTitle => 'Sincronizzazione iCloud fallita';

  @override
  String get icloudSyncErrorHelp =>
      'Assicurati che iCloud Drive sia abilitato nelle Impostazioni di sistema iOS in Impostazioni -> [Tuo Nome] -> iCloud -> iCloud Drive.';

  @override
  String get icloudSyncErrorCopyLog => 'Copia registro errori tecnici';

  @override
  String get icloudSyncErrorClose => 'Chiudi';

  @override
  String get icloudSyncErrorCopied =>
      'Registro degli errori copiato negli appunti!';

  @override
  String icloudLastSynced(String date) {
    return 'Ultima sincronizzazione: $date';
  }

  @override
  String get icloudNeverSynced => 'Mai sincronizzato';

  @override
  String get emptyStateDiaryColdStartTitle => 'Benvenuto nel tuo Diario!';

  @override
  String get emptyStateDiaryColdStartSubtitle =>
      'Tieni traccia della tua alimentazione e idratazione qui.';

  @override
  String get emptyStateActiveGapOverlay =>
      'Nessun dato disponibile per questo periodo';

  @override
  String get emptyStateDiaryColdStartCallToAction =>
      'Registra qui la tua prima voce';

  @override
  String get statisticsColdStartTitle => 'Benvenuto nelle tue statistiche!';

  @override
  String get statisticsColdStartSubtitle =>
      'I tuoi progressi verranno visualizzati qui non appena registrerai i tuoi primi allenamenti, pasti o traccerai i tuoi passi e il sonno.';

  @override
  String get statisticsActiveGapTitle => 'Nessun dato disponibile';

  @override
  String get reviewPromptTitle => 'Ti piace Train Libre?';

  @override
  String get reviewPromptSubtitle =>
      'Il tuo feedback ci aiuta a migliorare l\'app senza pubblicità o tracker.';

  @override
  String get reviewPromptYes => 'Sì, mi piace';

  @override
  String get reviewPromptNo => 'No, non proprio';

  @override
  String get reviewPromptLater => 'Ricordamelo più tardi';

  @override
  String get updateAvailableTitle => 'Aggiornamento disponibile';

  @override
  String get statusReady => 'Pronto';

  @override
  String get statusRequired => 'Richiesto';

  @override
  String get updatesAvailableBody =>
      'Sono disponibili nuovi aggiornamenti per i tuoi cataloghi locali. Vuoi aggiornare ora?';

  @override
  String get exerciseCatalogWger => 'Catalogo esercizi (OpenExerciseDB)';

  @override
  String get nutritionCatalogOff => 'Catalogo nutrizionale (OFF)';

  @override
  String get workoutImportZeroNew =>
      '0 nuovi allenamenti importati (tutti esistevano già).';

  @override
  String get telemetryDeleteDialogTitle => 'Eliminare i dati di telemetria?';

  @override
  String get telemetryDeleteDialogBody =>
      'Train Libre tenterà di reimpostare identificativi e contatori locali e di richiederne la cancellazione a PostHog. La richiesta può non riuscire, non conferma la cancellazione sul server e può escludere identificativi precedenti o backup.';

  @override
  String get telemetryDeleteConfirmButton => 'Elimina i dati ora';

  @override
  String get telemetryConsentTitle => 'Aiutare a migliorare Train Libre?';

  @override
  String get telemetryConsentBody =>
      'Train Libre è sviluppata in modo indipendente da una sola persona, senza account e senza pubblicità. Se vuoi, puoi condividere statistiche d\'uso pseudonimizzate. Mi aiutano a capire quali funzioni vengono utilizzate e dove l\'app può essere migliorata.';

  @override
  String get telemetryConsentPointAnonymous =>
      'Pseudonime: gli eventi possono includere identificativi tecnici, contesto dell’app e del dispositivo, uso di schermate e funzioni, conteggi esatti e durata degli allenamenti, conteggi degli inserimenti alimentari, stato delle richieste IA e indicatori relativi a nutrizione o peso. Anche senza nome possono essere dati personali o relativi alla salute.';

  @override
  String get telemetryConsentPointNotSold =>
      'Nessuna pubblicità nell’app: Train Libre non mostra annunci. Gli eventi d’uso vengono inviati per le statistiche dell’app; trattamento e hosting dipendono dalla configurazione del servizio.';

  @override
  String get telemetryConsentPointRevocable =>
      'Facoltativo: puoi disattivare i futuri invii nelle Impostazioni. Il comando di cancellazione reimposta identificativi e contatori locali e tenta una richiesta; non conferma la cancellazione lato server.';

  @override
  String get telemetryConsentAccept => 'Sì, condividi i dati d\'uso';

  @override
  String get telemetryConsentDecline => 'No, grazie';

  @override
  String get settingsTelemetryToggleTitle =>
      'Condividi statistiche d\'uso pseudonimizzate';

  @override
  String get settingsTelemetryToggleSubtitle =>
      'Le statistiche facoltative possono includere identificativi tecnici e misure che possono essere dati personali o relativi alla salute anche senza il tuo nome.';

  @override
  String get settingsTelemetryDeleteTitle => 'Elimina i dati di telemetria';

  @override
  String get settingsTelemetryDeleteSubtitle =>
      'Reimposta gli identificativi locali e tenta una richiesta di cancellazione; la cancellazione lato server non è confermata.';

  @override
  String liveActivitySetPosition(int index, int total) {
    return 'Serie $index di $total';
  }

  @override
  String get liveActivityOverdueLabel => 'in ritardo di';

  @override
  String get liveActivityRirLabel => 'RIR';

  @override
  String get liveActivityRpeLabel => 'RPE';

  @override
  String get liveActivityAddExercise => 'Aggiungi esercizio';

  @override
  String get liveActivityOpenApp => 'Apri l\'app';

  @override
  String get unit_pounds => 'lbs';

  @override
  String get unit_kilometers => 'km';

  @override
  String get unit_miles => 'mi';

  @override
  String get liveActivitySkipShort => 'Salta';

  @override
  String get whatsNewTitle => 'Novità';

  @override
  String get whatsNewSubtitle =>
      'Ecco cosa è cambiato dall\'ultimo aggiornamento.';

  @override
  String whatsNewVersionHeader(String version) {
    return 'Versione $version';
  }

  @override
  String get whatsNewCta => 'Iniziamo';

  @override
  String get whatsNewAboutRow => 'Novità';

  @override
  String get whatsNewAboutRowSubtitle =>
      'Novità di questa versione e delle precedenti';

  @override
  String get mealAnalysisPreparing => 'Preparazione dello scatto';

  @override
  String get mealAnalysisAnalyzing => 'Analisi del pasto';

  @override
  String get mealAnalysisMatching => 'Confronto degli ingredienti';

  @override
  String get mealAnalysisRepairing => 'Perfezionamento del risultato';

  @override
  String get mealAnalysisFailed => 'Non ha funzionato';

  @override
  String get mealAnalysisProcessingTag => 'AI VISION PROCESSING';

  @override
  String get aiScannerTitle => 'Scanner IA';

  @override
  String get aiCaptureAnalyzing => 'Analisi…';

  @override
  String aiCaptureAnalyzeMeal(int count) {
    return 'Analizza il pasto ($count)';
  }

  @override
  String get aiCaptureAnalyzeText => 'Analizza il testo';

  @override
  String get aiCaptureDescribeHint =>
      'Descrivi il pasto (es. 2 uova con toast)…';

  @override
  String get aiCaptureBarcodeDetected => 'Codice a barre rilevato';

  @override
  String get aiCaptureLogBarcode => 'Registra';

  @override
  String aiCaptureBarcodeFallback(String code) {
    return 'Codice a barre $code';
  }

  @override
  String get aiCaptureMoveCloser => 'Avvicinati un po’';

  @override
  String get aiCaptureMoveAway => 'Allontanati un po’';

  @override
  String get aiCaptureOpenSettings => 'Apri le impostazioni';

  @override
  String get voiceDictationTitle => 'Detta il pasto';

  @override
  String get voiceHoldToTalk => 'Tieni premuto per parlare';

  @override
  String get voiceSpeakNow => 'Parla ora — rilascia per terminare';

  @override
  String get voiceExampleStandalone =>
      'es. «Un kebab di verdure con pane piatto e salsa all’aglio»';

  @override
  String get voiceExampleWithPhoto =>
      'Aggiungi ciò che la foto non mostra — es. «fritto in due cucchiai di olio d’oliva»';

  @override
  String get voiceNetworkNotice =>
      'Questo dispositivo non riconosce il parlato localmente. La registrazione viene inviata al riconoscimento vocale di sistema per la trascrizione.';

  @override
  String get voiceTapToRecord => 'Tocca per registrare';

  @override
  String get voiceTapToFinish => 'In ascolto — tocca per terminare';

  @override
  String get aiChatAddImage => 'Aggiungi immagine';

  @override
  String get aiChatTakePhoto => 'Scatta una foto';

  @override
  String get aiChatChoosePhoto => 'Scegli dalla galleria';

  @override
  String get aiChatRemoveImage => 'Rimuovi immagine';

  @override
  String get aiChatCameraUnavailable =>
      'La fotocamera non è disponibile su questo dispositivo.';

  @override
  String get aiChatCameraPermission =>
      'Consenti l’accesso alla fotocamera per scattare una foto.';

  @override
  String get aiChatCapture => 'Scatta una foto';

  @override
  String get aiChatCameraOptions => 'Opzioni fotocamera';

  @override
  String get aiChatFlash => 'Flash';

  @override
  String get aiChatSwitchCamera => 'Cambia fotocamera';

  @override
  String get aiChatImageLimit => 'Puoi allegare fino a 4 immagini.';

  @override
  String get aiChatImageQuestion =>
      'Se questa immagine mostra cibo o bevande, stimane i valori nutrizionali e prepara una voce del diario da controllare. Altrimenti, descrivi brevemente cosa mostra.';

  @override
  String get aiChatImageUnsupported =>
      'Il modello IA selezionato non supporta le immagini. La bozza resta nel campo di testo.';

  @override
  String get voiceStarting => 'Un attimo…';

  @override
  String get voiceTidyingUp => 'Sto ripulendo il testo…';

  @override
  String get voiceNothingHeard =>
      'Nulla riconosciuto. Riprova oppure scrivi il testo.';

  @override
  String get voiceLanguage => 'Lingua';

  @override
  String get voiceLanguageTitle => 'Lingua di dettatura';

  @override
  String get voiceLanguageSystem => 'Come il dispositivo';

  @override
  String get voiceLanguageHint =>
      'Scegli la lingua che parli, non quella dell’app.';

  @override
  String get voiceCleanedNotice => 'Intercalari rimossi';

  @override
  String get voiceRetake => 'Registra di nuovo';

  @override
  String voiceTidiedIn(String seconds) {
    return 'Sistemato dall’IA in $seconds s';
  }

  @override
  String get aiDepthImageTitle => 'Invia anche la mappa di profondità';

  @override
  String get aiDepthImageSubtitle =>
      'Allega il rilievo a falsi colori come seconda immagine, così il modello valuta anche l’altezza e non solo il contorno. Costa un’immagine in più per analisi.';

  @override
  String get aiVoiceTidyTitle => 'Sistema la dettatura con l’IA';

  @override
  String get aiVoiceTidySubtitle =>
      'Dopo aver parlato, il testo viene corretto e diviso in punti elenco. Costa una richiesta e qualche secondo.';

  @override
  String get voicePermissionTitle => 'Microfono e riconoscimento vocale';

  @override
  String get voicePermissionBody =>
      'Per dettare un pasto, Train Libre ha bisogno del microfono durante la registrazione e del riconoscimento vocale per trascrivere ciò che dici. Il riconoscimento avviene sul dispositivo quando possibile. Nulla viene registrato o conservato.';

  @override
  String get voicePermissionContinue => 'Continua';

  @override
  String get voiceApplyText => 'Usa questo testo';

  @override
  String get voiceTranscriptHint => 'Testo riconosciuto — modificabile qui';

  @override
  String get voiceUnavailablePermission =>
      'La dettatura richiede l’accesso al microfono e al riconoscimento vocale. Puoi comunque digitare il testo.';

  @override
  String get voiceUnavailableUnsupported =>
      'Questo dispositivo non offre il riconoscimento vocale. Puoi digitare il testo.';

  @override
  String get voiceUnavailableFailed =>
      'Non è stato possibile avviare il riconoscimento vocale. Puoi digitare il testo.';

  @override
  String get mealFallbackTitle => 'Pasto';

  @override
  String mealIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredienti',
      one: '1 ingrediente',
    );
    return '$_temp0';
  }

  @override
  String get mealDetailOptions => 'Opzioni';

  @override
  String get mealDetailViewMode => 'Visualizza';

  @override
  String get mealDetailAddIngredient => 'Aggiungi ingrediente';

  @override
  String get mealDetailSaveAsTemplate => 'Salva come modello';

  @override
  String get mealDetailSavedAsTemplate => 'Salvato come modello di pasto.';

  @override
  String get mealDetailChangeMealType => 'Cambia tipo di pasto';

  @override
  String get mealDetailSelectMealType => 'Scegli il tipo di pasto';

  @override
  String get mealDetailAmountInGrams => 'Quantità in grammi';

  @override
  String get mealDetailApply => 'Applica';

  @override
  String get mealDeleteQuestion => 'Cosa vuoi fare con questo pasto?';

  @override
  String get mealDeleteUngroupTitle => 'Sciogli solo il raggruppamento';

  @override
  String mealDeleteUngroupBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'La foto e il raggruppamento vengono rimossi. Le $count voci restano da sole nel diario — i totali giornalieri non cambiano.',
      one: 'La foto e il raggruppamento vengono rimossi. La voce resta da sola nel diario — i totali giornalieri non cambiano.',
    );
    return '$_temp0';
  }

  @override
  String get mealDeleteAllTitle => 'Elimina il pasto e le sue voci';

  @override
  String mealDeleteAllBody(int count, int kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'La foto, il raggruppamento e tutte le $count voci spariscono dal diario. $kcal kcal vengono tolte dalla giornata.',
      one:
          'La foto, il raggruppamento e la voce spariscono dal diario. $kcal kcal vengono tolte dalla giornata.',
    );
    return '$_temp0';
  }

  @override
  String get reanalysisTitle => 'Nuovo risultato';

  @override
  String get reanalysisSubtitle => 'Decidi tu cosa resta salvato.';

  @override
  String get reanalysisPrevious => 'ATTUALE';

  @override
  String get reanalysisNew => 'NUOVO';

  @override
  String get reanalysisKeepPrevious => 'Mantieni l’attuale';

  @override
  String get reanalysisApplyNew => 'Usa il nuovo';

  @override
  String get reanalysisDiffHint => 'Evidenziato = diverso da ciò che è salvato';

  @override
  String get aiReviewDiscardTitle => 'Vuoi scartare questo pasto?';

  @override
  String get aiReviewDiscardBody =>
      'L’analisi non è stata salvata e andrà persa.';

  @override
  String get aiLidarScaleTitle => 'Invia la scala LiDAR';

  @override
  String get aiLidarScaleSubtitle =>
      'Misura distanza e inquadratura in centimetri e li passa all’IA. Disattiva per confrontare se la stima migliora davvero.';

  @override
  String get mealPhotoStorageSection => 'Foto dei pasti (spazio)';

  @override
  String get mealPhotoRetentionTitle => 'Periodo di conservazione';

  @override
  String get mealPhotoRetentionBody =>
      'Le foto vengono eliminate automaticamente allo scadere del periodo. Le voci nutrizionali nel diario restano.';

  @override
  String mealPhotoRetentionDays(int days) {
    return '$days giorni';
  }

  @override
  String get mealPhotoRetentionDefaultSuffix => '(predefinito)';

  @override
  String get mealPhotoRetentionUnlimited => 'Illimitato';

  @override
  String get mealPhotoRetentionSaved => 'Periodo di conservazione salvato.';

  @override
  String get mealPhotoDeleteAll => 'Elimina tutte le foto locali';

  @override
  String get mealPhotoDeleteAllTitle => 'Eliminare tutte le foto dei pasti?';

  @override
  String get mealPhotoDeleteAllBody =>
      'Vengono rimossi solo i file immagine dal dispositivo. Le voci e le calorie nel diario restano invariate.';

  @override
  String get mealPhotoDeleted => 'Foto eliminate.';

  @override
  String get speechSectionTitle => 'Input vocale e dettatura';

  @override
  String get speechOnDeviceActive =>
      'Riconoscimento vocale sul dispositivo attivo';

  @override
  String get speechOnDeviceBody =>
      'I pasti dettati («2 uova con toast e caffè») vengono trascritti direttamente sul dispositivo e restano privati.';

  @override
  String get aiCaptureTourStepShutterTitle => 'Fotografa il pasto';

  @override
  String get aiCaptureTourStepShutterDesc =>
      'Scatta fino a 4 foto da diverse angolazioni con il pulsante di scatto. Sui dispositivi supportati, il LiDAR rileva automaticamente i dati di profondità.';

  @override
  String get aiCaptureTourStepBarcodeTitle =>
      'Riconoscimento automatico del codice a barre';

  @override
  String get aiCaptureTourStepBarcodeDesc =>
      'Inquadra gli alimenti confezionati: il codice a barre viene riconosciuto all\'istante in tempo reale. Puoi attivare o disattivare lo scanner con questo pulsante.';

  @override
  String get aiCaptureTourBarcodeDemoProduct =>
      'Fiocchi d\'avena biologici 500g';

  @override
  String get aiCaptureTourBarcodeDemoHint =>
      'Ecco come appare la scansione del codice a barre!';

  @override
  String get aiCaptureTourStepGalleryTitle => 'Foto dalla galleria';

  @override
  String get aiCaptureTourStepGalleryDesc =>
      'Hai già scattato delle foto? Scegli fino a 4 immagini direttamente dalla tua libreria.';

  @override
  String get aiCaptureTourStepVoiceTitle => 'Dettatura vocale';

  @override
  String get aiCaptureTourStepVoiceDesc =>
      'Tocca il microfono e detta gli ingredienti e le quantità. Tocca Stop per controllare il testo prima dell’analisi.';

  @override
  String get aiCaptureTourStepTextTitle => 'Testo e note';

  @override
  String get aiCaptureTourStepTextDesc =>
      'Aggiungi dettagli scritti o descrivi il tuo pasto solo tramite testo se preferisci non scattare foto.';

  @override
  String get aiCaptureTourStepAnalyzeTitle => 'Analisi IA intelligente';

  @override
  String get aiCaptureTourStepAnalyzeDesc =>
      'Non appena foto, dettatura o testo sono pronti, tocca Analizza. L\'IA riconosce gli alimenti, stima i grammi e calcola i tuoi macronutrienti.';

  @override
  String get aiCaptureTourReplayTooltip => 'Rivedi l\'introduzione';

  @override
  String get workoutPhotoAdd => 'Aggiungi foto';

  @override
  String get workoutPhotoTake => 'Scatta foto';

  @override
  String get workoutPhotoFromLibrary => 'Scegli dalla libreria';

  @override
  String get workoutPhotoRemove => 'Rimuovi foto';

  @override
  String get workoutPhotoRemoveConfirm => 'Vuoi davvero rimuovere questa foto?';

  @override
  String get workoutPhotoLimitReached =>
      'Raggiunto il limite massimo di 4 foto';

  @override
  String workoutPhotoPagination(int current, int total) {
    return '$current di $total';
  }

  @override
  String get catalogFilterTitle => 'Filtro';

  @override
  String get catalogFilterBodyRegion => 'Regione del corpo';

  @override
  String get catalogFilterEquipment => 'Attrezzatura';

  @override
  String get catalogFilterUsage => 'Utilizzo';

  @override
  String get catalogFilterReset => 'Reimposta';

  @override
  String get catalogFilterCombineHint =>
      'Più scelte in una sezione ampliano i risultati; scelte in sezioni diverse li restringono.';

  @override
  String get catalogFilterDifficulty => 'Difficoltà';

  @override
  String get catalogFilterMechanic => 'Meccanica';

  @override
  String get catalogFilterLaterality => 'Lati';

  @override
  String get catalogFilterAlreadyDone => 'Già eseguito';

  @override
  String get catalogTrainedBadge => 'Eseguito';

  @override
  String get catalogLastTrainedToday => 'Eseguito oggi';

  @override
  String get catalogLastTrainedYesterday => 'Eseguito ieri';

  @override
  String catalogLastTrainedDaysAgo(int days) {
    return '$days giorni fa';
  }

  @override
  String catalogLastTrainedOn(String date) {
    return 'Il $date';
  }

  @override
  String get noTrainedExercisesFound =>
      'Nessun esercizio già eseguito trovato.';

  @override
  String get exerciseDifficultyBeginner => 'Principiante';

  @override
  String get exerciseDifficultyIntermediate => 'Intermedio';

  @override
  String get exerciseDifficultyAdvanced => 'Avanzato';

  @override
  String get exerciseMechanicCompound => 'Multiarticolare';

  @override
  String get exerciseMechanicIsolation => 'Isolamento';

  @override
  String get exerciseLateralityBilateral => 'Entrambi i lati';

  @override
  String get exerciseLateralityUnilateral => 'Un lato';

  @override
  String get exerciseLateralityAlternating => 'Alternato';

  @override
  String get exerciseClassificationTitle => 'Classificazione';

  @override
  String get exerciseMovementPatternLabel => 'Schema di movimento';

  @override
  String get exerciseForceVectorLabel => 'Direzione della forza';

  @override
  String get exerciseMechanicLabel => 'Tipo di esercizio';

  @override
  String get exerciseLateralityLabel => 'Lateralità';

  @override
  String get exerciseDifficultyLabel => 'Difficoltà';

  @override
  String get exerciseClassificationNotSpecified => 'Non specificato';

  @override
  String get exercisePatternOther => 'Altro';

  @override
  String get exerciseUsageWarmup => 'Riscaldamento';

  @override
  String get exerciseUsageActivation => 'Attivazione';

  @override
  String get exerciseUsageMainLift => 'Esercizio principale';

  @override
  String get exerciseUsageAccessory => 'Esercizio complementare';

  @override
  String get exerciseUsageConditioning => 'Condizionamento';

  @override
  String get exerciseUsageFinisher => 'Finisher';

  @override
  String get exerciseUsageCooldown => 'Defaticamento';

  @override
  String get exerciseUsagePrehab => 'Prevenzione';

  @override
  String get exerciseForcePush => 'Spinta';

  @override
  String get exerciseForcePull => 'Trazione';

  @override
  String get exerciseForceStatic => 'Statico';

  @override
  String get exercisePatternHorizontalPush => 'Spinta orizzontale';

  @override
  String get exercisePatternHorizontalPull => 'Trazione orizzontale';

  @override
  String get exercisePatternVerticalPush => 'Spinta verticale';

  @override
  String get exercisePatternVerticalPull => 'Trazione verticale';

  @override
  String get exercisePatternSquat => 'Squat';

  @override
  String get exercisePatternHinge => 'Hip hinge';

  @override
  String get exercisePatternLunge => 'Affondo';

  @override
  String get exercisePatternGait => 'Cammino e corsa';

  @override
  String get exercisePatternCarry => 'Trasporto';

  @override
  String get exercisePatternRotation => 'Rotazione';

  @override
  String get exercisePatternAntiRotation => 'Anti-rotazione';

  @override
  String get exercisePatternAntiExtension => 'Anti-estensione';

  @override
  String get exercisePatternAntiFlexion => 'Anti-flessione';

  @override
  String get exercisePatternAntiLateralFlexion => 'Anti-flessione laterale';

  @override
  String get exercisePatternSpinalFlexion => 'Flessione del tronco';

  @override
  String get exercisePatternSpinalExtension => 'Estensione del tronco';

  @override
  String get exercisePatternElbowFlexion => 'Flessione del gomito';

  @override
  String get exercisePatternElbowExtension => 'Estensione del gomito';

  @override
  String get exercisePatternShoulderFlexion => 'Flessione della spalla';

  @override
  String get exercisePatternShoulderAbduction => 'Abduzione della spalla';

  @override
  String get exercisePatternScapularElevation => 'Elevazione scapolare';

  @override
  String get exercisePatternHipExtension => 'Estensione dell\'anca';

  @override
  String get exercisePatternHipAbduction => 'Abduzione dell\'anca';

  @override
  String get exercisePatternHipAdduction => 'Adduzione dell\'anca';

  @override
  String get exercisePatternKneeFlexion => 'Flessione del ginocchio';

  @override
  String get exercisePatternKneeExtension => 'Estensione del ginocchio';

  @override
  String get exercisePatternPlantarFlexion => 'Flessione plantare';

  @override
  String get exercisePatternDorsiflexion => 'Dorsiflessione';

  @override
  String get exercisePatternWristFlexion => 'Flessione del polso';

  @override
  String get exercisePatternWristExtension => 'Estensione del polso';

  @override
  String get settingsDeveloperTitle => 'Sviluppatore';

  @override
  String get settingsDeveloperSubtitle => 'Diagnostica e opzioni sperimentali';

  @override
  String get developerLabExperienceSection => 'Livello di esperienza';

  @override
  String get developerLabExperienceLabel => 'Livello di esperienza';

  @override
  String get developerLabExperienceHint =>
      'Solo per i test — il livello non viene ancora chiesto durante l’onboarding.';

  @override
  String get experienceLevelBeginner => 'Principiante';

  @override
  String get experienceLevelAdvanced => 'Avanzato';

  @override
  String get experienceLevelPro => 'Pro';

  @override
  String get experienceLevelBeginnerDescription =>
      'Ideale per iniziare: concentrato sull\'essenziale con carico e ripetizioni. I muscoli usano termini semplici come «Spalle».';

  @override
  String get experienceLevelAdvancedDescription =>
      'Per chi si allena regolarmente: suddivisione anatomica dettagliata dei muscoli nel catalogo e negli esercizi (es. deltoide anteriore, laterale e posteriore).';

  @override
  String get experienceLevelProDescription =>
      'Per atleti esperti capaci di valutare lo sforzo: aggiunge RPE e zone di intensità cardio.';

  @override
  String get diaryWeightLabel => 'Peso';

  @override
  String get diaryWeightPitch =>
      'Lo storico del peso rende più precisa la raccomandazione calorica';

  @override
  String get diaryWeightStaleNudge =>
      'È passato un po\' – registrazioni regolari mantengono precisa la raccomandazione calorica';

  @override
  String get diaryWeightLog => 'Aggiungi';

  @override
  String get diaryWeightLogLong => 'Registra il peso';

  @override
  String diaryWeightDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni fa',
      one: '1 giorno fa',
    );
    return '$_temp0';
  }

  @override
  String get diaryWeightToday => 'oggi';

  @override
  String get diaryWeightRange => 'Valore fuori dall’intervallo abituale';

  @override
  String get diaryWeightLoadError => 'Impossibile caricare il peso.';

  @override
  String get diaryWeightSaveError => 'Impossibile salvare il peso. Riprova.';

  @override
  String get diaryWeightRetry => 'Riprova';

  @override
  String get settingsTrainingExperienceTitle => 'Esperienza di allenamento';

  @override
  String get settingsTrainingExperienceSubtitle =>
      'Livello di dettaglio dei termini muscolari e colonne di intensità';

  @override
  String get settingsTrainingProgressionTitle =>
      'Progressione dell\'allenamento';

  @override
  String get settingsTrainingProgressionSubtitle =>
      'Suggerimenti di carico basati sulla tua cronologia';

  @override
  String get progressionPromptTitle => 'Attivare la Progressive Engine?';

  @override
  String get progressionPromptDescription =>
      'Train Libre ha trovato prestazioni precedenti per i tuoi allenamenti. La Progressive Engine può suggerirti automaticamente il carico ideale per la tua prossima serie.';

  @override
  String get progressionPromptFeatureSmartWeights =>
      'Suggerimenti automatici di carico basati sulle tue serie recenti';

  @override
  String get progressionPromptFeatureStayInControl =>
      'Mantieni sempre il pieno controllo e puoi modificare qualsiasi valore';

  @override
  String get progressionPromptEnableAction => 'Attiva suggerimenti';

  @override
  String get progressionPromptDismissAction => 'Non ora';

  @override
  String get trainingProgressionOff => 'Disattivato';

  @override
  String get trainingProgressionSuggest => 'Suggerisci';

  @override
  String get progressionTogether => 'Sviluppa le serie insieme';

  @override
  String get progressionIndividually => 'Sviluppa le serie singolarmente';

  @override
  String get progressionPolicy => 'Progressione delle serie';

  @override
  String get progressionToggleEnabled => 'Progressione automatica attiva';

  @override
  String get progressionToggleDisabled => 'Progressione automatica disattivata';

  @override
  String get workoutKeyboardNextField => 'Vai al campo successivo';

  @override
  String get workoutKeyboardClose => 'Chiudi la tastiera';

  @override
  String get progressionSetOutcome => 'Valuta la serie come';

  @override
  String get progressionDetails => 'Progressione e attrezzatura';

  @override
  String get progressionLargeStep =>
      'Il prossimo carico disponibile è un salto ampio. Conferma per provarlo oppure mantieni il carico attuale.';

  @override
  String get progressionBridge =>
      'Obiettivo temporaneo facoltativo: due ripetizioni oltre il limite superiore. L’intervallo resta invariato. Raggiungerlo ripropone il salto di carico reale.';

  @override
  String get progressionUnavailable =>
      'Nessun livello successivo disponibile. Mantieni il carico, correggi i carichi disponibili o scegli una nuova base.';

  @override
  String get progressionOvershoot =>
      'Questo dato supera il limite di almeno tre ripetizioni. Confermalo, poi scegli il livello successivo o una nuova base.';

  @override
  String get progressionStall =>
      'Questa posizione è rimasta sotto l’intervallo in tre sessioni confrontabili. Puoi scegliere il carico più facile, mantenere il piano o modificare l’intervallo. Nulla cambia automaticamente.';

  @override
  String get progressionBoundary =>
      'Nuova metrica e nuova base. Conferma il passaggio per questo esercizio; assistenza, peso corporeo e carico aggiunto sono metriche distinte.';

  @override
  String get progressionAccept => 'Conferma obiettivo';

  @override
  String get progressionDecline => 'Mantieni il carico attuale';

  @override
  String get progressionDismiss => 'Chiudi revisione';

  @override
  String get progressionRecalibrate => 'Scegli una nuova base';

  @override
  String get progressionConfirmLog =>
      'Conferma il dato e verifica il prossimo livello';

  @override
  String get progressionLoads =>
      'Carichi disponibili (separati da punto e virgola)';

  @override
  String get progressionEquipment => 'Identità attrezzatura (facoltativa)';

  @override
  String get progressionContext => 'Contesto o motivo temporaneo (facoltativo)';

  @override
  String get progressionCompleted => 'Completata regolarmente';

  @override
  String get progressionAbandoned => 'Interrotta in anticipo';

  @override
  String get progressionPain => 'Interrotta per dolore';

  @override
  String get progressionEquipmentInterrupted =>
      'Attrezzatura o configurazione inadeguata';

  @override
  String get progressionPainGuidance =>
      'Ferma questa serie. Valuta un accertamento adeguato prima di continuare; non viene consigliato un carico.';

  @override
  String get progressionUserLadder => 'I tuoi carichi disponibili';

  @override
  String get progressionEquipmentLadder => 'Livelli dell’attrezzatura';

  @override
  String get progressionFallback => 'Incremento predefinito dell’attrezzatura';

  @override
  String get progressionHold =>
      'Carico mantenuto; le ripetizioni seguono intervallo e storico di questa posizione.';

  @override
  String get progressionOrdinary =>
      'Limite raggiunto: prossimo carico disponibile, ripetizioni al minimo dell’intervallo.';

  @override
  String get progressionAnchor =>
      'Le posizioni collegate mantengono oggi la differenza di carico della sessione precedente.';

  @override
  String get progressionNewPosition =>
      'Nuova posizione: base provvisoria dalla serie di oggi, non una prova storica di progressione.';

  @override
  String get progressionWithheld =>
      'Nessun dato confrontabile per un suggerimento.';

  @override
  String get progressionOffered => 'Proposta';

  @override
  String get progressionAccepted => 'Accettata';

  @override
  String get progressionRejected => 'Rifiutata';

  @override
  String get progressionInvalidLoads =>
      'Inserisci carichi non negativi; è richiesto almeno un valore.';

  @override
  String get progressionBodyweight => 'Peso corporeo';

  @override
  String get progressionWeighted => 'Peso corporeo con carico';

  @override
  String get progressionAssisted => 'Assistenza';

  @override
  String get createGoalTitle => 'Nuovo obiettivo';

  @override
  String get goalConfirmCreateButton => 'Attiva obiettivo';

  @override
  String get goalStep1Question => 'Cosa desideri raggiungere?';

  @override
  String get goalStep1Description =>
      'Scegli un orientamento o descrivi il tuo obiettivo con parole tue.';

  @override
  String goalStepProgress(int current, int total) {
    return 'Passaggio $current di $total';
  }

  @override
  String get goalStartingPointAndTargetTitle =>
      'Il tuo punto di partenza e il traguardo';

  @override
  String get goalStartingPointAndTargetDescription =>
      'Conferma il punto di partenza, poi scegli un obiettivo coerente con la tua direzione.';

  @override
  String get goalTargetDirectionLoseError =>
      'Per dimagrire, scegli un obiettivo inferiore al peso iniziale.';

  @override
  String get goalTargetDirectionGainError =>
      'Per aumentare di peso, scegli un obiettivo superiore al peso iniziale.';

  @override
  String get goalDriverSettingDescription =>
      'Train Libre usa questo obiettivo per adattare calorie e macronutrienti giornalieri.';

  @override
  String get goalPresetLoseWeight => 'Perdere peso';

  @override
  String get goalPresetLoseWeightDescription =>
      'Ridurre il grasso corporeo e il peso in modo controllato.';

  @override
  String get goalPresetGainWeight => 'Aumentare di peso';

  @override
  String get goalPresetGainWeightDescription =>
      'Sviluppare massa muscolare e peso costantemente.';

  @override
  String get goalPresetMaintainWeight => 'Mantenere il peso';

  @override
  String get goalPresetMaintainWeightDescription =>
      'Stabilizzare il peso corporeo in un intervallo equilibrato.';

  @override
  String get goalPresetRecomposition => 'Ricomposizione corporea';

  @override
  String get goalPresetRecompositionDescription =>
      'Perdere grasso sviluppando contemporaneamente massa muscolare.';

  @override
  String get goalPresetCustom => 'Obiettivo personalizzato';

  @override
  String get goalPresetCustomDescription =>
      'Formula un traguardo libero con parole tue.';

  @override
  String get goalCustomTitleLabel => 'Titolo del tuo progetto';

  @override
  String get goalCustomTitleHint =>
      'es. Forma estiva o preparazione mezza maratona';

  @override
  String get goalStep2Question => 'Come vuoi misurare i progressi?';

  @override
  String get goalStep2Description =>
      'Seleziona il parametro chiave per monitorare il tuo obiettivo.';

  @override
  String get goalMetricWeightTitle => 'Peso corporeo';

  @override
  String get goalMetricWeightSubtitle =>
      'Monitoraggio in kg o lbs tramite pesate regolari.';

  @override
  String get goalMetricBodyFatTitle => 'Massa grassa (%)';

  @override
  String get goalMetricBodyFatSubtitle =>
      'Percentuale di massa grassa nel tempo.';

  @override
  String get goalMetricCircumferenceTitle => 'Circonferenza corporea';

  @override
  String get goalMetricCircumferenceSubtitle =>
      'Monitora il girovita o altre misure corporee.';

  @override
  String get goalMetricDirectionalOnlyTitle => 'Solo orientamento';

  @override
  String get goalMetricDirectionalOnlySubtitle =>
      'Segui il percorso senza un numero fisso prefissato.';

  @override
  String get goalStep3Question => 'Ritmo & Parametri';

  @override
  String get goalStep3Description =>
      'Definisci facoltativamente un valore target e un ritmo settimanale.';

  @override
  String get goalCustomDirectionPrompt =>
      'Questo obiettivo deve guidare i tuoi target nutrizionali?';

  @override
  String get goalCustomDirectionNone => 'Solo documentazione';

  @override
  String get goalTargetValueOptionalLabel => 'Valore obiettivo (opzionale)';

  @override
  String get goalWeeklyRateLabel => 'Ritmo settimanale previsto';

  @override
  String get goalStep4Question => 'C\'è una data obiettivo?';

  @override
  String get goalStep4Description =>
      'La data obiettivo è puramente facoltativa. Train Libre non ti mette mai fretta.';

  @override
  String get goalNoDeadlineOption => 'Senza data obiettivo';

  @override
  String get goalSelectDatePrompt => 'Seleziona data';

  @override
  String get goalRemoveDeadlineChip => 'Rimuovi data obiettivo';

  @override
  String get goalStep5Question => 'Data di inizio & Base';

  @override
  String get goalStep5Description =>
      'Quando inizia o è iniziato questo progetto? Train Libre cerca in automatico la misurazione base.';

  @override
  String get goalStartDateLabel => 'Data di inizio';

  @override
  String get goalBaselineFoundTitle => 'Misurazione iniziale trovata';

  @override
  String get goalBaselineNotFoundTitle => 'Nessuna misurazione iniziale';

  @override
  String get goalBaselineNotFoundDescription =>
      'L\'obiettivo partirà nello stato \'In attesa di misurazione\' fino alla tua prima pesata.';

  @override
  String get goalStep6Question => 'Perché è importante per te?';

  @override
  String get goalStep6Description =>
      'La tua motivazione personale ti aiuta a mantenere il focus. Salvata unicamente in locale.';

  @override
  String get goalStepBaselineQuestion => 'Data di inizio e peso iniziale';

  @override
  String get goalStepBaselineDescription =>
      'Quando inizia questo obiettivo? Train Libre usa il peso di questa data come valore iniziale.';

  @override
  String get goalStepTargetWeightQuestion => 'Qual è il tuo peso obiettivo?';

  @override
  String get goalStepTargetWeightDescription =>
      'Inserisci il peso obiettivo desiderato.';

  @override
  String get goalStepTrajectoryQuestion => 'Pianifica ritmo e data obiettivo';

  @override
  String get goalStepTrajectoryDescription =>
      'Scegli una data obiettivo o un ritmo settimanale; l’altro valore verrà calcolato in tempo reale.';

  @override
  String goalEnterBaselineWeightPrompt(String unit) {
    return 'Inserisci il peso iniziale ($unit)';
  }

  @override
  String goalTargetWeightLabel(String unit) {
    return 'Peso obiettivo ($unit)';
  }

  @override
  String get goalWeightDifferenceLabel => 'Variazione pianificata';

  @override
  String get goalPlanByDate => 'Pianifica in base alla data obiettivo';

  @override
  String get goalPlanByRate => 'Pianifica in base al ritmo settimanale';

  @override
  String get goalEstimatedDailyDelta => 'Adeguamento calorico giornaliero';

  @override
  String goalEstimatedDuration(int weeks) {
    return 'Durata: $weeks settimane';
  }

  @override
  String get goalRateGentle => 'Leggero (0,25 kg/sett.)';

  @override
  String get goalRateModerate => 'Moderato (0,50 kg/sett.)';

  @override
  String get goalRateAthletic => 'Atletico (0,75 kg/sett.)';

  @override
  String get goalRateAggressive => 'Intenso (1,00 kg/sett.)';

  @override
  String get goalRateCustom => 'Ritmo personalizzato (cursore)';

  @override
  String get goalDurationCustom => 'Data obiettivo nel calendario...';

  @override
  String get goalPaceFeedbackSafe =>
      'Ritmo consigliato e sostenibile (0,5%-1,0% del peso corporeo a settimana).';

  @override
  String get goalPaceFeedbackAggressive =>
      'Ritmo intenso. Presta particolare attenzione a proteine adeguate e recupero.';

  @override
  String get goalPaceFeedbackGentle =>
      'Ritmo molto leggero, facile da sostenere a lungo termine.';

  @override
  String get goalPaceFeedbackMaintain =>
      'Mantieni il peso con un apporto energetico equilibrato.';

  @override
  String get goalReasonSuggestionHealth => 'Salute & vitalità';

  @override
  String get goalReasonSuggestionFitness => 'Fitness & prestazioni';

  @override
  String get goalReasonSuggestionShape => 'Peso forma & estetica';

  @override
  String get goalReasonSuggestionEvent => 'Gara & evento';

  @override
  String get goalReasonSuggestionEnergy => 'Più energia ogni giorno';

  @override
  String get goalReasonSuggestionStrength => 'Forza & massa muscolare';

  @override
  String get goalReasonSuggestionConfidence =>
      'Fiducia in se stessi & benessere';

  @override
  String get goalReasonSuggestionLongevity => 'Longevità & salute';

  @override
  String get goalReasonSuggestionHabits => 'Abitudini sane & disciplina';

  @override
  String get goalReasonSuggestionClothing =>
      'Sentirsi a proprio agio nei vestiti';

  @override
  String get goalReasonPlaceholder =>
      'es. Vorrei sentirmi più agile, energico e in forma...';

  @override
  String get goalReasonPrivacyNotice =>
      'La nota è archiviata nell’app e può essere inclusa nei backup o in una richiesta IA autorizzata.';

  @override
  String get goalStep7Question => 'Verifica & Attiva';

  @override
  String get goalStep7Description =>
      'Verifica i parametri prima di rendere attivo l\'obiettivo.';

  @override
  String get goalAreaLabel => 'Ambito';

  @override
  String get goalStartLabel => 'Partenza';

  @override
  String get goalWaitingForMeasurementShort => 'In attesa di pesata';

  @override
  String get goalTargetLabel => 'Obiettivo';

  @override
  String get goalDirectionalOnly => 'Orientato al processo';

  @override
  String get goalTargetDateLabel => 'Data obiettivo';

  @override
  String get goalDriverSettingLabel => 'Guida la nutrizione';

  @override
  String get noActiveGoalTitle => 'Nessun obiettivo attivo';

  @override
  String get noActiveGoalSubtitle =>
      'Train Libre funziona perfettamente senza obiettivi prefissati.';

  @override
  String get noActiveGoalDescription =>
      'Puoi impostare in qualsiasi momento un obiettivo di peso, massa grassa o un progetto personalizzato per attivare la traiettoria e i bilanci settimanali.';

  @override
  String get createGoalButton => 'Imposta un obiettivo';

  @override
  String get goalWaitingForBaselineLabel => 'In attesa di misurazione';

  @override
  String get goalBaselineHeader => 'Inizio (Base)';

  @override
  String get goalCurrentHeader => 'Attuale';

  @override
  String get goalTargetHeader => 'Obiettivo';

  @override
  String get goalProgressSectionTitle => 'Progresso';

  @override
  String goalRemainingDistanceLabel(String distance) {
    return 'Ancora $distance rimanenti';
  }

  @override
  String get weekShort => 'sett.';

  @override
  String get goalNoTargetDateShort => 'Senza data obiettivo';

  @override
  String get reviewStatusOnTrack => 'In linea con gli obiettivi';

  @override
  String get reviewStatusSlower => 'Più lento del previsto';

  @override
  String get reviewStatusFaster => 'Più rapido del previsto';

  @override
  String get reviewStatusCalibrating => 'In calibrazione';

  @override
  String get reviewStatusBehind => 'In ritardo sul piano';

  @override
  String get reviewStatusAhead => 'In anticipo sul piano';

  @override
  String get reviewStatusTargetReached => 'Obiettivo raggiunto';

  @override
  String get reviewStatusTargetDateNeedsReview => 'Data obiettivo da rivedere';

  @override
  String reviewOverallSummary(String overall, String momentum) {
    return 'Andamento complessivo: $overall. Ultimi 7 giorni: $momentum.';
  }

  @override
  String get reviewMomentumMatchingPlan => 'in linea con il piano';

  @override
  String get reviewMomentumCatchingUp => 'stai recuperando';

  @override
  String get reviewMomentumFallingBehind => 'stai perdendo altro terreno';

  @override
  String get reviewMomentumMovingFaster => 'andamento più rapido';

  @override
  String get reviewMomentumMovingSlower => 'andamento più lento';

  @override
  String get reviewMomentumUnclear => 'non ancora chiaro';

  @override
  String reviewNextAnalysisScheduled(String date) {
    return 'Prossima analisi adattiva il $date (min. 3 pesate e 4 giorni di calorie)';
  }

  @override
  String get weeklyReviewCardHeaderBadge => 'Bilancio settimanale';

  @override
  String get weeklyReviewCardOverallLabel => 'Andamento complessivo';

  @override
  String get weeklyReviewCardRecentLabel => 'Ultimi 7 giorni';

  @override
  String get weeklyReviewPendingDefaultExplanation =>
      'Il motore adattivo confronta il tuo trend a 7 giorni con la traiettoria dell\'obiettivo.';

  @override
  String get weeklyReviewNutritionSectionTitle => 'Consiglio nutrizionale';

  @override
  String get weeklyReviewCaloriesTitle => 'Obiettivo calorico giornaliero';

  @override
  String get weeklyReviewCaloriesCurrent => 'Attuale';

  @override
  String get weeklyReviewCaloriesRecommended => 'Consigliato';

  @override
  String weeklyReviewCaloriesChange(String change) {
    return '$change kcal al giorno';
  }

  @override
  String weeklyReviewCaloriesComparison(
    String current,
    String recommended,
    String change,
  ) {
    return '$current → $recommended kcal al giorno ($change)';
  }

  @override
  String get weeklyReviewWeightProgressTitle =>
      'Progressi verso l’obiettivo di peso';

  @override
  String get weeklyReviewWeightPlannedLabel => 'Previsto a oggi';

  @override
  String get weeklyReviewWeightTrendLabel => 'Andamento recente';

  @override
  String get weeklyReviewAdjustPlanTitle => 'Modifica il tuo obiettivo';

  @override
  String get weeklyReviewAdjustRate => 'Modifica il ritmo settimanale';

  @override
  String get weeklyReviewAdjustDate => 'Modifica la data obiettivo';

  @override
  String get weeklyReviewDetailsTitle => 'Dettagli dell\'andamento';

  @override
  String get weeklyReviewDecisionTitle => 'Il tuo prossimo passo';

  @override
  String get weeklyReviewContinueLogging => 'Continua a registrare';

  @override
  String get weeklyReviewPreviewNoChanges =>
      'Anteprima sandbox: non è stata salvata alcuna modifica.';

  @override
  String get reviewOpenDetailsButton => 'Vedi bilancio';

  @override
  String get applyRecommendationButton => 'Applica consiglio';

  @override
  String get weeklyReviewScreenTitle => 'Bilancio settimanale dell\'obiettivo';

  @override
  String get reviewSufficiencyGateTitle => 'Dati degli ultimi 7 giorni';

  @override
  String get reviewWeighInsCountLabel => 'Pesate registrate';

  @override
  String get reviewLoggedDaysCountLabel => 'Giorni con pasti registrati';

  @override
  String get reviewTrajectoryComparisonTitle => 'Confronto traiettorie';

  @override
  String get reviewPlanVsRealityTitle => 'Piano e realtà';

  @override
  String get reviewExpectedByNowLabel => 'Previsto a oggi';

  @override
  String get reviewSmoothedCurrentLabel => 'Valore attuale mediato';

  @override
  String get reviewTrajectoryGapLabel => 'Scostamento dal piano';

  @override
  String get reviewRequiredRateLabel => 'Necessario da ora';

  @override
  String get reviewProjectedDateLabel => 'Data obiettivo stimata';

  @override
  String get reviewNutritionAdjustTargets =>
      'L’andamento del peso si discosta dal ritmo previsto. I giorni registrati sono sufficienti per consigliare una modifica degli obiettivi giornalieri.';

  @override
  String get reviewNutritionKeepTargetsIntakeDiffers =>
      'Gli obiettivi attuali restano adatti. L\'apporto registrato è diverso, quindi modificare il piano non risolverebbe la causa principale.';

  @override
  String get reviewNutritionKeepTargets =>
      'Questa settimana non è consigliata alcuna modifica agli obiettivi giornalieri.';

  @override
  String get reviewNutritionTrajectoryChangeNeeded =>
      'Il ritmo necessario per mantenere la data attuale non è un adeguamento alimentare sensato. Modifica invece obiettivo, ritmo o data.';

  @override
  String get reviewNutritionInsufficientData =>
      'Continua a registrare normalmente. Non ci sono ancora dati recenti sufficienti per un adeguamento affidabile.';

  @override
  String get reviewObservedRateLabel => 'Trend osservato';

  @override
  String get reviewTargetRateLabel => 'Ritmo previsto';

  @override
  String get reviewEstimatedTDEELabel => 'Fabbisogno calorico stimato (TDEE)';

  @override
  String get reviewRecommendationTitle => 'Obiettivi giornalieri raccomandati';

  @override
  String get reviewActionApplyRecommendation =>
      'Applica i nuovi valori raccomandati';

  @override
  String get weeklyReviewApplyTargetsAction => 'Applica obiettivi';

  @override
  String get weeklyReviewDateExtensionTitle => 'Data obiettivo posticipata';

  @override
  String weeklyReviewDateExtensionContent(String rate, String date) {
    return 'Il ritmo necessario per mantenere la data attuale non è fisiologicamente sicuro. Il tuo ritmo è stato limitato a $rate e la data obiettivo è stata spostata al $date.';
  }

  @override
  String get weeklyReviewRateTitle => 'Ritmo settimanale';

  @override
  String get weeklyReviewDateTitle => 'Data obiettivo';

  @override
  String get weeklyReviewRateNoChange => 'Invariato';

  @override
  String get weeklyReviewDateOnTrack => 'In tabella';

  @override
  String weeklyReviewDateDaysChange(String days) {
    return '$days giorni';
  }

  @override
  String get weeklyReviewPlanUpdatedSnack =>
      'Obiettivi giornalieri e traiettoria aggiornati con successo.';

  @override
  String get reviewActionAdjustTrajectory => 'Adatta obiettivo e traiettoria';

  @override
  String get weeklyReviewKeepGoalAction => 'Mantieni obiettivo';

  @override
  String get reviewDismissedSnack =>
      'Bilancio chiuso. I valori attuali rimangono invariati.';

  @override
  String get adjustGoalTitle => 'Modifica obiettivo';

  @override
  String get adjustGoalDescription =>
      'Modifica il peso obiettivo, la data o il tasso settimanale. Le altre variabili verranno ricalcolate.';

  @override
  String get adjustGoalFixOptionKeepDate => 'Data fissa';

  @override
  String get adjustGoalFixOptionKeepRate => 'Ritmo fisso';

  @override
  String get adjustGoalExtremeRateWarning =>
      'Avviso: Questo ritmo devia sensibilmente dalle raccomandazioni fisiologiche ideali.';

  @override
  String get adjustGoalApplyAsSuccessorButton =>
      'Applica come obiettivo successivo';

  @override
  String get adjustGoalConfirmTitle => 'Aggiornare il piano?';

  @override
  String get adjustGoalConfirmContent =>
      'I progressi e tutte le misurazioni restano intatti. La nuova traiettoria parte da oggi.';

  @override
  String get adjustGoalUpdatePlanButton => 'Aggiorna piano';

  @override
  String get adjustGoalAcceptRecommendationAndUpdatePlan =>
      'Accetta il consiglio e aggiorna il piano';

  @override
  String get adjustGoalRecommendedTitle => 'Modifica consigliata';

  @override
  String adjustGoalRecommendedPlan(String date, String rate) {
    return 'Mantieni un ritmo realistico e sposta la data obiettivo al $date ($rate).';
  }

  @override
  String adjustGoalRecommendedKeepDatePlan(String date, String rate) {
    return 'Mantieni la data obiettivo del $date e adegua il ritmo a $rate.';
  }

  @override
  String get adjustGoalSelectRecommendedPlan => 'Seleziona consiglio';

  @override
  String get adjustGoalConfirmButton => 'Applica';

  @override
  String get adjustGoalTargetWeightLabel => 'Peso obiettivo';

  @override
  String get adjustGoalTargetDateLabel => 'Data obiettivo';

  @override
  String get adjustGoalWeeklyRateLabel => 'Ritmo settimanale previsto';

  @override
  String get goalDetailScreenTitle => 'Dettagli obiettivo';

  @override
  String get retireGoalDialogTitle => 'Terminare l\'obiettivo?';

  @override
  String get retireGoalDialogContent =>
      'L\'obiettivo verrà archiviato e non guiderà più la nutrizione adattiva. Potrai riattivarlo in seguito.';

  @override
  String get retireGoalConfirmButton => 'Termina obiettivo';

  @override
  String get goalRetiredSuccessSnack =>
      'L\'obiettivo è stato archiviato con successo.';

  @override
  String get resumeGoalDialogTitle => 'Riattivare l\'obiettivo?';

  @override
  String get resumeGoalDialogContent =>
      'Questo obiettivo tornerà attivo e guiderà nuovamente la nutrizione.';

  @override
  String get resumeGoalConfirmButton => 'Riattiva';

  @override
  String get goalResumedSuccessSnack =>
      'L\'obiettivo è stato riattivato con successo.';

  @override
  String get goalStatusActive => 'Attivo';

  @override
  String get goalStatusRetired => 'Archiviato';

  @override
  String get goalStatusSuperseded => 'Sostituito';

  @override
  String goalStartedOnLabel(String date) {
    return 'Iniziato il $date';
  }

  @override
  String get goalDrivesNutritionBadge => 'Guida la nutrizione';

  @override
  String get goalDocumentationOnlyBadge => 'Solo documentazione';

  @override
  String get goalWaitingForBaselineCalloutTitle =>
      'Misurazione iniziale necessaria';

  @override
  String get goalWaitingForBaselineCalloutDescription =>
      'Non esiste una misurazione alla data di inizio di questo obiettivo. Registra la prima pesata per calcolare progresso e traiettoria.';

  @override
  String get recordFirstMeasurementButton => 'Registra prima misurazione';

  @override
  String get goalWeightHistoryChartTitle => 'Andamento peso & Linea obiettivo';

  @override
  String get goalPersonalMotivationTitle => 'La tua motivazione personale';

  @override
  String get retireGoalButton => 'Termina obiettivo';

  @override
  String get resumeGoalButton => 'Riattiva obiettivo';

  @override
  String get myGoalsOperativeTargetsBanner =>
      'Vai agli obiettivi giornalieri (Calorie, Macro & Acqua)';

  @override
  String get myGoalsActiveGoalSectionHeader => 'Obiettivo attivo';

  @override
  String get myGoalsHistorySectionHeader => 'Storico obiettivi';

  @override
  String get goalsScreenToMyGoalsBannerTitle =>
      'Cerchi i tuoi obiettivi a lungo termine?';

  @override
  String get goalsScreenToMyGoalsBannerSubtitle =>
      'Gestisci le tue traiettorie di peso e bilanci in \'I miei obiettivi\'.';

  @override
  String get dailyOperatingTargetsTitle => 'Obiettivi del giorno';

  @override
  String get dailyOperatingTargetsSubtitle => 'Calorie, Macronutrienti & Acqua';

  @override
  String get adjustDailyTargetsButton => 'Modifica obiettivi';

  @override
  String get targetCaloriesLabel => 'Fabbisogno giornaliero';

  @override
  String get goalNotificationSettingsTitle => 'Notifiche obiettivi & bilanci';

  @override
  String get goalNotificationWeeklyReviewTitle => 'Bilancio settimanale pronto';

  @override
  String get goalNotificationWeeklyReviewSubtitle =>
      'Ti avvisa quando è disponibile l\'analisi a 7 giorni.';

  @override
  String get goalNotificationAdaptiveDueTitle =>
      'Consiglio adattivo in scadenza';

  @override
  String get goalNotificationAdaptiveDueSubtitle =>
      'Ti informa quando sono pronte nuove modifiche ai target.';

  @override
  String get goalNotificationTargetDateTitle => 'Promemoria data obiettivo';

  @override
  String get goalNotificationTargetDateSubtitle =>
      'Promemoria sereno all\'avvicinarsi della data (senza ansia).';

  @override
  String get goalNotificationPrivacyNotice =>
      'Tutte le notifiche sono gestite localmente. I tuoi dati di peso e calorie non appaiono mai nella schermata di blocco.';

  @override
  String get goalMaintainCorridor => '± 1,0 kg (Mantenimento)';

  @override
  String get goalNeedsFirstMeasurementPrompt =>
      'Registra la tua prima pesata per visualizzare progresso e andamento.';

  @override
  String goalRemainingDistanceText(String distance) {
    return 'Ancora $distance rimanenti';
  }

  @override
  String get goalMaintenanceStable => 'Stabile nel corridoio target';

  @override
  String get goalMaintenanceDrifting => 'Lieve scostamento dal corridoio';

  @override
  String get goalJourneyInProgress => 'Il tuo obiettivo è in movimento';

  @override
  String get goalExtendAction => 'Proroga obiettivo';

  @override
  String get goalTapToContinue => 'Tocca per continuare';

  @override
  String get goalJourneyTargetReached => 'Hai raggiunto il tuo obiettivo';

  @override
  String get goalNotifyWeeklyReviewTitle => 'Bilancio settimanale pronto';

  @override
  String get goalNotifyWeeklyReviewSubtitle =>
      'Ti avvisa quando è disponibile l\'analisi a 7 giorni.';

  @override
  String get goalNotifyRecommendationDueTitle =>
      'Consiglio adattivo in scadenza';

  @override
  String get goalNotifyRecommendationDueSubtitle =>
      'Ti informa quando sono pronte nuove modifiche ai target.';

  @override
  String get goalNotifyTargetDateTitle => 'Promemoria data obiettivo';

  @override
  String get goalNotifyTargetDateSubtitle =>
      'Promemoria sereno all\'avvicinarsi della data (senza ansia).';

  @override
  String get goalNotifyPrivacyTitle => 'Privacy e gestione locale';

  @override
  String get goalNotifyPrivacyBody =>
      'Le notifiche relative a obiettivi e revisioni vengono elaborate localmente e possono includere dettagli utili su obiettivo, peso o calorie. Gestisci anteprime nella schermata di blocco e orari silenziosi nelle impostazioni del sistema operativo.';

  @override
  String get goalNotificationSettingsSubtitle =>
      'Notifiche locali per bilanci e date obiettivo';

  @override
  String get notificationSettingsTitle => 'Notifiche';

  @override
  String get notificationSettingsSubtitle => 'Allenamenti, diario e obiettivi';

  @override
  String get notificationExactAlarmTitle => 'Consenti timer precisi';

  @override
  String get notificationExactAlarmSubtitle =>
      'Consenti sveglie e promemoria nelle impostazioni Android per riprodurre il suono di pausa in orario in background.';

  @override
  String get notificationLiveWorkoutSectionTitle => 'Allenamento in corso';

  @override
  String get notificationRestTimerTitle => 'Notifiche di pausa';

  @override
  String get notificationRestTimerSubtitle =>
      'Mostra una notifica di sistema al termine della pausa.';

  @override
  String get notificationIgnoreSilentTitle => 'Ignora modalità silenziosa';

  @override
  String get notificationIgnoreSilentSubtitle =>
      'Riproduci il suono della pausa nell’app anche in modalità silenziosa. Le notifiche in background seguono le impostazioni di sistema.';

  @override
  String get notificationWorkoutSectionTitle => 'Piano di allenamento';

  @override
  String get notificationGoalsSectionTitle => 'Obiettivi e revisioni';

  @override
  String get workoutPlanNotifyTitle => 'Ricorda nei giorni di allenamento';

  @override
  String get workoutPlanNotifySubtitle =>
      'Solo nei giorni pianificati. Nessun promemoria di recupero o colpevolizzante.';

  @override
  String get workoutPlanNotifyTimeTitle => 'Ora del promemoria';

  @override
  String get workoutPlanNotifyNoActivePlan =>
      'I promemoria si attivano quando è attivo un piano di allenamento.';

  @override
  String get notificationPermissionDenied =>
      'Le notifiche sono disattivate nelle impostazioni di sistema.';

  @override
  String get notificationPrivacyTitle => 'Locale e sotto il tuo controllo';

  @override
  String get notificationPrivacyBody =>
      'I promemoria sono programmati sul dispositivo e aggiornati quando apri l’app o modifichi il diario.';

  @override
  String get workoutPlanReminderTitle => 'Il tuo allenamento è pianificato';

  @override
  String workoutPlanReminderBody(String routineName, String planName) {
    return '$routineName è il prossimo allenamento di $planName.';
  }

  @override
  String get weeklyGoalReviewNotificationTitle => 'Bilancio settimanale pronto';

  @override
  String get weeklyGoalReviewNotificationBody =>
      'La nuova analisi a 7 giorni è disponibile nell\'hub Nutrizione.';

  @override
  String weeklyGoalReviewNotificationDetailedBody(
    String goalTitle,
    int calories,
  ) {
    return '$goalTitle: la raccomandazione aggiornata è di $calories kcal al giorno. Apri la revisione per la spiegazione completa.';
  }

  @override
  String get goalTargetDateReminderTitle => 'Data obiettivo raggiunta';

  @override
  String goalTargetDateReachedBody(String goalTitle) {
    return 'La data stabilita per \'$goalTitle\' è oggi.';
  }

  @override
  String goalTargetDateApproachingBody(String goalTitle) {
    return 'La data stabilita per \'$goalTitle\' si avvicina.';
  }

  @override
  String get back => 'Indietro';

  @override
  String get yes => 'Sì';

  @override
  String get no => 'No';

  @override
  String get retry => 'Riprova';

  @override
  String get saving => 'Salvataggio...';

  @override
  String get emptyStateMeasurements => 'Nessuna misurazione ancora registrata.';

  @override
  String get goalTrackingModeTitle => 'Come vuoi pianificare?';

  @override
  String get goalTrackingModeDescription =>
      'Scegli cosa deve definire il tuo obiettivo nutrizionale.';

  @override
  String get goalTrackingModeOpen => 'Obiettivo aperto';

  @override
  String get goalTrackingModeOpenDescription =>
      'Senza peso obiettivo, data o ritmo settimanale personalizzato.';

  @override
  String get goalTrackingModeWeeklyRate => 'Ritmo settimanale';

  @override
  String get goalTrackingModeWeeklyRateDescription =>
      'Imposta di quanto vuoi cambiare peso ogni settimana.';

  @override
  String get goalTrackingModeTargetWeight => 'Peso obiettivo';

  @override
  String get goalTrackingModeTargetWeightDescription =>
      'Imposta un peso obiettivo e, facoltativamente, una data.';

  @override
  String goalTrackingModeDefaultRateInfo(String rate) {
    return 'Nelle raccomandazioni viene usato e mostrato il valore sicuro predefinito di $rate.';
  }

  @override
  String get goalTrackingOpenReady =>
      'Il tuo obiettivo aperto è pronto. Le raccomandazioni usano il valore sicuro predefinito per questa direzione.';

  @override
  String get goalTargetDateOptional => 'Data obiettivo (facoltativa)';

  @override
  String get goalReplaceActiveTitle =>
      'Sostituire l’obiettivo nutrizionale attivo?';

  @override
  String get goalReplaceActiveBody =>
      'L’obiettivo nutrizionale attuale verrà completato e sostituito. Gli obiettivi giornalieri cambiano solo quando applichi una raccomandazione.';

  @override
  String get goalReplaceActiveConfirm => 'Sostituisci obiettivo';

  @override
  String goalCreateError(String error) {
    return 'Impossibile salvare l’obiettivo: $error';
  }

  @override
  String goalAdjustError(String error) {
    return 'Impossibile modificare l’obiettivo: $error';
  }

  @override
  String reviewActionError(String error) {
    return 'L’azione di revisione non è riuscita: $error';
  }

  @override
  String get calculationBasisTitle => 'Base di calcolo';

  @override
  String get calculationBasisSubtitle =>
      'Attività quotidiana e cardio aggiuntivo';

  @override
  String get estimatedOneRepMaxInfoTitle =>
      'Stima del massimale (formula di Brzycki)';

  @override
  String get estimatedOneRepMaxInfoExplanation =>
      'Stima la forza da una serie completata per monitorare i progressi.';

  @override
  String get estimatedOneRepMaxInfoPoints =>
      '1RM ≈ carico effettivo × (36 / (37 − ripetizioni)), da 1 a 12 ripetizioni.\nÈ una stima basata su una serie completata, non un test diretto del massimale.\nNegli esercizi a corpo libero o assistiti, il carico effettivo considera il peso corporeo e l\'assistenza.';

  @override
  String get estimatedOneRepMaxInfoDetailsTitle =>
      'Dettagli della formula di Brzycki';

  @override
  String get estimatedOneRepMaxInfoDetails =>
      'Train Libre stima il massimale per una ripetizione (1RM) dal carico effettivo della serie usando la formula di Brzycki: 1RM = carico effettivo × (36 / (37 − ripetizioni)). Le serie oltre 12 ripetizioni non vengono utilizzate. È comunque una stima; tecnica e prestazione individuali possono differire dal risultato.';

  @override
  String get setTimerStart => 'Avvia timer';

  @override
  String get setTimerRunning => 'Timer in corso';

  @override
  String get setTimerStop => 'Ferma timer';

  @override
  String get aiScanLogsTitle => 'Log riconoscimento pasti IA';

  @override
  String get aiScanLogsPrivacy =>
      'Salvati solo su questo dispositivo. Nessun testo del pasto, foto o chiave. Fino a 20 scansioni.';

  @override
  String get aiScanLogsEmpty => 'Nessuna scansione pasto registrata.';

  @override
  String aiScanLogsCount(int count) {
    return '$count scansioni';
  }

  @override
  String get aiScanLogsCopyAll => 'Copia tutti';

  @override
  String get aiScanLogsClear => 'Cancella log';

  @override
  String get aiScanLogsCopy => 'Copia log';

  @override
  String get aiScanLogsCopied => 'Log copiato negli appunti';

  @override
  String get aiScanLogsPhotos => 'Foto';

  @override
  String get aiScanLogsFirstPass => 'Prima convalida superata';

  @override
  String get aiScanLogsValidations => 'Convalide selezionate / totali';

  @override
  String get aiScanLogsRepairs => 'Correzioni automatiche';

  @override
  String get aiScanLogsHedge => 'Richiesta parallela';

  @override
  String get aiScanLogsTokens => 'Token totali (in / out)';

  @override
  String get aiScanLogsUnknown => 'Sconosciuto';

  @override
  String get aiScanLogsCalls => 'Richieste al provider';

  @override
  String get aiScanLogsReview => 'Esito revisione';

  @override
  String get aiScanLogsCorrections => 'Correzioni IA richieste';

  @override
  String get aiScanLogsTimeline => 'Cronologia';

  @override
  String get aiScanLogsInputText => 'Testo';

  @override
  String get aiScanLogsInputPhoto => 'Foto';

  @override
  String get aiScanLogsInputMixed => 'Foto + testo';

  @override
  String get aiScanLogsRunning => 'In corso';

  @override
  String get aiScanLogsAccepted => 'Accettato';

  @override
  String get aiScanLogsNeedsRepair => 'Correzione necessaria';

  @override
  String get aiScanLogsFailed => 'Non riuscito';

  @override
  String get aiScanLogsCancelled => 'Annullato';

  @override
  String get aiScanLogsSavedUnchanged => 'Salvato senza modifiche';

  @override
  String get aiScanLogsSavedEdited => 'Salvato dopo modifica';

  @override
  String get aiScanLogsSavedCorrected => 'Salvato dopo correzione IA';

  @override
  String get aiScanLogsDiscarded => 'Scartato';

  @override
  String get aiScanLogsStageRequested => 'Scansione avviata';

  @override
  String get aiScanLogsStagePrepared => 'Preparazione completata';

  @override
  String get aiScanLogsStagePrimary => 'Prima richiesta IA avviata';

  @override
  String get aiScanLogsStageHedge => 'Richiesta IA parallela avviata';

  @override
  String get aiScanLogsStageProvider => 'Risposta IA ricevuta';

  @override
  String get aiScanLogsStageValidation => 'Convalida locale completata';

  @override
  String get aiScanLogsStageRepairStart => 'Correzione IA avviata';

  @override
  String get aiScanLogsStageRepairEnd => 'Risposta correzione IA ricevuta';

  @override
  String get aiScanLogsStageReview => 'Revisione visibile';

  @override
  String get aiScanLogsStagePreliminaryNutrition =>
      'Prima stima nutrizionale disponibile';

  @override
  String get aiScanLogsStageReviewReady =>
      'Revisione pronta per il salvataggio';

  @override
  String get aiScanLogsStageCorrectionStart => 'Correzione utente avviata';

  @override
  String get aiScanLogsStageCorrectionEnd => 'Correzione utente completata';

  @override
  String get aiScanLogsClearConfirm =>
      'Eliminare tutti i log delle scansioni IA salvati localmente?';

  @override
  String get aiScanLogsStageSelected => 'Candidato selezionato';

  @override
  String get aiScanLogsCandidatePrimary => 'Prima richiesta';

  @override
  String get aiScanLogsCandidateHedge => 'Richiesta parallela';

  @override
  String get aiScanLogsScore => 'Punteggio';

  @override
  String get aiScanLogsIssueSemantic => 'Scelta catalogo';

  @override
  String get aiScanLogsIssueCatalog => 'Corrispondenza catalogo';

  @override
  String get aiScanLogsIssueQuantity => 'Quantità';

  @override
  String get aiScanLogsIssueNutrition => 'Riferimento nutrizionale';

  @override
  String get aiScanLogsIssuePreparation => 'Stato di preparazione';

  @override
  String get aiScanLogsIssueConfidence => 'Attendibilità';

  @override
  String get aiScanLogsIssueOther => 'Altra convalida';

  @override
  String get aiScanLogsStageUsage => 'Utilizzo provider ricevuto';

  @override
  String get aiScanLogsCall => 'Chiamata';

  @override
  String get blsModificationsDetail =>
      'Modifiche di Train Libre: traduzioni, alias di ricerca e categorie.';

  @override
  String get nutritionCatalogBls => 'Catalogo degli alimenti di base (BLS)';

  @override
  String get blsCatalogManagementDescription =>
      'Scarica e aggiorna il catalogo offline degli ingredienti BLS 4.0 (25,6 MB).';

  @override
  String get blsCatalogRefresh => 'Controlla gli aggiornamenti del catalogo';

  @override
  String get blsCatalogUpdated => 'Catalogo BLS aggiornato.';

  @override
  String get blsCatalogCurrent => 'Il catalogo BLS è aggiornato.';

  @override
  String get blsCatalogRefreshFailed =>
      'Impossibile aggiornare il catalogo BLS. Riprova più tardi.';

  @override
  String get blsCompleteNutrientProfile =>
      'Profilo nutrizionale completo (BLS)';

  @override
  String blsNutrientCount(int count) {
    return '$count valori nutrizionali per 100 g';
  }

  @override
  String get blsNutrientsUnavailable =>
      'I dettagli nutrizionali saranno disponibili dopo l’installazione del catalogo BLS.';

  @override
  String get blsNutrientDetails => 'Dettagli';

  @override
  String get blsNutrientOrigin => 'Misurazione o calcolo';

  @override
  String get blsNutrientReference => 'Riferimento';

  @override
  String get blsFoodSourceLabel => 'Fonte e licenza';

  @override
  String get blsFoodSource =>
      'Bundeslebensmittelschlüssel (BLS) 4.0 — Max Rubner-Institut';

  @override
  String get blsFoodLicense => 'Dati BLS: CC BY 4.0';

  @override
  String get blsFoodModifications => 'Traduzioni e categorie di Train Libre';

  @override
  String get developerAiOverlayDemoTitle => 'AI Overlay';

  @override
  String get developerAiOverlayDemoSubtitle =>
      'Anteprima UI scorrevole con schede di esempio';

  @override
  String get aiOverlayDemoGlobalEnabledTitle =>
      'Mostra l’assistente IA in tutta l’app';

  @override
  String get aiOverlayDemoGlobalEnabledSubtitle =>
      'Mostra la nuvola IA flottante su tutte le schermate.';

  @override
  String get aiOverlayDemoScreenTitle => 'Demo UI di AI Overlay';

  @override
  String get aiOverlayDemoIntroTitle => 'Un’anteprima dell’assistente';

  @override
  String get aiOverlayDemoIntroBody =>
      'Scorri i contenuti di esempio nello stile dell’app e prova l’anteprima delle autorizzazioni.';

  @override
  String get aiOverlayDemoPreviewNote =>
      'Solo dati di esempio. Nessuna chiamata AI e nessun accesso ai dati reali di allenamento o nutrizione.';

  @override
  String get aiOverlayDemoTodaySection => 'La tua giornata';

  @override
  String get aiOverlayDemoNutritionSection => 'Nutrizione';

  @override
  String get aiOverlayDemoActivitySection => 'Attività';

  @override
  String get aiOverlayDemoWorkoutTitle => 'Allenamento di forza';

  @override
  String get aiOverlayDemoWorkoutSubtitle => 'Parte superiore A · 2 ore fa';

  @override
  String get aiOverlayDemoWorkoutMeta => '47 min · 6 esercizi · 12 serie';

  @override
  String get aiOverlayDemoExerciseOne => 'Panca piana';

  @override
  String get aiOverlayDemoExerciseTwo => 'Rematore al cavo';

  @override
  String get aiOverlayDemoStepsValue => '7.842 su 10.000 passi';

  @override
  String get aiOverlayDemoWaterValue => '1,6 su 2,5 l';

  @override
  String get aiOverlayDemoAssistantSection => 'Azione con autorizzazione';

  @override
  String get aiOverlayNewChat => 'Nuova chat';

  @override
  String get aiOverlayChatHistory => 'Cronologia chat';

  @override
  String get aiOverlayAutoApprove =>
      'Approva automaticamente le richieste di dati';

  @override
  String get aiOverlayDemoAssistantMessage =>
      'Ti sei allenato tre volte questa settimana. Vuoi che confronti il carico di allenamento?';

  @override
  String get aiOverlayDemoRequestLabel => 'Dati necessari';

  @override
  String get aiOverlayDemoScope => 'Allenamenti degli ultimi 7 giorni';

  @override
  String get aiOverlayDemoScopeDetails => 'Durata e volume degli allenamenti';

  @override
  String get aiOverlayDemoPurpose =>
      'Scopo: confrontare il carico di allenamento';

  @override
  String get aiOverlayDemoDeny => 'Rifiuta';

  @override
  String get aiOverlayDemoAllowOnce => 'Consenti una volta';

  @override
  String get aiOverlayDemoApprovedFeedback =>
      'Autorizzazione simulata in questa demo.';

  @override
  String get aiOverlayDemoDeniedFeedback =>
      'Richiesta rifiutata in questa demo.';

  @override
  String get aiOverlayDemoCloudHint =>
      'Trascina la nuvola orizzontalmente. La posizione viene salvata.';

  @override
  String get aiOverlayDemoAssistantHint => 'Apri l’assistente IA';

  @override
  String get aiOverlayDemoColorSectionTitle => 'Bianco e nero';

  @override
  String get aiOverlayDemoColorWhite => 'Bianco';

  @override
  String get aiOverlayDemoColorBlack => 'Nero';

  @override
  String get aiOverlayDemoLivelinessTitle => 'Vivacità della nuvola';

  @override
  String get aiOverlayDemoLivelinessDescription =>
      'Regola il movimento della nuvola IA espansa.';

  @override
  String get aiOverlayDemoSafeSpaceTitle => 'Mostra i punti dell’area sicura';

  @override
  String get aiOverlayDemoSafeSpaceSubtitle =>
      'Mostra gli angoli per ridimensionare l’area';

  @override
  String get aiOverlayDemoFullscreenTitle =>
      'Apri direttamente a schermo intero';

  @override
  String get aiOverlayDemoFullscreenSubtitle =>
      'Salta la schermata intermedia all’apertura della nuvola';

  @override
  String get developerNutritionLabSubtitle =>
      'Esamina la logica nutrizionale e i consigli adattivi';

  @override
  String get appleFoundationReadyTitle => 'Disponibile su questo dispositivo';

  @override
  String get appleFoundationEnableTitle => 'Attiva nelle impostazioni di iOS';

  @override
  String get appleFoundationNoTransferSubtitle =>
      'Nessun trasferimento di dati e nessun costo API.';

  @override
  String get telemetryDeleteSuccess =>
      'È stato tentato il ripristino della telemetria. La cancellazione sul server non è stata confermata.';

  @override
  String aiAssistantAskModelHint(String model) {
    return 'Chiedi a $model';
  }

  @override
  String get aiStarterCheckNutritionTitle =>
      'Verifica valori nutrizionali di oggi';

  @override
  String get aiStarterCheckNutritionPrompt =>
      'Come si presenta il mio bilancio nutrizionale e dei macro per oggi? Mostrami calorie, proteine, carboidrati e grassi già assunti rispetto ai miei obiettivi giornalieri e cosa mi manca ancora.';

  @override
  String get aiStarterCheckRecoveryTitle => 'Controlla lo stato di recupero';

  @override
  String get aiStarterCheckRecoveryPrompt =>
      'Qual è il mio stato di recupero attuale? Quali gruppi muscolari sono completamente recuperati e quali hanno ancora bisogno di riposo prima del prossimo allenamento?';

  @override
  String get aiStarterSuggestMealTitle => 'Suggerisci pasto in base ai macro';

  @override
  String get aiStarterSuggestMealPrompt =>
      'Controlla il mio diario alimentare di oggi e i macro rimanenti: quali pasti ho già registrato oggi e cosa posso mangiare al prossimo pasto per coprire al meglio i miei obiettivi residui?';

  @override
  String get aiAssistantThinking => 'Sto ragionando…';

  @override
  String get aiAssistantProcessingData => 'Analisi dei dati approvati…';

  @override
  String get macroEntryButton => 'Macro';

  @override
  String get macroEntryTitle => 'Inserisci macro';

  @override
  String get macroEntryName => 'Nome (facoltativo)';

  @override
  String get macroEntryAmount => 'Quantità (facoltativa)';

  @override
  String get macroEntryAmountTotalHint =>
      'Lascia vuoto per inserire i valori dell’intera voce.';

  @override
  String get macroEntryAmountPer100GramHint =>
      'Con una quantità, i valori sono per 100 g.';

  @override
  String get macroEntryAmountPer100MlHint =>
      'Con una quantità, i valori sono per 100 ml.';

  @override
  String get macroEntryCalculate => 'Calcola automaticamente';

  @override
  String get macroEntryInvalidValues =>
      'Questi valori non producono una macro valida.';

  @override
  String get macroEntryLogAsFluid => 'Registra anche come bevanda';

  @override
  String get macroEntryFluidAmountRequired =>
      'Inserisci una quantità in ml per la bevanda.';

  @override
  String get macroEntryExtraNutrients => 'Aggiungi altri nutrienti';

  @override
  String get macroEntrySugar => 'Zuccheri';

  @override
  String get macroEntryFiber => 'Fibre';

  @override
  String get macroEntrySalt => 'Sale';

  @override
  String get macroEntryCaffeine => 'Caffeina';

  @override
  String get macroEntryPer100 => 'Per 100';

  @override
  String get macroEntryPortion => 'Porzione';

  @override
  String get macroEntrySaved => 'Macro registrati.';

  @override
  String get macroEntryDefaultName => 'Voce macro';

  @override
  String get macroEntryDetailTitle => 'Nutrienti';

  @override
  String get macroEntryFillThreeValues =>
      'Inserisci esattamente tre dei quattro valori macro.';

  @override
  String get macroEntryDeleteConfirm =>
      'Questa bevanda è collegata a una voce macro. Eliminandola verrà rimossa anche la voce macro.';

  @override
  String get recoveryMixedReadyZoneTitle => 'Misto / pronto';

  @override
  String get feedbackReportDirectRequiresTelemetry =>
      'L’invio diretto richiede l’attivazione delle statistiche d’uso pseudonime. Attivale nelle Impostazioni oppure usa l’e-mail o la condivisione.';

  @override
  String get feedbackReportDirectSent =>
      'PostHog ha accettato il rapporto. Grazie!';

  @override
  String get feedbackReportConfirmTitle => 'Inviare il rapporto diagnostico?';

  @override
  String get feedbackReportConfirmBody =>
      'L’intera anteprima può contenere informazioni personali e dati sanitari. Con il tuo consenso sarà inviata allo sviluppatore tramite PostHog per esaminare il problema. Controlla l’anteprima ed evita nomi, indirizzi, recapiti e altre informazioni personali nella nota. L’invio è facoltativo.';

  @override
  String get feedbackReportConfirmSend => 'Acconsento e invio';

  @override
  String get feedbackReportDirectFailed =>
      'Impossibile confermare la ricezione. Il rapporto resta disponibile. Controlla la connessione oppure usa copia, salva, condividi o email. Rapporti molto grandi non possono essere inviati direttamente.';

  @override
  String get feedbackReportPolicyDisclosure =>
      'Un rapporto diagnostico può essere inviato volontariamente per intero allo sviluppatore tramite PostHog solo dopo una conferma esplicita per ogni invio. L’anteprima, inclusa un’eventuale nota, può contenere informazioni personali e dati sanitari ed è usata per esaminare i problemi. Puoi controllare il contenuto selezionato o annullare prima dell’invio.';

  @override
  String get feedbackReportDirectSend => 'Invia direttamente allo sviluppatore';

  @override
  String get aiAssistantUpdateIntroTitle => 'Scopri la chat IA';

  @override
  String get aiAssistantUpdateIntroBody =>
      'Fai domande su allenamento e nutrizione o prepara bozze. Quando invii il messaggio, testo e immagini sono trasmessi al modello. L’accesso ai dati salvati richiede un’autorizzazione, salvo approvazione automatica attiva. Il destinatario può cambiare in caso di fallback.';

  @override
  String get aiAssistantUpdateIntroDemoLabel => 'Chat di esempio';

  @override
  String get aiAssistantUpdateIntroExampleQuestion =>
      'Cosa può fare la nuova chat IA di Train Libre?';

  @override
  String get aiAssistantUpdateIntroExampleAnswer =>
      'L’assistente può preparare routine, piani e ricette come bozze. Controlla suggerimenti e pasti prima di applicarli o salvarli.';

  @override
  String get aiAssistantUpdateIntroAiEnabled => 'Attiva le funzioni IA';

  @override
  String get aiAssistantUpdateIntroAiEnabledHint =>
      'Controlla la chat IA e le altre funzioni IA.';

  @override
  String get aiAssistantUpdateIntroLauncherEnabled =>
      'Mostra la chat IA flottante';

  @override
  String get aiAssistantUpdateIntroLauncherEnabledHint =>
      'Mostra o nascondi la nuvola della chat. Puoi comunque aprire la chat dal menu Aggiungi.';

  @override
  String get aiAssistantIntroAboutRow => 'Prova la chat IA';

  @override
  String get aiAssistantIntroAboutRowSubtitle =>
      'Riapri la presentazione della nuova chat IA quando vuoi.';

  @override
  String get aiFailureTitle => 'Analisi non riuscita';

  @override
  String get aiFailureEmptyTitle => 'Nessun alimento riconosciuto';

  @override
  String get aiFailureTimeoutTitle => 'La richiesta richiede troppo tempo';

  @override
  String get aiFailureUnavailableTitle => 'IA non disponibile';

  @override
  String get aiFailureNetworkTitle => 'Connessione non riuscita';

  @override
  String get aiFailureSetupTitle => 'Configura l’IA';

  @override
  String get aiFailureRateTitle => 'Limite di richieste raggiunto';

  @override
  String get aiFailureGenericBody =>
      'Impossibile elaborare la risposta dell’IA. Riprova o scegli un altro modello.';

  @override
  String get aiFailureEmptyBody =>
      'Non sono stati restituiti alimenti. L’immagine o la descrizione potrebbe non essere chiara oppure il modello potrebbe aver sbagliato.';

  @override
  String get aiFailureTimeoutBody =>
      'Il tempo di attesa impostato è scaduto. Aumentalo nelle impostazioni IA o prova un altro modello.';

  @override
  String get aiFailureNetworkBody =>
      'Impossibile raggiungere il provider IA. Controlla la connessione o il server.';

  @override
  String get aiFailureSetupBody =>
      'Controlla il provider e le credenziali nelle impostazioni IA.';

  @override
  String get aiFailureRateBody => 'Attendi un momento e riprova.';

  @override
  String get aiFailureUnavailableBody =>
      'Verifica che Apple Intelligence sia attivo e disponibile oppure scegli un altro provider.';

  @override
  String get aiFailureAppleHint =>
      'Apple Intelligence potrebbe non riconoscere i pasti in modo affidabile. Un altro modello potrebbe dare risultati migliori.';

  @override
  String get aiFailureEdit => 'Modifica inserimento';

  @override
  String get aiFailureSettings => 'Apri impostazioni IA';

  @override
  String get aiFailureSlowHint =>
      'Potrebbe volerci più tempo a seconda del dispositivo e del modello.';

  @override
  String get aiFailureUnsupportedImage =>
      'Apple Intelligence non può usare foto su questo dispositivo o versione di iOS. Descrivi il pasto o scegli un altro provider.';

  @override
  String get aiFailureAppleTimeoutBody =>
      'Il tempo di attesa impostato è scaduto. Aumentalo nelle impostazioni IA o scegli un altro provider.';

  @override
  String get glassCustomizationTitle => 'Aspetto del vetro';

  @override
  String get glassTint => 'Tonalità del vetro';

  @override
  String get glassTintClear => 'Chiaro';

  @override
  String get glassTintTinted => 'Colorato';

  @override
  String get glassBlur => 'Sfocatura';

  @override
  String get glassBlurOff => 'Disattivata';

  @override
  String get glassOpacity => 'Opacità';

  @override
  String get glassOpacityClear => '0% (Trasparente)';

  @override
  String get glassReset => 'Ripristina';

  @override
  String get glassCustomizationDescription =>
      'Regola il vetro da chiaro a colorato.';

  @override
  String get sessionMusclesTitle => 'Muscoli della sessione';

  @override
  String get sessionMusclesWorked => 'Già allenati';

  @override
  String get sessionMusclesRemaining => 'Da allenare';

  @override
  String get discardWorkoutAction => 'Elimina allenamento';

  @override
  String get sleepDashboardScore => 'Punteggio del sonno';

  @override
  String get sleepDashboardGoal => 'Obiettivo di sonno';

  @override
  String get sleepDashboardGoalEight => 'Obiettivo di 8 ore';

  @override
  String sleepDashboardSevenDays(int count) {
    return 'Ultimi $count giorni';
  }

  @override
  String get sleepDashboardRecordedNights => 'Notti registrate';

  @override
  String get sleepDashboardStageEstimate => 'Le fasi del sonno sono stime.';

  @override
  String get sleepDashboardStageHint =>
      'Tocca il grafico per esaminare una fase.';

  @override
  String get sleepDashboardEfficiency => 'Efficienza';

  @override
  String get sleepDashboardStart => 'Inizio';

  @override
  String get sleepDashboardEnd => 'Fine';

  @override
  String get sleepDashboardEmpty => 'Nessun dato sul sonno per questo giorno.';

  @override
  String get sleepDashboardNightHeartRate => 'Battito durante il sonno';

  @override
  String get sleepDashboardNightHrv => 'HRV durante il sonno';

  @override
  String get sleepDashboardSamples => 'Misurazioni disponibili';

  @override
  String get sleepDashboardContributors => 'Fattori del punteggio';

  @override
  String get sleepDashboardInsufficient => 'Dati insufficienti';

  @override
  String get sleepDashboardAsleep => 'Tempo di sonno';

  @override
  String get hrvTitle => 'Variabilità della frequenza cardiaca';

  @override
  String get hrvUnavailable => 'Nessun dato HRV';

  @override
  String get hrvMethodNote =>
      'Media delle misurazioni SDNN disponibili di Apple Salute in millisecondi.';

  @override
  String get hrvNoData => 'Nessun dato HRV';

  @override
  String get sleepDashboardDebtNote =>
      'Solo notti registrate; non è una misura fisiologica del debito di sonno.';

  @override
  String get sleepDashboardEstimate => 'Stima · dati limitati';

  @override
  String get sleepDashboardDurationCap => 'La durata limita il punteggio';

  @override
  String get sleepDashboardHrvError =>
      'Impossibile caricare le misurazioni HRV.';

  @override
  String get pulseSettingsEnableSubtitleIos =>
      'Legge frequenza cardiaca, frequenza cardiaca a riposo e HRV da Apple Salute quando l’analisi è attiva.';

  @override
  String get pulseSettingsPermissionSubtitleIos =>
      'Consenti l’accesso alla frequenza cardiaca, alla frequenza cardiaca a riposo e alla HRV in Apple Salute.';

  @override
  String get pulseHealthStatusIos =>
      'Apple Salute non rivela i permessi di lettura. Se mancano valori, controlla gli accessi in Salute.';

  @override
  String get sleepDashboardTonightDelta =>
      'Questa notte rispetto all’obiettivo';

  @override
  String get sleepDashboardMinimum => 'Minimo';

  @override
  String get sleepDashboardAverage => 'Media';

  @override
  String get sleepDashboardPersonalBaseline =>
      'Riferimento personale (30 giorni precedenti)';

  @override
  String get sleepDashboardBaselineUnavailable =>
      'Notti comparabili insufficienti';

  @override
  String get hrvQueryFailed => 'Impossibile caricare l’HRV. Riprova.';

  @override
  String get statisticsOverviewTitle => 'Panoramica';

  @override
  String get statisticsOverviewWorkouts => 'Allenamenti';

  @override
  String get statisticsOverviewAllTime => 'Totale';

  @override
  String get statisticsOverview30Days => 'Ultimi 30 giorni';

  @override
  String get statisticsOverviewWeightChange => 'Variazione peso';

  @override
  String get statisticsOverviewVolume => 'Volume';

  @override
  String get statisticsOverviewSets => 'serie';

  @override
  String get statisticsOverviewCalories => 'Calorie / giorno';

  @override
  String get statisticsOverviewProtein => 'Proteine / giorno';

  @override
  String get statisticsOverviewTrackedDays => '30 giorni · giorni registrati';

  @override
  String statisticsOverviewSince(String date) {
    return 'Dal $date';
  }

  @override
  String get statisticsEmptySteps =>
      'Nessun passo registrato negli ultimi 7 giorni.';

  @override
  String get statisticsEmptySleep =>
      'Nessun sonno registrato negli ultimi 7 giorni.';

  @override
  String get statisticsEmptyPulse =>
      'Nessun dato sul battito negli ultimi 7 giorni.';

  @override
  String get statisticsEmptyTraining =>
      'Completa un allenamento per vedere il tuo ritmo.';

  @override
  String get statisticsEmptyRecords =>
      'Nessun nuovo record negli ultimi 30 giorni.';

  @override
  String get statisticsEmptyMuscles =>
      'Completa serie di forza per vedere i gruppi muscolari.';

  @override
  String get statisticsEmptyBody =>
      'Registra peso o alimentazione per vedere le tendenze.';

  @override
  String get statisticsEmptyNutrition =>
      'Nessuna alimentazione registrata negli ultimi 7 giorni.';

  @override
  String get analyticsDailyBreakdown => 'Andamento giornaliero';

  @override
  String get analyticsCarbsShort => 'Carb.';

  @override
  String get analyticsCalorieTargetLine => 'Obiettivo calorico';

  @override
  String get analyticsWeightSlopePerWeek => 'Ritmo peso';

  @override
  String analyticsSlopePerWeekUnit(String value, String unit) {
    return '$value $unit/sett.';
  }

  @override
  String analyticsThisWeekSummary(int count) {
    return 'Questa settimana: $count';
  }

  @override
  String analyticsTrainingDaysCompact(String days) {
    return 'Giorni attivi: $days/sett.';
  }

  @override
  String get analyticsAtLeast2PerWeekCompact => '≥ 2 allenamenti / sett.';

  @override
  String get analyticsConsecutiveWeeks => 'Settimane consecutive';

  @override
  String get analyticsSelectWorkout => 'Seleziona allenamento';

  @override
  String get analyticsNoWorkoutsOnDay => 'Nessun allenamento in questo giorno';

  @override
  String get analyticsPrImprovementsWindowHint =>
      'Miglioramenti vs record precedente';

  @override
  String get analyticsAllTimeBadge => 'Di sempre';

  @override
  String get stepsModuleGoalProgress => 'Obiettivo';

  @override
  String get analyticsWaterTargetLabel => 'Obiettivo giornaliero';

  @override
  String get analyticsWaterLoggedDays => 'Giorni registrati';

  @override
  String get statisticsOverviewTotalWorkouts => 'Allenamenti totali';

  @override
  String get statisticsOverviewWorkouts30d => 'Allenamenti (30g)';

  @override
  String sleepHubNightsLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notti registrate',
      one: '1 notte registrata',
    );
    return '$_temp0';
  }

  @override
  String statisticsMicronutrientsHubSummary(int days, int count) {
    return '$days giorni · $count nutrienti';
  }

  @override
  String get statisticsResetDefaults => 'Ripristina predefiniti';

  @override
  String statisticsBestPerformancesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuovi record',
      one: '1 nuovo record',
      zero: 'Nessun nuovo record',
    );
    return '$_temp0';
  }

  @override
  String get diaryNutritionDayOptions =>
      'Opzioni del diario alimentare del giorno';

  @override
  String get diaryMarkNutritionDayIncomplete => 'Contrassegna come incompleto';

  @override
  String get diaryIncludeNutritionDay => 'Includi di nuovo nelle statistiche';

  @override
  String get diaryIncompleteDayTitle => 'Giorno incompleto';

  @override
  String get diaryIncompleteDayDetail =>
      'Escluso dalle statistiche nutrizionali';

  @override
  String get diaryNutritionDayIncompleteStatus =>
      'Incompleto · Escluso dalle statistiche nutrizionali';

  @override
  String nutritionStatisticsDayCoverage(int included, int incomplete) {
    String _temp0 = intl.Intl.pluralLogic(
      included,
      locale: localeName,
      other: '$included giorni analizzati',
      one: '1 giorno analizzato',
    );
    return '$_temp0 · $incomplete incompleti';
  }

  @override
  String get rpeEffortTitle => 'Sforzo percepito';

  @override
  String get rpeQuestion => 'Quanto è stata difficile la serie?';

  @override
  String get rpeNoReps => 'Nessuna ripetizione rimasta';

  @override
  String rpeRepsLeft(Object count) {
    return 'Circa $count ripetizioni rimaste';
  }

  @override
  String get rpeFourPlus => '4 o più ripetizioni rimaste';

  @override
  String get rpeClear => 'Cancella';

  @override
  String get rpeSave => 'Salva';

  @override
  String get rpeHelpTitle => 'Cos’è RPE?';

  @override
  String get rpeHelpBody =>
      'RPE descrive lo sforzo percepito. Stima quante ripetizioni avresti ancora potuto fare.';

  @override
  String get rpeInvalid => 'Inserisci un RPE da 6 a 10 a intervalli di 0,5.';

  @override
  String get rpeMaximumEffort => 'Sforzo massimo';

  @override
  String get rpeHardEffort => 'Difficile';

  @override
  String get rpeModerateEffort => 'Moderato';

  @override
  String get wbTitle => 'Benessere';

  @override
  String get wbAdd => 'Aggiungi';

  @override
  String get wbEdit => 'Modifica';

  @override
  String get wbSave => 'Salva';

  @override
  String get wbDelete => 'Elimina';

  @override
  String get wbKind => 'Cosa vuoi registrare?';

  @override
  String get wbComplaint => 'Sintomo';

  @override
  String get wbBowel => 'Evacuazione';

  @override
  String get wbAppetite => 'Fame e sazietà';

  @override
  String get wbEnergy => 'Energia';

  @override
  String get wbSleep => 'Qualità del sonno';

  @override
  String get wbSymptom => 'Quale sintomo?';

  @override
  String get wbCustom => 'Sintomo personalizzato';

  @override
  String get wbMore => 'Altri sintomi';

  @override
  String get wbStrength => 'Intensità';

  @override
  String get wbUnknown => 'Non specificata';

  @override
  String get wbMild => 'Lieve';

  @override
  String get wbModerate => 'Moderata';

  @override
  String get wbSevere => 'Forte';

  @override
  String get wbStart => 'Inizio';

  @override
  String get wbStatus => 'Stato';

  @override
  String get wbOngoing => 'In corso';

  @override
  String get wbEnded => 'Terminato';

  @override
  String get wbDetails => 'Altri dettagli';

  @override
  String get wbNote => 'Nota';

  @override
  String get wbDuration => 'Durata in minuti';

  @override
  String get wbEnd => 'Fine';

  @override
  String get wbConsistency => 'Consistenza';

  @override
  String get wbUrgent => 'Urgenza';

  @override
  String get wbStraining => 'Sforzo';

  @override
  String get wbExact => 'Esatto';

  @override
  String get wbApproximate => 'Approssimativo';

  @override
  String get wbPartOfDay => 'Momento della giornata';

  @override
  String get wbDateOnly => 'Solo data';

  @override
  String get wbMorning => 'Mattina';

  @override
  String get wbNoon => 'Mezzogiorno';

  @override
  String get wbAfternoon => 'Pomeriggio';

  @override
  String get wbEvening => 'Sera';

  @override
  String get wbNight => 'Notte';

  @override
  String get wbHunger => 'Fame';

  @override
  String get wbFullness => 'Sazietà';

  @override
  String get wbNoHunger => 'Nessuna fame';

  @override
  String get wbLittle => 'Poca';

  @override
  String get wbHigh => 'Alta';

  @override
  String get wbVeryHigh => 'Molto alta';

  @override
  String get wbVeryLow => 'Molto bassa';

  @override
  String get wbNotRested => 'Per niente riposato';

  @override
  String get wbSlightlyRested => 'Poco riposato';

  @override
  String get wbPartlyRested => 'Parzialmente riposato';

  @override
  String get wbWellRested => 'Riposato';

  @override
  String get wbVeryRested => 'Molto riposato';

  @override
  String get wbHard => 'Dura';

  @override
  String get wbFormed => 'Formata';

  @override
  String get wbSoft => 'Morbida';

  @override
  String get wbLiquid => 'Liquida';

  @override
  String get wbBloating => 'Gonfiore';

  @override
  String get wbAbdominalPain => 'Dolore addominale';

  @override
  String get wbDiscomfort => 'Senso di pienezza';

  @override
  String get wbNausea => 'Nausea';

  @override
  String get wbHeartburn => 'Bruciore di stomaco';

  @override
  String get wbDiarrhea => 'Diarrea';

  @override
  String get wbConstipation => 'Stitichezza';

  @override
  String get wbHeadache => 'Mal di testa';

  @override
  String get wbError => 'Impossibile salvare';

  @override
  String get wbRequired => 'Seleziona un valore';

  @override
  String get wbInvalidEnd => 'La fine deve seguire l’inizio';

  @override
  String get wellbeingTitle => 'Benessere';

  @override
  String get wellbeingActiveTitle => 'Sintomi in corso';

  @override
  String get wellbeingAdd => 'Aggiungi';

  @override
  String get wellbeingHistory => 'Mostra cronologia';

  @override
  String get wellbeingEmpty => 'Nessuna voce';

  @override
  String get wellbeingOngoing => 'In corso';

  @override
  String get wellbeingEnded => 'Terminato';

  @override
  String get wellbeingEndNow => 'Termina ora';

  @override
  String get wellbeingUndo => 'Annulla';

  @override
  String get wellbeingEdit => 'Modifica';

  @override
  String get wellbeingAll => 'Tutti';

  @override
  String get wellbeingPeriod => 'Periodo';

  @override
  String get wellbeingType => 'Tipo di voce';

  @override
  String get wellbeingAllTime => 'Tutto il periodo';

  @override
  String get wellbeingNoResults => 'Nessuna voce per questa selezione';

  @override
  String wellbeingSince(String date) {
    return 'Da $date';
  }

  @override
  String wellbeingFinishSuccess(String name) {
    return '$name terminato';
  }

  @override
  String get wellbeingLoadError =>
      'Impossibile caricare le voci sul benessere.';

  @override
  String get wellbeingSaveError => 'Impossibile salvare';

  @override
  String get wellbeingDelete => 'Elimina';

  @override
  String get wbSleepAlreadyExists =>
      'Esiste già una voce sul sonno per questo giorno. Modifica la voce esistente.';

  @override
  String get wbEditConflict => 'La voce è cambiata. Aprila di nuovo.';

  @override
  String get wbFutureDate => 'Scegli un momento nel passato o nel presente.';

  @override
  String get wbLogTitle => 'Registra benessere';

  @override
  String get wbNow => 'Adesso';

  @override
  String get wbTime => 'Ora';

  @override
  String get wbWholeDay => 'Tutto il giorno';

  @override
  String get wbQuestionHunger => 'Quanta fame hai?';

  @override
  String get wbQuestionSatiety => 'Quanto ti senti sazio?';

  @override
  String get wbQuestionEnergy => 'Com’è la tua energia?';

  @override
  String get wbQuestionSleep => 'Quanto ti sei svegliato riposato?';

  @override
  String get wbSelectRating => 'Scegli un livello';

  @override
  String get wbWhenBowel => 'Quando sei andato di corpo?';

  @override
  String get wbWhenFeeling => 'Quando ti sei sentito così?';

  @override
  String get wbWhenSleep => 'Quando ti sei svegliato?';

  @override
  String get wbTapToChange => 'Tocca per modificare';

  @override
  String get wbQuestionWhen => 'Quando è iniziato?';

  @override
  String wbQuestionWhenItem(String name) {
    return 'Quando è iniziato $name?';
  }

  @override
  String get wbQuestionSeverity => 'Quanto è intenso il tuo sintomo?';

  @override
  String get wbQuestionStatus => 'Il tuo sintomo è ancora presente?';

  @override
  String get wbQuestionBowel => 'Qual era la consistenza delle tue feci?';

  @override
  String get wbQuestionKind => 'Cosa vuoi annotare su come ti senti?';

  @override
  String get wbRecent => 'Recenti';

  @override
  String get wbSearchSymptom => 'Cerca o inserisci un sintomo…';

  @override
  String wbCreateSymptom(String name) {
    return '+ Crea “$name”';
  }

  @override
  String get wbNone => 'Nessuna';

  @override
  String get wbAssociatedFeatures => 'Caratteristiche';

  @override
  String get wbRating => 'Valutazione';

  @override
  String get wbAddNote => 'Aggiungi una nota…';

  @override
  String get wbPartShort => 'Fascia';

  @override
  String get wbApply => 'Fine';

  @override
  String get wbApproximateShort => 'circa';

  @override
  String get exerciseDetailTabSummary => 'Riepilogo';

  @override
  String get exerciseDetailTabHistory => 'Cronologia';

  @override
  String get exerciseDetailTabHowTo => 'Come si fa';

  @override
  String get repModeReps => 'Ripetizioni';

  @override
  String get repModeRange => 'Intervallo rip.';

  @override
  String get repRangeShortLabel => 'Intervallo';

  @override
  String get repRangeSeparator => 'a';

  @override
  String get repRangeInvalidError =>
      'Le ripetizioni minime non possono superare quelle massime.';

  @override
  String get curatedFilterType => 'Tipo';

  @override
  String get curatedDiscover => 'Scopri i modelli';

  @override
  String get curatedPlans => 'Piani di allenamento';

  @override
  String get curatedRoutines => 'Routine';

  @override
  String curatedBy(String author) {
    return 'Selezionato da $author';
  }

  @override
  String get curatedSavePlan => 'Salva piano';

  @override
  String get curatedSaveRoutine => 'Salva routine';

  @override
  String get curatedOpenPlan => 'Apri piano salvato';

  @override
  String get curatedOpenRoutine => 'Apri routine salvata';

  @override
  String get curatedPlanSaved => 'Salvato nei tuoi piani di allenamento.';

  @override
  String get curatedRoutineSaved => 'Salvato nelle tue routine.';

  @override
  String get curatedSaveError => 'Impossibile salvare il modello. Riprova.';

  @override
  String get curatedEmpty => 'Nessun modello disponibile.';

  @override
  String get curatedCopySaved => 'Copia salvata';

  @override
  String get curatedSaveAnother => 'Salva un’altra copia';

  @override
  String get curatedPlanInactive =>
      'Il piano viene salvato inattivo. Puoi modificarlo e attivarlo nei tuoi piani.';

  @override
  String get curatedEquipment => 'Attrezzatura';

  @override
  String get curatedSource => 'Fonte';

  @override
  String get curatedSchedule => 'Programma';

  @override
  String get curatedExercises => 'Esercizi';

  @override
  String get curatedUpdateAvailable =>
      'È disponibile una nuova versione. Puoi salvarla come nuova copia.';

  @override
  String get curatedActivatePlanTitle => 'Attivare il piano di allenamento?';

  @override
  String get curatedActivatePlanBody =>
      'Il piano è stato salvato. Vuoi impostarlo subito come piano di allenamento attivo?';

  @override
  String curatedActivatePlanReplaceBody(String planName) {
    return 'Il piano è stato salvato. Attivandolo ora verrà messo in pausa il tuo piano attuale «$planName».';
  }

  @override
  String get curatedActivateNow => 'Attiva ora';

  @override
  String get curatedNotNow => 'Non ora';

  @override
  String get curatedPlanActivated => 'Piano di allenamento attivato.';

  @override
  String get workoutMyRoutines => 'Le mie routine';

  @override
  String get workoutNewFolder => 'Nuova cartella';

  @override
  String get workoutCreateFolderTitle => 'Crea nuova cartella';

  @override
  String get workoutRenameFolderTitle => 'Rinomina cartella';

  @override
  String get workoutNewFolderHint => 'Nuova cartella';

  @override
  String get workoutFolderNameExists =>
      'Esiste già una cartella con questo nome.';

  @override
  String get workoutFolderAddRoutine => 'Aggiungi routine';

  @override
  String get workoutRenameFolder => 'Rinomina cartella';

  @override
  String get workoutDeleteFolder => 'Elimina cartella';

  @override
  String get workoutDeleteFolderTitle => 'Elimina cartella';

  @override
  String get workoutDeleteFolderConfirmContent =>
      'Eliminando questa cartella, tutte le routine verranno spostate in \"Le mie routine\".';

  @override
  String get suppSchedule => 'Programma';

  @override
  String get suppScheduleDaily => 'Ogni giorno';

  @override
  String get suppScheduleWeekdays => 'Giorni selezionati';

  @override
  String get suppScheduleInterval => 'Ogni N giorni';

  @override
  String get suppScheduleAsNeeded => 'Al bisogno';

  @override
  String get suppScheduleEveryDays => 'Ripeti ogni (giorni)';

  @override
  String get suppScheduleStartDate => 'Data di inizio';

  @override
  String get suppScheduleSelectDay => 'Seleziona almeno un giorno';

  @override
  String get suppSchedulePositiveInteger =>
      'Inserisci un numero intero maggiore di zero';

  @override
  String get suppRecommendationUnverified =>
      'Lo stato legale o l’idoneità medica non è stato verificato per il tuo luogo di residenza. Non assumere senza consultare un medico. Non è disponibile una dose automatica.';

  @override
  String get suppCreatineCalculate => 'Calculate creatine dose (0.1 g/kg)';

  @override
  String get suppCreatineNoWeight =>
      'Please record your body weight in measurements first.';

  @override
  String get suppMedicalAdvice =>
      'Usa questa sostanza solo su consiglio e sotto controllo medico. Non è disponibile una dose automatica.';

  @override
  String get suppAdviceUnknown =>
      'Le informazioni non consentono di classificare questa sostanza. Consulta un medico prima dell’uso.';

  @override
  String get suppExtraSettings => 'Impostazioni aggiuntive';

  @override
  String get suppOverviewGoal => 'Obiettivo giornaliero';

  @override
  String get suppOverviewLimit => 'Limite giornaliero';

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
  String get suppStack => 'La mia selezione';

  @override
  String get suppAllCatalog => 'Tutti gli integratori';

  @override
  String get suppAddStack => 'Aggiungi alla selezione';

  @override
  String get suppRemoveConfirm =>
      'Rimuovere questo integratore dalla tua selezione? Le registrazioni precedenti saranno conservate.';

  @override
  String get liveReplaceExercise => 'Sostituisci esercizio';

  @override
  String get checkWeightTitle => 'Verifica il peso';

  @override
  String checkWeightMessage(String previous, String current) {
    return 'Peso precedente $previous, nuovo peso $current. Salvare questo valore?';
  }

  @override
  String get reminderTest => 'Invia notifica di prova';

  @override
  String get reminderTestBody => 'Le notifiche sono attive.';

  @override
  String get reminderQuiet => 'Orario di silenzio';

  @override
  String get reminderQuietHint =>
      'Salta i promemoria in queste ore. Il timer di recupero resta attivo.';

  @override
  String get reminderQuietConflict => 'Durante l’orario di silenzio';

  @override
  String get reminderFrom => 'Dalle';

  @override
  String get reminderUntil => 'Alle';

  @override
  String get reminderSpacing => 'Intervallo minimo';

  @override
  String reminderMinutes(int count) {
    return '$count min';
  }

  @override
  String get reminderWindowError => 'Controlla gli orari di inizio e fine.';

  @override
  String get reminderWater => 'Promemoria per bere';

  @override
  String get reminderWaterHint =>
      'Solo se ti manca almeno un bicchiere rispetto all’obiettivo per questa ora.';

  @override
  String get reminderWaterBody => 'Ti va un bicchiere d’acqua?';

  @override
  String get reminderFood => 'Promemoria serale';

  @override
  String get reminderFoodHint => 'Solo nei giorni senza cibi registrati.';

  @override
  String get reminderFoodBody => 'Vuoi registrare i pasti di oggi?';

  @override
  String get reminderWeight => 'Peso del mattino';

  @override
  String get reminderWeightHint =>
      'Solo se oggi non hai ancora registrato il peso.';

  @override
  String get reminderWeightBody => 'Vuoi registrare il tuo peso?';

  @override
  String get reminderProtein => 'Controllo serale delle proteine';

  @override
  String get reminderProteinHint =>
      'Solo se hai registrato cibo e sei ancora lontano dall’obiettivo proteico.';

  @override
  String get reminderProteinBody => 'Controlla le proteine registrate oggi.';

  @override
  String get drinkSparkling => 'Frizzante';

  @override
  String get drinkTea => 'Tè';

  @override
  String get drinkCoffee => 'Caffè';

  @override
  String get drinkSoda => 'Bibita';

  @override
  String get drinkZero => 'Zero';

  @override
  String get drinkJuice => 'Succo';

  @override
  String get drinkEnergy => 'Energy';

  @override
  String get drinkBeer => 'Birra';

  @override
  String get drinkWine => 'Vino';

  @override
  String get drinkSpirits => 'Liquore';

  @override
  String get drinkCustom => 'Altro';

  @override
  String get drinkAlcohol => 'Alcol';

  @override
  String get drinkEstimate => 'Valori stimati';

  @override
  String drinkLogAmount(String amount) {
    return 'Registra $amount';
  }

  @override
  String get drinkEdit => 'Modifica bevanda';

  @override
  String drinkInvalidVolume(String amount) {
    return 'Inserisci una quantità fino a $amount.';
  }

  @override
  String get aiFailureServerOverloadedTitle =>
      'Provider IA temporaneamente occupato';

  @override
  String get aiFailureServerOverloadedBody =>
      'Il provider IA è al momento sovraccarico o non disponibile. Attendi un momento e riprova, oppure scegli un altro modello.';

  @override
  String get aiFailureProviderUnsupportedImage =>
      'Il provider IA selezionato non supporta l’analisi delle foto. Descrivi il pasto con il testo o scegli un altro provider.';

  @override
  String get developerInternalDeviceTitle => 'Dispositivo di test interno';

  @override
  String get developerInternalDeviceSubtitle =>
      'Contrassegna tutti gli eventi di telemetria di questo dispositivo come interni per escluderli dalle analisi.';

  @override
  String get feedbackReportDirectAlreadySent => 'Report inviato';

  @override
  String get statisticsStrengthTitle => 'Forza';

  @override
  String get bigThreeActual => 'Sollevato';

  @override
  String get bigThreeSquat => 'Squat';

  @override
  String get bigThreeBench => 'Panca piana';

  @override
  String get bigThreeDeadlift => 'Stacco da terra';

  @override
  String get bigThreePair => 'Peso per mano (×2)';

  @override
  String get bigThreeInvalid =>
      'Scegli un altro esercizio con peso e ripetizioni.';

  @override
  String get bigThreeInfo =>
      'Le migliori serie allenanti di tutte le sessioni. e1RM stima il massimale da 1–12 ripetizioni con Brzycki. DOTS usa l’ultimo peso corporeo noto a ogni data. Il grafico di ogni esercizio mostra la serie migliore di ogni giornata di allenamento.';

  @override
  String get bigThreeMissing =>
      'Per il DOTS servono i tre esercizi, il peso corporeo e la voce maschile o femminile nel profilo.';

  @override
  String get bigThreeSelection => 'Selezione personale';

  @override
  String get bigThreeCustom =>
      'Selezione personale · Confronta solo gli stessi esercizi.';

  @override
  String get bigThreeBest => 'Record';

  @override
  String get anyChartTitle => 'Any-Chart';

  @override
  String get anyChartCategoryExplore => 'Esplora';

  @override
  String get anyChartEmptyStateHint =>
      'Registra dati per le metriche selezionate per confrontarle qui.';

  @override
  String get anyChartAddSecondMetric => 'Aggiungi 2ª metrica';

  @override
  String get anyChartRemoveSecondMetric => 'Solo una metrica';

  @override
  String get anyChartSwapMetrics => 'Scambia metriche';

  @override
  String get anyChartPrimaryMetric => 'Metrica 1';

  @override
  String get anyChartSecondaryMetric => 'Metrica 2';

  @override
  String get anyChartSelectMetricTitle => 'Seleziona metrica';

  @override
  String get anyChartSearchMetricsHint => 'Cerca metriche...';

  @override
  String get anyChartCategoryAll => 'Tutte';

  @override
  String get anyChartCategorySleep => 'Sonno';

  @override
  String get anyChartCategoryPulse => 'Battito e HRV';

  @override
  String get anyChartCategoryNutrition => 'Nutrizione';

  @override
  String get anyChartCategoryBody => 'Corpo';

  @override
  String get anyChartCategoryActivity => 'Attività';

  @override
  String get anyChartCategoryTraining => 'Allenamento';

  @override
  String get anyChartCategoryWellbeing => 'Benessere';

  @override
  String get anyChartCategorySupplements => 'Integratori';

  @override
  String get anyChartCategoryMicronutrients => 'Micronutrienti';

  @override
  String get anyChartOnlyWithData => 'Solo con dati';

  @override
  String get anyChartNoMatchingMetrics =>
      'Nessuna metrica corrispondente trovata.';

  @override
  String get anyChartProfilesTitle => 'Profili';

  @override
  String anyChartProfileDefaultName(int number) {
    return 'Profilo $number';
  }

  @override
  String get anyChartPresetRecovery => 'Recupero';

  @override
  String get anyChartPresetBodyNutrition => 'Corpo e Nutrizione';

  @override
  String get anyChartPresetActivitySleep => 'Attività e Sonno';

  @override
  String get anyChartNewProfile => 'Nuovo profilo';

  @override
  String get anyChartRenameProfile => 'Rinomina profilo';

  @override
  String get anyChartDeleteProfile => 'Elimina profilo';

  @override
  String get anyChartProfileNameHint => 'Nome del profilo';

  @override
  String get anyChartResetProfiles => 'Ripristina profili predefiniti';

  @override
  String get anyChartOptionsTitle => 'Opzioni grafico';

  @override
  String get anyChartTimeline => 'Andamento';

  @override
  String get anyChartAreaHint => 'Area colora lo spazio sotto la linea.';

  @override
  String get anyChartModeLabel => 'Tipo di grafico';

  @override
  String get anyChartModeAuto => 'Auto';

  @override
  String get anyChartModeLine => 'Linea';

  @override
  String get anyChartModeBar => 'Barre';

  @override
  String get anyChartModeScatter => 'Correlazione';

  @override
  String get anyChartSeriesStyleLabel => 'Stile per metrica';

  @override
  String get anyChartStyleArea => 'Area';

  @override
  String get anyChartSmoothingTitle => 'Smussa tendenza';

  @override
  String get anyChartSmoothingSubtitle =>
      'Media mobile a 7 giorni o trend EWMA';

  @override
  String get anyChartShowPointsTitle => 'Mostra punti dati';

  @override
  String get anyChartLagTitle => 'Sfasa 2ª metrica';

  @override
  String anyChartLagSubtitle(String offset) {
    return 'Confronta il giorno T della metrica 1 con il giorno T$offset della metrica 2';
  }

  @override
  String anyChartLagChip(String offset) {
    return 'Sfasamento ${offset}g';
  }

  @override
  String get anyChartSmoothedChip => 'Smussato';

  @override
  String get anyChartCorrelationSection => 'Relazione';

  @override
  String get anyChartSummarySection => 'Riepilogo';

  @override
  String anyChartOverlapDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni in comune',
      one: '1 giorno in comune',
    );
    return '$_temp0';
  }

  @override
  String get anyChartCorrelationInsufficient =>
      'Servono almeno 7 giorni in comune per valutare una relazione.';

  @override
  String get anyChartCorrelationStrongPositive => 'Forte relazione positiva';

  @override
  String get anyChartCorrelationModeratePositive =>
      'Relazione positiva moderata';

  @override
  String get anyChartCorrelationWeakPositive => 'Lieve relazione positiva';

  @override
  String get anyChartCorrelationNeutral => 'Nessuna relazione chiara';

  @override
  String get anyChartCorrelationWeakNegative => 'Lieve relazione negativa';

  @override
  String get anyChartCorrelationModerateNegative =>
      'Relazione negativa moderata';

  @override
  String get anyChartCorrelationStrongNegative => 'Forte relazione negativa';

  @override
  String anyChartSplitInsight(
    String threshold,
    String metricA,
    String metricB,
    String highValue,
    String lowValue,
  ) {
    return 'Con $metricA pari o superiore a $threshold, la media di $metricB era $highValue, rispetto a $lowValue sotto la soglia.';
  }

  @override
  String anyChartIncompleteDaysExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni nutrizionali incompleti esclusi',
      one: '1 giorno nutrizionale incompleto escluso',
    );
    return '$_temp0';
  }

  @override
  String get anyChartAvgLabel => 'Media';

  @override
  String get anyChartLatestLabel => 'Ultimo';

  @override
  String get anyChartRangeLabel => 'Min – Max';

  @override
  String get anyChartTrackedDaysLabel => 'Giorni registrati';

  @override
  String get anyChartScatterNeedsTwoMetrics =>
      'Seleziona una seconda metrica per vedere il grafico di correlazione.';

  @override
  String get anyChartScatterInsufficientPoints =>
      'Servono almeno 2 giorni in comune per il grafico a dispersione.';

  @override
  String get anyChartMetricSleepScore => 'Punteggio sonno';

  @override
  String get anyChartMetricSleepDuration => 'Durata del sonno';

  @override
  String get anyChartMetricSleepEfficiency => 'Efficienza del sonno';

  @override
  String get anyChartMetricSleepRegularity => 'Regolarità del sonno';

  @override
  String get anyChartMetricSleepDeep => 'Sonno profondo';

  @override
  String get anyChartMetricSleepRem => 'Sonno REM';

  @override
  String get anyChartMetricSleepLight => 'Sonno leggero';

  @override
  String get anyChartMetricSleepAwake => 'Tempo sveglio';

  @override
  String get anyChartMetricSleepInterruptions => 'Interruzioni del sonno';

  @override
  String get anyChartMetricSleepRestingHr => 'Battito a riposo (sonno)';

  @override
  String get anyChartMetricPulseResting => 'Battito a riposo';

  @override
  String get anyChartMetricPulseAvg => 'Battito medio';

  @override
  String get anyChartMetricPulseMin => 'Battito minimo';

  @override
  String get anyChartMetricPulseMax => 'Battito massimo';

  @override
  String get anyChartMetricPulseHrv => 'HRV (SDNN)';

  @override
  String get anyChartMetricCalories => 'Calorie';

  @override
  String get anyChartMetricProtein => 'Proteine';

  @override
  String get anyChartMetricCarbs => 'Carboidrati';

  @override
  String get anyChartMetricFat => 'Grassi';

  @override
  String get anyChartMetricWater => 'Idratazione';

  @override
  String get anyChartMetricCaffeine => 'Caffeina';

  @override
  String get anyChartMetricSugar => 'Zucchero';

  @override
  String get anyChartMetricFiber => 'Fibre';

  @override
  String get anyChartMetricSalt => 'Sale';

  @override
  String get anyChartMetricCalorieDelta => 'Calorie vs obiettivo';

  @override
  String get anyChartMetricWeight => 'Peso corporeo';

  @override
  String get anyChartMetricWeightTrend => 'Trend peso';

  @override
  String get anyChartMetricBodyFat => 'Massa grassa';

  @override
  String get anyChartMetricSteps => 'Passi';

  @override
  String get anyChartMetricCardioDuration => 'Durata cardio';

  @override
  String get anyChartMetricCardioDistance => 'Distanza cardio';

  @override
  String get anyChartMetricCardioCalories => 'Calorie cardio';

  @override
  String get anyChartMetricTrainingVolume => 'Volume di allenamento';

  @override
  String get anyChartMetricTrainingSets => 'Serie completate';

  @override
  String get anyChartMetricTrainingReps => 'Ripetizioni totali';

  @override
  String get anyChartMetricTrainingDuration => 'Durata allenamento';

  @override
  String get anyChartMetricTrainingWorkouts => 'Allenamenti';

  @override
  String get anyChartMetricTrainingRpe => 'RPE medio';

  @override
  String get anyChartMetricTrainingRir => 'RIR medio';

  @override
  String get anyChartMetricTrainingMaxE1rm => 'e1RM massimo giornaliero';

  @override
  String get anyChartMetricWellbeingEnergy => 'Livello di energia';

  @override
  String get anyChartMetricWellbeingSleep => 'Senso di riposo';

  @override
  String get anyChartMetricWellbeingHunger => 'Fame';

  @override
  String get anyChartMetricWellbeingSatiety => 'Sazietà';

  @override
  String get anyChartMetricWellbeingComplaints => 'Disturbi';

  @override
  String get anyChartMetricWellbeingSeverity => 'Intensità disturbi';

  @override
  String get anyChartMetricWellbeingBowel => 'Evacuazioni';

  @override
  String get anyChartMetricSupplementsLogs => 'Assunzioni integratori';

  @override
  String get surveyTitle => 'Il tuo parere';

  @override
  String get surveyInvite => 'Cosa vorresti in futuro?';

  @override
  String get surveyLetter =>
      'Grazie per usare Train Libre! Cosa ti aiuta ogni giorno e cosa ti manca? Leggo personalmente ogni risposta e uso le tue idee per scegliere cosa sviluppare.';

  @override
  String get surveyTime => 'Circa 2 minuti';

  @override
  String get surveyStart => 'Lascia un parere';

  @override
  String get surveyLater => 'Più tardi';

  @override
  String get surveyNo => 'No, grazie';

  @override
  String get surveyUses => 'Per cosa usi Train Libre?';

  @override
  String get surveyMultiple => 'Seleziona tutte le risposte che vuoi.';

  @override
  String get surveyPrimary => 'Cosa conta di più per te?';

  @override
  String get surveyUseOptions =>
      'Allenamento · Nutrizione · Perdere peso · Aumentare massa · Forza · Statistiche · Sonno e recupero · Salute · Integratori · Assistente IA · Pianificazione · Abitudini · Altro';

  @override
  String get surveyLayout => 'Cosa vorresti in primo piano?';

  @override
  String get surveyLayoutHint =>
      'Immagina di aprire Train Libre domani. Cosa vuoi vedere?';

  @override
  String get surveyLayoutOptions =>
      'Solo allenamento · Solo nutrizione · Tutto insieme · Vista personalizzata';

  @override
  String get surveyLayoutDetail =>
      'Allenamenti, schede e forza · Pasti, nutrienti e obiettivi · Allenamento e nutrizione insieme · Scelgo io le sezioni da vedere';

  @override
  String get surveyPriorities => 'Cosa dovrei sviluppare ora?';

  @override
  String get surveyRankHint =>
      'Seleziona in ordine di priorità tutte le opzioni che vuoi. Tocca il numero per salire o la riga per rimuovere.';

  @override
  String get surveyFeatures =>
      'App per smartwatch · Esercizi animati · Amici e community · Schede pubbliche · Più statistiche · Confronto della forza · Vista personalizzata · App per tablet · Pianificare i pasti · IA senza chiave API · Sincronizzazione e backup privati · Serie e traguardi · Comandi rapidi e automazioni · Migliorare le funzioni esistenti';

  @override
  String get surveyWatch => 'Useresti Train Libre al polso?';

  @override
  String get surveyWatchOptions =>
      'Apple Watch · Wear OS · Garmin · Altro smartwatch · Forse più avanti · No';

  @override
  String get surveyWatchActions => 'Cosa faresti con l’orologio?';

  @override
  String get surveyWatchTasks =>
      'Registrare serie · Modificare peso e ripetizioni · Cronometrare pause · Vedere il battito · Allenarmi senza telefono · Registrare pasti e acqua';

  @override
  String get surveySocial => 'Quanto conta la community?';

  @override
  String get surveySocialItems =>
      'Seguire amici · Condividere progressi · Scoprire schede · Scoprire persone';

  @override
  String get surveyImportance => 'Per nulla · Poco · Molto · Moltissimo';

  @override
  String get surveyPublish => 'Condivideresti le tue schede?';

  @override
  String get surveyPublishing =>
      'Pubblicamente · Solo con amici · Forse · Voglio solo consultarle · Non mi interessa';

  @override
  String get surveyAi => 'Come vorresti usare l’IA?';

  @override
  String get surveyAiHint =>
      'L’IA integrata senza una chiave personale avrebbe costi per me. Solo questa opzione sarebbe a pagamento. Le funzioni di base resterebbero gratuite.';

  @override
  String get surveyAiOptions =>
      'Tenere la mia chiave API · Pagare per l’IA integrata · Solo se gratuita · Preferisco l’IA locale · Non uso l’IA · Configurazione poco chiara';

  @override
  String get surveyPrice => 'Quale prezzo mensile ti sembra giusto?';

  @override
  String get surveyPrices => 'Fino a 2 € · 3–5 € · 6–8 € · Da 9 €';

  @override
  String get surveyStyle => 'Come vorresti Train Libre?';

  @override
  String get surveyStats => 'Quantità di statistiche';

  @override
  String get surveyStatsOptions => 'Meno · Va bene così · Di più';

  @override
  String get surveyDesign => 'Aspetto';

  @override
  String get surveyDesignOptions =>
      'Minimale e basato sui dati · Più personale e motivante · Giocoso e animato · Personalizzabile';

  @override
  String get surveyMotivation => 'Cosa ti motiverebbe?';

  @override
  String get surveyRewards =>
      'Serie · Distintivi · Report settimanali · Riepilogo annuale · Colori e temi · Lasciare così';

  @override
  String get surveyRating => 'Quanto ti soddisfa Train Libre?';

  @override
  String get surveyLow => 'Per nulla';

  @override
  String get surveyHigh => 'Moltissimo';

  @override
  String get surveyWrite => 'Se potessi cambiare una cosa, quale sarebbe?';

  @override
  String get surveyHint => 'Cosa manca? Cosa terresti?';

  @override
  String get surveyPrivate => 'Evita dati personali o medici.';

  @override
  String get surveyOnce =>
      'Solo le tue risposte vanno a PostHog UE con un ID casuale monouso. Nessun profilo, allenamento o ID dispositivo. L’analisi dell’uso resta disattivata.';

  @override
  String get surveySend => 'Invia parere';

  @override
  String get surveySendOnce => 'Invia solo questa volta';

  @override
  String get surveyDecline => 'Non inviare';

  @override
  String get surveySure => 'Sei sicuro?';

  @override
  String get surveyHelp => 'Il tuo parere mi aiuterebbe molto.';

  @override
  String get surveyOnceShort =>
      'Un solo invio a PostHog UE. L’analisi resta disattivata.';

  @override
  String get surveySendInstead => 'No, invia il parere';

  @override
  String get surveyDiscard => 'Eliminare le risposte?';

  @override
  String get surveyConfirm =>
      'Le risposte vengono inviate con un ID monouso, senza profilo né allenamenti. L’impostazione dell’analisi non cambia.';

  @override
  String get surveyStay => 'Sì, elimina';

  @override
  String get surveyReassure => 'Continua a modificare';

  @override
  String get surveyThanks => 'Grazie per l’aiuto!';

  @override
  String get surveySent =>
      'Ho ricevuto il tuo parere. Lo leggerò personalmente per pianificare i prossimi passi di Train Libre.';

  @override
  String get surveyError =>
      'Invio non confermato. Le risposte sono ancora qui. Riprova.';

  @override
  String get surveyOptional => 'Tutte le domande sono facoltative.';

  @override
  String get surveySkip => 'Salta';

  @override
  String get surveyEmpty =>
      'Scegli una risposta o scrivi un commento per inviare.';
}
