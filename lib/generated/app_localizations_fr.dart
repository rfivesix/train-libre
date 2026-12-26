// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String goalDistanceToTarget(String distance, String target) {
    return 'Encore $distance pour atteindre $target';
  }

  @override
  String get goalTrendLegend => 'Évolution du poids';

  @override
  String get goalTargetLegend => 'Objectif';

  @override
  String get goalNewAction => 'Nouvel objectif';

  @override
  String get goalPrevious => 'Anciens objectifs';

  @override
  String get suppRemovedItems => 'Compléments retirés';

  @override
  String get suppRemove => 'Retirer de mes compléments';

  @override
  String get suppRemoved => 'Retiré de mes compléments';

  @override
  String get suppRestore => 'Ajouter à nouveau';

  @override
  String get suppNotListedNote =>
      'L’absence d’une substance dans la liste ne signifie pas qu’elle est autorisée.';

  @override
  String get suppInformation => 'Informations';

  @override
  String get suppFuture => 'À venir';

  @override
  String get suppExpired => 'Expiré';

  @override
  String get suppCurrent => 'Actuel';

  @override
  String get suppExplorerTitle => 'Ajouter un complément';

  @override
  String get suppSearch => 'Rechercher des compléments';

  @override
  String get suppFilters => 'Filtres';

  @override
  String get suppCategory => 'Catégorie';

  @override
  String get suppAll => 'Tous';

  @override
  String get suppMyFilter => 'Mes compléments';

  @override
  String get suppAdded => 'Ajouté';

  @override
  String get suppNotAdded => 'Non ajouté';

  @override
  String get suppAuthority => 'Instance sportive';

  @override
  String get suppSportStatus => 'Statut dans le sport';

  @override
  String get suppUnknown => 'Inconnu';

  @override
  String get suppApply => 'Appliquer';

  @override
  String get suppReset => 'Réinitialiser';

  @override
  String get suppCreateCustom => 'Créer un complément personnalisé';

  @override
  String get suppMySupplement => 'Mon complément';

  @override
  String get suppAddMine => 'Ajouter';

  @override
  String get suppAbout => 'À propos';

  @override
  String get suppEffects => 'Effets et données scientifiques';

  @override
  String get suppMedicalUse => 'Usage médical';

  @override
  String get suppAmounts => 'Quantités étudiées';

  @override
  String get suppSafety => 'Sécurité';

  @override
  String get suppEvidence => 'Qualité des preuves et sources';

  @override
  String get suppLegal => 'Réglementation sportive et statut légal';

  @override
  String get suppRelated => 'Substances apparentées';

  @override
  String get suppEvidenceCertainty => 'Niveau de certitude des preuves';

  @override
  String get suppPopulation => 'Population étudiée';

  @override
  String get suppLastReviewed => 'Dernière révision';

  @override
  String get suppSourceList => 'Sources';

  @override
  String get suppOpenSource => 'Ouvrir la source';

  @override
  String get suppReviewAi => 'Généré par IA · Sans vérification humaine';

  @override
  String get suppNoMedicalAdvice =>
      'À titre informatif uniquement. Ne remplace pas un avis médical.';

  @override
  String get suppLinkExisting => 'Associer un complément existant';

  @override
  String get suppAlreadyLinked =>
      'Cette entrée du catalogue est déjà associée.';

  @override
  String get suppNoCandidates => 'Aucun complément à associer.';

  @override
  String get suppLinked => 'Complément associé.';

  @override
  String get suppLinkError => 'Impossible d’associer le complément.';

  @override
  String get suppNoResults => 'Aucun résultat';

  @override
  String get suppCatalogError => 'Impossible d’ouvrir le catalogue.';

  @override
  String get suppNoValue => 'Non défini';

  @override
  String get suppOn => 'Activé';

  @override
  String get suppOff => 'Désactivé';

  @override
  String get suppLastChecked => 'Dernière vérification';

  @override
  String get suppEffective => 'En vigueur';

  @override
  String get suppConditions => 'Conditions';

  @override
  String get suppContentLanguage => 'Langue du contenu';

  @override
  String get suppAllSources => 'Toutes les sources';

  @override
  String get suppSourceUnavailable => 'Détails de la source indisponibles';

  @override
  String get suppOther => 'Autres informations';

  @override
  String get suppFormulations => 'Substances apparentées';

  @override
  String get suppAddedAction => 'Complément ajouté';

  @override
  String get settingsWorkoutDisplay => 'Affichage des entraînements';

  @override
  String get settingsShowWorkoutE1rm =>
      'Afficher le maximum estimé sur une répétition';

  @override
  String get settingsShowWorkoutE1rmSubtitle =>
      'Affiche le maximum estimé par série et la comparaison des séances.';

  @override
  String get selectDateTitle => 'Choisir une date';

  @override
  String get selectTimeTitle => 'Choisir une heure';

  @override
  String get selectDateTimeTitle => 'Choisir la date et l\'heure';

  @override
  String get mealDetailChangeDateTime => 'Modifier la date et l\'heure';

  @override
  String mealMovedToDate(String date) {
    return 'Repas déplacé au $date';
  }

  @override
  String get removeTimer => 'Supprimer le minuteur';

  @override
  String get connectSuperset => 'Relier en superset';

  @override
  String get disconnectSuperset => 'Dissoudre le superset';

  @override
  String get connectSupersetShort => 'Superset';

  @override
  String get disconnectSupersetShort => 'Dissocier';

  @override
  String get noTimerLabel => 'Aucun minuteur';

  @override
  String get appTitle => 'Train Libre';

  @override
  String get bannerText => 'Recommandation / Entraînement actuel';

  @override
  String get calories => 'Calories';

  @override
  String get water => 'Eau';

  @override
  String get protein => 'Protéines';

  @override
  String get carbs => 'Glucides';

  @override
  String get fat => 'Lipides';

  @override
  String get steps => 'Pas';

  @override
  String get daily => 'Tous les jours';

  @override
  String get nowLabel => 'Now';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get workoutSection => 'Section entraînement - pas encore implémentée';

  @override
  String get addMenuTitle => 'Que veux-tu ajouter ?';

  @override
  String get addFoodOption => 'ajouter de la nourriture';

  @override
  String get addLiquidOption => 'ajouter du liquide';

  @override
  String get searchHintText => 'Recherche...';

  @override
  String get mealtypeBreakfast => 'Petit-déjeuner';

  @override
  String get mealtypeLunch => 'Déjeuner';

  @override
  String get mealtypeDinner => 'Dîner';

  @override
  String get mealtypeSnack => 'Collation';

  @override
  String get waterHeader => 'Eau et boissons';

  @override
  String get openFoodFactsSource => 'Données d’Open Food Facts';

  @override
  String get tabRecent => 'Pertinence';

  @override
  String get tabSearch => 'Recherche';

  @override
  String get tabFavorites => 'Favoris';

  @override
  String get fabCreateOwnFood => 'Nourriture personnalisée';

  @override
  String get recentEmptyState =>
      'Les aliments pertinents de ton journal apparaîtront ici.';

  @override
  String get favoritesEmptyState =>
      'Vous n\'avez pas encore de favoris.\nMarquez un aliment avec l\'icône en forme de cœur pour le voir ici.';

  @override
  String get searchInitialHint => 'Veuillez saisir un terme de recherche.';

  @override
  String get searchNoResults => 'Aucun résultat trouvé.';

  @override
  String get createFoodScreenTitle => 'Créer des aliments personnalisés';

  @override
  String get formFieldName => 'Nom de la nourriture';

  @override
  String get formFieldBrand => 'Marque (facultatif)';

  @override
  String get formSectionMainNutrients => 'Principaux nutriments (pour 100 g)';

  @override
  String get formFieldCalories => 'Calories (kcal)';

  @override
  String get formFieldProtein => 'Protéine (g)';

  @override
  String get formFieldCarbs => 'Glucides (g)';

  @override
  String get formFieldFat => 'Graisse (g)';

  @override
  String get formSectionOptionalNutrients =>
      'Nutriments supplémentaires (facultatif, par 100 g)';

  @override
  String get formFieldSugar => 'Dont sucres (g)';

  @override
  String get formFieldFiber => 'Fibres (g)';

  @override
  String get formFieldKj => 'Kilojoules (kJ)';

  @override
  String get formFieldSalt => 'Sel (g)';

  @override
  String get formFieldSodium => 'Sodium (mg)';

  @override
  String get formFieldCalcium => 'Calcium (mg)';

  @override
  String get buttonSave => 'Sauvegarder';

  @override
  String get validatorPleaseEnterName => 'Veuillez saisir un nom.';

  @override
  String get validatorPleaseEnterNumber => 'Veuillez entrer un numéro valide.';

  @override
  String snackbarSaveSuccess(String foodName) {
    return '$foodName a été enregistré avec succès.';
  }

  @override
  String get foodDetailSegmentPortion => 'Partie';

  @override
  String get foodDetailSegment100g => '100g';

  @override
  String get foodDetailEnergyGroup => 'Énergie';

  @override
  String get foodDetailMacronutrientsGroup => 'Macronutriments';

  @override
  String get foodDetailOtherNutrientsGroup => 'Autres nutriments';

  @override
  String get sugar => 'Sucre';

  @override
  String get fiber => 'Fibre';

  @override
  String get salt => 'Sel';

  @override
  String get caffeine => 'Caféine';

  @override
  String get nutritionScreenTitle => 'Analyse nutritionnelle';

  @override
  String get entriesForDateRangeLabel => 'Entrées pour';

  @override
  String get noEntriesForPeriod =>
      'Aucune entrée pour cette période pour l\'instant.';

  @override
  String get waterEntryTitle => 'Eau';

  @override
  String get profileScreenTitle => 'Profil';

  @override
  String get profileDailyGoals => 'Objectifs quotidiens';

  @override
  String get profileDailyGoalsCL => 'OBJECTIFS QUOTIDIENS';

  @override
  String get snackbarGoalsSaved => 'Objectifs enregistrés avec succès !';

  @override
  String get measurementsScreenTitle => 'Mesures';

  @override
  String get measurementsEmptyState =>
      'Aucune mesure enregistrée pour l\'instant.\nCommencez par le bouton « + ».';

  @override
  String get addMeasurementDialogTitle => 'Ajouter une nouvelle mesure';

  @override
  String get formFieldMeasurementType => 'Type de mesure';

  @override
  String formFieldMeasurementValue(Object unit) {
    return 'Valeur ($unit)';
  }

  @override
  String get validatorPleaseEnterValue => 'Veuillez saisir une valeur';

  @override
  String get measurementWeight => 'Poids corporel';

  @override
  String get measurementFatPercent => 'Graisse corporelle';

  @override
  String get measurementNeck => 'Cou';

  @override
  String get measurementShoulder => 'Épaule';

  @override
  String get measurementChest => 'Poitrine';

  @override
  String get measurementLeftBicep => 'Biceps gauche';

  @override
  String get measurementRightBicep => 'Biceps droit';

  @override
  String get measurementLeftForearm => 'Avant-bras gauche';

  @override
  String get measurementRightForearm => 'Avant-bras droit';

  @override
  String get measurementAbdomen => 'Abdomen';

  @override
  String get measurementWaist => 'Taille';

  @override
  String get measurementHips => 'Les hanches';

  @override
  String get measurementLeftThigh => 'Cuisse gauche';

  @override
  String get measurementRightThigh => 'Cuisse droite';

  @override
  String get measurementLeftCalf => 'Mollet gauche';

  @override
  String get measurementRightCalf => 'Veau droit';

  @override
  String get drawerMenuTitle => 'Menu Train Libre';

  @override
  String get drawerDashboard => 'Tableau de bord';

  @override
  String get drawerDataManagement => 'Sauvegarde des données';

  @override
  String get drawerMeasurements => 'Mesures';

  @override
  String get dataManagementTitle => 'Sauvegarde des données';

  @override
  String get exportCardTitle => 'Exporter des données';

  @override
  String get exportCardDescription =>
      'Enregistre toutes vos entrées de journal, favoris et aliments personnalisés dans un seul fichier de sauvegarde.';

  @override
  String get exportCardButton => 'Créer une sauvegarde';

  @override
  String get importCardTitle => 'Importer des données';

  @override
  String get importCardDescription =>
      'Restaure vos données à partir d\'un fichier de sauvegarde précédemment créé. AVERTISSEMENT : toutes les données actuellement stockées dans l\'application seront écrasées !';

  @override
  String get importCardButton => 'Restaurer la sauvegarde';

  @override
  String get recommendationDefault => 'Suivez votre premier repas !';

  @override
  String recommendationOverTarget(Object count, Object difference) {
    return '$count derniers jours : +$difference kcal par rapport à l\'objectif';
  }

  @override
  String recommendationUnderTarget(Object count, Object difference) {
    return '$count derniers jours : $difference kcal en dessous de l\'objectif';
  }

  @override
  String recommendationOnTarget(Object count) {
    return '$count derniers jours : objectif atteint ✅';
  }

  @override
  String get recommendationFirstEntry =>
      'Super, votre première entrée est enregistrée !';

  @override
  String get dialogConfirmTitle => 'Confirmation requise';

  @override
  String get dialogConfirmImportContent =>
      'Voulez-vous vraiment restaurer les données de cette sauvegarde ?\n\nAVERTISSEMENT : toutes vos entrées, favoris et aliments personnalisés actuels seront définitivement supprimés et remplacés.';

  @override
  String get dialogButtonCancel => 'Annuler';

  @override
  String get dialogButtonOverwrite => 'Oui, tout écraser';

  @override
  String get snackbarNoFileSelected => 'Aucun fichier sélectionné.';

  @override
  String get snackbarImportSuccessTitle => 'Importation réussie !';

  @override
  String get snackbarImportSuccessContent =>
      'Vos données ont été restaurées. Il est recommandé de redémarrer l\'application pour un affichage correct.';

  @override
  String get snackbarButtonOK => 'D\'ACCORD';

  @override
  String get snackbarImportError =>
      'Erreur lors de l\'importation des données.';

  @override
  String get snackbarExportSuccess =>
      'Le fichier de sauvegarde a été transmis au système. Veuillez choisir un emplacement à enregistrer.';

  @override
  String get snackbarExportFailed =>
      'L\'exportation a été annulée ou a échoué.';

  @override
  String get profileUserHeight => 'Hauteur (cm)';

  @override
  String get workoutRoutinesTitle => 'Programmes';

  @override
  String get workoutHistoryTitle => 'Historique d\'entraînement';

  @override
  String get workoutHistoryButton => 'Histoire';

  @override
  String get emptyRoutinesTitle => 'Aucune routine trouvée';

  @override
  String get emptyRoutinesSubtitle =>
      'Créez votre première routine ou démarrez un entraînement vierge.';

  @override
  String get createFirstRoutineButton => 'Créer la première routine';

  @override
  String get startEmptyWorkoutButton => 'Entraînement gratuit';

  @override
  String get editRoutineSubtitle =>
      'Appuyez pour modifier ou démarrer l\'entraînement.';

  @override
  String get startButton => 'Commencer';

  @override
  String get addRoutineButton => 'Nouvelle routine';

  @override
  String get freeWorkoutTitle => 'Entraînement gratuit';

  @override
  String get finishWorkoutButton => 'Finition';

  @override
  String get addSetButton => 'Ajouter un ensemble';

  @override
  String get addExerciseToWorkoutButton =>
      'Ajouter de l\'exercice à l\'entraînement';

  @override
  String get lastTimeLabel => 'Dernière fois';

  @override
  String get setLabel => 'Ensemble';

  @override
  String kgLabel(String unit) {
    return 'Weight ($unit)';
  }

  @override
  String get repsLabel => 'Représentants';

  @override
  String cardioDistanceLabel(String unit) {
    return 'Distance ($unit)';
  }

  @override
  String get cardioTimeLabel => 'Temps';

  @override
  String get cardioIntensityLabel => 'Intenses.';

  @override
  String get cardioIntensityShortLabel => 'Int.';

  @override
  String get restTimerLabel => 'Repos';

  @override
  String get pauseTimerLabel => 'Minuteur de repos';

  @override
  String get timerOffLabel => 'Désactivé';

  @override
  String get skipButton => 'Sauter';

  @override
  String get appInitStarting => 'Démarrage de l\'application...';

  @override
  String get appInitFailed =>
      'Train Libre n’a pas pu démarrer. Vos données enregistrées n’ont pas été supprimées. Veuillez réessayer.';

  @override
  String get appInitInitializing => 'Initialisation...';

  @override
  String get appInitFinalizing => 'Finalisation';

  @override
  String get appInitCheckingBackups => 'Vérification des sauvegardes...';

  @override
  String get appInitSkipDownload => 'Ignorer le téléchargement';

  @override
  String get appInitSkippingRemoteDownload =>
      'Ignorer le téléchargement à distance...';

  @override
  String get emptyHistory => 'Aucun entraînement terminé pour l\'instant.';

  @override
  String get workoutDetailsTitle => 'Détails de l\'entraînement';

  @override
  String get workoutHeartRateSectionTitle => 'Fréquence cardiaque';

  @override
  String get workoutHeartRateAverageLabel => 'Moy.';

  @override
  String get workoutHeartRateMaxLabel => 'Max.';

  @override
  String get workoutHeartRateMinLabel => 'Min.';

  @override
  String get workoutHeartRateQualityReady => 'Bonne couverture';

  @override
  String get workoutHeartRateQualityLimited => 'Données limitées';

  @override
  String get workoutHeartRateQualityInsufficient => 'Très clairsemé';

  @override
  String get workoutHeartRateQualityNoData => 'Aucune donnée';

  @override
  String get workoutHeartRateNoDataGeneral =>
      'Aucun échantillon de fréquence cardiaque n\'a été trouvé pour cette fenêtre d\'entraînement.';

  @override
  String get workoutHeartRateNoDataPermission =>
      'Une autorisation de fréquence cardiaque est requise pour afficher la fréquence cardiaque de l\'entraînement.';

  @override
  String get workoutHeartRateNoDataUnavailable =>
      'Les données de fréquence cardiaque ne sont actuellement pas disponibles sur cet appareil.';

  @override
  String get workoutHeartRateNoDataWorkoutNotFinished =>
      'Un résumé de la fréquence cardiaque apparaît après un entraînement terminé.';

  @override
  String get workoutHeartRateNoDataInvalidWindow =>
      'La fenêtre de temps d’entraînement n’est pas valide, la FC ne peut donc pas être analysée.';

  @override
  String get workoutHeartRateNoDataQueryFailed =>
      'Impossible de lire les données de fréquence cardiaque pour cet entraînement.';

  @override
  String get workoutHeartRateLimitedChartHint =>
      'Pas assez d’échantillons cohérents pour un graphique fiable.';

  @override
  String workoutHeartRateSampleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count échantillons',
      one: '1 echantillon',
      zero: 'Aucun echantillon',
    );
    return '$_temp0';
  }

  @override
  String get workoutNotFound => 'Entraînement introuvable.';

  @override
  String get totalVolumeLabel => 'Volume total';

  @override
  String get notesLabel => 'Remarques';

  @override
  String get workoutImportTitle => 'Importation d\'entraînement externe';

  @override
  String get workoutImportDescription =>
      'Importez votre historique de formation à partir d’un fichier d’export CSV ou Excel.';

  @override
  String workoutImportPreviewSummary(int workouts, int sets, int duplicates) {
    return '$workouts entraînements et $sets séries sont prêts. $duplicates entraînements existants seront ignorés.';
  }

  @override
  String get workoutImportHevyInstructions =>
      'Export Hevy détecté. Exportez depuis Profil > Paramètres > Export & Import Data > Export Data > Export Workouts.';

  @override
  String get workoutImportStrongInstructions =>
      'Export Strong détecté. Dans les paramètres, choisissez Export Strong Data sur iOS ou Export Data sur Android.';

  @override
  String get workoutImportGenericInstructions =>
      'Fichier CSV ou Excel détecté. Vérifiez l’unité de poids avant l’import.';

  @override
  String workoutImportPreviewInvalidRows(int count) {
    return '$count lignes sans date valide seront ignorées.';
  }

  @override
  String get onboardingWorkoutImportHint =>
      'Vous suivez déjà vos entraînements ailleurs ? Importez votre historique à l’étape suivante ou plus tard dans Paramètres > Données et sauvegarde.';

  @override
  String get onboardingWorkoutImportTitle =>
      'Importer votre historique d’entraînement ?';

  @override
  String get onboardingWorkoutImportDescription =>
      'Importez votre historique depuis Hevy, Strong ou un fichier CSV. Vous pourrez vérifier un aperçu avant l’ajout.';

  @override
  String get onboardingWorkoutImportButton => 'Choisir un fichier d’export';

  @override
  String get onboardingWorkoutImportLater => 'Je le ferai plus tard';

  @override
  String get onboardingWorkoutImportPrivacy =>
      'Votre export est traité sur cet appareil. Si les statistiques pseudonymes sont activées, l’état de l’import peut être enregistré ; les détails de cet entraînement ne sont pas transmis.';

  @override
  String get workoutImportButton => 'Importer des données d\'entraînement';

  @override
  String workoutImportSuccess(Object count) {
    return '$count entraînements ont été importés avec succès !';
  }

  @override
  String get workoutImportFailed =>
      'L\'importation a échoué. Veuillez vérifier le fichier.';

  @override
  String get importUnitSelectionTitle => 'Unité d\'importation';

  @override
  String get importUnitSelectionDescription =>
      'Dans quelle unité les données du fichier sont-elles fournies ?';

  @override
  String get unitMetricLabel => 'Métrique (kg)';

  @override
  String get unitImperialLabel => 'Impérial (lbs)';

  @override
  String get excelExportButton => 'Export complet des données (.xlsx)';

  @override
  String get exportWorkoutHistory => 'Historique d\'entraînement';

  @override
  String get exportNutritionDiary => 'Journal nutritionnel';

  @override
  String get exportMeasurements => 'Mesures';

  @override
  String get startWorkout => 'Commencer l\'entraînement';

  @override
  String get addMeasurement => 'Ajouter une mesure';

  @override
  String get filterToday => 'Aujourd\'hui';

  @override
  String get filter7Days => '7 jours';

  @override
  String get filter30Days => '30 jours';

  @override
  String get filter30DaysShort => '30j';

  @override
  String get filter90DaysShort => '90j';

  @override
  String get filter180DaysShort => '180j';

  @override
  String get filter1DayShort => '1j';

  @override
  String get filter7DaysShort => '7j';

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
  String get filterAll => 'Tous';

  @override
  String get showLess => 'Afficher moins';

  @override
  String get showMoreDetails => 'Afficher plus de détails';

  @override
  String get deleteConfirmTitle => 'Confirmer la suppression';

  @override
  String get deleteConfirmContent =>
      'Voulez-vous vraiment supprimer cette entrée ?';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get save => 'Enregistrer';

  @override
  String get unsavedChangesTitle => 'Modifications non enregistrées';

  @override
  String get unsavedChangesContent =>
      'Vous avez des modifications non enregistrées. Voulez-vous les sauvegarder avant de partir ?';

  @override
  String get share => 'Partager';

  @override
  String get shareWorkout => 'Partager l\'entraînement';

  @override
  String get shareRoutine => 'Partager la routine';

  @override
  String get shareAsImage => 'Partager en tant qu\'image';

  @override
  String get shareAsText => 'Partager sous forme de texte';

  @override
  String get shareWebLink => 'Partager un lien web';

  @override
  String get shareFormattedText => 'Partager en texte formaté';

  @override
  String get sharePortableJson => 'Exporter en JSON / données';

  @override
  String get shareCopyJson => 'Copier le JSON';

  @override
  String get shareJsonCopied => 'JSON copié dans le presse-papiers';

  @override
  String get shareJsonFile => 'Partager le fichier JSON';

  @override
  String get shareImportFile => 'Importer un fichier JSON partagé';

  @override
  String get shareImportSectionTitle => 'Importer du contenu partagé';

  @override
  String get shareImportSectionDescription =>
      'Importez des routines, des programmes, des recettes ou des séances depuis un fichier JSON, ou collez du texte JSON, par exemple depuis une réponse d’IA. Vérifiez le contenu avant l’importation.';

  @override
  String get shareImportPasteButton => 'Coller du texte JSON';

  @override
  String get shareImportPasteTitle => 'Importer du texte JSON';

  @override
  String get shareImportPasteDescription =>
      'Collez ici le contenu JSON complet de Train Libre. Vous pourrez le vérifier avant de l’enregistrer.';

  @override
  String get shareImportPasteHint => 'Collez le JSON ici';

  @override
  String get shareImportReplaceWarning =>
      'Le contenu actuellement ouvert sera entièrement remplacé. Les séances déjà effectuées et les anciennes révisions du programme seront conservées.';

  @override
  String get shareImportAddWarning =>
      'Ce contenu sera importé comme nouvel élément. Les routines, programmes, recettes et séances existants resteront inchangés.';

  @override
  String get shareImportPreview => 'Importer un élément partagé';

  @override
  String get shareImportConfirm => 'Importer dans Train Libre';

  @override
  String get shareImportSuccess => 'Importation réussie';

  @override
  String get shareImportInvalid =>
      'Cet élément partagé n’a pas pu être importé.';

  @override
  String get shareImportRetry => 'Réessayer';

  @override
  String get sharePlanWeekly => 'Plan hebdomadaire';

  @override
  String get sharePlanSequence => 'Séquence d’entraînement';

  @override
  String get shareRestDay => 'Jour de repos';

  @override
  String get shareDay => 'Jour';

  @override
  String get shareDays => 'jours';

  @override
  String get sharePortions => 'Portions';

  @override
  String get shareIngredients => 'Ingrédients';

  @override
  String get shareRestSeconds => 'Repos (secondes)';

  @override
  String get shareTargetMuscles => 'Muscles ciblés';

  @override
  String get shareTotal => 'Total';

  @override
  String get sharedFromTrainLibre => 'Partagé depuis Train Libre';

  @override
  String get sharedWithTrainLibre => 'Partagé avec Train Libre';

  @override
  String get shareImageSummary => 'Résumé';

  @override
  String get shareImageExercises => 'Exercices';

  @override
  String get shareImageMuscleFocus => 'Concentration musculaire';

  @override
  String get shareImageMinimal => 'Minimal';

  @override
  String get volume => 'Volume';

  @override
  String moreExercises(int count) {
    return '+ $count exercices supplémentaires';
  }

  @override
  String shareSetNumber(int number) {
    return 'Définir $number';
  }

  @override
  String get repsShort => 'représentants';

  @override
  String get shareFailed => 'Le partage a échoué';

  @override
  String get workoutShareTitle => 'Entraînement';

  @override
  String get routineShareTitle => 'Routine';

  @override
  String get setTypeWarmup => 'Réchauffer';

  @override
  String get setTypeWork => 'Ensembles de travail';

  @override
  String get setTypeFailure => 'Échec';

  @override
  String get setTypeDropset => 'Ensemble de gouttes';

  @override
  String get setTypeSuperset => 'Surensemble';

  @override
  String get setTypeOther => 'Autre';

  @override
  String get setTypeWarmupSuffix => 'Réchauffer';

  @override
  String get setTypeFailureSuffix => 'Échec';

  @override
  String get setTypeDropsetSuffix => 'Ensemble de gouttes';

  @override
  String get setTypeSupersetSuffix => 'Surensemble';

  @override
  String get setTypeOtherSuffix => 'Autre';

  @override
  String warmupSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ensembles d\'echauffement $count',
      one: '1 kit d\'echauffement',
    );
    return '$_temp0';
  }

  @override
  String workSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ensembles de travaux $count',
      one: '1 ensemble de travail',
    );
    return '$_temp0';
  }

  @override
  String failureSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ensembles de defaillances $count',
      one: '1 jeu de pannes',
    );
    return '$_temp0';
  }

  @override
  String dropsetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ensembles de gouttes $count',
      one: '1 dropset',
    );
    return '$_temp0';
  }

  @override
  String supersetSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Surensembles $count',
      one: '1 surensemble',
    );
    return '$_temp0';
  }

  @override
  String otherSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres ensembles',
      one: '1 autre ensemble',
    );
    return '$_temp0';
  }

  @override
  String warmupCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count échauffement',
      one: '1 echauffement',
    );
    return '$_temp0';
  }

  @override
  String workCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count travail',
      one: '1 uvre',
    );
    return '$_temp0';
  }

  @override
  String failureCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Echec $count',
      one: '1 echec',
    );
    return '$_temp0';
  }

  @override
  String dropsetCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ensembles de gouttes $count',
      one: '1 dropset',
    );
    return '$_temp0';
  }

  @override
  String supersetCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Surensembles $count',
      one: '1 surensemble',
    );
    return '$_temp0';
  }

  @override
  String otherCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autre',
      one: '1 autre',
    );
    return '$_temp0';
  }

  @override
  String get shareExercisesLabel => 'exercices';

  @override
  String get shareSetsLabel => 'ensembles';

  @override
  String get shareSetLabel => 'ensemble';

  @override
  String get tabBaseFoods => 'Aliments de base';

  @override
  String get baseFoodsEmptyState =>
      'Cette section sera bientôt remplie d\'une liste organisée d\'aliments de base comme des fruits, des légumes et plus encore.';

  @override
  String get noBrand => 'Aucune marque';

  @override
  String get unknown => 'Inconnu';

  @override
  String backupFileSubject(String timestamp) {
    return 'Sauvegarde de l\'application Train Libre - $timestamp';
  }

  @override
  String foodItemSubtitle(String brand, int calories) {
    return '$brand - $calories kcal / 100g';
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
  String get exerciseCatalogTitle => 'Catalogue d\'exercices';

  @override
  String get filterByMuscle => 'Filtrer par groupe musculaire';

  @override
  String get noExercisesFound => 'Aucun exercice trouvé.';

  @override
  String get noDescriptionAvailable => 'Aucune description disponible.';

  @override
  String get filterByCategory => 'Filtrer par catégorie';

  @override
  String get edit => 'Modifier';

  @override
  String get repsLabelShort => 'représentants';

  @override
  String get titleNewRoutine => 'Nouvelle routine';

  @override
  String get titleEditRoutine => 'Modifier la routine';

  @override
  String get editRoutine => 'Modifier la routine';

  @override
  String get validatorPleaseEnterRoutineName =>
      'Veuillez saisir un nom pour la routine.';

  @override
  String get snackbarRoutineCreated =>
      'Routine créée. Ajoutez maintenant quelques exercices.';

  @override
  String get snackbarRoutineSaved => 'Routine enregistrée.';

  @override
  String get saveAsRoutineButton => 'Enregistrer comme routine';

  @override
  String get saveAsRoutineTitle => 'Enregistrer comme routine';

  @override
  String get saveAsRoutinePrompt =>
      'Veuillez saisir un nom pour la nouvelle routine :';

  @override
  String get saveAsRoutineSuccess => 'Routine créée !';

  @override
  String get snackbarRoutineSavedAction => 'Voir';

  @override
  String get formFieldRoutineName => 'Nom de la routine';

  @override
  String get emptyStateAddFirstExercise => 'Ajoutez votre premier exercice.';

  @override
  String setCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ensembles $count',
      one: '1 ensemble',
    );
    return '$_temp0';
  }

  @override
  String get fabAddExercise => 'Ajouter un exercice';

  @override
  String get drawerExerciseCatalog => 'Catalogue d\'exercices';

  @override
  String get lastWorkoutTitle => 'Dernier entraînement';

  @override
  String get repeatButton => 'Répéter';

  @override
  String get weightHistoryTitle => 'Historique du poids';

  @override
  String get hideSummary => 'Masquer le résumé';

  @override
  String get showSummary => 'Afficher le résumé';

  @override
  String get exerciseDataAttribution => 'Données d\'exercice d\'OpenExerciseDB';

  @override
  String get exerciseDataLicense => 'Licence des données d\'exercice';

  @override
  String get exerciseDataUpstream => 'Dérivé en partie de wger';

  @override
  String get duplicate => 'Double';

  @override
  String deleteRoutineConfirmContent(String routineName) {
    return 'Êtes-vous sûr de vouloir supprimer définitivement la routine « $routineName » ?';
  }

  @override
  String get editPauseTimeTitle => 'Modifier la durée de la pause';

  @override
  String get pauseInSeconds => 'Pause en secondes';

  @override
  String get editPauseTime => 'Modifier la pause';

  @override
  String pauseDuration(int seconds) {
    return '$seconds seconde pause';
  }

  @override
  String maxPauseDuration(int seconds) {
    return 'Pause jusqu\'à $seconds s';
  }

  @override
  String get deleteWorkoutConfirmContent =>
      'Êtes-vous sûr de vouloir supprimer définitivement ce journal d\'entraînement ?';

  @override
  String get removeExercise => 'Supprimer l\'exercice';

  @override
  String get deleteExerciseConfirmTitle => 'Supprimer l\'exercice ?';

  @override
  String deleteExerciseConfirmContent(String exerciseName) {
    return 'Êtes-vous sûr de vouloir supprimer « $exerciseName » de cette routine ?';
  }

  @override
  String get doneButtonLabel => 'Fait';

  @override
  String get setRestTimeButton => 'Définir le temps de repos';

  @override
  String get deleteExerciseButton => 'Supprimer l\'exercice';

  @override
  String get deleteCustomExerciseTitle => 'Supprimer l\'exercice personnalisé';

  @override
  String deleteCustomExerciseBody(String name) {
    return '« $name » sera supprimé définitivement. Cette action est irréversible.';
  }

  @override
  String get deleteCustomExerciseWithLogsWarning =>
      'Cet exercice apparaît dans votre historique d\'entraînements. Vos entrées de journal seront conservées, mais le lien vers l\'exercice sera supprimé.';

  @override
  String get deleteCustomExerciseWithRoutinesWarning =>
      'Cet exercice est utilisé dans une ou plusieurs routines. Il sera supprimé de ces routines.';

  @override
  String get deleteCustomExerciseSuccess => 'Exercice supprimé.';

  @override
  String get restOverLabel => 'La pause est terminée';

  @override
  String get workoutRunningLabel => 'L’entraînement est actif…';

  @override
  String get continueButton => 'Continuer';

  @override
  String get discardButton => 'Jeter';

  @override
  String get workoutStatsTitle => 'Formation (7 jours)';

  @override
  String get workoutsLabel => 'Entraînements';

  @override
  String get durationLabel => 'Durée';

  @override
  String get clearDuration => 'Effacer la durée';

  @override
  String get volumeLabel => 'Volume';

  @override
  String get setsLabel => 'Ensembles';

  @override
  String get muscleSplitLabel => 'Division musculaire';

  @override
  String get snackbar_could_not_open_open_link =>
      'Impossible d\'ouvrir le lien';

  @override
  String get chart_no_data_for_period =>
      'Aucune donnée graphique pour cette période';

  @override
  String get amount_in_milliliters => 'Quantité';

  @override
  String get amount_in_grams => 'Quantité en grammes';

  @override
  String get meal_label => 'Repas';

  @override
  String get add_to_water_intake => 'Ajouter à la prise d\'eau';

  @override
  String get create_exercise_screen_title => 'Créer un exercice personnalisé';

  @override
  String get exercise_name_label => 'Nom de l\'exercice';

  @override
  String get category_label => 'Catégorie';

  @override
  String get description_optional_label => 'Description (facultatif)';

  @override
  String get primary_muscles_label => 'Muscles primaires';

  @override
  String get primary_muscles_hint => 'par ex. Poitrine, Triceps';

  @override
  String get secondary_muscles_label => 'Muscles secondaires (facultatif)';

  @override
  String get secondary_muscles_hint => 'par ex. Épaules';

  @override
  String get fluidNameLabel => 'Nom';

  @override
  String get sugarPer100mlLabel => 'Sucre (g/100ml)';

  @override
  String get set_type_normal => 'Normale';

  @override
  String get set_type_warmup => 'Réchauffer';

  @override
  String get set_type_failure => 'Échec';

  @override
  String get set_type_dropset => 'Ensemble de gouttes';

  @override
  String get set_type_info => 'Infos et explications';

  @override
  String get set_type_normal_help =>
      'Une série de travail normale. Après l\'échauffement, la première est généralement votre série lourde de référence ; elle compte pour la progression.';

  @override
  String get set_type_warmup_help =>
      'Échauffez-vous en augmentant progressivement la charge. Ne compte pas pour la progression.';

  @override
  String get set_type_failure_help =>
      'Une série de travail jusqu\'à ce qu\'aucune répétition propre ne soit possible. Compte pour la progression.';

  @override
  String get set_type_dropset_help =>
      'Réduisez la charge juste après une série de travail et continuez. Ne compte pas pour la progression.';

  @override
  String get set_reps_hint => '8-12';

  @override
  String get data_export_button => 'Exporter';

  @override
  String get data_import_button => 'Importer';

  @override
  String get snackbar_button_ok => 'D\'ACCORD';

  @override
  String get measurement_session_detail_view =>
      'Vue détaillée de la session de mesure';

  @override
  String get unit_grams => 'g';

  @override
  String get unit_kcal => 'kilocalories';

  @override
  String get delete_profile_picture_button => 'Supprimer la photo de profil';

  @override
  String get attribution_title => 'Attribution';

  @override
  String get add_liquid_title => 'Ajouter une boisson';

  @override
  String get add_button => 'Ajouter';

  @override
  String get discard_button => 'Jeter';

  @override
  String get continue_workout_button => 'Continuer';

  @override
  String get minimizeWorkoutButton => 'Réduire';

  @override
  String get soon_available_snackbar => 'Cet écran sera bientôt disponible';

  @override
  String get start_button => 'Commencer';

  @override
  String get today_overview_text => 'EN UN COUP D\'ŒIL';

  @override
  String get quick_add_text => 'AJOUT RAPIDE';

  @override
  String get scann_barcode_capslock => 'Scanner le code-barres';

  @override
  String get protocol_today_capslock => 'PROTOCOLE';

  @override
  String get my_plans_capslock => 'MES PROJETS';

  @override
  String get overview_capslock => 'APERÇU';

  @override
  String get manage_all_plans => 'Gérer tous les forfaits';

  @override
  String get workoutSectionStart => 'Commencer';

  @override
  String get workoutSectionMyPlans => 'Mes projets';

  @override
  String get emptyStateWorkoutRoutinesCallout =>
      'Créez votre première routine pour suivre vos entraînements en salle de manière structurée.';

  @override
  String get workoutSectionHistoryLibrary => 'Histoire et bibliothèque';

  @override
  String get workoutAllRoutines => 'Toutes les routines';

  @override
  String get workoutEntryWorkouts => 'Entraînements';

  @override
  String get free_training => 'formation gratuite';

  @override
  String get my_consistency => 'MA COHÉRENCE';

  @override
  String get calendar_currently_not_available =>
      'La vue du calendrier sera bientôt disponible.';

  @override
  String get datePickerCalendar => 'Vue calendrier';

  @override
  String get datePickerWheel => 'Vue roulette';

  @override
  String get in_depth_analysis => 'ANALYSE APPROFONDIE';

  @override
  String get body_measurements => 'Mesures du corps';

  @override
  String get measurements_description =>
      'Analysez le poids, le pourcentage de graisse corporelle et la circonférence.';

  @override
  String get nutrition_description =>
      'Évaluez les macros, les calories et les tendances.';

  @override
  String get training_analysis => 'Analyse de la formation';

  @override
  String get training_analysis_description =>
      'Suivez le volume, la force et la progression.';

  @override
  String get load_dots => 'chargement...';

  @override
  String get profile_capslock => 'PROFIL';

  @override
  String get settings_capslock => 'PARAMÈTRES';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsUpdateFoodDatabase => 'Mettre à jour les bases de données';

  @override
  String get settingsUpdateFoodDatabaseSubtitle =>
      'Vérifier manuellement les mises à jour des bases de données d\'aliments et d\'exercices.';

  @override
  String get settingsUpdateFoodDatabaseSuccess =>
      'Bases de données mises à jour avec succès.';

  @override
  String settingsUpdateFoodDatabaseError(String error) {
    return 'Erreur lors de la mise à jour des bases de données : $error';
  }

  @override
  String get settingsGuidedTourSectionTitle => 'Visite guidée';

  @override
  String get settingsRestartAppTourTitle =>
      'Redémarrer la visite guidée de l\'application';

  @override
  String get settingsRestartAppTourSubtitle =>
      'Exécutez à nouveau la courte procédure pas à pas dans l’application.';

  @override
  String get my_goals => 'Mes objectifs';

  @override
  String get my_goals_description =>
      'Ajustez les calories, les macros et l\'eau.';

  @override
  String get backup_and_import => 'Sauvegarde et importation de données';

  @override
  String get backup_and_import_description =>
      'Créez des sauvegardes, restaurez et importez des données.';

  @override
  String get feedbackReportSettingsSectionTitle => 'Soutien';

  @override
  String get feedbackReportSettingsEntryTitle => 'Envoyer des commentaires';

  @override
  String get feedbackReportSettingsEntrySubtitle =>
      'Créez un rapport de diagnostic local et choisissez comment le partager.';

  @override
  String get about_and_legal_capslock => 'À PROPOS ET LÉGAL';

  @override
  String get feedbackReportScreenTitle => 'Rapport de rétroaction';

  @override
  String get feedbackReportPrivacyTitle => 'La confidentialité avant tout';

  @override
  String get feedbackReportPrivacyBody =>
      'Ce rapport est généré localement sur votre appareil. Rien n\'est envoyé automatiquement. Seul ce que vous voyez dans l\'aperçu est inclus lorsque vous choisissez de copier, enregistrer, partager ou envoyer par courrier électronique. L\'e-mail ouvre un brouillon à feedback@schotte.me afin que vous puissiez le consulter, le modifier ou l\'annuler avant de l\'envoyer.';

  @override
  String get feedbackReportOptionalNoteTitle => 'Remarque facultative';

  @override
  String get feedbackReportOptionalNoteLabel => 'Votre note (facultatif)';

  @override
  String get feedbackReportOptionalNoteHint =>
      'Décrivez ce qui s\'est passé, le comportement attendu et les étapes à suivre pour reproduire.';

  @override
  String get feedbackReportIncludeSectionTitle => 'Inclure dans le rapport';

  @override
  String get feedbackReportIncludeAdaptiveNutrition =>
      'Diagnostic nutritionnel adaptatif';

  @override
  String get feedbackReportIncludeBackupRestore =>
      'Diagnostic de sauvegarde/restauration';

  @override
  String get feedbackReportIncludePerformance =>
      'Journal de performance (temps d\'image)';

  @override
  String get settingsPerformanceLogTitle => 'Journal de performance';

  @override
  String get settingsPerformanceLogSubtitle =>
      'Indique sur quels écrans des images sont perdues';

  @override
  String get performanceLogIntro =>
      'Enregistre la fréquence d\'affichage et les saccades directement sur cet appareil. Fonctionne en arrière-plan et ne quitte l\'appareil que si vous partagez le journal.';

  @override
  String get performanceLogDeviceLabel => 'Appareil';

  @override
  String get performanceLogDisplayLabel => 'Affichage';

  @override
  String get performanceLogFramesLabel => 'Images';

  @override
  String get performanceLogJankLabel => 'Saccades';

  @override
  String get performanceLogStallsLabel => 'Blocages';

  @override
  String get performanceLogCopyButton => 'Copier';

  @override
  String get performanceLogShareButton => 'Partager';

  @override
  String get performanceLogCopiedSnack => 'Journal de performance copié.';

  @override
  String get performanceLogScreensSection => 'Écrans';

  @override
  String get performanceLogEmpty => 'Aucune image enregistrée pour l\'instant.';

  @override
  String get performanceLogStallsSection => 'Blocages (thread UI bloqué)';

  @override
  String get performanceLogStartupSection => 'Démarrage et reprise';

  @override
  String get performanceLogStartupEmpty =>
      'Aucun démarrage mesuré pour l\'instant.';

  @override
  String get performanceLogStartupCold => 'Démarrage à froid';

  @override
  String get performanceLogStartupResume => 'Reprise';

  @override
  String get performanceLogStartupUnattributed => 'Framework et premier rendu';

  @override
  String get performanceLogSevereLabel => 'graves';

  @override
  String get performanceLogPauseTitle => 'Suspendre la mesure';

  @override
  String get performanceLogResetTitle => 'Réinitialiser les mesures';

  @override
  String get performanceLogResetDialogBody =>
      'Toutes les statistiques d\'images et les blocages enregistrés seront supprimés. La mesure repartira de zéro.';

  @override
  String get performanceLogResetConfirm => 'Réinitialiser';

  @override
  String get performanceLogResetDoneSnack => 'Mesures réinitialisées.';

  @override
  String get feedbackReportIncludeUserNote => 'Remarque utilisateur';

  @override
  String get feedbackReportGeneratePreview => 'Afficher l’aperçu';

  @override
  String get feedbackReportHidePreview => 'Masquer l’aperçu';

  @override
  String get feedbackReportPreviewTitle => 'Aperçu';

  @override
  String get feedbackReportActionCopy => 'Copie';

  @override
  String get feedbackReportActionSave => 'Sauvegarder';

  @override
  String get feedbackReportActionShare => 'Partager';

  @override
  String get feedbackReportActionEmail => 'E-mail';

  @override
  String get feedbackReportCopied => 'Rapport copié dans le presse-papiers.';

  @override
  String get feedbackReportSavedToTemporaryFile =>
      'Enregistré dans un fichier de rapport temporaire.';

  @override
  String get feedbackReportShareCompleted => 'Feuille de partage ouverte.';

  @override
  String get feedbackReportShareCanceled => 'Partage annulé.';

  @override
  String get feedbackReportEmailOpenFailed =>
      'Impossible d\'ouvrir l\'application de messagerie.';

  @override
  String get feedbackReportEmailSubject =>
      'Rapport de retour d\'information sur Train Libre';

  @override
  String get feedbackReportReportTitle =>
      'Rapport de rétroaction sur Train Libre';

  @override
  String get feedbackReportReportGeneratedAt => 'Généré';

  @override
  String get feedbackReportReportAppVersion => 'Version de l\'application';

  @override
  String get feedbackReportReportBuildNumber => 'Numéro de build';

  @override
  String get feedbackReportReportPlatform => 'Plate-forme';

  @override
  String get feedbackReportReportOsVersion =>
      'Version du système d\'exploitation';

  @override
  String get feedbackReportUnavailable => 'indisponible';

  @override
  String get feedbackReportSectionUserNote => 'Remarque utilisateur';

  @override
  String get feedbackReportSectionAdaptiveNutrition =>
      'Diagnostic nutritionnel adaptatif';

  @override
  String get feedbackReportSectionBackupRestore =>
      'Diagnostic de sauvegarde/restauration';

  @override
  String get attribution_and_license => 'Attribution et licences';

  @override
  String get data_from_off_and_wger => 'Données d’Open Food Facts et wger.';

  @override
  String get app_version => 'Version de l\'application';

  @override
  String get all_measurements => 'TOUTES LES MESURES';

  @override
  String get all_measurements_no_cap => 'Toutes les mesures';

  @override
  String get date_and_time_of_measurement => 'Date et heure de la mesure';

  @override
  String get onbWelcomeTitle => 'Bienvenue chez Train Libre';

  @override
  String get onbWelcomeBody =>
      'Commençons par fixer des objectifs personnels pour guider l’entraînement et la nutrition.';

  @override
  String get onbTrackTitle => 'Suivez tout';

  @override
  String get onbTrackBody =>
      'Enregistrez la nutrition, les entraînements et les mesures, le tout au même endroit.';

  @override
  String get onbPrivacyTitle => 'Hors ligne et confidentialité';

  @override
  String get onbPrivacyBody =>
      'Train Libre stocke principalement les données sur l’appareil. Des fonctions facultatives peuvent les transmettre ou les copier ailleurs.';

  @override
  String get onbFinishTitle => 'Tout est prêt';

  @override
  String get onbFinishBody =>
      'Vous êtes prêt à explorer l\'application. Vous pouvez ajuster les paramètres à tout moment.';

  @override
  String get onbFinishCta => 'Allons-y!';

  @override
  String get onbShowTutorialAgain => 'Afficher à nouveau l\'intégration';

  @override
  String get appTourOfferTitle => 'Faire une visite rapide de l\'application ?';

  @override
  String get appTourOfferBody =>
      'Obtenez une brève présentation des principaux domaines de l’application. Vous pouvez ignorer maintenant et redémarrer plus tard dans Paramètres.';

  @override
  String get appTourOfferStart => 'Commencer la visite';

  @override
  String get appTourOfferSkip => 'Peut-être plus tard';

  @override
  String get appTourSkip => 'Sauter';

  @override
  String get appTourNext => 'Suivant';

  @override
  String get appTourDone => 'Fait';

  @override
  String get appTourStepNavigationTitle => 'Navigation principale';

  @override
  String get appTourStepNavigationBody =>
      'Utilisez les onglets du bas pour vous déplacer entre Journal, Entraînement, Statistiques et Nutrition.';

  @override
  String get appTourStepQuickActionsTitle => 'Actions rapides';

  @override
  String get appTourStepQuickActionsBody =>
      'Appuyez sur le bouton plus pour ajouter rapidement de la nourriture, des liquides, des mesures, des séances d\'entraînement et bien plus encore.';

  @override
  String get appTourStepDiaryTitle => 'Agenda';

  @override
  String get appTourStepDiaryBody =>
      'Le journal est votre aperçu quotidien. Suivez vos repas, votre hydratation, vos suppléments et votre journée en un coup d\'œil.';

  @override
  String get appTourStepWorkoutTitle => 'Entraînement';

  @override
  String get appTourStepWorkoutBody =>
      'L\'entraînement est l\'endroit où vous démarrez des séances, gérez des routines et consultez votre historique d\'entraînement.';

  @override
  String get appTourStepNutritionTitle => 'Nutrition';

  @override
  String get appTourStepNutritionBody =>
      'La nutrition vous aide à planifier vos repas, à revoir vos objectifs et à accéder à des outils tels que des modèles de repas.';

  @override
  String get appTourStepStatisticsTitle => 'Statistiques';

  @override
  String get appTourStepStatisticsBody =>
      'Les statistiques montrent les tendances et les progrès afin que vous puissiez comprendre comment vos données évoluent au fil du temps.';

  @override
  String get appTourRestartTitle => 'Voir la visite guidée';

  @override
  String get appTourRestartSubtitle =>
      'Revoir l\'introduction et les fonctionnalités clés';

  @override
  String get onbSetGoalsCta => 'Fixer des objectifs';

  @override
  String get onbHeaderTitle => 'Tutoriel';

  @override
  String get onbHeaderSkip => 'Sauter';

  @override
  String get onbBack => 'Dos';

  @override
  String get onbNext => 'Suivant';

  @override
  String get onbGuideTitle => 'Comment fonctionne ce tutoriel';

  @override
  String get onbGuideBody =>
      'Faites glisser votre doigt entre les diapositives ou utilisez Suivant. Appuyez sur les boutons de chaque diapositive pour essayer les fonctionnalités. Vous pouvez terminer à tout moment avec Skip.';

  @override
  String get onbCtaOpenNutrition => 'Alimentation ouverte';

  @override
  String get onbCtaLearnMore => 'Apprendre encore plus';

  @override
  String get onbBadgeDone => 'Fait';

  @override
  String get onbTipSetGoals => 'Astuce : ajustez d\'abord les cibles';

  @override
  String get onbTipAddEntry => 'Astuce : ajoutez une entrée aujourd\'hui';

  @override
  String get onbTipLocalControl =>
      'Vous contrôlez toutes les données localement';

  @override
  String get onbTrackHowBody =>
      'Comment enregistrer la nutrition :\n• Ouvrez l\'onglet Aliments.\n• Appuyez sur le bouton +.\n• Recherchez des produits ou scannez un code-barres.\n• Ajustez la portion et le temps.\n• Enregistrez dans votre agenda.';

  @override
  String get onbMeasureTitle => 'Suivre les mesures';

  @override
  String get onbMeasureBody =>
      'Comment ajouter des mesures :\n• Ouvrez l\'onglet Statistiques.\n• Appuyez sur le bouton +.\n• Choisissez une mesure (par exemple, poids, taille, graisse corporelle).\n• Entrez la valeur et l\'heure.\n• Enregistrez dans votre historique.';

  @override
  String get onbTipMeasureToday =>
      'Astuce : ajoutez le poids du jour pour commencer votre graphique';

  @override
  String get onbTrainTitle => 'Entraînez-vous avec des routines';

  @override
  String get onbTrainBody =>
      'Créez une routine et démarrez un entraînement :\n• Ouvrez l\'onglet Train.\n• Appuyez sur Créer une routine pour ajouter des exercices et des séries.\n• Sauvegardez la routine.\n• Appuyez sur Démarrer pour commencer ou utilisez « Démarrer un entraînement vide ».';

  @override
  String get onbTipStartWorkout =>
      'Astuce : démarrez un entraînement vide pour enregistrer une séance rapide';

  @override
  String get unitsSection => 'Unités';

  @override
  String get weightUnit => 'Unités de poids';

  @override
  String get lengthUnit => 'unité de longueur';

  @override
  String get comingSoon => 'À venir';

  @override
  String get noFavorites => 'Aucun favori';

  @override
  String get nothingTrackedYet => 'Rien de suivi pour l\'instant';

  @override
  String snackbarBarcodeNotFound(String barcode) {
    return 'Aucun produit trouvé pour le code-barres \"$barcode\".';
  }

  @override
  String get categoryHint => 'par ex. Poitrine, Dos, Jambes...';

  @override
  String get validatorPleaseEnterCategory => 'Veuillez entrer une catégorie.';

  @override
  String get dialogEnterPasswordImport =>
      'Entrez le mot de passe pour importer la sauvegarde';

  @override
  String get dataManagementBackupTitle => 'Sauvegarde des données Train Libre';

  @override
  String get dataManagementBackupDescription =>
      'Sauvegardez ou restaurez vos données Train Libre et leurs aperçus. Les photos originales restent sur cet appareil.';

  @override
  String get exportEncrypted => 'Exporter crypté';

  @override
  String get dialogPasswordForExport =>
      'Mot de passe pour l\'exportation cryptée';

  @override
  String get snackbarEncryptedBackupShared => 'Sauvegarde cryptée partagée.';

  @override
  String get exportFailed => 'L\'exportation a échoué.';

  @override
  String get csvExportTitle => 'Exportation de données';

  @override
  String get csvExportDescription =>
      'Exportez des données sélectionnées en fichiers CSV, ou toutes vos données personnelles tabulaires dans un classeur Excel. Utilisez une sauvegarde pour restaurer vos données.';

  @override
  String get snackbarSharingNutrition => 'Partager le journal nutritionnel...';

  @override
  String get snackbarExportFailedNoEntries =>
      'L\'exportation a échoué. Il n\'y a peut-être pas encore d\'entrées.';

  @override
  String get snackbarSharingMeasurements => 'Partage des mesures...';

  @override
  String get snackbarSharingWorkouts =>
      'Partager l\'historique des entraînements...';

  @override
  String get mapExercisesTitle => 'Exercices de cartes';

  @override
  String get mapExercisesDescription =>
      'Mappez les noms inconnus des journaux vers les exercices wger.';

  @override
  String get mapExercisesButton => 'Commencer la cartographie';

  @override
  String get autoBackupTitle => 'Sauvegardes automatiques';

  @override
  String get autoBackupDescription =>
      'Enregistre périodiquement une sauvegarde dans le dossier. Dossier actuel :';

  @override
  String get autoBackupDefaultFolder =>
      'Documents d\'application/sauvegardes (par défaut)';

  @override
  String get autoBackupChooseFolder => 'Choisir un dossier';

  @override
  String get autoBackupCopyPath => 'Copier le chemin';

  @override
  String get autoBackupRunNow => 'Vérifier & exécuter la sauvegarde auto';

  @override
  String get icloudAutoBackupTitle => 'Sauvegarde Auto iCloud';

  @override
  String get icloudAutoBackupDescription =>
      'Synchronise automatiquement votre base de données sur iCloud Drive lorsque l\'application est en arrière-plan. Vos données peuvent être restaurées sur un nouvel appareil ou après une réinstallation.';

  @override
  String get icloudBackupNow => 'Sauvegarder sur iCloud maintenant';

  @override
  String get icloudBackupUploading => 'Téléchargement…';

  @override
  String get icloudBackupSuccess => 'Sauvegarde téléchargée avec succès.';

  @override
  String get icloudBackupFailed =>
      'Échec de la sauvegarde. Vérifiez votre connexion iCloud.';

  @override
  String get autoBackupRequestAccessSubtitle =>
      'Pour sauvegarder automatiquement vos données, Train Libre a besoin d\'accéder à un dossier que vous choisissez. Vos sauvegardes y seront stockées.';

  @override
  String get snackbarAutoBackupSuccess => 'Sauvegarde automatique terminée.';

  @override
  String get snackbarAutoBackupFailed =>
      'La sauvegarde automatique a échoué ou a été annulée.';

  @override
  String get localDataDeletionCardTitle => 'Données d\'application locale';

  @override
  String get localDataDeletionCardDescription =>
      'Supprimer les entrées, pièces jointes, réglages et rappels sur cet appareil.';

  @override
  String get deleteAllLocalAppData =>
      'Supprimer toutes les données de l\'application locale';

  @override
  String get localDataDeletionConfirmTitle =>
      'Supprimer toutes les données de l\'application locale ?';

  @override
  String get localDataDeletionConfirmBody =>
      'Vos entrées locales, photos, pièces jointes, réglages et clés API enregistrées seront définitivement supprimés. Les rappels seront annulés. Les sauvegardes, les fichiers exportés et les données des plateformes de santé ou d’autres fournisseurs seront conservés.';

  @override
  String get localDataDeletionTypeDeleteLabel => 'Tapez SUPPR pour confirmer';

  @override
  String get localDataDeletionSuccessTitle => 'Données locales supprimées';

  @override
  String get localDataDeletionSuccessBody =>
      'Train Libre reviendra à son état de configuration initial.';

  @override
  String get localDataDeletionFailed =>
      'Les données locales n\'ont pas pu être supprimées. Veuillez réessayer.';

  @override
  String get noUnknownExercisesFound => 'Aucun exercice inconnu trouvé';

  @override
  String snackbarAutoBackupFolderSet(String path) {
    return 'Ensemble de dossiers de sauvegarde automatique :\n$path';
  }

  @override
  String get snackbarPathCopied => 'Chemin copié';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get involvedMuscles => 'Muscles impliqués';

  @override
  String get primaryLabel => 'Primaire:';

  @override
  String get secondaryLabel => 'Secondaire:';

  @override
  String get noMusclesSpecified => 'Aucun muscle spécifié.';

  @override
  String get frontLabel => 'Devant';

  @override
  String get backLabel => 'Dos';

  @override
  String get noSelection => 'Aucune sélection';

  @override
  String get selectButton => 'Sélectionner';

  @override
  String get applyingChanges => 'Application des modifications...';

  @override
  String get applyMapping => 'Appliquer le mappage';

  @override
  String get mappingSuggestions => 'Suggestions';

  @override
  String get mappingSuggestionsEmpty => 'Aucun exercice correspondant trouvé';

  @override
  String get personalData => 'Données personnelles';

  @override
  String get personalDataCL => 'DONNÉES PERSONNELLES';

  @override
  String get macroDistribution => 'Distribution des macronutriments';

  @override
  String get dialogFinishWorkoutBody =>
      'Êtes-vous sûr de vouloir terminer cet entraînement ?';

  @override
  String get attributionText =>
      'Cette application utilise des données provenant de sources externes :\n\n● Données d\'exercice d\'OpenExerciseDB (github.com/rfivesix/OpenExerciseDB), sous licence CC BY-SA 4.0, dérivées en partie du projet wger (wger.de).\n\n● Base de données alimentaire d\'Open Food Facts (openfoodfacts.org), disponible sous licence Open Database (ODbL).\n\n● Données nutritionnelles des aliments de base du Bundeslebensmittelschlüssel (BLS) 4.0, publié par le Max Rubner-Institut, DOI 10.25826/Data20251217-134202-0, sous licence CC BY 4.0. Train Libre ajoute des traductions, des alias de recherche et des catégories.';

  @override
  String get errorRoutineNotFound => 'Routine introuvable';

  @override
  String get workoutHistoryEmptyTitle => 'Votre historique est vide';

  @override
  String get workoutSummaryTitle => 'Entraînement terminé';

  @override
  String get workoutSummaryExerciseOverview => 'Aperçu de l\'exercice';

  @override
  String get nutritionDiary => 'Agenda';

  @override
  String get detailedNutrientGoals => 'Nutriments détaillés';

  @override
  String get detailedNutrientGoalsCL => 'NUTRIMENTS DÉTAILLÉS';

  @override
  String get supplementTrackerTitle => 'Suivi des suppléments';

  @override
  String get supplementTrackerDescription =>
      'Suivez les objectifs, les limites et les apports.';

  @override
  String get createSupplementTitle => 'Créer un supplément';

  @override
  String get supplementNameLabel => 'Nom du supplément';

  @override
  String get defaultDoseLabel => 'Dose par défaut';

  @override
  String get unitLabel => 'Unité';

  @override
  String get dailyGoalLabel => 'Objectif quotidien (facultatif)';

  @override
  String get dailyLimitLabel => 'Limite quotidienne (facultatif)';

  @override
  String get dailyProgressTitle => 'Progrès quotidien';

  @override
  String get todaysLogTitle => 'Journal du jour';

  @override
  String get logIntakeTitle => 'Entrée de journal';

  @override
  String get emptySupplementGoals =>
      'Fixez des objectifs ou des limites pour les suppléments pour voir vos progrès ici.';

  @override
  String get emptySupplementLogs =>
      'Aucune prise enregistrée pour aujourd\'hui pour l\'instant.';

  @override
  String get doseLabel => 'Dose';

  @override
  String get settingsDescription => 'Thème, unités, données et plus';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Lumière';

  @override
  String get themeDark => 'Sombre';

  @override
  String get caffeinePrompt => 'Caféine (facultatif)';

  @override
  String get caffeineUnit => 'mg pour 100 ml';

  @override
  String get profile => 'Profil';

  @override
  String get measurementWeightCapslock => 'POIDS CORPOREL';

  @override
  String get diary => 'Agenda';

  @override
  String get analysis => 'Analyse';

  @override
  String get yesterday => 'Hier';

  @override
  String get dayBeforeYesterday => 'Il y a deux jours';

  @override
  String get statistics => 'Statistiques';

  @override
  String get workout => 'Entraînement';

  @override
  String get addFoodTitle => 'ajouter de la nourriture';

  @override
  String get nutritionExplorerTitle => 'Explorateur de nutrition';

  @override
  String get myMeals => 'Mes recettes';

  @override
  String get myMealsCL => 'MES RECETTES';

  @override
  String get nutritionSectionTodayInFocus => 'Aujourd’hui à l’honneur';

  @override
  String get nutritionSectionMyMeals => 'Mes recettes';

  @override
  String get emptyStateNutritionRecipesCallout =>
      'Créez votre première recette pour enregistrer rapidement vos repas fréquents.';

  @override
  String get nutritionSectionToolsAndLibrary => 'Outils et bibliothèque';

  @override
  String get supplement_caffeine => 'Caféine';

  @override
  String get supplement_creatine_monohydrate => 'Créatine Monohydrate';

  @override
  String get manageSupplementsTitle => 'Gérer les suppléments';

  @override
  String get deleted => 'supprimé';

  @override
  String get operationNotAllowed => 'Cette opération n\'est pas autorisée';

  @override
  String get emptySupplements => 'Aucun supplément disponible';

  @override
  String get undo => 'Défaire';

  @override
  String get deleteSupplementConfirm =>
      'Êtes-vous sûr de vouloir supprimer ce supplément ? Toutes les données historiques seront perdues.\n\nAstuce : Vous pouvez simplement supprimer le suivi en modifiant le supplément à la place.';

  @override
  String get editSupplementLogTitle => 'Modifier l\'entrée';

  @override
  String get deleteSupplementLogConfirm =>
      'Voulez-vous vraiment supprimer cette entrée ?';

  @override
  String get fieldRequired => 'Requis';

  @override
  String get unitNotSupported => 'Unité non prise en charge.';

  @override
  String get caffeineUnitLocked => 'Pour la caféine l’unité est fixe : mg.';

  @override
  String get caffeineMustBeMg => 'La caféine doit être enregistrée en mg.';

  @override
  String get tabCatalogSearch => 'Catalogue';

  @override
  String get tabMeals => 'Recettes';

  @override
  String get emptyCategory => 'Aucune entrée';

  @override
  String get searchSectionBase => 'Aliments de base';

  @override
  String get searchSectionOther => 'Autres résultats';

  @override
  String get mealsComingSoonTitle => 'Recettes (à venir)';

  @override
  String get mealsComingSoonBody =>
      'Bientôt, vous pourrez créer vos propres recettes à partir de plusieurs aliments.';

  @override
  String get mealsEmptyTitle => 'Aucun modèle de recette enregistré';

  @override
  String get mealsEmptyBody =>
      'Créez des recettes pour enregistrer rapidement plusieurs aliments à la fois.';

  @override
  String get mealsEmptyBodyWithShortcut =>
      'Dans le journal, utilisez l\'option « Enregistrer comme recette » sous votre petit-déjeuner ou votre dîner pour enregistrer les combinaisons alimentaires courantes comme modèle rapide.';

  @override
  String get mealsCreateManually => 'Créer une recette manuellement';

  @override
  String get saveMealTemplateShortcut => 'Enregistrer comme recette';

  @override
  String get mealsCreate => 'Créer une recette';

  @override
  String get mealsEdit => 'Modifier la recette';

  @override
  String get mealsDelete => 'Supprimer la recette';

  @override
  String get mealsAddToDiary => 'Ajouter de la nourriture';

  @override
  String get mealNameLabel => 'Nom de la recette';

  @override
  String get mealNotesLabel => 'Remarques';

  @override
  String get mealIngredientsTitle => 'Ingrédients';

  @override
  String get mealAddIngredient => 'Ajouter un ingrédient';

  @override
  String get mealIngredientAmountLabel => 'Montant';

  @override
  String get mealTotalAmountLabel => 'Quantité totale de la recette';

  @override
  String get aiMealRawEquivalent => 'Équivalent cru';

  @override
  String get aiMealServed => 'Servi';

  @override
  String get mealWeightBasisLabel => 'État';

  @override
  String get mealWeightBasisRaw => 'Cru';

  @override
  String get mealWeightBasisCooked => 'Cuit';

  @override
  String get mealPreviewBasisLabel => 'Ajuster l’aperçu par';

  @override
  String get mealTotalNutrientsLabel => 'au total';

  @override
  String mealTotalAmountHint(int grams) {
    return 'Recette entière : $grams g. Les ingrédients sont ajustés proportionnellement.';
  }

  @override
  String get mealServingCountLabel => 'Portions dans la recette';

  @override
  String get mealServingCountHint =>
      'Nombre de portions pour toute la recette.';

  @override
  String get mealCookedWeightLabel => 'Poids final après cuisson';

  @override
  String get mealCookedWeightHint =>
      'Facultatif : pesez la recette terminée pour ajuster précisément les portions en grammes.';

  @override
  String mealServingsSummary(String count) {
    return '$count portions';
  }

  @override
  String mealCookedWeightSummary(String weight) {
    return '$weight g cuit';
  }

  @override
  String get mealPortionAmountLabel => 'Portions consommées';

  @override
  String get mealDecreasePortion => 'Diminuer de 0,5 portion';

  @override
  String get mealIncreasePortion => 'Augmenter de 0,5 portion';

  @override
  String mealPortionAmountHint(int count) {
    return 'Recette enregistrée : $count portions';
  }

  @override
  String get mealDuplicate => 'Dupliquer la recette';

  @override
  String get mealCopySuffix => '(copie)';

  @override
  String get mealDeleteConfirmTitle => 'Supprimer la recette';

  @override
  String mealDeleteConfirmBody(Object name) {
    return 'Êtes-vous sûr de vouloir supprimer la recette « $name » ? Tous ses ingrédients seront également supprimés.';
  }

  @override
  String mealAddedToDiary(Object name) {
    return 'La recette \'$name\' a été ajoutée à votre agenda.';
  }

  @override
  String get mealSaved => 'Recette sauvée.';

  @override
  String get mealDeleted => 'Recette supprimée.';

  @override
  String get confirm => 'Confirmer';

  @override
  String get addMealToDiaryTitle => 'Ajouter au journal';

  @override
  String get mealTypeLabel => 'Recette';

  @override
  String get amountLabel => 'Montant';

  @override
  String get mealAddedToDiarySuccess => 'Recette ajoutée au journal';

  @override
  String get error => 'Erreur';

  @override
  String get mealsViewTitle => 'Recettes';

  @override
  String get noNotes => 'Aucune note';

  @override
  String get ingredientsCapsLock => 'INGRÉDIENTS';

  @override
  String get nutritionSectionLabel => 'FAITS NUTRITIONNELS';

  @override
  String get nutritionCalculatedForCurrentAmounts =>
      'pour les quantités actuelles';

  @override
  String get startCapsLock => 'COMMENCER';

  @override
  String get nutritionHubSubtitle =>
      'Découvrez des informations, suivez vos repas et planifiez votre alimentation ici bientôt.';

  @override
  String get nutritionHubTitle => 'Nutrition';

  @override
  String get nutrition => 'Nutrition';

  @override
  String get changeSetTypTitle => 'Modifier le type d\'ensemble';

  @override
  String get settingsVisualStyleTitle => 'Style visuel';

  @override
  String get settingsVisualStyleStandard => 'Verre dépoli';

  @override
  String get settingsVisualStyleLiquid => 'Verre liquide (fluide)';

  @override
  String get settingsVisualStyleLiquidDesc =>
      'Éléments d\'interface utilisateur arrondis et flottants';

  @override
  String get settingsMaterialColorsTitle => 'Couleurs des matériaux';

  @override
  String get settingsMaterialColorsSubtitle =>
      'Utilisez les couleurs dynamiques du système (Material You) au lieu de l\'accent de la marque Train Libre';

  @override
  String get settingsAppColorTitle => 'Couleur de l’application';

  @override
  String get settingsAppColorSubtitle =>
      'Choisissez une couleur d’accent adaptée aux modes clair et sombre.';

  @override
  String get appColorPresetTrainLibre => 'Train Libre';

  @override
  String get appColorPresetMonochrome => 'Noir et blanc';

  @override
  String get appColorPresetBlue => 'Bleu';

  @override
  String get appColorPresetTeal => 'Turquoise';

  @override
  String get appColorPresetPurple => 'Violet';

  @override
  String get appColorPresetOrange => 'Orange';

  @override
  String get appColorPresetRose => 'Rose';

  @override
  String get appColorPresetCustom => 'Personnalisée';

  @override
  String get appColorPresetSystem => 'Couleurs du système';

  @override
  String get appColorCustomDialogTitle => 'Choisir une couleur';

  @override
  String get appColorHexLabel => 'Couleur hexadécimale';

  @override
  String get appColorHexInvalid =>
      'Saisissez une couleur hexadécimale à 6 chiffres.';

  @override
  String get appColorHexOutOfRange =>
      'Choisissez une couleur avec une luminosité de 40 à 82 %.';

  @override
  String get appColorHueLabel => 'Teinte';

  @override
  String get appColorSaturationLabel => 'Saturation';

  @override
  String get appColorBrightnessLabel => 'Luminosité';

  @override
  String get appColorCancel => 'Annuler';

  @override
  String get appColorApply => 'Appliquer';

  @override
  String get settingsAppIconSectionTitle => 'Icône de l\'app';

  @override
  String get settingsAppIconSyncTitle =>
      'Synchroniser avec la couleur de l\'app';

  @override
  String get settingsAppIconSyncSubtitle =>
      'Assortit automatiquement l\'icône à la couleur choisie.';

  @override
  String get settingsAppIconChooseTitle => 'Choisir l\'icône de l\'app';

  @override
  String get settingsAppIconPickerTitle => 'Choisir l\'icône de l\'app';

  @override
  String get settingsAppIconDefaultBadge => 'Par défaut';

  @override
  String get settingsAppIconSwitchFailed =>
      'Impossible de mettre à jour l\'icône de l\'app. Veuillez réessayer.';

  @override
  String get appIconVariantWhite => 'Blanc';

  @override
  String get appIconVariantRed => 'Rouge';

  @override
  String get appIconVariantGold => 'Or';

  @override
  String get appIconVariantGray => 'Gris';

  @override
  String get settingsFoodDbSectionTitle => 'Base de données alimentaire';

  @override
  String get settingsFoodDbRegionTitle => 'Région de la base de données';

  @override
  String get settingsFoodDbRegionSubtitle =>
      'Sélectionnez la région du catalogue de produits Open Food Facts utilisée.';

  @override
  String get settingsFoodDbRegionCurrent => 'Région actuelle';

  @override
  String get settingsFoodDbRegionDialogTitle =>
      'Choisir la région de la base de données';

  @override
  String get settingsFoodDbRegionDialogSubtitle =>
      'Cela modifie la source du catalogue Open Food Facts pour la recherche.';

  @override
  String get settingsFoodDbRegionSearchPlaceholder =>
      'Rechercher une région...';

  @override
  String get settingsFoodDbRegionNoResults => 'Aucune région trouvée';

  @override
  String get settingsFoodDbRegionIssueHint =>
      'Si votre pays ne figure pas encore dans la liste, n\'hésitez pas à ouvrir un ticket GitHub et à demander de l\'aide.';

  @override
  String get settingsFoodDbRegionGermany => 'Allemagne (DE)';

  @override
  String get settingsFoodDbRegionSwitzerland => 'Suisse (CH)';

  @override
  String get settingsFoodDbRegionUnitedStates => 'États-Unis (US)';

  @override
  String get settingsFoodDbRegionFrance => 'France (FR)';

  @override
  String get settingsFoodDbRegionItaly => 'Italie (IT)';

  @override
  String get settingsFoodDbRegionJapan => 'Japon (JP)';

  @override
  String get settingsFoodDbRegionAustria => 'Autriche (AT)';

  @override
  String get settingsFoodDbRegionNetherlands => 'Pays-Bas (NL)';

  @override
  String get settingsFoodDbRegionSpain => 'Espagne (ES)';

  @override
  String get settingsFoodDbRegionAustralia => 'Australie (AU)';

  @override
  String get settingsFoodDbRegionSweden => 'Suède (SE)';

  @override
  String get settingsColorfulMacroBadgesTitle => 'Insignes macro colorés';

  @override
  String get settingsColorfulMacroBadgesSubtitle =>
      'Utilise également la conception du badge à code couleur issue de la vérification par l\'IA dans le journal.';

  @override
  String get settingsFoodDbRegionUnitedKingdom => 'Royaume-Uni (UK)';

  @override
  String settingsFoodDbRegionChanged(String region) {
    return 'Région de la base de données définie sur $region. Les modifications s\'appliqueront lors du prochain cycle d\'importation.';
  }

  @override
  String get searchBaseFoodHint => 'Rechercher des aliments de base';

  @override
  String get searchNoHits => 'Aucun coup sûr.';

  @override
  String get onbSubtitleWelcome =>
      'Votre outil central pour la forme physique, la nutrition et le progrès.';

  @override
  String get onbBodyWelcome =>
      'Nous vous aidons à définir et suivre vos objectifs. Enregistrez efficacement vos entraînements, votre nutrition, vos suppléments et vos mensurations.';

  @override
  String get onbBodyNutritionVisual =>
      'Enregistrez vos repas en quelques clics. Gardez un œil sur les calories, les macros et l\'eau pour suivre sans effort votre objectif.';

  @override
  String get onbBodyMeasurementsVisual =>
      'Visualisez vos progrès. Le tableau des poids et des circonférences rend votre réussite visible et vous maintient motivé.';

  @override
  String get onbBodyWorkoutVisual =>
      'Créez des routines et démarrez votre entraînement en quelques secondes. Enregistrez les séries, les poids et les repos pour une progression maximale.';

  @override
  String get onbTitleAppLayout => 'Navigation et ajout rapide';

  @override
  String get onbBodyAppLayout =>
      'La barre inférieure permet de basculer rapidement entre les zones. Utilisez le gros bouton [+] pour tout enregistrer instantanément.';

  @override
  String get dataHubTitle => 'Centre de données';

  @override
  String get resumeButton => 'CV';

  @override
  String get onboardingWelcomeTitle => 'Bienvenue chez Train Libre';

  @override
  String get onboardingWelcomeSubtitle =>
      'Configurons votre profil pour obtenir les meilleurs résultats.';

  @override
  String get onboardingMissionTitle => 'Notre Mission';

  @override
  String get onboardingMissionBody =>
      'Train Libre est destiné aux bodybuilders naturels passionnés qui exigent des progrès basés sur la science et les données.';

  @override
  String get onboardingFeatureWorkoutTitle => 'Suivi des entraînements';

  @override
  String get onboardingFeatureWorkoutBody =>
      'Enregistrez vos séries (RPE) et suivez votre récupération musculaire.';

  @override
  String get onboardingFeatureTdeeTitle => 'TDEE adaptatif';

  @override
  String get onboardingFeatureTdeeBody =>
      'Un filtre de Kalman intégré calcule votre dépense calorique réelle.';

  @override
  String get onboardingFeatureNutritionTitle => 'Nutrition et eau';

  @override
  String get onboardingFeatureNutritionBody =>
      'Suivez les macros, l\'eau et utilisez la reconnaissance d\'images IA optionnelle.';

  @override
  String get onboardingFeaturePrivacyTitle =>
      'Données locales et confidentialité';

  @override
  String get onboardingFeaturePrivacyBody =>
      'Aucun compte, aucun cloud obligatoire. Vos données vous appartiennent.';

  @override
  String get onboardingSettingsHint =>
      'Tous les réglages peuvent être modifiés plus tard à tout moment dans les paramètres.';

  @override
  String get adaptiveRatePerWeekLabel => 'Taux cible hebdomadaire';

  @override
  String get customTargetRateOption => 'Personnalisé';

  @override
  String get customTargetRateDialogTitle => 'Définir l\'objectif personnalisé';

  @override
  String get onboardingNameTitle => 'Quel est ton nom?';

  @override
  String get onboardingNameLabel => 'Votre nom';

  @override
  String get onboardingProfilePhotoSubtitle =>
      'Ajoutez facultativement une photo de profil pour personnaliser votre profil dès le départ.';

  @override
  String get onboardingProfilePhotoAdd => 'Ajouter une photo de profil';

  @override
  String get onboardingNameError => 'Veuillez entrer votre nom';

  @override
  String get onboardingDobTitle => 'Quand êtes-vous né?';

  @override
  String get onboardingAgeTitle => 'Quel âge avez-vous ?';

  @override
  String get onboardingDobLabel => 'Date de naissance';

  @override
  String get onboardingDobPlaceholder => 'Sélectionnez votre date de naissance';

  @override
  String get onboardingDobError =>
      'Veuillez sélectionner votre date de naissance';

  @override
  String get onboardingDobUnderageError =>
      'Vous devez avoir au moins 16 ans pour utiliser Train Libre.';

  @override
  String get onboardingWeightTitle => 'Poids actuel';

  @override
  String get onboardingWeightLabel => 'Poids';

  @override
  String get onboardingWeightError => 'Veuillez entrer un poids valide';

  @override
  String get onboardingGoalsTitle => 'Vos objectifs nutritionnels';

  @override
  String get onboardingGoalsSubtitle =>
      'Vous pourrez les modifier ultérieurement dans les paramètres.';

  @override
  String get onboardingGoalCalories => 'Calories quotidiennes (kcal)';

  @override
  String get onboardingGoalProtein => 'Protéine (g)';

  @override
  String get onboardingGoalCarbs => 'Glucides (g)';

  @override
  String get onboardingGoalFat => 'Graisse (g)';

  @override
  String get onboardingGoalWater => 'Eau';

  @override
  String get onboardingExperienceLevelTitle =>
      'Quelle est votre expérience en musculation ?';

  @override
  String get onboardingExperienceLevelSubtitle =>
      'Nous adaptons les termes musculaires et les options de séance à vos connaissances.';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get onboardingBack => 'Dos';

  @override
  String get onboardingFinish => 'Commencer le suivi';

  @override
  String get onboardingAiHealthTitle => 'IA et santé';

  @override
  String get onboardingAiHealthSubtitle =>
      'Configuration facultative : configurez la reconnaissance des repas par IA avec BYOK (Bring Your Own Key) et choisissez les données de santé que Train Libre peut lire.';

  @override
  String get onboardingOpenSettings => 'Ouvrir';

  @override
  String get onboardingUnitSystemTitle => 'Choisissez votre système d\'unités';

  @override
  String get onboardingUnitSystemSubtitle =>
      'Vous pourrez modifier cela ultérieurement dans Paramètres.';

  @override
  String get onboardingUnitMetric => 'Métrique';

  @override
  String get onboardingUnitMetricSubtitle => 'kg, cm, ml';

  @override
  String get onboardingUnitImperial => 'Impérial';

  @override
  String get onboardingUnitImperialSubtitle => 'livres, po, fl oz';

  @override
  String get onboardingHeightLabel => 'Hauteur';

  @override
  String get onboardingHeightTitle => 'Quelle est votre taille ?';

  @override
  String get onboardingHeightSubtitle =>
      'Faites glisser la règle vers le haut ou le bas pour définir votre taille.';

  @override
  String get onboardingGenderLabel => 'Genre';

  @override
  String get onboardingBioDataInfo =>
      'Votre âge et votre sexe biologique déterminent les fenêtres de récupération de base de votre modèle de récupération musculaire et alimentent les algorithmes de votre Sleep Health Engine.';

  @override
  String get onboardingFieldCannotBeEmpty => 'Ce champ ne peut pas être vide.';

  @override
  String get onboardingPhysiologicalRangeWarning =>
      'Attention : Cette valeur est en dehors de la plage physiologique attendue. Nos analyses en sciences du sport et nos moteurs heuristiques ne sont pas calibrés pour des mesures extrêmes. Si cette valeur est intentionnelle, cliquez à nouveau sur \'Suivant\' pour continuer malgré tout.';

  @override
  String get onboardingMeasurementsTitle => 'Mesures et référence';

  @override
  String get onboardingMeasurementsSubtitle =>
      'Définissez votre référence actuelle pour la recommandation adaptative.';

  @override
  String get onboardingMeasurementsDisclaimer =>
      'Vous pouvez saisir et journaliser votre poids, votre masse grasse et d\'autres mesures à tout moment dans le tableau de bord.';

  @override
  String get onboardingActivityTitle =>
      'Quel est votre niveau d\'activité actuel ?';

  @override
  String get onboardingActivitySubtitle =>
      'Votre activité quotidienne et votre cardio existant permettent d\'estimer votre dépense énergétique de base. Les entraînements futurs ne sont pas pris en compte ici.';

  @override
  String get onboardingGoalDecisionTitle =>
      'Souhaitez-vous définir un objectif nutritionnel personnel ?';

  @override
  String get onboardingGoalDecisionSubtitle =>
      'Définissez votre direction, votre poids cible et votre rythme. Vous pouvez également passer cette étape et maintenir votre poids actuel.';

  @override
  String get onboardingGoalDecisionSetupNow => 'Configurer maintenant';

  @override
  String get onboardingGoalDecisionSetupLater => 'Configurer plus tard';

  @override
  String onboardingWaterNeedLabel(String unit) {
    return 'Besoin en eau ($unit)';
  }

  @override
  String get genderMale => 'Mâle';

  @override
  String get genderFemale => 'Femelle';

  @override
  String get genderDiverse => 'Divers';

  @override
  String get vegan => 'Végétalien';

  @override
  String get vegetarian => 'Végétarien';

  @override
  String get ingredients => 'Ingrédients';

  @override
  String get aiSettingsTitle => 'Fonctionnalités d’IA';

  @override
  String get aiSettingsDescription =>
      'Configurer les fonctions d’IA comme le chat et la reconnaissance des repas.';

  @override
  String get aiProviderSection => 'Fournisseur d\'IA';

  @override
  String get aiProviderLabel => 'Fournisseur';

  @override
  String get aiApiKeySection => 'Clé API';

  @override
  String get aiApiKeyLabel => 'Clé API';

  @override
  String get aiApiKeyHint => 'Collez votre clé API ici';

  @override
  String get aiSaveKey => 'Enregistrer la clé';

  @override
  String get aiTestConnection => 'Test';

  @override
  String get aiTestSuccess => 'Connexion réussie !';

  @override
  String get aiStoredKeyHint => 'Enregistrée. Laisser vide pour la garder.';

  @override
  String get foodOftenPaired => 'Souvent avec';

  @override
  String get foodViewSuggestion => 'Voir';

  @override
  String get aiKeySaved => 'Clé API enregistrée en toute sécurité.';

  @override
  String get aiPrivacySection => 'Confidentialité';

  @override
  String get aiPrivacyDisclosure =>
      'Les fonctions d’IA peuvent envoyer du texte, des images et du contexte au modèle utilisé. Le chat peut utiliser un autre fournisseur configuré. L’accès aux données enregistrées nécessite une autorisation, sauf si l’approbation automatique est activée. Consultez les conditions du fournisseur ; les clés API utilisent le stockage sécurisé de la plateforme.';

  @override
  String get aiMealCapture => 'Repas IA';

  @override
  String get aiChatAction => 'Chat IA';

  @override
  String get aiCaptureTitle => 'Capture de repas IA';

  @override
  String get aiCaptureTabPhoto => 'Photo';

  @override
  String get aiCaptureTabText => 'Texte';

  @override
  String get aiCapturePhotoHint =>
      'Prenez ou sélectionnez jusqu\'à 4 photos de votre repas.';

  @override
  String get aiCaptureTextHint =>
      'Décrivez votre repas (par exemple \"Poulet grillé avec riz et salade\")...';

  @override
  String get aiAnalyzeButton => 'Analyser';

  @override
  String get aiAnalyzing => 'Analyser votre repas...';

  @override
  String get aiReviewTitle => 'Suggestions de révision';

  @override
  String aiReviewFoundItems(int count) {
    return 'L\'IA a trouvé $count éléments';
  }

  @override
  String get aiReviewNoMatch =>
      'Aucune correspondance – appuyez pour rechercher';

  @override
  String get aiValidationCandidateSelectionRequired =>
      'Veuillez vérifier et modifier les ingrédients avant d’enregistrer.';

  @override
  String aiReviewUncertain(int percent) {
    return 'Incertain ($percent%)';
  }

  @override
  String get aiReviewConfidence => 'Confiance';

  @override
  String get aiReviewAddItem => 'Ajouter un article manuellement';

  @override
  String get aiReviewReplaceItem => 'Remplacer l\'élément';

  @override
  String get aiReviewSaveToDiary => 'Enregistrer dans le journal';

  @override
  String aiReviewTokensUsed(int count) {
    return '$count jetons';
  }

  @override
  String get aiReviewTokensPending => 'mise à jour…';

  @override
  String get aiReviewTokensUnknown => 'Utilisation de l’IA : indisponible';

  @override
  String get aiReviewPreliminaryNutrition =>
      'Valeurs nutritionnelles provisoires – vérification en cours.';

  @override
  String get aiReviewScanFailed =>
      'L’analyse n’a pas pu être terminée. Revenez en arrière et réessayez.';

  @override
  String get aiReviewScanTimedOut =>
      'La requête IA a pris trop de temps. L’analyse a été arrêtée. Revenez en arrière et réessayez.';

  @override
  String get aiReviewAdjustPortions => 'Ajuster l’estimation';

  @override
  String get aiReviewPortionsLarger => 'Portions plus grandes';

  @override
  String get aiReviewPortionsSmaller => 'Portions plus petites';

  @override
  String get aiReviewFeedbackHint => 'Décrivez ce que l\'IA s\'est trompé...';

  @override
  String get aiReviewRetryButton => 'Réessayez avec commentaires';

  @override
  String get aiReviewFeedbackSection => 'Correction';

  @override
  String get aiErrorNoKey =>
      'Aucune clé API configurée. Veuillez en définir une dans Paramètres → Fonctionnalités d’IA.';

  @override
  String get aiErrorNetwork =>
      'Erreur réseau. Veuillez vérifier votre connexion et réessayer.';

  @override
  String get aiErrorAuth =>
      'L\'authentification a échoué. Veuillez vérifier votre clé API.';

  @override
  String get aiErrorParse =>
      'Impossible de comprendre la réponse de l\'IA. Veuillez réessayer.';

  @override
  String get aiErrorRateLimit =>
      'Trop de demandes. Veuillez patienter un moment.';

  @override
  String get aiEnableTitle => 'Activer les fonctionnalités d\'IA';

  @override
  String get aiEnableSubtitle =>
      'Active les fonctions d’IA comme le chat et la reconnaissance des repas. La désactivation masque tous les points d’accès à l’IA.';

  @override
  String get aiNutritionEngineLabel => 'Méthode d’estimation nutritionnelle';

  @override
  String get aiNutritionEngineSubtitle =>
      'L’estimation directe enregistre les nutriments sans rechercher dans la base alimentaire. Le mode catalogue conserve la recherche locale.';

  @override
  String get aiNutritionEngineEstimate => 'Estimation directe par l’IA';

  @override
  String get aiNutritionEngineCatalog => 'Catalogue alimentaire local';

  @override
  String get aiDirectEstimateLabel => 'Estimation IA';

  @override
  String get aiFloatingAssistantTitle => 'Afficher l’assistant IA flottant';

  @override
  String get aiFloatingAssistantSubtitle =>
      'Affiche le nuage IA par-dessus l’application. Le chat IA reste accessible depuis le menu Ajouter lorsque le nuage est masqué.';

  @override
  String get aiStatusAndFeaturesSectionTitle => 'Statut et fonctionnalités';

  @override
  String get aiProviderSectionTitle => 'Modèle d\'IA et fournisseur';

  @override
  String get aiAdvancedOptionsTitle => 'Options avancées';

  @override
  String get aiCustomInstructionsTitle => 'Instructions mondiales sur l\'IA';

  @override
  String get aiCustomInstructionsSubtitle =>
      'Donnez à l\'IA des règles fixes (par exemple, allergies, aliments interdits comme « pas de bols » ou intolérances) à suivre à chaque capture.';

  @override
  String get aiValidationNoMatchedItemsSaveYet =>
      'Aucun élément correspondant ne peut encore être enregistré.';

  @override
  String get aiValidationNoMatchedIngredientsSaveYet =>
      'Aucun ingrédient correspondant ne peut encore être enregistré.';

  @override
  String get aiValidationSomeItemsNeedReviewTitle =>
      'Certains éléments doivent être révisés';

  @override
  String get aiValidationSomeIngredientsNeedReviewTitle =>
      'Certains ingrédients doivent être révisés';

  @override
  String get aiValidationSaveMatchedItemsButton =>
      'Enregistrer les éléments correspondants';

  @override
  String get aiValidationSaveMatchedIngredientsButton =>
      'Enregistrez les ingrédients correspondants';

  @override
  String get aiValidationValidationPassedTitle => 'Validation réussie';

  @override
  String get aiValidationReviewSuggestedTitle => 'Avis suggéré';

  @override
  String get aiValidationMacroFitValidatedTitle => 'Ajustement macro validé';

  @override
  String get aiValidationNeedsReviewTitle => 'Besoin d\'un examen';

  @override
  String get aiValidationRepairLimitReachedReview =>
      'Limite de réparation automatique atteinte. Veuillez vérifier avant d\'enregistrer.';

  @override
  String get aiValidationRecentMealContextIncluded =>
      'Le contexte du repas récent a été inclus.';

  @override
  String get aiValidationGeneratedWithoutRecentMealHistory =>
      'Généré sans historique de repas récent.';

  @override
  String get aiValidationApiKeyRequiredTitle => 'Clé API requise';

  @override
  String aiValidationScoreLabel(int score) {
    return 'Note : $score/100';
  }

  @override
  String aiValidationDeltaSummary(
    int kcalDelta,
    int proteinDelta,
    int carbsDelta,
    int fatDelta,
  ) {
    return 'Delta : $kcalDelta kcal · ${proteinDelta}g Protéines · ${carbsDelta}g Glucides · ${fatDelta}g Lipides';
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
          'Les elements $unmatchedCount n\'ont pas de correspondance dans la base de données locale et ne seront pas enregistrés.',
      one: '1 element n\'a pas de correspondance dans la base de donnees locale et ne sera pas enregistre.',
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
          'Les ingredients $unmatchedCount n\'ont pas de correspondance dans la base de données locale et ne seront pas enregistrés.',
      one: '1 ingredient n\'a pas de correspondance dans la base de donnees locale et ne sera pas enregistre.',
    );
    return '$_temp0';
  }

  @override
  String get aiValidationEmptyItemName =>
      'Un article n\'a pas de nom d\'aliment.';

  @override
  String aiValidationDuplicateItemMerged(String name) {
    return 'Les entrées « $name » en double ont été fusionnées avant la validation.';
  }

  @override
  String get aiValidationInvalidQuantity =>
      'La quantité doit être supérieure à 0g.';

  @override
  String get aiValidationTinyQuantity =>
      'La quantité est très petite ; vérifiez la quantité en grammes.';

  @override
  String get aiValidationExtremeQuantity =>
      'La quantité est invraisemblablement élevée pour un repas.';

  @override
  String get aiValidationLargeQuantity =>
      'La quantité est inhabituellement importante ; vérifiez la quantité en grammes.';

  @override
  String get aiValidationLowAiConfidence =>
      'La confiance de l’IA est faible pour cet élément.';

  @override
  String get aiValidationUnmatchedItem =>
      'Aucune correspondance avec la base de données locale n\'a été trouvée.';

  @override
  String get aiValidationWeakDbMatch =>
      'La correspondance avec la base de données locale est faible.';

  @override
  String get aiValidationPartialDbMatch =>
      'La correspondance avec la base de données locale est partielle.';

  @override
  String get aiValidationAmbiguousDbMatch =>
      'Plusieurs correspondances de bases de données locales semblent tout aussi plausibles.';

  @override
  String get aiValidationStateMismatch =>
      'L\'état de l\'élément AI peut ne pas correspondre à l\'entrée de la base de données.';

  @override
  String get aiValidationZeroNutritionMatch =>
      'L’entrée de base de données correspondante ne contient aucune donnée nutritionnelle utilisable.';

  @override
  String get aiValidationImplausibleFoodDensity =>
      'Les aliments assortis contiennent des calories inhabituellement élevées pour 100 g.';

  @override
  String get aiValidationMacroEnergyMismatch =>
      'Les macros alimentaires assorties ne correspondent pas bien aux kcal.';

  @override
  String get aiValidationImplausibleItemNutrition =>
      'La nutrition pour cette quantité est inhabituellement élevée.';

  @override
  String get aiValidationEmptyMeal => 'L’IA n’a renvoyé aucun repas.';

  @override
  String get aiValidationAllItemsUnmatched =>
      'Aucun article n\'a pu être associé à la base de données sur les aliments locaux.';

  @override
  String aiValidationPartialUnmatchedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Les elements $count ne peuvent pas être enregistrés tant qu\'ils n\'ont pas été mis en correspondance.',
      one: '1 element ne peut pas etre enregistre tant qu\'il n\'a pas ete associe.',
    );
    return '$_temp0';
  }

  @override
  String get aiValidationZeroTotalKcal =>
      'Les éléments correspondants produisent 0 kcal.';

  @override
  String get aiValidationCaptureTotalKcalExtreme =>
      'Le total de kcal est incroyablement élevé pour un repas capturé.';

  @override
  String get aiValidationCaptureTotalKcalHigh =>
      'Le kcal total est inhabituellement élevé ; passer en revue des parties.';

  @override
  String get aiValidationMacroTotalExtreme =>
      'Le total des macros est incroyablement élevé.';

  @override
  String get aiValidationMacroTotalHigh =>
      'Le total des macros est inhabituellement élevé ; passer en revue des parties.';

  @override
  String aiValidationTargetKcalMismatch(int delta) {
    return 'Les calories manquent l\'objectif de $delta kcal.';
  }

  @override
  String aiValidationTargetProteinMismatch(int delta) {
    return 'La protéine manque la cible de $delta g.';
  }

  @override
  String aiValidationTargetCarbsMismatch(int delta) {
    return 'Les glucides manquent la cible de $delta g.';
  }

  @override
  String aiValidationTargetFatMismatch(int delta) {
    return 'Fat manque la cible de ${delta}g.';
  }

  @override
  String aiValidationUnknownIssue(String code) {
    return 'Problème de validation : $code';
  }

  @override
  String get currentlyTracking => 'Actuellement';

  @override
  String get currentlyTrackingDesc => 'Afficher dans le hub de suivi quotidien';

  @override
  String get filter3Months => '3 mois';

  @override
  String get filter6Months => '6 mois';

  @override
  String get sectionConsistency => 'Cohérence et fréquence';

  @override
  String get metricsWorkoutsWeek => 'Entraînements (semaine)';

  @override
  String get metricsCurrentStreak => 'Série actuelle';

  @override
  String get metricsActiveWeeks => 'semaines d\'activité';

  @override
  String get placeholderCalendarHeatmap =>
      'Visuel de la carte thermique du calendrier';

  @override
  String get consistencyTrackerTitle => 'Rythme d\'entraînement';

  @override
  String get consistencyTrackerComingSoon =>
      'Suivi de la cohérence et des habitudes (à venir)';

  @override
  String get sectionMuscleVolume => 'Groupes musculaires et volume';

  @override
  String get metricsTopTrained => 'Les mieux formés';

  @override
  String get metricsMostNeglected => 'Les plus négligés';

  @override
  String get placeholderMuscleHeatmap =>
      'Visuel de la carte thermique musculaire';

  @override
  String get muscleAnalyticsTitle => 'Analyse des groupes musculaires';

  @override
  String get muscleAnalyticsComingSoon =>
      'Volume musculaire et cartes thermiques (à venir)';

  @override
  String get sectionPerformance => 'Performances et relations publiques';

  @override
  String get metricsRecentPrs => 'PR récents';

  @override
  String get metricsVolumeLifted => 'Volume';

  @override
  String get metricsMostImproved => 'Le plus amélioré';

  @override
  String get exerciseAnalyticsTitle => 'Analyse des exercices';

  @override
  String get exerciseAnalyticsSubtitle =>
      'Rechercher et analyser des exercices spécifiques';

  @override
  String get prDashboardTitle => 'Tableau de bord des relations publiques';

  @override
  String get prDashboardComingSoon => 'Records et progrès (à venir)';

  @override
  String get exerciseAnalyticsComingSoon =>
      'Recherche d\'exercices et tendances spécifiques (à venir)';

  @override
  String get sectionRecovery => 'Récupération';

  @override
  String get metricsMuscleReadiness => 'Préparation musculaire';

  @override
  String get recoveryTrackerTitle => 'Suivi de récupération';

  @override
  String get recoveryTrackerComingSoon =>
      'Préparation musculaire et fatigue (à venir)';

  @override
  String get recoveryOverallInsufficientData =>
      'Pas encore assez de données pour obtenir des informations sur la récupération';

  @override
  String recoveryHubCountsSummary(int recovering, int ready, int fresh) {
    return 'Récupération : $recovering Prêt : $ready Frais : $fresh';
  }

  @override
  String get recoveryHubNoDataSummary =>
      'Continuez à enregistrer vos entraînements pour débloquer des informations sur la récupération.';

  @override
  String get recoveryByMuscleTitle => 'Récupération par Muscle';

  @override
  String get recoveryStateRecovering => 'Récupération';

  @override
  String get recoveryStateReady => 'Prêt';

  @override
  String get recoveryStateFresh => 'Frais';

  @override
  String get recoveryStateUnknown => 'Inconnu';

  @override
  String recoveryReadyInHours(int hours) {
    return 'Prêt dans env. $hours h';
  }

  @override
  String recoveryFreshInHours(int hours) {
    return 'Totalement rétabli dans env. $hours h';
  }

  @override
  String get recoveryStillRecovering => 'Encore en récupération';

  @override
  String get recoveryReadyForNormalTraining =>
      'Prêt pour un entraînement normal';

  @override
  String get recoveryFreshForFullTraining =>
      'En forme · prêt pour une charge complète';

  @override
  String get recoveryDetailLastSession => 'Dernière séance';

  @override
  String get recoveryNoRecentLoad => 'Aucune charge significative enregistrée';

  @override
  String get recoveryDetailEquivalentSets => 'séries équivalentes';

  @override
  String get recoveryDataConfidence => 'Fiabilité des données';

  @override
  String get recoveryDetailEligibleSets => 'séries prises en compte';

  @override
  String get recoveryDetailResidualLoad => 'charge résiduelle';

  @override
  String get recoveryDetailDirectLoad => 'charge directe';

  @override
  String get recoveryDetailIndirectLoad => 'charge indirecte';

  @override
  String get recoveryDetailAverageRir => 'RIR moyen';

  @override
  String get recoveryDetailAverageRpe => 'RPE moyen';

  @override
  String get recoveryMovementPatterns => 'Schémas de mouvement';

  @override
  String get recoveryDetailForecast => 'Prévision';

  @override
  String get recoveryDetailRirData => 'Données RPE';

  @override
  String recoveryCompactHours(int hours) {
    return '≈ $hours h';
  }

  @override
  String recoverySessionLoadAndAge(String load, int hours) {
    return '$load unités de charge · il y a $hours h';
  }

  @override
  String recoveryLastSessionDetails(String load, int hours) {
    return 'Dernière séance : $load unités de charge · il y a $hours h';
  }

  @override
  String recoveryRirCoverage(int covered, int total) {
    return 'RPE saisi pour $covered séries sur $total';
  }

  @override
  String recoveryLastLoadedHours(int hours) {
    return 'Dernier chargement significatif : il y a $hours h';
  }

  @override
  String get recoveryFatigueContextHigh =>
      'Contexte de fatigue : fatigue de séance élevée';

  @override
  String get recoveryFatigueContextBaseline =>
      'Contexte de fatigue : fatigue de base de la séance';

  @override
  String recoveryExplanationWithHighFatigue(String muscle, int hours) {
    return '$muscle : dernière charge significative il y a $hours h, avec une fatigue de session élevée.';
  }

  @override
  String recoveryExplanationBasic(String muscle, int hours) {
    return '$muscle : dernière charge significative il y a $hours h.';
  }

  @override
  String get recoveryHeuristicDisclaimer =>
      'Il s’agit d’une heuristique conservatrice basée sur des efforts de chargement et de session importants récents. Il ne s’agit pas d’une mesure de récupération médicale.';

  @override
  String get recoveryReadinessLabel => 'Préparation';

  @override
  String recoveryRecentLoad(String sets) {
    return 'Dernier chargement : $sets ensembles équivalents';
  }

  @override
  String recoveryLastLoadPressure(String level) {
    return 'Dernière pression de charge : $level';
  }

  @override
  String get recoveryPressureLow => 'faible';

  @override
  String get recoveryPressureModerate => 'modéré';

  @override
  String get recoveryPressureHigh => 'haut';

  @override
  String get recoveryPressureVeryHigh => 'très élevé';

  @override
  String recoveryCurrentWindow(int recoveringUpper, int readyUpper) {
    return 'Fenêtre actuelle : récupération jusqu\'à environ $recoveringUpper h, prêt jusqu\'à environ $readyUpper h.';
  }

  @override
  String recoveryWindowHeuristic(int from, int to) {
    return 'Fenêtre actuelle : récupération jusqu\'à environ $from h, prêt jusqu\'à environ $to h.';
  }

  @override
  String get recoveryRadarHeuristicCaption =>
      'Aperçu radar de l\'état de préparation actuel par muscle. Les badges de statut restent le signal principal.';

  @override
  String get recoveryNoDataBody =>
      'Une charge d’entraînement suffisamment significative n’a pas encore été enregistrée pour estimer la récupération musculaire.';

  @override
  String get sectionBodyNutrition => 'Corps & Nutrition';

  @override
  String get statisticsSectionTraining => 'Entraînement';

  @override
  String get statisticsSectionBody => 'Corps';

  @override
  String get statisticsEditCardsTitle => 'Modifier les statistiques';

  @override
  String get statisticsPinnedTitle => 'Épinglées';

  @override
  String get statisticsAddCardsTitle => 'Autres statistiques';

  @override
  String get statisticsMicronutrientsTitle => 'Micronutriments';

  @override
  String get statisticsMicronutrientsCoverage =>
      'Uniquement pour les aliments BLS consignés';

  @override
  String get statisticsMicronutrientsPreviewSubtitle =>
      'Vitamines, minéraux et autres nutriments';

  @override
  String get statisticsMicronutrientsNoData =>
      'Aucun aliment BLS consigné pour le moment';

  @override
  String get statisticsAveragePerLoggedDay => 'Moyenne par jour consigné';

  @override
  String get statisticsMicronutrientsLoggedDays => 'jours consignés';

  @override
  String statisticsMicronutrientsNutrientCoverage(int count) {
    return 'Valeur renseignée sur $count jours';
  }

  @override
  String get diaryMicronutrientsAction => 'Voir les micronutriments de ce jour';

  @override
  String get statisticsWaterDailyAverage => 'Moyenne quotidienne';

  @override
  String get statisticsWaterNoData => 'Aucune boisson consignée pour le moment';

  @override
  String statisticsWaterGoalProgress(int percent) {
    return '$percent % de l’objectif quotidien';
  }

  @override
  String get statisticsActivityCategory => 'Activité';

  @override
  String get statisticsPinnedEmptyHint =>
      'Ajoutez ci-dessous les statistiques à afficher ici.';

  @override
  String get statisticsAllDataTitle => 'Toutes les données';

  @override
  String get statisticsAllDataAction => 'Afficher toutes les données';

  @override
  String get statisticsRemoveCard => 'Retirer la statistique';

  @override
  String get statisticsEnableStepTrackingHint =>
      'Activer le suivi des étapes dans les paramètres';

  @override
  String get statisticsNoStepDataYet => 'Aucune donnée de pas pour l\'instant';

  @override
  String get statisticsTotalSteps => 'Nombre total d\'étapes';

  @override
  String get statisticsLast7Days => '7 derniers jours';

  @override
  String get statisticsLast30Days => '30 derniers jours';

  @override
  String get statisticsLast3Months => '3 derniers mois';

  @override
  String get statisticsLast6Months => '6 derniers mois';

  @override
  String get metricsCurrentWeight => 'Poids actuel';

  @override
  String get metricsAvgCalories => 'Moy. Calories';

  @override
  String get placeholderWeightTrend =>
      'Graphique linéaire de tendance du poids';

  @override
  String get exerciseAnalyticsPrsLabel => 'DOSSIERS PERSONNELS';

  @override
  String get exerciseAnalyticsTrendsLabel => 'TENDANCES';

  @override
  String get exerciseAnalyticsNoData =>
      'Aucune donnée de suivi pour cet exercice.';

  @override
  String get exerciseAnalyticsNotEnoughData => 'Pas assez de données';

  @override
  String get exerciseAnalyticsChartWeight => 'Poids dans le temps (kg)';

  @override
  String get exerciseAnalyticsChartVolume => 'Volume dans le temps (kg)';

  @override
  String get exerciseAnalyticsChartSets => 'Se fixe au fil du temps';

  @override
  String get exerciseMetricMaxWeight => 'Poids maximum';

  @override
  String get exerciseMetricVolume => 'Volume';

  @override
  String get exerciseMetricEst1RM => 'HNE. 1RM';

  @override
  String get exerciseMetricDistance => 'Distance';

  @override
  String get exerciseMetricDuration => 'Durée';

  @override
  String get exerciseMetricPace => 'Allure';

  @override
  String get prBannerBestMaxWeight => 'Meilleur poids maximum';

  @override
  String get prBannerBestVolumeSet => 'Meilleur ensemble de volumes';

  @override
  String get prBannerBest1RM => 'Meilleur 1 répétition maximum';

  @override
  String get newPersonalRecordLabel => 'Nouveau record personnel';

  @override
  String get prBadgeTooltip => 'Nouveau record personnel !';

  @override
  String get workoutSummaryNewRecordsTitle => 'Nouveaux records';

  @override
  String get workoutRecordsTitle => 'Records';

  @override
  String get allTimeRecordsLabel => 'Records de tous les temps';

  @override
  String get recentActivityLabel => 'Activité récente';

  @override
  String get prsByRepRangeLabel => 'Meilleur ensemble par plage de répétitions';

  @override
  String get volumeAnalyticsTitle => 'Analyse des volumes';

  @override
  String get weeklyTonnageLabel => 'Tonnage hebdomadaire';

  @override
  String get volumeByMuscleLabel => 'Par groupe musculaire';

  @override
  String get topExercisesLabel => 'Meilleurs exercices';

  @override
  String get thisWeekLabel => 'Cette semaine';

  @override
  String get avgPerWeekLabel => 'Moyenne / Semaine';

  @override
  String get streakLabel => 'Traînée';

  @override
  String get trainingCalendarLabel => 'Calendrier de formation';

  @override
  String get workoutsPerWeekLabel => 'Entraînements par semaine';

  @override
  String get totalWorkoutsLabel => 'Nombre total d’entraînements';

  @override
  String get weeksLabel => 'Semaines';

  @override
  String get tonnageKgLabel => 'Tonnage (kg)';

  @override
  String get noWorkoutDataLabel =>
      'Aucune donnée d\'entraînement pour l\'instant. Commencez à vous connecter pour voir les statistiques.';

  @override
  String get analyticsSectionVolumeMuscles => 'Groupes de volume et de muscles';

  @override
  String get analyticsSectionPerformanceRecords => 'Performances et records';

  @override
  String get analyticsTopVolume => 'Les mieux formés';

  @override
  String get analyticsLowestVolume => 'Volume le plus bas';

  @override
  String get analyticsRecentRecords => 'Enregistrements récents';

  @override
  String get analyticsNewBestPerformances =>
      'Nouvelles meilleures performances';

  @override
  String get analyticsTop => 'Top';

  @override
  String analyticsLastWeeks(int weeks) {
    return 'Les $weeks dernières semaines';
  }

  @override
  String get analyticsMuscleGroups => 'Groupes musculaires';

  @override
  String get analyticsStrongestBreakthrough => 'Plus grande progression';

  @override
  String get analyticsRecordOverview => 'Vue d\'ensemble des records';

  @override
  String get analyticsRecentlySet => 'Établis récemment';

  @override
  String get analyticsByRepetitionRange => 'Par répétitions';

  @override
  String analyticsPerfWithReps(String weight, int reps, Object unit) {
    return '$weight $unit x $reps';
  }

  @override
  String get analyticsKgThisWeek => 'kg (cette semaine)';

  @override
  String get analyticsRecoverySummary => '3 en récupération, 8 prêts';

  @override
  String get analyticsViewDetails => 'Afficher les détails';

  @override
  String get analyticsRepRangeSuffix => 'représentants';

  @override
  String get analyticsNoRecordYet => 'Pas encore d\'enregistrement';

  @override
  String get analyticsNoRecordsInPeriod => 'Aucun record sur cette période';

  @override
  String get analyticsNotableImprovements => 'Améliorations notables';

  @override
  String get analyticsNoPrTrendInWindow =>
      'Il n’y a pas encore de tendance claire en matière de relations publiques dans cette fenêtre.';

  @override
  String analyticsE1rmProgress(String previous, String recent, Object unit) {
    return 'e1RM $previous -> $recent $unit';
  }

  @override
  String get analyticsUnitKg => 'kilos';

  @override
  String get analyticsUnitSets => 'ensembles';

  @override
  String get analyticsViewLabel => 'Voir';

  @override
  String get analyticsViewChart => 'Graphique';

  @override
  String get analyticsViewOverview => 'Vue d\'ensemble';

  @override
  String get analyticsVolumeWeeklyAverage => 'Moyenne hebdomadaire';

  @override
  String get analyticsVolumeTotal => 'Total';

  @override
  String get analyticsSwitchToChart => 'Afficher le graphique';

  @override
  String get analyticsSwitchToOverview => 'Afficher l’aperçu';

  @override
  String get analyticsViewWeek => 'Semaine';

  @override
  String get analyticsViewMonth => 'Mois';

  @override
  String get analyticsViewByExercise => 'Par exercice';

  @override
  String get analyticsViewByMuscle => 'Par groupe musculaire';

  @override
  String get analyticsMetricLabel => 'Métrique';

  @override
  String get analyticsMovedWeightKg => 'Poids déplacé (kg)';

  @override
  String get analyticsWorkSets => 'Ensembles de travail';

  @override
  String get analyticsVolumeContextWithSets =>
      'Poids déplacé = poids x répétitions. Passez aux ensembles de travaux pour une charge basée sur le nombre.';

  @override
  String get analyticsVolumeContextTonnageOnly =>
      'Cette vue utilise le poids déplacé (poids x répétitions).';

  @override
  String get analyticsKpisHeader => 'KPI';

  @override
  String get analyticsTrainingDaysPerWeek => 'Jours de formation/semaine';

  @override
  String get analyticsLast4Weeks => 'les 4 dernières semaines';

  @override
  String get analyticsRhythm => 'Rythme';

  @override
  String get analyticsVsPrior4Weeks => 'vs les 4 semaines précédentes';

  @override
  String get analyticsRollingConsistency => 'Cohérence de roulement';

  @override
  String get analyticsWeeksAtLeast2Workouts =>
      'semaines avec au moins 2 séances';

  @override
  String get analyticsInTimeframe => 'Dans la période';

  @override
  String get analyticsVsPriorPeriod => 'vs période précédente';

  @override
  String get analyticsCalendarExplainer =>
      'La couleur indique les séances par jour.';

  @override
  String get analyticsSelectDayPrompt =>
      'Sélectionnez un jour pour inspecter le nombre de sessions.';

  @override
  String analyticsSelectedDayWorkouts(String date, int count) {
    return '$date : $count sessions';
  }

  @override
  String get analyticsTotalSessions => 'Nombre total de séances';

  @override
  String get analyticsPlaceholderWeightValue => '82,5';

  @override
  String get analyticsPlaceholderWeightTrend => 'kg (-0,5)';

  @override
  String get analyticsPlaceholderCaloriesValue => '2 450';

  @override
  String get analyticsPlaceholderCaloriesUnit => 'kcal/jour';

  @override
  String get analyticsMuscleWeeklySets => 'Ensembles hebdomadaires';

  @override
  String get analyticsMuscleTopFrequency => 'Fréquence la plus élevée';

  @override
  String get analyticsPerWeekAbbrev => 'semaine';

  @override
  String get analyticsKeepTrackingUnlockInsights =>
      'Continuez à suivre pour débloquer des informations.';

  @override
  String get analyticsGuidanceNoClearWeakPoint =>
      'Orientation : Pas de point faible évident sur cette période.';

  @override
  String analyticsGuidanceLowerEmphasis(String muscles) {
    return 'Conseils : Moins d\'accent récemment mis sur les $muscles.';
  }

  @override
  String get analyticsPeriodLabel => 'Période';

  @override
  String get analyticsCoverageMuscles => 'Muscles';

  @override
  String get analyticsCoverageMovementPatterns => 'Mouvements';

  @override
  String get analyticsWorkingSetsByMuscle => 'Séries de travail par muscle';

  @override
  String get analyticsWorkingSetsByPattern => 'Séries de travail par mouvement';

  @override
  String get analyticsPrimaryMuscleCoverageCaption =>
      'Affiche uniquement les séries normales et à l’échec terminées pour les muscles principaux.';

  @override
  String get analyticsMovementPatternCoverageCaption =>
      'Affiche les séries normales et à l’échec terminées par mouvement.';

  @override
  String get analyticsUnclassified => 'Non classé';

  @override
  String get analyticsPatternOther => 'Autre';

  @override
  String analyticsAverageWorkingSetsPerWeek(String value) {
    return 'Ø $value séries de travail par semaine';
  }

  @override
  String get analyticsFrequencyWorkingSetFooter =>
      'La fréquence compte les jours avec au moins une série de travail pour ce muscle.';

  @override
  String analyticsAverageFrequencyPerWeek(String value) {
    return 'Fréquence moyenne : $value / sem.';
  }

  @override
  String analyticsTotalWorkingSets(String value) {
    return '$value séries de travail';
  }

  @override
  String get analyticsEquivalentSetsExplainer =>
      'Les ensembles durs équivalents utilisent une pondération primaire x1,0 et secondaire x0,3. La fréquence ne compte que les jours atteignant >= 1,0 ensembles équivalents.';

  @override
  String get analyticsWeeklySetsByMuscle => 'Ø Séries hebdomadaires par muscle';

  @override
  String get analyticsFrequencyByMuscle => 'Fréquence par muscle';

  @override
  String get analyticsRecentDistributionHeatmap =>
      'Carte thermique de distribution récente';

  @override
  String get analyticsRadarOverviewTitle => 'Aperçu des radars';

  @override
  String get analyticsRadarVolumeCaption =>
      'Affiche la répartition relative du volume entre les muscles pour un résumé rapide en un coup d\'œil.';

  @override
  String get analyticsGuidanceTitle => 'Conseils';

  @override
  String get analyticsGuidanceDirectionalDisclaimer =>
      'Il s\'agit d\'un guidage directionnel basé sur votre distribution d\'ensemble récente, et non d\'un diagnostic absolu.';

  @override
  String get analyticsGuidanceSoftenedDisclaimer =>
      'Les informations sont intentionnellement adoucies jusqu\'à ce que suffisamment de données soient disponibles.';

  @override
  String analyticsWeekTotalEquivalentSets(String value) {
    return 'Ø $value séries équivalentes par semaine';
  }

  @override
  String get analyticsFrequencyRuleFooter =>
      'La fréquence ne compte que les jours où le muscle a atteint >= 1,0 séries équivalentes.';

  @override
  String liveWorkoutE1rmCurrentSet(String value, Object unit) {
    return 'e1RM $value $unit';
  }

  @override
  String liveWorkoutE1rmBestSession(String value, Object unit) {
    return 'Meilleur e1RM cette session : $value $unit';
  }

  @override
  String liveWorkoutE1rmVsLastSession(String delta, Object unit) {
    return 'vs dernière séance : $delta $unit';
  }

  @override
  String get bodyNutritionCorrelationTitle => 'Tendances corps et nutrition';

  @override
  String get metricsWeightChange => 'Changement de poids';

  @override
  String get analyticsKcalPerDay => 'kcal/jour';

  @override
  String get analyticsDaysWithWeightData => 'jours avec du poids';

  @override
  String get analyticsDayUnitLabel => 'jours';

  @override
  String get analyticsPerDayLabel => 'par jour';

  @override
  String get analyticsEffectiveRangeLabel => 'Portée efficace';

  @override
  String get analyticsAxisXLabel => 'X';

  @override
  String get analyticsAxisYLabel => 'Oui';

  @override
  String get analyticsHighConfidenceLabel => 'Modèle de confiance plus élevée';

  @override
  String get analyticsLowConfidenceLabel => 'Modèle de confiance inférieure';

  @override
  String get analyticsObservedPatternLabel => 'Modèle observé';

  @override
  String get analyticsBodyNutritionTrendContext =>
      'Poids et calories au fil du temps';

  @override
  String analyticsBodyNutritionTrendContextHint(Object unit) {
    return 'Le graphique met à l\'échelle chaque série pour s\'adapter au même espace ; les info-bulles affichent les valeurs brutes en $unit et en kcal.';
  }

  @override
  String analyticsBodyNutritionNormalizedHint(Object unit) {
    return 'Le graphique met à l\'échelle le poids et les calories pour s\'adapter au même espace ; les info-bulles affichent les valeurs brutes en $unit et en kcal.';
  }

  @override
  String analyticsBodyNutritionTotalWeightLabel(Object unit) {
    return 'Poids total ($unit)';
  }

  @override
  String get analyticsBodyNutritionTotalCaloriesLabel =>
      'Calories totales (kcal)';

  @override
  String analyticsWeightTrendLabel(String unit) {
    return 'Poids ($unit)';
  }

  @override
  String get analyticsCaloriesTrendLabel => 'Calories (kcal)';

  @override
  String get analyticsInterpretationTitle => 'Interprétation';

  @override
  String get analyticsBodyNutritionConfidenceHighHint =>
      'La couverture des données dans cette plage est suffisamment forte pour une lecture de modèle plus fiable.';

  @override
  String get analyticsBodyNutritionConfidenceModerateHint =>
      'La couverture des données est modérée. Les tendances constituent un contexte utile, mais continuez à les enregistrer pour renforcer votre confiance.';

  @override
  String get analyticsBodyNutritionConfidenceLowHint =>
      'La couverture des données dans cette plage est encore limitée, il faut donc considérer cela comme un contexte précoce.';

  @override
  String get analyticsBodyNutritionLowConfidenceNudge =>
      'Continuez à enregistrer régulièrement votre poids et vos calories pour améliorer votre confiance.';

  @override
  String get analyticsBodyNutritionInterpretationConfidenceHigh =>
      'Confiance dans l’interprétation : plus élevée. Utilisez-le comme contexte de tendance, et non comme énoncé de cause directe.';

  @override
  String get analyticsBodyNutritionInterpretationConfidenceLow =>
      'Confiance dans l’interprétation : inférieure. Utilisez-le comme signal de modèle précoce et continuez à suivre.';

  @override
  String get analyticsCorrelationDisclaimer =>
      'Cette vue fournit un contexte de tendance. Cela ne prouve pas que les changements de calories entraînent directement des changements de poids.';

  @override
  String get analyticsInsightStableWeightCaloriesUp =>
      'La tendance du poids est stable tandis que les calories moyennes augmentent.';

  @override
  String get analyticsInsightWeightUpCaloriesUp =>
      'Le poids tend à augmenter parallèlement à un apport calorique moyen plus élevé.';

  @override
  String get analyticsInsightCaloriesDownWeightStable =>
      'La réduction récente des calories n’a pas encore clairement modifié la tendance en matière de poids.';

  @override
  String get analyticsInsightWeightDownCaloriesDown =>
      'Le poids tend à diminuer parallèlement à une baisse de l’apport calorique moyen.';

  @override
  String get analyticsInsightMixedPattern =>
      'Les tendances en matière de poids et de calories sont mitigées sans encore de relation claire.';

  @override
  String get analyticsInsightNotEnoughData =>
      'Pas encore assez de données cohérentes pour une lecture de tendance significative.';

  @override
  String get analyticsModerateConfidenceLabel => 'Modèle de confiance modérée';

  @override
  String get analyticsInsufficientConfidenceLabel =>
      'Confiance insuffisante des données';

  @override
  String get analyticsTrendRising => 'Soulèvement';

  @override
  String get analyticsTrendFalling => 'Chute';

  @override
  String get analyticsTrendStable => 'Écurie';

  @override
  String get analyticsTrendUnclear => 'Peu clair';

  @override
  String get analyticsRelationshipAlignedCut =>
      'La baisse de la consommation et la baisse du poids corporel sont alignées.';

  @override
  String get analyticsRelationshipAlignedBulk =>
      'Une consommation plus élevée et une augmentation du poids corporel sont alignées.';

  @override
  String get analyticsRelationshipStableMaintenance =>
      'Le poids et la consommation semblent globalement stables.';

  @override
  String get analyticsRelationshipMixed =>
      'Les signaux sont mélangés ou retardés.';

  @override
  String get analyticsRelationshipInsufficient =>
      'Pas encore assez de chevauchement cohérent pour classer le motif.';

  @override
  String analyticsBasedOnDataCoverage(int weightDays, int calorieDays) {
    return 'Basé sur $weightDays pesées et $calorieDays jours caloriques';
  }

  @override
  String get restTimerNotificationTitle => 'Reste terminé';

  @override
  String get restTimerNotificationBody =>
      'Votre minuteur de pause est terminé. Prêt pour le prochain set.';

  @override
  String get onboardingContinueSetup => 'Configurer le profil';

  @override
  String get onboardingRestoreFromBackup =>
      'Restaurer à partir d\'une sauvegarde';

  @override
  String get onboardingRestoreImporting => 'Importation de la sauvegarde...';

  @override
  String get onboardingRestoreSuccess => 'Sauvegarde restaurée avec succès !';

  @override
  String get onboardingRestoreFailed =>
      'L\'importation a échoué. Veuillez vérifier le fichier et réessayer.';

  @override
  String get onboardingRestoreFromICloud => 'Restaurer depuis iCloud';

  @override
  String get onboardingRestoreICloudSuccess =>
      'La sauvegarde iCloud a été restaurée avec succès !';

  @override
  String get onboardingRestoreICloudFailed =>
      'La restauration iCloud a échoué. Vérifiez votre connexion et réessayez.';

  @override
  String get finishWorkoutTitleLabel => 'Titre de l\'entraînement';

  @override
  String get finishWorkoutNotesLabel => 'Remarques (facultatif)';

  @override
  String get finishWorkoutNotesHint => 'Comment s’est passé l’entraînement ?';

  @override
  String get sleepSectionTitle => 'Dormir';

  @override
  String get sleepSectionSubtitleDayEntry =>
      'Aperçu de la journée et détails détaillés';

  @override
  String get sleepSectionSubtitleAllEntry =>
      'Les vues du jour, de la semaine et du mois du sommeil sont disponibles à partir de cette entrée';

  @override
  String get sleepScopeDay => 'Jour';

  @override
  String get sleepScopeWeek => 'Semaine';

  @override
  String get sleepScopeMonth => 'Mois';

  @override
  String get sleepWeekSummaryTitle => 'Résumé de la semaine';

  @override
  String get sleepMonthSummaryTitle => 'Résumé du mois';

  @override
  String get sleepSleepWindowTitle => 'Fenêtre de veille';

  @override
  String get sleepDailyScoreTitle => 'Score quotidien';

  @override
  String get sleepMonthDailyScoreStatesTitle => 'États de score quotidiens';

  @override
  String sleepMeanScoreLabel(String value) {
    return 'Score moyen : $value';
  }

  @override
  String get sleepHubScoreLabel => 'Score de sommeil';

  @override
  String get sleepHubAverageLabel => 'Moyenne';

  @override
  String get sleepHubBedtimeLabel => 'Heure du coucher';

  @override
  String get sleepHubInterruptionsLabel => 'Interruptions';

  @override
  String sleepHubInterruptionsSummary(int count, String duration) {
    return '$count réveils, $duration au total';
  }

  @override
  String sleepWeekdayAvgDurationLabel(String value) {
    return 'Durée moyenne en semaine : $value';
  }

  @override
  String sleepWeekendAvgDurationLabel(String value) {
    return 'Durée moyenne du week-end : $value';
  }

  @override
  String get sleepWeekNoScoredNights =>
      'Aucune nuit de sommeil notée n\'est encore disponible cette semaine.';

  @override
  String get sleepMonthNoScoredNights =>
      'Aucune nuit de sommeil notée n\'est encore disponible ce mois-ci.';

  @override
  String get sleepSettingsSectionTitle => 'Dormir';

  @override
  String get sleepEnableTrackingTitle => 'Activer le suivi du sommeil';

  @override
  String get sleepEnableTrackingSubtitle =>
      'Lisez le sommeil et la fréquence cardiaque nocturne à partir de Health Connect / HealthKit';

  @override
  String get sleepHealthConnectionStatusTitle => 'État de la connexion santé';

  @override
  String get sleepRequestAccessTitle => 'Demander l\'accès';

  @override
  String get sleepRequestAccessSubtitle =>
      'Demander ou redemander des autorisations de sommeil/fréquence cardiaque';

  @override
  String get sleepImportNowTitle =>
      'Importez les données de sommeil maintenant';

  @override
  String get sleepImportNowSubtitle =>
      'Importer toutes les données de sommeil disponibles (à tout moment)';

  @override
  String get sleepRawImportsTitle =>
      'Afficher les importations brutes de sommeil';

  @override
  String get sleepRawImportsSubtitle =>
      'Afficher les charges utiles Health Connect récentes';

  @override
  String get sleepDataStatusTitle => 'Statut des données';

  @override
  String get sleepDataStatusSubtitle =>
      'Autorisations accordées. Si aucune veille n\'apparaît encore, exécutez une importation manuelle ci-dessous.';

  @override
  String get sleepDataStatusSubtitleIos =>
      'Connexion active. Si des données manquent (0 sessions importées), vérifiez manuellement les autorisations de lecture dans l\'application Apple Health.';

  @override
  String get sleepNoPermissionSubtitle =>
      'Des autorisations de sommeil et de fréquence cardiaque sont requises pour importer des données de sommeil.';

  @override
  String get sleepFeatureUnavailableTitle => 'Fonctionnalité indisponible';

  @override
  String get sleepFeatureUnavailableSubtitle =>
      'L’importation du sommeil n’est pas disponible sur cet appareil ou Health Connect n’est pas installé.';

  @override
  String get sleepNoRawImportsFound =>
      'Aucune importation de sommeil brut n\'a encore été trouvée.';

  @override
  String get sleepRawImportsSheetTitle =>
      'Importations de sommeil brut (dernières)';

  @override
  String sleepImportFinishedSessions(int count) {
    return 'Importation du sommeil terminée ($count sessions).';
  }

  @override
  String get sleepImportUnavailableCheckPermissions =>
      'L\'importation du sommeil n\'est pas disponible. Vérifiez les autorisations.';

  @override
  String get sleepStatusChecking =>
      'Vérification de l\'état des autorisations…';

  @override
  String get sleepStatusReady => 'Prêt';

  @override
  String get sleepStatusDenied => 'Refusé';

  @override
  String get sleepStatusPartial => 'Accès partiel';

  @override
  String get sleepStatusUnavailable => 'Indisponible sur cet appareil';

  @override
  String get sleepStatusNotInstalled => 'Health Connect n\'est pas installé';

  @override
  String get sleepStatusTechnicalError => 'Erreur technique';

  @override
  String get sleepConnectHealthDataTitle => 'Connecter les données de santé';

  @override
  String get sleepConnectHealthDataMessage =>
      'Connectez HealthKit ou Health Connect pour importer des enregistrements de sommeil.';

  @override
  String get sleepPermissionDeniedTitle => 'Autorisation refusée';

  @override
  String get sleepPermissionDeniedMessage =>
      'Les autorisations de veille sont refusées. Ouvrez les paramètres pour accorder l’accès.';

  @override
  String get sleepSourceUnavailableTitle => 'Source indisponible';

  @override
  String get sleepSourceUnavailableMessage =>
      'La source de données de veille n\'est pas disponible ou n\'est pas installée sur cet appareil.';

  @override
  String get sleepEmptyDayNoData =>
      'Aucune donnée sur le sommeil disponible pour cette journée.';

  @override
  String get sleepEmptyDayConnectMessage =>
      'Connectez Health Connect/HealthKit dans Paramètres et importez les données de sommeil récentes.';

  @override
  String get sleepOpenSettingsButton => 'Ouvrir les paramètres';

  @override
  String get sleepImportNowButton => 'Importer maintenant';

  @override
  String get sleepImportFinishedRefreshing =>
      'L\'importation du sommeil est terminée. Rafraîchissant...';

  @override
  String get sleepImportUnavailableSettingsHint =>
      'L\'importation du sommeil n\'est pas disponible. Vérifiez les autorisations dans Paramètres.';

  @override
  String get sleepTimelineTitle => 'Chronologie';

  @override
  String get sleepTimelineUnavailable =>
      'Aucun calendrier de scène disponible pour cette soirée.';

  @override
  String get sleepSessionTypeCore => 'Sommeil de base';

  @override
  String get sleepSessionTypeNap => 'Somme';

  @override
  String get sleepIntervalsDrawerTitle => 'Intervalles de sommeil';

  @override
  String get sleepStageDeepLabel => 'Profond';

  @override
  String get sleepStageLightLabel => 'Lumière';

  @override
  String get sleepStageRemLabel => 'REM';

  @override
  String get sleepStageAwakeLabel => 'Éveillé';

  @override
  String get sleepScoreCardTitle => 'Qualité du sommeil';

  @override
  String get sleepScoreUnavailableForNight =>
      'Score indisponible pour cette soirée.';

  @override
  String sleepScoreCompletenessLabel(String value) {
    return 'Complétude du score : $value';
  }

  @override
  String get sleepQualityGood => 'Bien';

  @override
  String get sleepQualityAverage => 'Moyenne';

  @override
  String get sleepQualityPoor => 'Pauvre';

  @override
  String get sleepQualityUnavailable => 'Indisponible';

  @override
  String get sleepQualitySubtitleGood =>
      'La reprise a semblé forte du jour au lendemain.';

  @override
  String get sleepQualitySubtitleAverage =>
      'Le sommeil était correct et pouvait être amélioré.';

  @override
  String get sleepQualitySubtitlePoor =>
      'Les signaux de reprise étaient faibles ce soir.';

  @override
  String get sleepQualitySubtitleUnavailable =>
      'Pas assez de données pour marquer ce soir.';

  @override
  String get sleepQualityRegularityNotContributing =>
      'La régularité n\'a pas contribué (<5 jours valables).';

  @override
  String get sleepQualityRegularityPreliminary =>
      'La régularité est préliminaire (5-6 jours valables).';

  @override
  String sleepQualityRegularityStable(int days) {
    return 'La régularité est stable ($days jours).';
  }

  @override
  String sleepRegularityNightView(int count) {
    return '$count-vue de nuit';
  }

  @override
  String get sleepMetricUnavailable => 'Indisponible';

  @override
  String get sleepMetricDurationTitle => 'Durée';

  @override
  String get sleepMetricHeartRateTitle => 'Fréquence cardiaque';

  @override
  String get sleepMetricRegularityTitle => 'Régularité';

  @override
  String get sleepMetricDepthTitle => 'Profondeur';

  @override
  String get sleepMetricInterruptionsTitle => 'Interruptions du sommeil';

  @override
  String get sleepMetricDepthLowConfidence => 'Faible confiance';

  @override
  String get sleepMetricDepthStagesAvailable => 'Étapes disponibles';

  @override
  String get sleepDurationUnavailable =>
      'Les données de durée ne sont pas disponibles.';

  @override
  String get sleepDurationStatusWithinTarget => 'Dans la cible';

  @override
  String get sleepDurationStatusBelowTarget => 'En dessous de l\'objectif';

  @override
  String get sleepDurationSubtitle =>
      'Votre durée totale de sommeil pour cette nuit.';

  @override
  String get sleepDurationBenchmarkHint =>
      'Les adultes réussissent souvent mieux avec environ 7 à 9 heures. Cette référence vous aide à voir où se situe votre nuit dans cette plage.';

  @override
  String get sleepDepthUnavailable =>
      'Les données de profondeur ne sont pas disponibles.';

  @override
  String get sleepDepthConfidenceTooLow =>
      'La confiance dans la scène est trop faible pour une analyse fiable de la profondeur.';

  @override
  String get sleepDepthBreakdownUnavailable =>
      'La répartition de la durée de l\'étape n\'est pas disponible pour cette nuit.';

  @override
  String get sleepDepthRatingRestorative => 'Réparateur';

  @override
  String get sleepDepthRatingLightLeaning => 'Tendance à la lumière';

  @override
  String sleepDepthStageConfidenceLabel(String value) {
    return 'Confiance de l\'étape : $value';
  }

  @override
  String get sleepDepthSubtitle =>
      'Distribution des étapes basée sur des segments de chronologie dérivés.';

  @override
  String get sleepInterruptionsUnavailable =>
      'Les données sur les interruptions ne sont pas disponibles.';

  @override
  String get sleepInterruptionsStatusNoneDetected => 'Aucun détecté';

  @override
  String get sleepInterruptionsStatusDetected => 'Détecté';

  @override
  String get sleepInterruptionsSubtitle =>
      'Interruptions de réveil qualificatives pendant la nuit.';

  @override
  String get sleepInterruptionsTotalWakeDuration => 'Durée totale de réveil';

  @override
  String get sleepInterruptionsFootnote =>
      'Cette vue inclut uniquement les interruptions qualifiées des sorties d’analyse dérivées.';

  @override
  String get sleepRegularityUnavailable =>
      'Les données de régularité ne sont pas disponibles.';

  @override
  String sleepRegularityNightRange(int count) {
    return 'Plage de $count nuit';
  }

  @override
  String get sleepRegularityStatusSufficientTrend =>
      'Données de tendance suffisantes';

  @override
  String get sleepRegularityStatusLimitedTrend =>
      'Données de tendance limitées';

  @override
  String get sleepRegularitySubtitle =>
      'Fenêtres d’heure de coucher et de réveil pour les nuits récentes.';

  @override
  String get sleepRegularityAverageBedtime => 'Heure moyenne du coucher';

  @override
  String get sleepRegularityAverageWake => 'Sillage moyen';

  @override
  String get sleepHeartRateUnavailable =>
      'Les données de fréquence cardiaque pendant le sommeil ne sont pas disponibles.';

  @override
  String get sleepHeartRateStatusNoSampleSeries =>
      'Aucune série d\'échantillons pour cette nuit';

  @override
  String get sleepHeartRateStatusBaselineNotEstablished =>
      'Base de référence non établie';

  @override
  String get sleepHeartRateStatusComparisonUnavailable =>
      'Comparaison de base indisponible';

  @override
  String get sleepHeartRateStatusBelowBaseline =>
      'En dessous de la ligne de base';

  @override
  String get sleepHeartRateStatusAboveBaseline =>
      'Au-dessus de la ligne de base';

  @override
  String get sleepHeartRateNoSamplesText =>
      'Aucun échantillon persistant de fréquence cardiaque pendant le sommeil n\'est disponible pour cette nuit.';

  @override
  String get sleepHeartRateBaselineNotEstablishedText =>
      'Base de référence pas encore établie. Ceci est neutre et attendu dès le début.';

  @override
  String get sleepHeartRateComparisonUnavailableText =>
      'La comparaison de base n\'est actuellement pas disponible pour cette nuit.';

  @override
  String sleepHeartRateDeltaText(String direction, String delta, String unit) {
    return 'Votre FC de sommeil est la référence de $direction par $delta $unit.';
  }

  @override
  String get sleepHeartRateDirectionBelow => 'ci-dessous';

  @override
  String get sleepHeartRateDirectionAbove => 'au-dessus de';

  @override
  String get sleepHeartRateComparedBaselineSubtitle =>
      'Par rapport à votre base de sommeil établie.';

  @override
  String get sleepHeartRateNoBaselineSubtitle =>
      'La ligne de base n’est pas encore établie. C\'est neutre.';

  @override
  String get sleepHeartRateSamplesUnavailable =>
      'Aucun échantillon de fréquence cardiaque n\'a été stocké pour cette nuit. Le graphique de tendance n\'est pas disponible.';

  @override
  String sleepHeartRateDashedLineHint(String value, String unit) {
    return 'La ligne pointillée montre la ligne de base ($value $unit).';
  }

  @override
  String get sleepBpmUnit => 'bpm';

  @override
  String get sleepRawImportImportedAt => 'Importé à';

  @override
  String get sleepRawImportStatus => 'Statut';

  @override
  String get sleepRawImportSource => 'Source d’importation';

  @override
  String get sleepRawImportApp => 'Application';

  @override
  String get sleepRawImportConfidence => 'Confiance';

  @override
  String get sleepRawImportPayload => 'Charge utile';

  @override
  String get adaptiveBodyweightTargetSectionTitle =>
      'Objectif de poids corporel adaptatif';

  @override
  String get adaptiveRecommendationSettingsSectionTitle =>
      'Paramètres de recommandation';

  @override
  String get adaptiveGoalDirectionLabel => 'Direction du but';

  @override
  String get adaptiveGoalLose => 'Perdre du poids';

  @override
  String get adaptiveGoalMaintain => 'Maintenir le poids';

  @override
  String get adaptiveGoalGain => 'Prendre du poids';

  @override
  String adaptiveRatePerWeek(String value, Object unit) {
    return '$value $unit/semaine';
  }

  @override
  String get adaptivePriorActivityLabel => 'Activité quotidienne de base';

  @override
  String get adaptivePriorActivityLow => 'Faible activité';

  @override
  String get adaptivePriorActivityModerate => 'Activité modérée';

  @override
  String get adaptivePriorActivityHigh => 'Haute activité';

  @override
  String get adaptivePriorActivityVeryHigh => 'Très forte activité';

  @override
  String get adaptivePriorActivityHelpIntro =>
      'Activité quotidienne de base uniquement (séparée du cardio supplémentaire) :';

  @override
  String get adaptivePriorActivityHelpLowLine =>
      'Faible : principalement assis, étudiant/élève ou routine de bureau.';

  @override
  String get adaptivePriorActivityHelpModerateLine =>
      'Modéré : mixte assis, marchant et debout.';

  @override
  String get adaptivePriorActivityHelpHighLine =>
      'Élevé : beaucoup de temps debout/marché ou un travail physiquement actif.';

  @override
  String get adaptivePriorActivityHelpVeryHighLine =>
      'Très élevé : routine/travail très exigeant en mouvements avec une activité quotidienne constamment élevée.';

  @override
  String get adaptiveExtraCardioLabel =>
      'Cardio/endurance supplémentaire en dehors de l\'application';

  @override
  String get adaptiveExtraCardioOption0 => '0 h/semaine';

  @override
  String get adaptiveExtraCardioOption1 => '1h/semaine';

  @override
  String get adaptiveExtraCardioOption2 => '2h/semaine';

  @override
  String get adaptiveExtraCardioOption3 => '3h/semaine';

  @override
  String get adaptiveExtraCardioOption5 => '5h/semaine';

  @override
  String get adaptiveExtraCardioOption7Plus => '7+ heures/semaine';

  @override
  String get adaptiveExtraCardioHelp =>
      'Incluez le jogging, la course à pied, le vélo, la natation ou d\'autres séances d\'endurance non enregistrées comme entraînements Train Libre.';

  @override
  String get onboardingAdaptiveGoalTitle =>
      'Recommandation nutritionnelle adaptative';

  @override
  String get onboardingAdaptiveGoalSubtitle =>
      'Définissez votre direction et votre tarif hebdomadaire. Nous créons une recommandation de départ conservatrice et l\'adaptons avec vos journaux.';

  @override
  String get adaptiveRecommendationGenerating => 'Générateur...';

  @override
  String get adaptiveRecommendationRefresh => 'Actualiser la recommandation';

  @override
  String get onboardingAdaptiveSummaryEmpty =>
      'Définissez vos objectifs et appuyez sur Actualiser pour prévisualiser votre recommandation de départ.';

  @override
  String get onboardingAdaptiveSummaryTitle => 'Aperçu de la recommandation';

  @override
  String onboardingAdaptiveSummaryCalories(int value) {
    return 'Calories : $value kcal';
  }

  @override
  String onboardingAdaptiveSummaryProtein(int value) {
    return 'Protéine : $value g';
  }

  @override
  String onboardingAdaptiveSummaryCarbs(int value) {
    return 'Glucides : $value g';
  }

  @override
  String onboardingAdaptiveSummaryFat(int value) {
    return 'Graisse : $value g';
  }

  @override
  String onboardingAdaptiveSummaryConfidence(String value) {
    return 'Base de données : $value';
  }

  @override
  String get onboardingAdaptiveSummaryApply =>
      'Appliquer aux objectifs quotidiens';

  @override
  String get onboardingAdaptiveSummaryApplied =>
      'Appliqué aux objectifs quotidiens';

  @override
  String get onboardingBodyFatPageTitle => '% de graisse corporelle';

  @override
  String get onboardingBodyFatPageSubtitle =>
      'Étape facultative : saisissez une estimation approximative si vous la connaissez.';

  @override
  String get onboardingBodyFatOptionalLabel =>
      '% de graisse corporelle (facultatif)';

  @override
  String get onboardingBodyFatOptionalHelper =>
      'Facultatif : ne saisissez cette valeur que si vous connaissez à peu près votre valeur. Le laisser vide, c\'est bien. Cela permet de personnaliser la recommandation initiale.';

  @override
  String get onboardingBodyFatHelpAction => 'Comment puis-je estimer cela ?';

  @override
  String get bodyFatGuidanceTitle => '% de graisse corporelle';

  @override
  String get bodyFatGuidanceIntro =>
      'Le pourcentage de graisse corporelle ne peut être estimé qu’approximativement à partir de l’apparence. Il s\'agit uniquement d\'une orientation, pas d\'un diagnostic précis.';

  @override
  String get bodyFatGuidanceDisclaimer =>
      'L\'apparence peut varier considérablement pour un même niveau de graisse corporelle en raison de la masse musculaire, de la répartition des graisses, de la génétique, de la rétention d\'eau, de la posture et de l\'éclairage.';

  @override
  String get bodyFatGuidanceSexLabel => 'Sexe de référence';

  @override
  String bodyFatGuidancePercent(int percent) {
    return '$percent%';
  }

  @override
  String get bodyFatGuidanceMale10 => 'Définition très simple et claire.';

  @override
  String get bodyFatGuidanceMale15 => 'Athlétique, visiblement défini.';

  @override
  String get bodyFatGuidanceMale20 => 'Sportif, légèrement plus doux.';

  @override
  String get bodyFatGuidanceMale25 =>
      'Moins de définition, plus de douceur à la taille et au ventre.';

  @override
  String get bodyFatGuidanceMale30 => 'Clairement plus doux, plus rond.';

  @override
  String get bodyFatGuidanceMale35 =>
      'Très doux, presque aucune définition visible.';

  @override
  String get bodyFatGuidanceMale40 =>
      'Aspect fortement plus rond, pas de définition visible.';

  @override
  String get bodyFatGuidanceFemale15 => 'Très maigre, très défini.';

  @override
  String get bodyFatGuidanceFemale20 => 'Mince et athlétique.';

  @override
  String get bodyFatGuidanceFemale25 => 'Ajusté, légèrement doux.';

  @override
  String get bodyFatGuidanceFemale30 =>
      'Gamme moyenne athlétique à normale, douce et d\'apparence saine.';

  @override
  String get bodyFatGuidanceFemale35 => 'Visiblement plus doux.';

  @override
  String get bodyFatGuidanceFemale40 =>
      'Aspect général nettement plus doux et plus rond.';

  @override
  String get adaptiveRecommendationCardTitle => 'Recommandation adaptative';

  @override
  String get adaptiveRecommendationEmptyBody =>
      'Suivez votre poids et votre nutrition pendant environ une semaine pour débloquer votre première recommandation hebdomadaire.';

  @override
  String adaptiveRecommendationGoalLine(String goal, String rate) {
    return 'Objectif : $goal ($rate)';
  }

  @override
  String adaptiveRecommendationMaintenanceLine(int value) {
    return 'Estimation d\'entretien : $value kcal';
  }

  @override
  String adaptiveRecommendationMaintenanceRangeLine(int lower, int upper) {
    return 'Fourchette probable : $lower - $upper kcal';
  }

  @override
  String get adaptiveRecommendationUncertaintyHintNarrow =>
      'Votre plage de maintenance probable est assez étroite. De petits quarts de travail quotidiens sont normaux.';

  @override
  String get adaptiveRecommendationUncertaintyHintModerate =>
      'Votre plage de maintenance probable est modérée en ce moment. Certains mouvements de semaine en semaine sont normaux.';

  @override
  String get adaptiveRecommendationUncertaintyHintWide =>
      'Votre marge de maintenance probable est encore large. C\'est normal pendant que nous collectons des données plus stables.';

  @override
  String get adaptiveRecommendationStabilizingHint =>
      'Nous sommes encore en train de nous adapter à votre phase récente, cette estimation peut donc bouger plus que d\'habitude.';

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
    return 'Base de données : $value';
  }

  @override
  String adaptiveRecommendationDataBasisLine(
    int windowDays,
    int weightLogs,
    int intakeDays,
  ) {
    return 'Base de données : $windowDays jours, $weightLogs journaux de poids, $intakeDays jours de prise';
  }

  @override
  String adaptiveRecommendationActiveCaloriesLine(int value) {
    return 'Calories actives actuelles : $value kcal';
  }

  @override
  String adaptiveRecommendationCalculatedAtLine(String value) {
    return 'Calculé à : $value';
  }

  @override
  String adaptiveRecommendationNextDueLine(String value) {
    return 'Prochaine recommandation adaptative attendue : $value';
  }

  @override
  String adaptiveRecommendationNextDueShort(String value) {
    return 'Suivant $value';
  }

  @override
  String get adaptiveRecommendationDueNowLine =>
      'Une nouvelle recommandation adaptative est attendue cette semaine.';

  @override
  String get adaptiveRecommendationDueNowShort => 'À rendre cette semaine';

  @override
  String get adaptiveRecommendationMaintenanceLabel => 'Entretien estimé';

  @override
  String get adaptiveRecommendationWhyTitle =>
      'Pourquoi cette recommandation ?';

  @override
  String get adaptiveRecommendationWhySubtitle =>
      'Entretien estimé, qualité des données et détails du calcul';

  @override
  String get adaptiveRecommendationMaintenanceSourceLabel =>
      'Profils journaux antérieurs et récents';

  @override
  String get adaptiveRecommendationMaintenanceUnit => 'kcal/jour';

  @override
  String get adaptiveRecommendationMacroTargetsLabel => 'Cibles recommandées';

  @override
  String get adaptiveRecommendationAlreadyActive => 'Déjà actif';

  @override
  String adaptiveRecommendationTargetChange(String value) {
    return '$value par rapport à l’actuel';
  }

  @override
  String get adaptiveRecommendationTargetCaloriesLabel => 'Kcal cible';

  @override
  String get adaptiveRecommendationDataQualityLabel => 'Qualité des données';

  @override
  String adaptiveRecommendationTrajectoryCorrectionLine(String value) {
    return 'Ajustement de trajectoire : $value kcal/jour';
  }

  @override
  String get adaptiveRecommendationTrajectoryCorrectionExplanation =>
      'Un ajustement limité aide à ramener votre rythme récent de variation du poids vers votre objectif.';

  @override
  String get adaptiveRecommendationRecalculateNowAction =>
      'Recalculer maintenant';

  @override
  String get adaptiveRecommendationRecalculating => 'Recalculer...';

  @override
  String get adaptiveRecommendationApplying => 'Candidature...';

  @override
  String get adaptiveRecommendationApplyAction => 'Appliquer la recommandation';

  @override
  String get adaptiveRecommendationWarningCalorieFloor =>
      'Recommandation limitée par un seuil minimum de sécurité calorique. Examinez les données de profil et les journaux récents avant de postuler.';

  @override
  String get adaptiveRecommendationWarningUnresolvedFood =>
      'Certaines entrées nutritionnelles n\'ont pas pu être entièrement résolues pour les calories. Vérifiez les journaux récents avant de postuler.';

  @override
  String get adaptiveRecommendationWarningLargeAdjustment =>
      'Ajustement important détecté. Veuillez vérifier l\'intégralité de votre journalisation récente avant de postuler.';

  @override
  String get adaptiveRecommendationWarningMacroConstrained =>
      'La répartition macro était limitée par le budget calorique. Vérifiez si votre taux cible est trop agressif.';

  @override
  String get adaptiveRecommendationWarningConservative =>
      'Examen suggéré : la recommandation a été ajustée de manière conservatrice en raison de la variabilité des données.';

  @override
  String get adaptiveRecommendationDataBasisHintDefault =>
      'L’évaluation tient compte des données alimentaires et de poids ainsi que de la stabilité de l’estimation.';

  @override
  String get adaptiveRecommendationDataBasisHintPriorOnly =>
      'Les données disponibles ne permettent pas encore une évaluation fiable.';

  @override
  String get adaptiveRecommendationDataBasisHintSparseWeight =>
      'Les journaux de poids récents sont rares, la qualité des tendances est donc limitée.';

  @override
  String get adaptiveRecommendationDataBasisHintSparseIntake =>
      'Les journaux d’admission récents sont rares, donc l’inférence de maintenance est limitée.';

  @override
  String get adaptiveRecommendationDataBasisHintSparseWeightAndIntake =>
      'Les registres récents de poids et de consommation sont rares, cette recommandation est donc plus conservatrice.';

  @override
  String get adaptiveConfidenceNotEnoughData => 'Données fiables insuffisantes';

  @override
  String get adaptiveConfidenceLow => 'Base de données limitée';

  @override
  String get adaptiveConfidenceMedium => 'Journaux récents utilisables';

  @override
  String get adaptiveConfidenceHigh => 'Journaux récents solides';

  @override
  String get adaptiveRecommendationRecalculatedSnack =>
      'Recommandation recalculée.';

  @override
  String get adaptiveRecommendationAppliedToGoalsSnack =>
      'Recommandation appliquée aux objectifs actifs.';

  @override
  String get adaptiveRecommendationNotAvailableSnack =>
      'Aucune recommandation disponible pour postuler.';

  @override
  String get settingsSectionApp => 'Application';

  @override
  String get settingsAppearanceSubtitle =>
      'Ajustez le thème, le style visuel et l\'haptique';

  @override
  String get settingsShowSugarInDiaryOverviewTitle =>
      'Afficher le sucre dans l\'aperçu du journal';

  @override
  String get settingsShowSugarInDiaryOverviewSubtitle =>
      'Affiche le sucre dans la section supérieure d\'aperçu quotidien';

  @override
  String get settingsOverviewExtraNutrientTitle =>
      'Nutriment supplémentaire dans l\'aperçu';

  @override
  String get settingsOverviewExtraNutrientSubtitle =>
      'Ajoutez un troisième nutriment à l\'aperçu quotidien';

  @override
  String get settingsSectionHealthTracking => 'Santé et suivi';

  @override
  String get healthSettingsTitle => 'Santé';

  @override
  String get onboardingHealthSettingsDescription =>
      'Gérez les pas, le sommeil, le pouls et Apple Santé ou Health Connect';

  @override
  String get healthSettingsStepActive => 'Le suivi des pas est activé';

  @override
  String get healthSettingsStepAvailable =>
      'Les données de pas sont disponibles';

  @override
  String get healthSettingsStepUnavailable =>
      'Les données de pas sont indisponibles';

  @override
  String get healthSettingsSyncPulse => 'Synchroniser le pouls';

  @override
  String healthSettingsPulseSyncResult(int count) {
    return '$count mesures du pouls lues pour la dernière année';
  }

  @override
  String get healthSettingsSyncSteps => 'Synchroniser les pas';

  @override
  String get healthSettingsSyncExport => 'Exporter maintenant';

  @override
  String healthSettingsStepsSyncResult(int count) {
    return '$count segments de pas mis à jour';
  }

  @override
  String healthSettingsSleepSyncResult(int count) {
    return '$count sessions de sommeil importées';
  }

  @override
  String get settingsStepsSubtitle =>
      'Suivi, politique de source et fournisseurs';

  @override
  String get settingsSleepSubtitle =>
      'Importation, autorisations et état de veille';

  @override
  String get settingsPulseSubtitle =>
      'Analyse du pouls et accès à la fréquence cardiaque en option';

  @override
  String get settingsHealthExportSubtitle =>
      'Gérer l’exportation Apple Health et Health Connect';

  @override
  String get settingsSectionNutritionAndData => 'Nutrition et données';

  @override
  String get settingsSectionSupportAbout => 'Assistance / À propos';

  @override
  String get settingsHapticFeedbackTitle => 'Retour haptique';

  @override
  String get settingsHapticFeedbackSubtitle =>
      'Vibrations légères pour les confirmations et l\'attente de l\'IA';

  @override
  String get stepsSettingsEnableTrackingTitle => 'Activer le suivi des étapes';

  @override
  String get stepsSettingsEnableTrackingSubtitle =>
      'Lire les données d\'étape d\'Apple Health / Health Connect';

  @override
  String get stepsSettingsSourcePolicyTitle => 'Politique de source';

  @override
  String get stepsSettingsSourcePolicyAutoDominant =>
      'Automatique (source dominante)';

  @override
  String get stepsSettingsSourcePolicyAutoDominantSubtitle =>
      'Recommandé : utilisez une source par jour pour éviter les chevauchements d\'inflation.';

  @override
  String get stepsSettingsSourcePolicyMaxPerHour =>
      'Fusionner (maximum par heure)';

  @override
  String get stepsSettingsSourcePolicyMaxPerHourSubtitle =>
      'Combinez les sources en prenant la tranche horaire la plus élevée.';

  @override
  String get stepsSettingsProviderFilterTitle => 'Filtre de fournisseur';

  @override
  String get pulseTitle => 'Impulsion';

  @override
  String get pulseChartTitle => 'Pouls au fil du temps';

  @override
  String get pulseRangeLabel => 'Gamme';

  @override
  String get pulseAverageLabel => 'Moyenne';

  @override
  String get pulseRestingLabel => 'Repos';

  @override
  String get pulseEstimatedRestingLabel => 'Pouls au repos estimé';

  @override
  String get pulseEstimateLabel => 'Estimé';

  @override
  String get pulseInsufficientData =>
      'Trop peu d\'échantillons d\'impulsions pour un graphique fiable.';

  @override
  String get pulseMethodNote =>
      'Train Libre utilise le pouls au repos d’Apple Santé ou de Health Connect lorsqu’il est disponible. Sinon, il l’estime à partir des mesures du pouls.';

  @override
  String pulseSampleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count échantillons',
      one: '1 echantillon',
      zero: 'Aucun echantillon',
    );
    return '$_temp0';
  }

  @override
  String get pulseQualityReady => 'Bonne couverture';

  @override
  String get pulseQualityLimited => 'Données limitées';

  @override
  String get pulseQualityInsufficient => 'Très clairsemé';

  @override
  String get pulseQualityNoData => 'Aucune donnée';

  @override
  String get pulseNoDataDisabled =>
      'L\'analyse du pouls est désactivée dans les paramètres.';

  @override
  String get pulseNoDataPermissionDenied =>
      'Une autorisation de fréquence cardiaque est requise pour afficher l\'analyse du pouls.';

  @override
  String get pulseNoDataUnavailable =>
      'Les données de pouls ne sont actuellement pas disponibles sur cet appareil.';

  @override
  String get pulseNoDataQueryFailed =>
      'Impossible de lire les données de pouls.';

  @override
  String get pulseNoDataDefault =>
      'Aucun échantillon de légumineuses n’a été trouvé pour cette période.';

  @override
  String get pulseSettingsEnableTitle => 'Activer l\'analyse du pouls';

  @override
  String get pulseSettingsEnableSubtitle =>
      'Lit les données de fréquence cardiaque pour l\'affichage du pouls uniquement lorsque vous l\'activez.';

  @override
  String get pulseSettingsPermissionTitle =>
      'Autoriser l\'accès à la fréquence cardiaque';

  @override
  String get pulseSettingsPermissionSubtitle =>
      'Autorisez l’accès au pouls et au pouls au repos dans Health Connect.';

  @override
  String get pulseSettingsAnalysisSubtitle =>
      'Affiche la plage, la moyenne et le pouls au repos.';

  @override
  String get pulseSettingsPermissionGranted =>
      'L\'accès à la fréquence cardiaque est prêt.';

  @override
  String get pulseSettingsPermissionFailed =>
      'L\'accès à la fréquence cardiaque n\'a pas été accordé.';

  @override
  String get pulseOptInChip => 'S\'inscrire';

  @override
  String get statisticsPulseDescription =>
      'Plage, moyenne pondérée dans le temps et pouls au repos pour les périodes sélectionnées.';

  @override
  String get statisticsPulseOpenCaption => 'Ouvre l\'analyse du pouls';

  @override
  String get healthExportTitle => 'Exportation de santé';

  @override
  String get healthExportAppleHealthTitle => 'Exportation Apple Santé';

  @override
  String get healthExportHealthConnectTitle => 'Exportation Connexion Santé';

  @override
  String get healthExportDomainNutritionHydration => 'Nutrition & hydratation';

  @override
  String get healthNutritionImportTitle => 'Importer la nutrition';

  @override
  String get healthNutritionImportSubtitle =>
      'Importer les totaux quotidiens d’Apple Santé ou Health Connect dans le journal.';

  @override
  String get healthNutritionImportPolicy =>
      'Les entrées manuelles restent séparées. Les jours importés ne sont pas écrasés après une modification locale et ne sont pas recréés après suppression.';

  @override
  String get healthExportDomainWorkouts => 'Entraînements';

  @override
  String get healthExportStateIdle => 'Inactif';

  @override
  String get healthExportStateExporting => 'Exportation';

  @override
  String get healthExportStateSuccess => 'Succès';

  @override
  String get healthExportStateFailed => 'Échoué';

  @override
  String get healthExportStatePermissionRequired => 'Autorisation requise';

  @override
  String get healthExportStateDisabled => 'Désactivé';

  @override
  String get healthExportResultComplete => 'Exportation terminée';

  @override
  String get healthExportResultFailed => 'Échec de l\'exportation';

  @override
  String get healthExportAppleHealthSubtitle =>
      'Export à sens unique vers Apple Santé. Train Libre lit uniquement ses propres données exportées afin de les remplacer en toute sécurité après modification.';

  @override
  String get healthExportHealthConnectSubtitle =>
      'Exportation unidirectionnelle de Train Libre vers Health Connect';

  @override
  String get healthExportAppleHealthStatusTitle =>
      'Statut d\'exportation d\'Apple Health';

  @override
  String get healthExportHealthConnectStatusTitle =>
      'Statut d\'exportation de Health Connect';

  @override
  String get healthConnectWeightImportTitle =>
      'Importer les mensurations depuis Health Connect';

  @override
  String get healthConnectWeightImportSubtitle =>
      'Importe le poids et la masse grasse enregistrés par les balances et d\'autres apps. Les données Train Libre sont ignorées.';

  @override
  String get appleHealthWeightImportTitle =>
      'Importer les mensurations depuis Apple Santé';

  @override
  String get appleHealthWeightImportSubtitle =>
      'Importe le poids, la masse grasse et le tour de taille depuis Apple Santé. Les données Train Libre sont ignorées.';

  @override
  String get healthConnectWeightImportReady =>
      'Accès à tout l\'historique activé';

  @override
  String get healthConnectWeightImportLimited =>
      'Limité à l\'historique récent disponible';

  @override
  String get healthConnectWeightImportUnavailable =>
      'Health Connect n\'est pas disponible';

  @override
  String get healthConnectWeightImportNow => 'Importer maintenant';

  @override
  String healthConnectWeightImportResult(int imported, int updated) {
    return '$imported importés, $updated mis à jour';
  }

  @override
  String get settingsBaseFoodLanguageTitle =>
      'Langue d\'affichage des aliments';

  @override
  String get settingsBaseFoodLanguageSubtitle =>
      'Choisissez la langue à utiliser pour les noms des aliments de base.';

  @override
  String get settingsBaseFoodLanguageFollowApp =>
      'Suivre la langue de l\'application';

  @override
  String get settingsBaseFoodLanguageEnglish => 'Anglais';

  @override
  String get settingsBaseFoodLanguageGerman => 'Allemand';

  @override
  String get settingsBaseFoodLanguageFrench => 'Français';

  @override
  String get settingsBaseFoodLanguageItalian => 'Italien';

  @override
  String get settingsBaseFoodLanguageJapanese => 'Japonais';

  @override
  String get settingsBaseFoodLanguageSpanish => 'Espagnol';

  @override
  String get settingsBaseFoodLanguageDutch => 'Néerlandais';

  @override
  String get settingsBaseFoodLanguageSwedish => 'Suédois';

  @override
  String get aiModelLabel => 'Modèle';

  @override
  String get aiModelListFallbackTitle => 'Liste de modèles intégrée affichée';

  @override
  String get aiModelListRetry => 'Recharger les modèles';

  @override
  String get aiModelListErrorMissingKey =>
      'Enregistrez votre clé API pour charger les modèles actuels du fournisseur.';

  @override
  String get aiModelListErrorNetwork =>
      'Le fournisseur est injoignable. Vérifiez votre connexion Internet.';

  @override
  String get aiModelListErrorTimeout =>
      'Le fournisseur n\'a pas répondu dans le délai configuré.';

  @override
  String aiModelListErrorAuth(Object status) {
    return 'Le fournisseur a refusé votre clé API (HTTP $status). Vérifiez la clé et ses autorisations.';
  }

  @override
  String aiModelListErrorRateLimit(Object status) {
    return 'Le fournisseur limite les requêtes ou votre quota est épuisé (HTTP $status). Réessayez dans un instant.';
  }

  @override
  String aiModelListErrorHttp(Object status) {
    return 'Le fournisseur a répondu avec HTTP $status.';
  }

  @override
  String get aiModelListErrorResponse =>
      'Impossible de lire la liste de modèles du fournisseur.';

  @override
  String get autoBackupStoragePickerUnavailable =>
      'Sélecteur de stockage indisponible. Veuillez redémarrer/réinstaller complètement l\'application après la mise à jour.';

  @override
  String autoBackupFolderPickerFailed(Object error) {
    return 'Échec du sélecteur de dossier : $error';
  }

  @override
  String get healthExportPermissionDenied => 'Autorisation refusée';

  @override
  String get healthExportAdapterUnavailable => 'Adaptateur indisponible';

  @override
  String get healthExportPlatformUnavailable => 'Plateforme indisponible';

  @override
  String get healthExportPlatformNotInstalled => 'Plateforme non installée';

  @override
  String get healthExportExportDisabled => 'Exportation désactivée';

  @override
  String get onboardingMacrosStepTitle => 'Macronutriments';

  @override
  String get onboardingMacrosStepSubtitle =>
      'Comment est composée votre alimentation ?';

  @override
  String get statisticsProviderAppleHealth => 'Pomme Santé';

  @override
  String get statisticsProviderHealthConnect => 'Connexion Santé';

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
  String get unit_kilograms => 'kilos';

  @override
  String get mealEditorHintExample => 'par ex. Bol de poulet';

  @override
  String get mealEditorNoIngredientsYet =>
      'Aucun pour l\'instant – à venir plus tard';

  @override
  String get foodDetailSavedBaseDb => 'Enregistré (base de données de base)';

  @override
  String foodDetailExportError(Object error) {
    return 'Erreur d\'exportation : $error';
  }

  @override
  String get stepsModulePrevious => 'Précédent';

  @override
  String get stepsModuleNext => 'Suivant';

  @override
  String get stepsModuleTotalSteps => 'Nombre total d\'étapes';

  @override
  String get stepsModuleThisWeek => 'Cette semaine';

  @override
  String get stepsModuleThisMonth => 'Ce mois-ci';

  @override
  String stepsModuleUpdated(String time) {
    return 'Mis à jour $time';
  }

  @override
  String get stepsModuleScopeSwitcherSemantics =>
      'Changer la portée de l\'étape';

  @override
  String get stepsModuleDay => 'Jour';

  @override
  String get stepsModuleWeek => 'Semaine';

  @override
  String get stepsModuleMonth => 'Mois';

  @override
  String get stepsModuleHourlyTimeline => 'Chronologie horaire';

  @override
  String get stepsModuleTotal => 'Total';

  @override
  String get stepsModuleActiveHours => 'Heures d\'activité';

  @override
  String get stepsModulePeakHour => 'Heure de pointe';

  @override
  String get stepsModuleAvgPerDay => 'Moy. / Jour';

  @override
  String get stepsModuleGoalHit => 'Objectif atteint';

  @override
  String get stepsModuleGoalDays => 'Jours d\'objectif';

  @override
  String get diarySyncingSteps => 'Étapes de synchronisation...';

  @override
  String get diaryLoadingSleep => 'Chargement du sommeil...';

  @override
  String get unit_milligrams => 'mg';

  @override
  String get scannerPermissionRequired =>
      'L\'accès à la caméra est requis pour scanner les codes-barres.';

  @override
  String get scannerPermissionPermanentlyDenied =>
      'L\'accès à la caméra est définitivement refusé. Veuillez l\'activer dans les paramètres pour scanner les codes-barres.';

  @override
  String get scannerOpenSettings => 'Ouvrir les paramètres';

  @override
  String get scannerGrantPermission => 'Continuer';

  @override
  String get scannerAlignInstruction =>
      'Alignez le code-barres horizontalement à l\'intérieur de la ligne laser rouge';

  @override
  String get scannerToggleFlash => 'Activer/désactiver le flash';

  @override
  String get about_train_libre => 'À propos de Train Libre';

  @override
  String get legal_notice => 'Mentions légales';

  @override
  String get privacy_policy => 'Charte de confidentialité';

  @override
  String get terms_of_service => 'Conditions d\'utilisation';

  @override
  String get view_in_browser => 'Afficher dans le navigateur';

  @override
  String get legal_document_version => 'Version du document';

  @override
  String get legal_document_last_updated => 'Dernière mise à jour';

  @override
  String get used_libraries => 'Bibliothèques utilisées';

  @override
  String get licensing_info => 'Informations sur la licence';

  @override
  String get project_website => 'Site Web du projet';

  @override
  String get github_repository => 'Dépôt GitHub';

  @override
  String get appleHealthOnboardingPermissions =>
      'Choisissez les fonctions souhaitées. Apple Santé vous demandera les autorisations nécessaires en une seule fois. Les données importées peuvent figurer dans les sauvegardes ou être partagées avec l’IA si vous l’utilisez. Vous pouvez modifier l’accès dans les réglages de l’appareil.';

  @override
  String get health_permission_dialog_title =>
      'Données de santé et confidentialité';

  @override
  String get health_permission_dialog_body =>
      'Train Libre utilise les pas pour les statistiques quotidiennes et hebdomadaires. Les données importées peuvent aussi figurer dans des sauvegardes ou être partagées avec l’IA lorsque vous utilisez cette fonction. Gérez l’accès à la santé dans les réglages de l’appareil.';

  @override
  String get health_permission_continue => 'Continuer';

  @override
  String get health_permission_not_now => 'Pas maintenant';

  @override
  String get welcome_privacy_title => 'Bienvenue et confidentialité';

  @override
  String get welcome_privacy_body =>
      'Pour fournir le suivi des entraînements et des analyses, nous traitons vos données de forme et d\'activité comme décrit dans notre politique de confidentialité.';

  @override
  String get i_agree_to_privacy_policy =>
      'J’accepte expressément le traitement de mes données de forme et de santé pour le suivi des entraînements et les analyses, comme décrit dans la politique de confidentialité. Pour toute question sur le retrait de mon consentement, je peux contacter feedback@schotte.me.';

  @override
  String get i_agree_to_optional_telemetry =>
      '(Optionnel) Je souhaite partager des statistiques d’utilisation pseudonymes. Les événements peuvent inclure des identifiants techniques et des mesures d’utilisation qui peuvent être personnelles ou liées à la santé, même sans mon nom.';

  @override
  String get welcome_back_updated_legal_title =>
      'Bon retour & Politiques mises à jour';

  @override
  String legal_update_body(String version) {
    return 'Nous avons mis à jour notre politique de confidentialité et nos conditions d\'utilisation (Version $version). Pour continuer à utiliser Train Libre, veuillez accepter les conditions mises à jour. Vos données restent conservées sur votre appareil.';
  }

  @override
  String i_agree_to_updated_privacy_policy(String version) {
    return 'J\'accepte expressément la politique de confidentialité mise à jour (v$version) et le traitement de mes données de santé.';
  }

  @override
  String get accept_and_continue => 'Accepter et continuer';

  @override
  String get by_tapping_accept_continue =>
      'En appuyant sur \"Accepter et continuer\", vous acceptez les';

  @override
  String get acceptTermsPrompt => 'J\'accepte les conditions d\'utilisation';

  @override
  String get viewTermsInline => 'Conditions d\'utilisation';

  @override
  String get accept_and_get_started => 'Accepter et commencer';

  @override
  String get by_tapping_accept =>
      'En appuyant sur « Accepter et commencer », vous acceptez nos';

  @override
  String get and_acknowledge => 'et prenez connaissance de notre';

  @override
  String get about_section => 'À propos';

  @override
  String get legal_section => 'Mentions légales et confidentialité';

  @override
  String get aiSettingsInstructionTitle => 'Fonctionnement des fonctions d’IA';

  @override
  String get aiSettingsInstructionBody =>
      'Les fonctions d’IA comprennent le chat et la reconnaissance des repas. Messages, images et contexte sont transmis au modèle utilisé. Le chat peut utiliser un autre fournisseur. Les données enregistrées nécessitent une autorisation, sauf si l’approbation automatique est activée.';

  @override
  String get aiSettingsSetupGuideTitle => 'Guide de configuration';

  @override
  String get aiSettingsSetupGuideBody =>
      'Pour utiliser cette fonctionnalité, vous avez besoin d\'une clé API d\'un fournisseur d\'IA. Google Gemini est utilisé comme exemple principal car il propose actuellement un niveau gratuit pour les développeurs et les utilisateurs.';

  @override
  String get aiSettingsGetApiKeyButton => 'Afficher le guide de configuration';

  @override
  String get legal_document_version_value => '1.2';

  @override
  String get legal_document_last_updated_value => '20 mai 2026';

  @override
  String get muscleChest => 'Pectoraux';

  @override
  String get muscleBack => 'Dos';

  @override
  String get muscleShoulders => 'Épaules';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleQuads => 'Quadriceps';

  @override
  String get muscleHamstrings => 'Ischio-jambiers';

  @override
  String get muscleLegs => 'Jambes';

  @override
  String get muscleArms => 'Bras';

  @override
  String get muscleGlutes => 'Fessiers';

  @override
  String get muscleCalves => 'Mollets';

  @override
  String get muscleLowerBack => 'Bas du dos';

  @override
  String get muscleAbs => 'Abdos';

  @override
  String get muscleAdductors => 'Adducteurs';

  @override
  String get muscleForearms => 'Avant-bras';

  @override
  String get sleepDetailAnalysisHeader => 'Analyse détaillée';

  @override
  String get sleepMetricDurationLabel => 'Durée du sommeil';

  @override
  String get sleepMetricContinuityLabel => 'Continuité (WASO/SE)';

  @override
  String get sleepMetricDepthLabel => 'Profondeur du stade du sommeil';

  @override
  String get sleepMetricTimingLabel => 'Synchronisation circadienne';

  @override
  String get sleepMetricRegularityLabel => 'Régularité';

  @override
  String get sleepBannerTstBottleneck =>
      'Pénalité de durée de sommeil active : votre volume total de sommeil était inférieur à l\'optimum de régénération de 6,5 heures, ce qui limite la libération d\'hormones anabolisantes.';

  @override
  String get sleepBannerRemBottleneck =>
      'Pénalité de déficit de sommeil paradoxal : votre sommeil paradoxal était inférieur à 60 minutes. Cela altère la récupération neuronale et la fraîcheur mentale.';

  @override
  String get sleepBannerN3Bottleneck =>
      'Pénalité de déficit de sommeil profond : manque critique de sommeil profond N3 (<70 min). La réparation physique des tissus musculaires est sous-optimale.';

  @override
  String get sleepBannerTimingBottleneck =>
      'Pénalité de déphasage circadien : votre sommeil en plein milieu s\'est produit après 05h30. Dormir contre l’horloge interne réduit la qualité du sommeil et la sensibilité à l’insuline.';

  @override
  String get sleepBannerDefaultPenalty =>
      'Frein de protection clinique actif : votre volume de sommeil était sous-optimal (<6 h) ou le rythme circadien (début du sommeil) était gravement modifié. Le score total a été limité.';

  @override
  String get infoTdeeTitle => 'Estimateur adaptatif de calories et TDEE';

  @override
  String get infoTdeeExplanation =>
      'Estimation de votre dépense énergétique quotidienne totale (TDEE) en fonction de votre profil, des repas enregistrés et des changements de poids corporel.';

  @override
  String get infoTdeeKeyPoints =>
      '• Utilise vos 14 derniers jours de poids et d\'apports pour estimer le maintien.\n• Traite les premières fluctuations après un changement de phase comme une incertitude supplémentaire.\n• Utilise un ajustement séparé et limité si votre rythme s\'écarte durablement de l\'objectif.';

  @override
  String get infoTdeeTechnicalTitle =>
      'Filtrage récursif bayésien et lissage métabolique';

  @override
  String get infoTdeeTechnicalExplanation =>
      'Train Libre estime le maintien comme un état caché dynamique avec un filtre de Kalman récursif. L\'incertitude hebdomadaire du processus permet de suivre les changements métaboliques réels, tandis que l\'incertitude d\'observation limite les réactions au poids d\'eau et aux journaux incomplets. Après deux écarts de rythme cohérents, un contrôleur séparé et plafonné peut ajuster l\'objectif calorique sans modifier l\'estimation du maintien.';

  @override
  String get infoRecoveryTitle => 'Estimateur de récupération musculaire';

  @override
  String get infoRecoveryExplanation =>
      'Estimation des courbes de préparation et de récupération spécifiques aux muscles en fonction du volume d\'entraînement, de l\'intensité et de la proximité de l\'échec.';

  @override
  String get infoRecoveryKeyPoints =>
      '• Tient compte du stress musculaire qui se chevauche (par exemple, le développé couché compte pour la poitrine, les triceps et les épaules).\n• Ajuste la vitesse de récupération en fonction du RIR/RPE et étend la fenêtre pour les ensembles mis en échec.\n• Calibre les fenêtres de récupération de base en fonction de la taille du groupe musculaire et des propriétés métaboliques.';

  @override
  String get infoRecoveryTechnicalTitle =>
      'Modèle équivalent de fatigue et de décroissance par morceaux';

  @override
  String get infoRecoveryTechnicalExplanation =>
      'Calcule la préparation dynamique via des courbes de décroissance non linéaires. Le suivi du volume répartit automatiquement la charge entre les groupes musculaires primaires et secondaires. La vitesse de récupération évolue en fonction de la proximité de la défaillance (RIR) et applique une extension de délai stricte pour les ensembles amenés à une défaillance absolue.';

  @override
  String get infoScientificReferencesButton =>
      'Voir les références scientifiques et sources';

  @override
  String get infoScientificDisclaimer =>
      'Cette fonctionnalité repose sur la littérature établie en sciences du sport et en modélisation métabolique. La liste complète des sources évaluées par des pairs est disponible sur notre site web.';

  @override
  String get infoAiMealTitle => 'Centre de capture de repas IA';

  @override
  String get infoAiMealExplanation =>
      'En mode catalogue, les suggestions de l’IA sont rapprochées des aliments locaux. Le mode d’estimation directe peut utiliser des valeurs nutritionnelles estimées par l’IA. Vérifiez les résultats avant l’enregistrement.';

  @override
  String get infoAiMealKeyPoints =>
      'En mode catalogue, les suggestions de l’IA sont rapprochées des aliments locaux. Le mode d’estimation directe peut utiliser des valeurs nutritionnelles estimées par l’IA. Vérifiez les résultats avant l’enregistrement.';

  @override
  String get infoAiMealTechnicalTitle =>
      'Hybride BYOK AI et correspondance Jaro-Winkler';

  @override
  String get infoAiMealTechnicalExplanation =>
      'En mode catalogue, les suggestions de l’IA sont rapprochées des aliments locaux. Le mode d’estimation directe peut utiliser des valeurs nutritionnelles estimées par l’IA. Vérifiez les résultats avant l’enregistrement.';

  @override
  String get infoSleepTitle => 'Score de sommeil';

  @override
  String get infoSleepExplanation =>
      'Une estimation basée sur les données disponibles.';

  @override
  String get infoSleepKeyPoints =>
      'Durée, continuité, sommeil profond, REM et régularité contribuent au score.\nLes éléments manquants sont exclus.\nLes phases sont des estimations.';

  @override
  String get infoSleepTechnicalTitle => 'Méthode de calcul';

  @override
  String get infoSleepTechnicalExplanation =>
      'Durée 45 %, continuité 25 %, profond 10 %, REM 10 %, régularité 10 %. Une courte durée peut limiter le score. Ce n’est pas une mesure clinique.';

  @override
  String get tdeeRecalculationNotificationTitle => 'TDEE recalculé';

  @override
  String tdeeRecalculationNotificationBody(
    int calories,
    int protein,
    int carbs,
    int fat,
  ) {
    return 'Nouveaux objectifs quotidiens : $calories kcal | ${protein}g Protéine | ${carbs}g Glucides | ${fat}g Graisse';
  }

  @override
  String recommendationBannerText(String delta) {
    return 'Nouveaux objectifs disponibles ($delta kcal).';
  }

  @override
  String get recommendationBannerApply => 'Appliquer';

  @override
  String get cancelingAndRollingBack =>
      'Annulation, retour en arrière sécurisé...';

  @override
  String get sleepSyncTitle => 'Synchronisation de l\'historique du sommeil...';

  @override
  String get backupExportTitle => 'Exportation de la sauvegarde...';

  @override
  String get backupImportTitle => 'Importation de la sauvegarde...';

  @override
  String progressImportingNight(int index, int total) {
    return 'Importation de la nuit $index/$total...';
  }

  @override
  String progressExportingTable(String table) {
    return 'Exportation de $table...';
  }

  @override
  String progressImportingTable(String table) {
    return 'Restauration de $table...';
  }

  @override
  String get shareDailyLogTitle => 'Journal quotidien';

  @override
  String get shareSleepStartTime => 'Heure de coucher';

  @override
  String get shareSleepEndTime => 'Heure de réveil';

  @override
  String get shareSleepDeep => 'Sommeil profond';

  @override
  String get shareSleepLight => 'Sommeil léger';

  @override
  String get shareSleepRem => 'Sommeil paradoxal';

  @override
  String get shareSleepAwake => 'Éveillé/Interruptions';

  @override
  String get shareTotalWater => 'Total eau/fluides';

  @override
  String get shareNutritionSummary => 'Résumé de la nutrition';

  @override
  String get shareSleepEfficiency => 'Efficacité';

  @override
  String get shareSleepRestingHeartRate => 'Fréquence cardiaque au repos';

  @override
  String get shareAsTextOrCopy => 'Partager / copier sous forme de texte';

  @override
  String get editExercise => 'Modifier l\'exercice';

  @override
  String exerciseCopyCreated(String exerciseName) {
    return 'Copie de \'$exerciseName\' créée.';
  }

  @override
  String get copySystemExerciseTitle => 'Copier l\'exercice système';

  @override
  String get copySystemExerciseBody =>
      'Cet exercice est fourni par le système et ne peut pas être modifié directement. Souhaitez-vous en créer une copie personnalisée pour le modifier ?';

  @override
  String get createCopyAndEdit => 'Créer une copie et modifier';

  @override
  String get profileEdit => 'Modifier le profil';

  @override
  String get selectBirthday => 'Sélectionner la date de naissance';

  @override
  String get exerciseNoteTitle => 'Note de l\'exercice';

  @override
  String get exerciseNoteHint => 'Saisir des notes ou des indices...';

  @override
  String get editExerciseNotes => 'Ajouter/modifier une note';

  @override
  String get workoutNoteAddHint => 'Ajouter une note ici...';

  @override
  String get noteTypeTitle => 'Type de note';

  @override
  String get pinnedExerciseNoteTitle => 'Note d’exercice épinglée';

  @override
  String get pinnedExerciseNoteDescription =>
      'Préremplie à chaque enregistrement de cet exercice.';

  @override
  String get pinnedRoutineNoteTitle => 'Note de routine épinglée';

  @override
  String get pinnedRoutineNoteDescription =>
      'Préremplie uniquement pour cet exercice dans cette routine.';

  @override
  String get workoutExerciseNotesLimit =>
      'Les notes de cet exercice sont trop longues. Raccourcissez une note et réessayez.';

  @override
  String get workoutExerciseNoteTitle => 'Note de séance';

  @override
  String get workoutExerciseNoteDescription =>
      'Concerne uniquement cet exercice dans cette séance.';

  @override
  String get deleteNoteTooltip => 'Supprimer la note';

  @override
  String get emptyStateAddFirstExerciseSubtitle =>
      'Ajoutez un exercice pour commencer à enregistrer.';

  @override
  String get syncRoutineTitle => 'Mettre à jour la routine ?';

  @override
  String get syncRoutineSubtitle =>
      'Changements de structure ou d\'ordre détectés.';

  @override
  String syncRoutineBody(String routineName) {
    return 'Souhaitez-vous mettre à jour la routine \'$routineName\' avec les données de la séance en cours (exercices, ordre, séries) ?';
  }

  @override
  String get discard => 'Abandonner';

  @override
  String get updateNow => 'Mettre à jour maintenant';

  @override
  String get syncRoutineSuccess => 'Routine mise à jour avec succès !';

  @override
  String syncRoutineError(String error) {
    return 'Erreur lors de la mise à jour de la routine : $error';
  }

  @override
  String createRoutineError(String error) {
    return 'Erreur lors de la création de la routine : $error';
  }

  @override
  String nutritionPerQuantity(String quantity) {
    return 'Valeurs nutritionnelles pour ${quantity}g';
  }

  @override
  String get settingsLocalModelName => 'Nom du modèle local';

  @override
  String get settingsCustomBaseUrl => 'URL de base personnalisée';

  @override
  String get settingsCustomModelName => 'Nom du modèle personnalisé';

  @override
  String get settingsAiFoodNameLanguage =>
      'Langue des noms d\'aliments par l\'IA';

  @override
  String get settingsRequestTimeout => 'Délai d\'attente de la demande';

  @override
  String settingsSeconds(int seconds) {
    return '$seconds secondes';
  }

  @override
  String get semanticsApplyRecommendation => 'Appliquer la recommandation';

  @override
  String get semanticsDismissBanner => 'Fermer la bannière';

  @override
  String get importedWorkout => 'Séance importée';

  @override
  String get unknownExercise => 'Exercice inconnu';

  @override
  String get devExportBaseDb => 'Exporter la base de données de base';

  @override
  String get initCheckingExercises => 'Vérification des exercices...';

  @override
  String get initLoadingRemoteManifest => 'Chargement du manifeste distant...';

  @override
  String get initExercisesUpToDate => 'Exercices à jour';

  @override
  String get initNoDownloadRequired => 'Aucun téléchargement distant requis.';

  @override
  String get initLoadingExercises => 'Chargement des exercices...';

  @override
  String initDownloadingRemoteCatalog(String version) {
    return 'Téléchargement du catalogue d\'exercices distant $version...';
  }

  @override
  String get initPreparingImport =>
      'Préparation du téléchargement pour l\'importation...';

  @override
  String get initExercisesReady => 'Exercices prêts';

  @override
  String initImportingRemoteCatalog(String version) {
    return 'Importation du catalogue d\'exercices distant $version...';
  }

  @override
  String initCheckingProductDatabase(String country) {
    return 'Vérification de la base de données produits ($country)...';
  }

  @override
  String get initProductDatabaseUpToDate => 'Base de données produits à jour';

  @override
  String get initLoadingProductDatabase =>
      'Chargement de la base de données produits...';

  @override
  String initDownloadingProductBundle(String version) {
    return 'Téléchargement du pack de produits distant $version...';
  }

  @override
  String get initProductDatabaseReady => 'Base de données produits prête';

  @override
  String initImportingProductBundle(String version) {
    return 'Importation du pack de produits distant $version...';
  }

  @override
  String get initNoOffBundle =>
      'Aucun pack OFF/distant disponible. Les données OFF locales existantes restent inchangées.';

  @override
  String initEntriesProgress(String processed, String totalCount) {
    return '$processed / $totalCount entrées';
  }

  @override
  String initUpdateTask(String task) {
    return 'Mettre à jour $task';
  }

  @override
  String initCheckingTask(String task) {
    return 'Vérification de $task...';
  }

  @override
  String initTaskUpToDate(String task) {
    return '$task à jour';
  }

  @override
  String get initInitializing => 'Initialisation...';

  @override
  String get initPreparation => 'Préparation...';

  @override
  String get initReady => 'Prêt';

  @override
  String yearsOld(int age) {
    return '$age ans';
  }

  @override
  String get customFoodsTitle => 'Aliments personnalisés';

  @override
  String get deleteFoodConfirmTitle => 'Supprimer l\'aliment';

  @override
  String get deleteFoodConfirmBody =>
      'Êtes-vous sûr de vouloir supprimer cet aliment personnalisé ? Les journaux historiques ne seront pas affectés.';

  @override
  String get foodItemDeleted => 'Aliment supprimé';

  @override
  String get copySystemFoodTitle => 'Copier l\'aliment système';

  @override
  String get copySystemFoodBody =>
      'Les aliments système ne peuvent pas être modifiés directement. Souhaitez-vous créer une copie personnalisée et la modifier ?';

  @override
  String foodCopyCreated(String name) {
    return 'Copie créée : $name';
  }

  @override
  String get nutritionPer100g => 'Valeurs nutritionnelles pour 100g';

  @override
  String nutritionPerPortion(int grams) {
    return 'Valeurs nutritionnelles par portion (${grams}g)';
  }

  @override
  String get workoutConflictTitle => 'Entraînement en cours';

  @override
  String get workoutConflictContent =>
      'Vous avez déjà une séance d\'entraînement active. Voulez-vous la reprendre ou l\'abandonner pour en commencer une nouvelle ?';

  @override
  String get resumeWorkoutButton => 'Reprendre l\'entraînement';

  @override
  String get discardAndStartButton => 'Abandonner et recommencer';

  @override
  String get profileTapToSetUp => 'Appuyer pour configurer';

  @override
  String get customLabel => 'Personnalisé';

  @override
  String get noData => 'Aucune donnée';

  @override
  String get languageAuto => 'Auto';

  @override
  String aiValidationCostEstimation(num tokenCount) {
    return 'Coût : ~$tokenCount jetons';
  }

  @override
  String showAllWithCount(num count) {
    return 'Tout afficher ($count)';
  }

  @override
  String repsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count répétitions',
      one: '1 répétition',
    );
    return '$_temp0';
  }

  @override
  String get offDownloadTitle =>
      'Télécharger les catalogues de base de données';

  @override
  String get offDownloadBody =>
      'Téléchargez les catalogues locaux pour utiliser hors ligne les aliments de base, la recherche de produits, les codes-barres, les exercices et la reconnaissance des repas par IA. Le catalogue BLS 4.0 fait environ 25,6 Mo ; les catalogues de produits et d’exercices sont téléchargés séparément.';

  @override
  String get offDownloadConfirm => 'Télécharger maintenant';

  @override
  String get offDownloadCancel => 'Pas maintenant';

  @override
  String get offDownloadCTA => 'Télécharger la base de données';

  @override
  String get offPlaceholderText =>
      'Les fonctionnalités de nutrition nécessitent le catalogue de base de données local.';

  @override
  String get backupImportLockedTitle => 'Catalogue de base de données requis';

  @override
  String get backupImportLockedBody =>
      'Avant d\'importer une sauvegarde, le catalogue d\'exercices et le catalogue nutritionnel doivent être entièrement téléchargés et initialisés pour éviter toute incohérence des données. Veuillez d\'abord télécharger les bases de données requises.';

  @override
  String get wgerPlaceholderText =>
      'Le catalogue d\'exercices nécessite le téléchargement du catalogue de base de données local.';

  @override
  String get onboardingRegionTitle => 'Sélectionner la région';

  @override
  String get onboardingRegionExplanation =>
      'Sélectionnez le pays où vous achetez vos courses. Cela garantit que nous téléchargeons la base de données Open Food Facts correcte pour vos produits locaux.';

  @override
  String get onboardingRegionSettingsHint =>
      'Vous pouvez modifier cela à tout moment plus tard dans Paramètres → Nutrition → Région de la base de données.';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String rollingDaysLabel(int days) {
    return 'Les $days derniers jours (glissant)';
  }

  @override
  String get muscleTraps => 'Trapèzes';

  @override
  String get muscleObliques => 'Obliques';

  @override
  String get icloudSyncErrorTitle => 'Échec de la synchronisation iCloud';

  @override
  String get icloudSyncErrorHelp =>
      'Veuillez vous assurer que iCloud Drive est activé dans les réglages système d\'iOS sous Réglages -> [Votre Nom] -> iCloud -> iCloud Drive.';

  @override
  String get icloudSyncErrorCopyLog =>
      'Copier le journal technique des erreurs';

  @override
  String get icloudSyncErrorClose => 'Fermer';

  @override
  String get icloudSyncErrorCopied =>
      'Journal des erreurs copié dans le presse-papiers !';

  @override
  String icloudLastSynced(String date) {
    return 'Dernière synchronisation : $date';
  }

  @override
  String get icloudNeverSynced => 'Jamais synchronisé';

  @override
  String get emptyStateDiaryColdStartTitle => 'Bienvenue dans votre Journal !';

  @override
  String get emptyStateDiaryColdStartSubtitle =>
      'Gardez une trace de votre alimentation et de votre hydratation ici.';

  @override
  String get emptyStateActiveGapOverlay =>
      'Aucune donnée disponible pour cette période';

  @override
  String get emptyStateDiaryColdStartCallToAction =>
      'Enregistrez votre première entrée ici';

  @override
  String get statisticsColdStartTitle => 'Bienvenue dans vos statistiques !';

  @override
  String get statisticsColdStartSubtitle =>
      'Vos progrès seront visualisés ici dès que vous aurez enregistré vos premiers entraînements, repas ou suivi vos pas et votre sommeil.';

  @override
  String get statisticsActiveGapTitle => 'Aucune donnée disponible';

  @override
  String get reviewPromptTitle => 'Aimez-vous Train Libre ?';

  @override
  String get reviewPromptSubtitle =>
      'Vos retours nous aident à améliorer l\'application sans publicité ni traqueurs.';

  @override
  String get reviewPromptYes => 'Oui, j\'aime bien';

  @override
  String get reviewPromptNo => 'Non, pas vraiment';

  @override
  String get reviewPromptLater => 'Rappelez-moi plus tard';

  @override
  String get updateAvailableTitle => 'Mise à jour disponible';

  @override
  String get statusReady => 'Prêt';

  @override
  String get statusRequired => 'Requis';

  @override
  String get updatesAvailableBody =>
      'De nouvelles mises à jour sont disponibles pour vos catalogues locaux. Souhaitez-vous les mettre à jour maintenant ?';

  @override
  String get exerciseCatalogWger => 'Catalogue d\'exercices (OpenExerciseDB)';

  @override
  String get nutritionCatalogOff => 'Catalogue de nutrition (OFF)';

  @override
  String get workoutImportZeroNew =>
      '0 nouvel entraînement importé (tous existaient déjà).';

  @override
  String get telemetryDeleteDialogTitle =>
      'Supprimer les données de télémétrie ?';

  @override
  String get telemetryDeleteDialogBody =>
      'Train Libre tentera de réinitialiser les identifiants et compteurs locaux et de demander leur suppression à PostHog. La demande peut échouer, ne confirme pas la suppression sur le serveur et peut exclure les anciens identifiants ou sauvegardes.';

  @override
  String get telemetryDeleteConfirmButton => 'Supprimer les données maintenant';

  @override
  String get telemetryConsentTitle => 'Aider à améliorer Train Libre ?';

  @override
  String get telemetryConsentBody =>
      'Train Libre est développé de manière indépendante par une seule personne, sans comptes ni publicité. Si vous le souhaitez, vous pouvez partager des statistiques d\'utilisation pseudonymisées. Elles m\'aident à comprendre quelles fonctions sont utilisées et où l\'application peut être améliorée.';

  @override
  String get telemetryConsentPointAnonymous =>
      'Pseudonymes : les événements peuvent inclure des identifiants techniques, le contexte de l’application et de l’appareil, l’utilisation des écrans et fonctions, des nombres exacts d’entraînements et leur durée, le nombre d’entrées alimentaires, l’état des requêtes IA et des indicateurs liés à la nutrition ou au poids. Même sans nom, ces données peuvent être personnelles ou liées à la santé.';

  @override
  String get telemetryConsentPointNotSold =>
      'Pas de publicité dans l’application : Train Libre n’affiche pas de publicités. Les événements d’utilisation servent aux statistiques de l’application ; le traitement et l’hébergement dépendent de la configuration du service.';

  @override
  String get telemetryConsentPointRevocable =>
      'Facultatif : vous pouvez désactiver les futurs envois dans les réglages. La commande d’effacement réinitialise les identifiants et compteurs locaux et tente une demande ; elle ne confirme pas la suppression côté serveur.';

  @override
  String get telemetryConsentAccept => 'Oui, partager les données d\'usage';

  @override
  String get telemetryConsentDecline => 'Non, merci';

  @override
  String get settingsTelemetryToggleTitle =>
      'Partager des statistiques d\'usage pseudonymisées';

  @override
  String get settingsTelemetryToggleSubtitle =>
      'Les statistiques facultatives peuvent inclure des identifiants techniques et des mesures qui peuvent être personnelles ou liées à la santé, même sans votre nom.';

  @override
  String get settingsTelemetryDeleteTitle =>
      'Supprimer les données de télémétrie';

  @override
  String get settingsTelemetryDeleteSubtitle =>
      'Réinitialise les identifiants locaux et tente une demande d’effacement ; la suppression côté serveur n’est pas confirmée.';

  @override
  String liveActivitySetPosition(int index, int total) {
    return 'Série $index sur $total';
  }

  @override
  String get liveActivityOverdueLabel => 'en retard de';

  @override
  String get liveActivityRirLabel => 'RIR';

  @override
  String get liveActivityRpeLabel => 'RPE';

  @override
  String get liveActivityAddExercise => 'Ajouter un exercice';

  @override
  String get liveActivityOpenApp => 'Ouvrir l\'app';

  @override
  String get unit_pounds => 'lbs';

  @override
  String get unit_kilometers => 'km';

  @override
  String get unit_miles => 'mi';

  @override
  String get liveActivitySkipShort => 'Passer';

  @override
  String get whatsNewTitle => 'Nouveautés';

  @override
  String get whatsNewSubtitle =>
      'Voici ce qui a changé depuis ta dernière mise à jour.';

  @override
  String whatsNewVersionHeader(String version) {
    return 'Version $version';
  }

  @override
  String get whatsNewCta => 'C\'est parti';

  @override
  String get whatsNewAboutRow => 'Nouveautés';

  @override
  String get whatsNewAboutRowSubtitle =>
      'Points forts de cette version et des précédentes';

  @override
  String get mealAnalysisPreparing => 'Préparation de la prise de vue';

  @override
  String get mealAnalysisAnalyzing => 'Analyse du repas';

  @override
  String get mealAnalysisMatching => 'Correspondance des ingrédients';

  @override
  String get mealAnalysisRepairing => 'Amélioration du résultat';

  @override
  String get mealAnalysisFailed => 'Cela n\'a pas fonctionné';

  @override
  String get mealAnalysisProcessingTag => 'AI VISION PROCESSING';

  @override
  String get aiScannerTitle => 'Scanner IA';

  @override
  String get aiCaptureAnalyzing => 'Analyse…';

  @override
  String aiCaptureAnalyzeMeal(int count) {
    return 'Analyser le repas ($count)';
  }

  @override
  String get aiCaptureAnalyzeText => 'Analyser le texte';

  @override
  String get aiCaptureDescribeHint =>
      'Décris le repas (p. ex. 2 œufs avec du pain grillé)…';

  @override
  String get aiCaptureBarcodeDetected => 'Code-barres détecté';

  @override
  String get aiCaptureLogBarcode => 'Ajouter';

  @override
  String aiCaptureBarcodeFallback(String code) {
    return 'Code-barres $code';
  }

  @override
  String get aiCaptureMoveCloser => 'Approche-toi un peu';

  @override
  String get aiCaptureMoveAway => 'Éloigne-toi un peu';

  @override
  String get aiCaptureOpenSettings => 'Ouvrir les réglages';

  @override
  String get voiceDictationTitle => 'Dicter le repas';

  @override
  String get voiceHoldToTalk => 'Maintiens pour parler';

  @override
  String get voiceSpeakNow => 'Parle maintenant — relâche pour terminer';

  @override
  String get voiceExampleStandalone =>
      'p. ex. « Un kebab aux légumes avec pain plat et sauce à l’ail »';

  @override
  String get voiceExampleWithPhoto =>
      'Ajoute ce que la photo ne montre pas — p. ex. « frit dans deux cuillères d’huile d’olive »';

  @override
  String get voiceNetworkNotice =>
      'Cet appareil ne reconnaît pas la parole localement. L’enregistrement est envoyé à la reconnaissance vocale du système pour être transcrit.';

  @override
  String get voiceTapToRecord => 'Touchez pour enregistrer';

  @override
  String get voiceTapToFinish => 'À l’écoute — touchez pour terminer';

  @override
  String get aiChatAddImage => 'Ajouter une image';

  @override
  String get aiChatTakePhoto => 'Prendre une photo';

  @override
  String get aiChatChoosePhoto => 'Choisir dans la photothèque';

  @override
  String get aiChatRemoveImage => 'Supprimer l’image';

  @override
  String get aiChatCameraUnavailable =>
      'L’appareil photo n’est pas disponible sur cet appareil.';

  @override
  String get aiChatCameraPermission =>
      'Autorisez l’accès à l’appareil photo pour prendre une photo.';

  @override
  String get aiChatCapture => 'Prendre une photo';

  @override
  String get aiChatCameraOptions => 'Options de l’appareil photo';

  @override
  String get aiChatFlash => 'Flash';

  @override
  String get aiChatSwitchCamera => 'Changer d’appareil photo';

  @override
  String get aiChatImageLimit => 'Vous pouvez joindre jusqu’à 4 images.';

  @override
  String get aiChatImageQuestion =>
      'Si cette image montre des aliments ou des boissons, estime leurs valeurs nutritionnelles et prépare une entrée de journal à vérifier. Sinon, décris brièvement ce qu’elle montre.';

  @override
  String get aiChatImageUnsupported =>
      'Le modèle d’IA sélectionné ne prend pas en charge les images. Votre brouillon reste dans le champ de saisie.';

  @override
  String get voiceStarting => 'Un instant…';

  @override
  String get voiceTidyingUp => 'Nettoyage du texte…';

  @override
  String get voiceNothingHeard =>
      'Rien n’a été reconnu. Réessayez ou saisissez le texte.';

  @override
  String get voiceLanguage => 'Langue';

  @override
  String get voiceLanguageTitle => 'Langue de dictée';

  @override
  String get voiceLanguageSystem => 'Comme l’appareil';

  @override
  String get voiceLanguageHint =>
      'Choisissez la langue que vous parlez, pas celle de l’app.';

  @override
  String get voiceCleanedNotice => 'Mots de remplissage supprimés';

  @override
  String get voiceRetake => 'Réenregistrer';

  @override
  String voiceTidiedIn(String seconds) {
    return 'Mis au propre par l’IA en $seconds s';
  }

  @override
  String get aiDepthImageTitle => 'Envoyer aussi la carte de profondeur';

  @override
  String get aiDepthImageSubtitle =>
      'Joint le relief en fausses couleurs comme deuxième image, pour que le modèle juge aussi la hauteur et pas seulement le contour. Coûte une image de plus par analyse.';

  @override
  String get aiVoiceTidyTitle => 'Mettre la dictée au propre avec l’IA';

  @override
  String get aiVoiceTidySubtitle =>
      'Après avoir parlé, le texte est corrigé et découpé en points. Coûte une requête et quelques secondes.';

  @override
  String get voicePermissionTitle => 'Microphone et reconnaissance vocale';

  @override
  String get voicePermissionBody =>
      'Pour dicter un repas, Train Libre a besoin du microphone pendant l’enregistrement et de la reconnaissance vocale pour transcrire vos paroles. La reconnaissance se fait sur votre appareil dès que possible. Rien n’est enregistré ni conservé.';

  @override
  String get voicePermissionContinue => 'Continuer';

  @override
  String get voiceApplyText => 'Utiliser ce texte';

  @override
  String get voiceTranscriptHint => 'Texte reconnu — modifiable ici';

  @override
  String get voiceUnavailablePermission =>
      'La dictée nécessite l’accès au micro et à la reconnaissance vocale. Tu peux toujours saisir le texte.';

  @override
  String get voiceUnavailableUnsupported =>
      'Cet appareil ne propose pas de reconnaissance vocale. Tu peux saisir le texte.';

  @override
  String get voiceUnavailableFailed =>
      'La reconnaissance vocale n’a pas pu démarrer. Tu peux saisir le texte.';

  @override
  String get mealFallbackTitle => 'Repas';

  @override
  String mealIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingrédients',
      one: '1 ingrédient',
    );
    return '$_temp0';
  }

  @override
  String get mealDetailOptions => 'Options';

  @override
  String get mealDetailViewMode => 'Affichage';

  @override
  String get mealDetailAddIngredient => 'Ajouter un ingrédient';

  @override
  String get mealDetailSaveAsTemplate => 'Enregistrer comme modèle';

  @override
  String get mealDetailSavedAsTemplate => 'Enregistré comme modèle de repas.';

  @override
  String get mealDetailChangeMealType => 'Changer le type de repas';

  @override
  String get mealDetailSelectMealType => 'Choisir le type de repas';

  @override
  String get mealDetailAmountInGrams => 'Quantité en grammes';

  @override
  String get mealDetailApply => 'Appliquer';

  @override
  String get mealDeleteQuestion => 'Que faire de ce repas ?';

  @override
  String get mealDeleteUngroupTitle => 'Dissoudre uniquement le groupe';

  @override
  String mealDeleteUngroupBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'La photo et le groupe sont supprimés. Les $count entrées restent seules dans le journal — tes totaux du jour ne changent pas.',
      one: 'La photo et le groupe sont supprimés. L’entrée reste seule dans le journal — tes totaux du jour ne changent pas.',
    );
    return '$_temp0';
  }

  @override
  String get mealDeleteAllTitle => 'Supprimer le repas et ses entrées';

  @override
  String mealDeleteAllBody(int count, int kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'La photo, le groupe et les $count entrées disparaissent du journal. $kcal kcal sont retirées de ta journée.',
      one:
          'La photo, le groupe et l’entrée disparaissent du journal. $kcal kcal sont retirées de ta journée.',
    );
    return '$_temp0';
  }

  @override
  String get reanalysisTitle => 'Nouveau résultat';

  @override
  String get reanalysisSubtitle =>
      'C’est toi qui décides ce qui reste enregistré.';

  @override
  String get reanalysisPrevious => 'ACTUEL';

  @override
  String get reanalysisNew => 'NOUVEAU';

  @override
  String get reanalysisKeepPrevious => 'Garder l’actuel';

  @override
  String get reanalysisApplyNew => 'Utiliser le nouveau';

  @override
  String get reanalysisDiffHint => 'Marqué = diffère de ce qui est enregistré';

  @override
  String get aiReviewDiscardTitle => 'Abandonner ce repas ?';

  @override
  String get aiReviewDiscardBody =>
      'L’analyse n’a pas été enregistrée et sera perdue.';

  @override
  String get aiLidarScaleTitle => 'Envoyer l’échelle LiDAR';

  @override
  String get aiLidarScaleSubtitle =>
      'Mesure la distance et la taille du cadre en centimètres et les transmet à l’IA. Désactive pour comparer si l’estimation s’améliore vraiment.';

  @override
  String get mealPhotoStorageSection => 'Photos de repas (stockage)';

  @override
  String get mealPhotoRetentionTitle => 'Durée de conservation';

  @override
  String get mealPhotoRetentionBody =>
      'Les photos sont supprimées automatiquement à l’expiration du délai. Les entrées nutritionnelles du journal sont conservées.';

  @override
  String mealPhotoRetentionDays(int days) {
    return '$days jours';
  }

  @override
  String get mealPhotoRetentionDefaultSuffix => '(par défaut)';

  @override
  String get mealPhotoRetentionUnlimited => 'Illimité';

  @override
  String get mealPhotoRetentionSaved => 'Durée de conservation enregistrée.';

  @override
  String get mealPhotoDeleteAll => 'Supprimer toutes les photos locales';

  @override
  String get mealPhotoDeleteAllTitle =>
      'Supprimer toutes les photos de repas ?';

  @override
  String get mealPhotoDeleteAllBody =>
      'Seuls les fichiers image sont supprimés de l’appareil. Tes entrées et calories dans le journal restent inchangées.';

  @override
  String get mealPhotoDeleted => 'Photos supprimées.';

  @override
  String get speechSectionTitle => 'Saisie vocale et dictée';

  @override
  String get speechOnDeviceActive =>
      'Reconnaissance vocale sur l’appareil active';

  @override
  String get speechOnDeviceBody =>
      'Les repas dictés (« 2 œufs avec pain grillé et café ») sont transcrits directement sur ton appareil et restent privés.';

  @override
  String get aiCaptureTourStepShutterTitle => 'Photographier le repas';

  @override
  String get aiCaptureTourStepShutterDesc =>
      'Prends jusqu\'à 4 photos sous différents angles avec le déclencheur. Sur les appareils compatibles, le LiDAR capture automatiquement les données de profondeur.';

  @override
  String get aiCaptureTourStepBarcodeTitle =>
      'Détection automatique de code-barres';

  @override
  String get aiCaptureTourStepBarcodeDesc =>
      'Place les aliments emballés devant la caméra : le code-barres est reconnu instantanément en temps réel. Ce bouton permet d\'activer ou désactiver le scanner.';

  @override
  String get aiCaptureTourBarcodeDemoProduct => 'Flocons d\'avoine bio 500g';

  @override
  String get aiCaptureTourBarcodeDemoHint =>
      'Voici comment s\'affiche la détection de code-barres !';

  @override
  String get aiCaptureTourStepGalleryTitle => 'Photos depuis la galerie';

  @override
  String get aiCaptureTourStepGalleryDesc =>
      'Tu as déjà pris des photos ? Sélectionne jusqu\'à 4 images directement depuis ta photothèque.';

  @override
  String get aiCaptureTourStepVoiceTitle => 'Dictée vocale';

  @override
  String get aiCaptureTourStepVoiceDesc =>
      'Appuie sur le micro et indique les ingrédients et les quantités. Appuie sur Arrêter pour vérifier le texte avant l’analyse.';

  @override
  String get aiCaptureTourStepTextTitle => 'Texte et notes';

  @override
  String get aiCaptureTourStepTextDesc =>
      'Ajoute des précisions ou décris ton repas entièrement par texte si tu ne souhaites pas prendre de photo.';

  @override
  String get aiCaptureTourStepAnalyzeTitle => 'Analyse IA intelligente';

  @override
  String get aiCaptureTourStepAnalyzeDesc =>
      'Dès qu\'une photo, dictée ou note est prête, appuie sur Analyser. L\'IA détecte les aliments, estime les portions et fait le lien avec tes macros.';

  @override
  String get aiCaptureTourReplayTooltip => 'Revoir l\'introduction';

  @override
  String get workoutPhotoAdd => 'Ajouter une photo';

  @override
  String get workoutPhotoTake => 'Prendre une photo';

  @override
  String get workoutPhotoFromLibrary => 'Choisir dans la bibliothèque';

  @override
  String get workoutPhotoRemove => 'Supprimer la photo';

  @override
  String get workoutPhotoRemoveConfirm =>
      'Voulez-vous vraiment supprimer cette photo ?';

  @override
  String get workoutPhotoLimitReached => 'Maximum de 4 photos atteint';

  @override
  String workoutPhotoPagination(int current, int total) {
    return '$current sur $total';
  }

  @override
  String get catalogFilterTitle => 'Filtre';

  @override
  String get catalogFilterBodyRegion => 'Région du corps';

  @override
  String get catalogFilterEquipment => 'Équipement';

  @override
  String get catalogFilterUsage => 'Usage';

  @override
  String get catalogFilterReset => 'Réinitialiser';

  @override
  String get catalogFilterCombineHint =>
      'Plusieurs choix dans une section élargissent les résultats ; des choix dans plusieurs sections les restreignent.';

  @override
  String get catalogFilterDifficulty => 'Difficulté';

  @override
  String get catalogFilterMechanic => 'Mécanique';

  @override
  String get catalogFilterLaterality => 'Côtés';

  @override
  String get catalogFilterAlreadyDone => 'Déjà pratiqué';

  @override
  String get catalogTrainedBadge => 'Pratiqué';

  @override
  String get catalogLastTrainedToday => 'Pratiqué aujourd\'hui';

  @override
  String get catalogLastTrainedYesterday => 'Pratiqué hier';

  @override
  String catalogLastTrainedDaysAgo(int days) {
    return 'Il y a $days jours';
  }

  @override
  String catalogLastTrainedOn(String date) {
    return 'Le $date';
  }

  @override
  String get noTrainedExercisesFound => 'Aucun exercice déjà pratiqué trouvé.';

  @override
  String get exerciseDifficultyBeginner => 'Débutant';

  @override
  String get exerciseDifficultyIntermediate => 'Intermédiaire';

  @override
  String get exerciseDifficultyAdvanced => 'Avancé';

  @override
  String get exerciseMechanicCompound => 'Polyarticulaire';

  @override
  String get exerciseMechanicIsolation => 'Isolation';

  @override
  String get exerciseLateralityBilateral => 'Deux côtés';

  @override
  String get exerciseLateralityUnilateral => 'Un côté';

  @override
  String get exerciseLateralityAlternating => 'En alternance';

  @override
  String get exerciseClassificationTitle => 'Classification';

  @override
  String get exerciseMovementPatternLabel => 'Schéma de mouvement';

  @override
  String get exerciseForceVectorLabel => 'Direction de force';

  @override
  String get exerciseMechanicLabel => 'Type d’exercice';

  @override
  String get exerciseLateralityLabel => 'Latéralité';

  @override
  String get exerciseDifficultyLabel => 'Difficulté';

  @override
  String get exerciseClassificationNotSpecified => 'Non défini';

  @override
  String get exercisePatternOther => 'Autre';

  @override
  String get exerciseUsageWarmup => 'Échauffement';

  @override
  String get exerciseUsageActivation => 'Activation';

  @override
  String get exerciseUsageMainLift => 'Exercice principal';

  @override
  String get exerciseUsageAccessory => 'Exercice accessoire';

  @override
  String get exerciseUsageConditioning => 'Condition physique';

  @override
  String get exerciseUsageFinisher => 'Finisher';

  @override
  String get exerciseUsageCooldown => 'Retour au calme';

  @override
  String get exerciseUsagePrehab => 'Prévention';

  @override
  String get exerciseForcePush => 'Poussée';

  @override
  String get exerciseForcePull => 'Tirage';

  @override
  String get exerciseForceStatic => 'Statique';

  @override
  String get exercisePatternHorizontalPush => 'Poussée horizontale';

  @override
  String get exercisePatternHorizontalPull => 'Tirage horizontal';

  @override
  String get exercisePatternVerticalPush => 'Poussée verticale';

  @override
  String get exercisePatternVerticalPull => 'Tirage vertical';

  @override
  String get exercisePatternSquat => 'Squat';

  @override
  String get exercisePatternHinge => 'Charnière de hanche';

  @override
  String get exercisePatternLunge => 'Fente';

  @override
  String get exercisePatternGait => 'Marche et course';

  @override
  String get exercisePatternCarry => 'Port de charge';

  @override
  String get exercisePatternRotation => 'Rotation';

  @override
  String get exercisePatternAntiRotation => 'Anti-rotation';

  @override
  String get exercisePatternAntiExtension => 'Anti-extension';

  @override
  String get exercisePatternAntiFlexion => 'Anti-flexion';

  @override
  String get exercisePatternAntiLateralFlexion => 'Anti-flexion latérale';

  @override
  String get exercisePatternSpinalFlexion => 'Flexion du tronc';

  @override
  String get exercisePatternSpinalExtension => 'Extension du tronc';

  @override
  String get exercisePatternElbowFlexion => 'Flexion du coude';

  @override
  String get exercisePatternElbowExtension => 'Extension du coude';

  @override
  String get exercisePatternShoulderFlexion => 'Flexion de l\'épaule';

  @override
  String get exercisePatternShoulderAbduction => 'Abduction de l\'épaule';

  @override
  String get exercisePatternScapularElevation => 'Élévation scapulaire';

  @override
  String get exercisePatternHipExtension => 'Extension de hanche';

  @override
  String get exercisePatternHipAbduction => 'Abduction de hanche';

  @override
  String get exercisePatternHipAdduction => 'Adduction de hanche';

  @override
  String get exercisePatternKneeFlexion => 'Flexion du genou';

  @override
  String get exercisePatternKneeExtension => 'Extension du genou';

  @override
  String get exercisePatternPlantarFlexion => 'Flexion plantaire';

  @override
  String get exercisePatternDorsiflexion => 'Flexion dorsale';

  @override
  String get exercisePatternWristFlexion => 'Flexion du poignet';

  @override
  String get exercisePatternWristExtension => 'Extension du poignet';

  @override
  String get settingsDeveloperTitle => 'Développeur';

  @override
  String get settingsDeveloperSubtitle =>
      'Diagnostics et options expérimentales';

  @override
  String get developerLabExperienceSection => 'Niveau d’expérience';

  @override
  String get developerLabExperienceLabel => 'Niveau d’expérience';

  @override
  String get developerLabExperienceHint =>
      'Uniquement pour les tests — le niveau n’est pas encore demandé lors de l’intégration.';

  @override
  String get experienceLevelBeginner => 'Débutant';

  @override
  String get experienceLevelAdvanced => 'Confirmé';

  @override
  String get experienceLevelPro => 'Pro';

  @override
  String get experienceLevelBeginnerDescription =>
      'Idéal pour débuter : va à l\'essentiel avec charges et répétitions. Noms de muscles simples du quotidien (ex. « Épaules »).';

  @override
  String get experienceLevelAdvancedDescription =>
      'Pour les habitués de la salle : découpage anatomique détaillé des muscles dans le catalogue et les séances (ex. deltoïde antérieur, latéral et postérieur).';

  @override
  String get experienceLevelProDescription =>
      'Pour les sportifs expérimentés capables d’évaluer leur effort : ajoute le RPE et les zones cardio.';

  @override
  String get diaryWeightLabel => 'Poids';

  @override
  String get diaryWeightPitch =>
      'Votre historique de poids rend votre recommandation calorique plus précise';

  @override
  String get diaryWeightStaleNudge =>
      'Cela fait un moment – des saisies régulières gardent votre recommandation calorique précise';

  @override
  String get diaryWeightLog => 'Ajouter';

  @override
  String get diaryWeightLogLong => 'Ajouter un poids';

  @override
  String diaryWeightDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'il y a $days jours',
      one: 'il y a 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get diaryWeightToday => 'aujourd’hui';

  @override
  String get diaryWeightRange => 'Valeur hors de la plage habituelle';

  @override
  String get diaryWeightLoadError => 'Impossible de charger le poids.';

  @override
  String get diaryWeightSaveError =>
      'Impossible d’enregistrer le poids. Veuillez réessayer.';

  @override
  String get diaryWeightRetry => 'Réessayer';

  @override
  String get settingsTrainingExperienceTitle => 'Expérience d\'entraînement';

  @override
  String get settingsTrainingExperienceSubtitle =>
      'Niveau de détail des termes musculaires et colonnes d\'intensité';

  @override
  String get settingsTrainingProgressionTitle =>
      'Progression de l\'entraînement';

  @override
  String get settingsTrainingProgressionSubtitle =>
      'Suggestions de poids basées sur votre historique';

  @override
  String get progressionPromptTitle => 'Activer le moteur progressif ?';

  @override
  String get progressionPromptDescription =>
      'Train Libre a trouvé des performances passées pour vos entraînements. Le moteur progressif peut vous suggérer automatiquement la charge idéale pour votre prochaine série.';

  @override
  String get progressionPromptFeatureSmartWeights =>
      'Suggestions automatiques de charge basées sur vos séries récentes';

  @override
  String get progressionPromptFeatureStayInControl =>
      'Vous gardez le contrôle total et pouvez modifier chaque valeur à tout moment';

  @override
  String get progressionPromptEnableAction => 'Activer les suggestions';

  @override
  String get progressionPromptDismissAction => 'Pas maintenant';

  @override
  String get trainingProgressionOff => 'Désactivé';

  @override
  String get trainingProgressionSuggest => 'Suggérer';

  @override
  String get progressionTogether => 'Faire progresser les séries ensemble';

  @override
  String get progressionIndividually =>
      'Faire progresser les séries séparément';

  @override
  String get progressionPolicy => 'Progression des séries';

  @override
  String get progressionToggleEnabled => 'Progression automatique activée';

  @override
  String get progressionToggleDisabled => 'Progression automatique désactivée';

  @override
  String get workoutKeyboardNextField => 'Passer au champ suivant';

  @override
  String get workoutKeyboardClose => 'Fermer le clavier';

  @override
  String get progressionSetOutcome => 'Évaluer la série comme';

  @override
  String get progressionDetails => 'Progression et équipement';

  @override
  String get progressionLargeStep =>
      'La charge suivante représente un grand palier. Confirmez pour la tester, ou gardez la charge actuelle.';

  @override
  String get progressionBridge =>
      'Objectif temporaire facultatif : deux répétitions au-dessus du maximum. Votre plage reste inchangée. Ce résultat proposera à nouveau le palier réel.';

  @override
  String get progressionUnavailable =>
      'Aucun palier suivant disponible. Gardez la charge, corrigez les charges disponibles ou choisissez une nouvelle base.';

  @override
  String get progressionOvershoot =>
      'Cette saisie dépasse le maximum d’au moins trois répétitions. Confirmez-la puis choisissez le prochain palier ou une nouvelle base.';

  @override
  String get progressionStall =>
      'Cette position était sous sa plage lors de trois séances comparables. Vous pouvez choisir la charge plus facile, garder le plan ou modifier la plage. Rien ne change automatiquement.';

  @override
  String get progressionBoundary =>
      'Nouvelle mesure et nouvelle base. Confirmez la transition pour cet exercice ; assistance, poids du corps et charge ajoutée sont des mesures distinctes.';

  @override
  String get progressionAccept => 'Confirmer la cible';

  @override
  String get progressionDecline => 'Garder la charge actuelle';

  @override
  String get progressionDismiss => 'Fermer cet avis';

  @override
  String get progressionRecalibrate => 'Choisir une nouvelle base';

  @override
  String get progressionConfirmLog =>
      'Confirmer la saisie et examiner le prochain palier';

  @override
  String get progressionLoads =>
      'Charges disponibles (séparées par des points-virgules)';

  @override
  String get progressionEquipment => 'Identifiant de l’équipement (facultatif)';

  @override
  String get progressionContext => 'Contexte ou raison temporaire (facultatif)';

  @override
  String get progressionCompleted => 'Terminée normalement';

  @override
  String get progressionAbandoned => 'Arrêtée avant la fin';

  @override
  String get progressionPain => 'Arrêtée à cause d’une douleur';

  @override
  String get progressionEquipmentInterrupted => 'Matériel ou réglage perturbé';

  @override
  String get progressionPainGuidance =>
      'Arrêtez cette série. Envisagez une évaluation appropriée avant de continuer ; aucune charge n’est recommandée.';

  @override
  String get progressionUserLadder => 'Vos charges disponibles';

  @override
  String get progressionEquipmentLadder => 'Paliers de l’équipement';

  @override
  String get progressionFallback => 'Incrément par défaut du matériel';

  @override
  String get progressionHold =>
      'Charge maintenue ; les répétitions suivent la plage et l’historique de cette position.';

  @override
  String get progressionOrdinary =>
      'Maximum atteint : charge suivante, répétitions au minimum de la plage.';

  @override
  String get progressionAnchor =>
      'Les positions liées conservent aujourd’hui l’écart de charge de la séance précédente.';

  @override
  String get progressionNewPosition =>
      'Nouvelle position : base provisoire issue de la série réalisée aujourd’hui, sans preuve historique de progression.';

  @override
  String get progressionWithheld =>
      'Aucune donnée comparable pour une suggestion.';

  @override
  String get progressionOffered => 'Proposée';

  @override
  String get progressionAccepted => 'Acceptée';

  @override
  String get progressionRejected => 'Refusée';

  @override
  String get progressionInvalidLoads =>
      'Saisissez des charges positives ou nulles ; au moins une valeur est requise.';

  @override
  String get progressionBodyweight => 'Poids du corps';

  @override
  String get progressionWeighted => 'Poids du corps lesté';

  @override
  String get progressionAssisted => 'Assistance';

  @override
  String get createGoalTitle => 'Définir un nouvel objectif';

  @override
  String get goalConfirmCreateButton => 'Activer l\'objectif';

  @override
  String get goalStep1Question => 'Que souhaitez-vous accomplir ?';

  @override
  String get goalStep1Description =>
      'Choisissez une orientation ou décrivez votre objectif avec vos propres mots.';

  @override
  String goalStepProgress(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get goalStartingPointAndTargetTitle =>
      'Votre point de départ et votre objectif';

  @override
  String get goalStartingPointAndTargetDescription =>
      'Confirmez votre point de départ, puis choisissez une cible cohérente avec votre orientation.';

  @override
  String get goalTargetDirectionLoseError =>
      'Pour perdre du poids, choisissez une cible inférieure à votre poids de départ.';

  @override
  String get goalTargetDirectionGainError =>
      'Pour prendre du poids, choisissez une cible supérieure à votre poids de départ.';

  @override
  String get goalDriverSettingDescription =>
      'Train Libre utilise cet objectif pour adapter vos calories et macronutriments quotidiens.';

  @override
  String get goalPresetLoseWeight => 'Perdre du poids';

  @override
  String get goalPresetLoseWeightDescription =>
      'Réduire la masse grasse et le poids corporel de manière ciblée.';

  @override
  String get goalPresetGainWeight => 'Prendre du poids';

  @override
  String get goalPresetGainWeightDescription =>
      'Développer la masse musculaire et le poids corporel régulièrement.';

  @override
  String get goalPresetMaintainWeight => 'Maintenir le poids';

  @override
  String get goalPresetMaintainWeightDescription =>
      'Stabiliser le poids corporel dans un corridor équilibré.';

  @override
  String get goalPresetRecomposition => 'Recomposition corporelle';

  @override
  String get goalPresetRecompositionDescription =>
      'Perdre du gras tout en développant la masse musculaire.';

  @override
  String get goalPresetCustom => 'Objectif personnalisé';

  @override
  String get goalPresetCustomDescription =>
      'Formulez un projet libre avec vos propres mots.';

  @override
  String get goalCustomTitleLabel => 'Titre de votre projet';

  @override
  String get goalCustomTitleHint =>
      'ex. Forme estivale ou préparation semi-marathon';

  @override
  String get goalStep2Question =>
      'Comment souhaitez-vous mesurer vos progrès ?';

  @override
  String get goalStep2Description =>
      'Sélectionnez le paramètre clé pour suivre votre objectif.';

  @override
  String get goalMetricWeightTitle => 'Poids corporel';

  @override
  String get goalMetricWeightSubtitle =>
      'Suivi en kg ou lbs via des pesées régulières.';

  @override
  String get goalMetricBodyFatTitle => 'Masse grasse (%)';

  @override
  String get goalMetricBodyFatSubtitle =>
      'Suivi du pourcentage de masse grasse dans le temps.';

  @override
  String get goalMetricCircumferenceTitle => 'Mensuration / Tour de taille';

  @override
  String get goalMetricCircumferenceSubtitle =>
      'Suivre le tour de taille ou d\'autres mensurations.';

  @override
  String get goalMetricDirectionalOnlyTitle => 'Orientation uniquement';

  @override
  String get goalMetricDirectionalOnlySubtitle =>
      'Suivre le processus sans objectif chiffré fixe.';

  @override
  String get goalStep3Question => 'Rythme & Paramètres';

  @override
  String get goalStep3Description =>
      'Définissez éventuellement une valeur cible et un rythme hebdomadaire.';

  @override
  String get goalCustomDirectionPrompt =>
      'Cet objectif doit-il piloter vos cibles nutritionnelles ?';

  @override
  String get goalCustomDirectionNone => 'Documentation uniquement';

  @override
  String get goalTargetValueOptionalLabel => 'Valeur cible (optionnel)';

  @override
  String get goalWeeklyRateLabel => 'Rythme hebdomadaire prévu';

  @override
  String get goalStep4Question => 'Y a-t-il une date cible ?';

  @override
  String get goalStep4Description =>
      'La date cible est purement optionnelle. Train Libre ne vous met jamais sous pression.';

  @override
  String get goalNoDeadlineOption => 'Sans date fixe';

  @override
  String get goalSelectDatePrompt => 'Choisir une date';

  @override
  String get goalRemoveDeadlineChip => 'Supprimer la date cible';

  @override
  String get goalStep5Question => 'Date de départ & Base';

  @override
  String get goalStep5Description =>
      'Quand commence ou a commencé ce projet ? Train Libre recherche automatiquement la pesée de référence.';

  @override
  String get goalStartDateLabel => 'Date de début';

  @override
  String get goalBaselineFoundTitle => 'Pesée de référence trouvée';

  @override
  String get goalBaselineNotFoundTitle => 'Aucune pesée de référence';

  @override
  String get goalBaselineNotFoundDescription =>
      'L\'objectif démarrera avec le statut \'En attente de mesure\' jusqu\'à votre première pesée.';

  @override
  String get goalStep6Question => 'Pourquoi est-ce important pour vous ?';

  @override
  String get goalStep6Description =>
      'Votre motivation personnelle vous aide à rester concentré. Stockée uniquement en local.';

  @override
  String get goalStepBaselineQuestion => 'Date de début et poids initial';

  @override
  String get goalStepBaselineDescription =>
      'Quand cet objectif commence-t-il ? Train Libre utilise votre poids à cette date comme valeur initiale.';

  @override
  String get goalStepTargetWeightQuestion => 'Quel est votre poids cible ?';

  @override
  String get goalStepTargetWeightDescription =>
      'Saisissez le poids cible souhaité.';

  @override
  String get goalStepTrajectoryQuestion =>
      'Planifier le rythme et la date cible';

  @override
  String get goalStepTrajectoryDescription =>
      'Choisissez une date cible ou un rythme hebdomadaire ; l’autre valeur est calculée instantanément.';

  @override
  String goalEnterBaselineWeightPrompt(String unit) {
    return 'Saisir le poids initial ($unit)';
  }

  @override
  String goalTargetWeightLabel(String unit) {
    return 'Poids cible ($unit)';
  }

  @override
  String get goalWeightDifferenceLabel => 'Évolution prévue';

  @override
  String get goalPlanByDate => 'Planifier selon la date cible';

  @override
  String get goalPlanByRate => 'Planifier selon le rythme hebdomadaire';

  @override
  String get goalEstimatedDailyDelta => 'Ajustement calorique quotidien';

  @override
  String goalEstimatedDuration(int weeks) {
    return 'Durée : $weeks semaines';
  }

  @override
  String get goalRateGentle => 'Doux (0,25 kg/sem.)';

  @override
  String get goalRateModerate => 'Modéré (0,50 kg/sem.)';

  @override
  String get goalRateAthletic => 'Sportif (0,75 kg/sem.)';

  @override
  String get goalRateAggressive => 'Intensif (1,00 kg/sem.)';

  @override
  String get goalRateCustom => 'Rythme personnalisé (curseur)';

  @override
  String get goalDurationCustom => 'Date cible dans le calendrier...';

  @override
  String get goalPaceFeedbackSafe =>
      'Rythme recommandé et durable (0,5 % à 1,0 % du poids corporel par semaine).';

  @override
  String get goalPaceFeedbackAggressive =>
      'Rythme intensif. Veillez particulièrement à un apport suffisant en protéines et à la récupération.';

  @override
  String get goalPaceFeedbackGentle =>
      'Rythme très doux, facile à maintenir sur le long terme.';

  @override
  String get goalPaceFeedbackMaintain =>
      'Maintenez votre poids avec un apport énergétique équilibré.';

  @override
  String get goalReasonSuggestionHealth => 'Santé & vitalité';

  @override
  String get goalReasonSuggestionFitness => 'Forme & performance';

  @override
  String get goalReasonSuggestionShape => 'Poids de bien-être & silhouette';

  @override
  String get goalReasonSuggestionEvent => 'Compétition & événement';

  @override
  String get goalReasonSuggestionEnergy => 'Plus d\'énergie au quotidien';

  @override
  String get goalReasonSuggestionStrength => 'Force & prise de muscle';

  @override
  String get goalReasonSuggestionConfidence => 'Confiance en soi & bien-être';

  @override
  String get goalReasonSuggestionLongevity => 'Longévité & santé préventive';

  @override
  String get goalReasonSuggestionHabits => 'Routine saine & discipline';

  @override
  String get goalReasonSuggestionClothing =>
      'Se sentir bien dans ses vêtements';

  @override
  String get goalReasonPlaceholder =>
      'ex. Je veux me sentir plus en forme et plus agile...';

  @override
  String get goalReasonPrivacyNotice =>
      'Votre note est stockée dans l’application et peut être incluse dans une sauvegarde ou une demande d’IA autorisée.';

  @override
  String get goalStep7Question => 'Vérifier & Activer';

  @override
  String get goalStep7Description =>
      'Vérifiez vos paramètres avant d\'activer l\'objectif.';

  @override
  String get goalAreaLabel => 'Type d\'objectif';

  @override
  String get goalStartLabel => 'Point de départ';

  @override
  String get goalWaitingForMeasurementShort => 'En attente de pesée';

  @override
  String get goalTargetLabel => 'Cible';

  @override
  String get goalDirectionalOnly => 'Axé sur le processus';

  @override
  String get goalTargetDateLabel => 'Date cible';

  @override
  String get goalDriverSettingLabel => 'Pilote la nutrition';

  @override
  String get noActiveGoalTitle => 'Aucun objectif actif';

  @override
  String get noActiveGoalSubtitle =>
      'Train Libre fonctionne parfaitement sans objectifs prédéfinis.';

  @override
  String get noActiveGoalDescription =>
      'Vous pouvez définir un objectif de poids corporel, de masse grasse ou un projet personnalisé à tout moment pour activer le suivi de trajectoire et les bilans hebdomadaires.';

  @override
  String get createGoalButton => 'Définir un objectif';

  @override
  String get goalWaitingForBaselineLabel => 'En attente de mesure';

  @override
  String get goalBaselineHeader => 'Début (Référence)';

  @override
  String get goalCurrentHeader => 'Actuel';

  @override
  String get goalTargetHeader => 'Cible';

  @override
  String get goalProgressSectionTitle => 'Progression';

  @override
  String goalRemainingDistanceLabel(String distance) {
    return 'Encore $distance restant';
  }

  @override
  String get weekShort => 'sem.';

  @override
  String get goalNoTargetDateShort => 'Sans date cible';

  @override
  String get reviewStatusOnTrack => 'Sur la bonne voie';

  @override
  String get reviewStatusSlower => 'Plus lent que prévu';

  @override
  String get reviewStatusFaster => 'Plus rapide que prévu';

  @override
  String get reviewStatusCalibrating => 'En cours de calibrage';

  @override
  String get reviewStatusBehind => 'En retard sur le plan';

  @override
  String get reviewStatusAhead => 'En avance sur le plan';

  @override
  String get reviewStatusTargetReached => 'Objectif atteint';

  @override
  String get reviewStatusTargetDateNeedsReview => 'Date cible à revoir';

  @override
  String reviewOverallSummary(String overall, String momentum) {
    return 'Trajectoire globale : $overall. 7 derniers jours : $momentum.';
  }

  @override
  String get reviewMomentumMatchingPlan => 'conforme au plan';

  @override
  String get reviewMomentumCatchingUp => 'vous rattrapez le retard';

  @override
  String get reviewMomentumFallingBehind => 'vous prenez davantage de retard';

  @override
  String get reviewMomentumMovingFaster => 'progression plus rapide';

  @override
  String get reviewMomentumMovingSlower => 'progression plus lente';

  @override
  String get reviewMomentumUnclear => 'pas encore clair';

  @override
  String reviewNextAnalysisScheduled(String date) {
    return 'Prochaine analyse adaptative le $date (min. 3 pesées & 4 jours de calories)';
  }

  @override
  String get weeklyReviewCardHeaderBadge => 'Bilan hebdomadaire';

  @override
  String get weeklyReviewCardOverallLabel => 'Progression globale';

  @override
  String get weeklyReviewCardRecentLabel => '7 derniers jours';

  @override
  String get weeklyReviewPendingDefaultExplanation =>
      'Le moteur adaptatif compare votre tendance sur 7 jours avec votre trajectoire cible.';

  @override
  String get weeklyReviewNutritionSectionTitle =>
      'Recommandation nutritionnelle';

  @override
  String get weeklyReviewCaloriesTitle => 'Objectif calorique quotidien';

  @override
  String get weeklyReviewCaloriesCurrent => 'Actuel';

  @override
  String get weeklyReviewCaloriesRecommended => 'Recommandé';

  @override
  String weeklyReviewCaloriesChange(String change) {
    return '$change kcal/jour';
  }

  @override
  String weeklyReviewCaloriesComparison(
    String current,
    String recommended,
    String change,
  ) {
    return '$current → $recommended kcal/jour ($change)';
  }

  @override
  String get weeklyReviewWeightProgressTitle =>
      'Progression vers l’objectif de poids';

  @override
  String get weeklyReviewWeightPlannedLabel => 'Prévu à ce stade';

  @override
  String get weeklyReviewWeightTrendLabel => 'Tendance récente';

  @override
  String get weeklyReviewAdjustPlanTitle => 'Ajuster votre objectif';

  @override
  String get weeklyReviewAdjustRate => 'Ajuster le rythme hebdomadaire';

  @override
  String get weeklyReviewAdjustDate => 'Modifier la date cible';

  @override
  String get weeklyReviewDetailsTitle => 'Détails de la progression';

  @override
  String get weeklyReviewDecisionTitle => 'Votre prochaine étape';

  @override
  String get weeklyReviewContinueLogging => 'Continuer le suivi';

  @override
  String get weeklyReviewPreviewNoChanges =>
      'Aperçu de la sandbox : aucune modification n\'a été enregistrée.';

  @override
  String get reviewOpenDetailsButton => 'Voir le bilan';

  @override
  String get applyRecommendationButton => 'Appliquer la recommandation';

  @override
  String get weeklyReviewScreenTitle => 'Bilan hebdomadaire d\'objectif';

  @override
  String get reviewSufficiencyGateTitle => 'Données des 7 derniers jours';

  @override
  String get reviewWeighInsCountLabel => 'Pesées enregistrées';

  @override
  String get reviewLoggedDaysCountLabel => 'Jours de nutrition consignés';

  @override
  String get reviewTrajectoryComparisonTitle => 'Comparaison des trajectoires';

  @override
  String get reviewPlanVsRealityTitle => 'Plan et réalité';

  @override
  String get reviewExpectedByNowLabel => 'Prévu à ce jour';

  @override
  String get reviewSmoothedCurrentLabel => 'Valeur actuelle lissée';

  @override
  String get reviewTrajectoryGapLabel => 'Écart au plan';

  @override
  String get reviewRequiredRateLabel => 'Rythme nécessaire désormais';

  @override
  String get reviewProjectedDateLabel => 'Date cible estimée';

  @override
  String get reviewNutritionAdjustTargets =>
      'Votre tendance pondérale s’écarte du rythme prévu. Les journées enregistrées suffisent pour recommander un changement de vos objectifs quotidiens.';

  @override
  String get reviewNutritionKeepTargetsIntakeDiffers =>
      'Vos objectifs actuels restent adaptés. Votre apport enregistré en diffère ; modifier le plan ne corrigerait donc pas la cause principale.';

  @override
  String get reviewNutritionKeepTargets =>
      'Aucune modification de vos objectifs quotidiens n\'est recommandée cette semaine.';

  @override
  String get reviewNutritionTrajectoryChangeNeeded =>
      'Le rythme nécessaire pour conserver cette date n\'est pas un ajustement nutritionnel raisonnable. Modifiez plutôt l\'objectif, le rythme ou la date.';

  @override
  String get reviewNutritionInsufficientData =>
      'Continuez simplement à enregistrer vos données. Elles sont encore insuffisantes pour un ajustement nutritionnel fiable.';

  @override
  String get reviewObservedRateLabel => 'Tendance observée';

  @override
  String get reviewTargetRateLabel => 'Rythme prévu';

  @override
  String get reviewEstimatedTDEELabel => 'Besoins de maintien estimés (TDEE)';

  @override
  String get reviewRecommendationTitle => 'Cibles quotidiennes recommandées';

  @override
  String get reviewActionApplyRecommendation =>
      'Appliquer les nouvelles valeurs recommandées';

  @override
  String get weeklyReviewApplyTargetsAction => 'Appliquer les objectifs';

  @override
  String get weeklyReviewDateExtensionTitle => 'Date cible prolongée';

  @override
  String weeklyReviewDateExtensionContent(String rate, String date) {
    return 'Le rythme nécessaire pour respecter votre date actuelle n\'est pas recommandé physiologiquement. Votre rythme a été plafonné à $rate et la date cible a été reportée au $date.';
  }

  @override
  String get weeklyReviewRateTitle => 'Rythme hebdomadaire';

  @override
  String get weeklyReviewDateTitle => 'Date cible';

  @override
  String get weeklyReviewRateNoChange => 'Inchangé';

  @override
  String get weeklyReviewDateOnTrack => 'Dans les temps';

  @override
  String weeklyReviewDateDaysChange(String days) {
    return '$days jours';
  }

  @override
  String get weeklyReviewPlanUpdatedSnack =>
      'Objectifs quotidiens et trajectoire mis à jour avec succès.';

  @override
  String get reviewActionAdjustTrajectory =>
      'Ajuster l\'objectif et la trajectoire';

  @override
  String get weeklyReviewKeepGoalAction => 'Garder l’objectif';

  @override
  String get reviewDismissedSnack =>
      'Bilan fermé. Les valeurs actuelles restent actives.';

  @override
  String get adjustGoalTitle => 'Ajuster l\'objectif';

  @override
  String get adjustGoalDescription =>
      'Ajustez le poids cible, la date ou le rythme hebdomadaire. Les autres variables se recalculent en temps réel.';

  @override
  String get adjustGoalFixOptionKeepDate => 'Date fixe';

  @override
  String get adjustGoalFixOptionKeepRate => 'Rythme fixe';

  @override
  String get adjustGoalExtremeRateWarning =>
      'Attention : Ce rythme s\'écarte sensiblement des recommandations physiologiques usuelles.';

  @override
  String get adjustGoalApplyAsSuccessorButton =>
      'Appliquer comme objectif successeur';

  @override
  String get adjustGoalConfirmTitle => 'Mettre à jour le plan ?';

  @override
  String get adjustGoalConfirmContent =>
      'Votre progression et toutes vos mesures restent intactes. La nouvelle trajectoire commence aujourd\'hui.';

  @override
  String get adjustGoalUpdatePlanButton => 'Mettre à jour le plan';

  @override
  String get adjustGoalAcceptRecommendationAndUpdatePlan =>
      'Accepter la recommandation et mettre à jour le plan';

  @override
  String get adjustGoalRecommendedTitle => 'Ajustement recommandé';

  @override
  String adjustGoalRecommendedPlan(String date, String rate) {
    return 'Conserver un rythme réaliste et déplacer la date cible au $date ($rate).';
  }

  @override
  String adjustGoalRecommendedKeepDatePlan(String date, String rate) {
    return 'Conserver la date cible du $date et ajuster le rythme à $rate.';
  }

  @override
  String get adjustGoalSelectRecommendedPlan =>
      'Sélectionner la recommandation';

  @override
  String get adjustGoalConfirmButton => 'Appliquer';

  @override
  String get adjustGoalTargetWeightLabel => 'Poids cible';

  @override
  String get adjustGoalTargetDateLabel => 'Date cible';

  @override
  String get adjustGoalWeeklyRateLabel => 'Rythme hebdomadaire prévu';

  @override
  String get goalDetailScreenTitle => 'Détails de l\'objectif';

  @override
  String get retireGoalDialogTitle => 'Terminer l\'objectif ?';

  @override
  String get retireGoalDialogContent =>
      'L\'objectif sera archivé et ne pilotera plus la nutrition adaptative. Vous pourrez le réactiver à tout moment.';

  @override
  String get retireGoalConfirmButton => 'Terminer l\'objectif';

  @override
  String get goalRetiredSuccessSnack =>
      'L\'objectif a été archivé avec succès.';

  @override
  String get resumeGoalDialogTitle => 'Réactiver l\'objectif ?';

  @override
  String get resumeGoalDialogContent =>
      'Cet objectif redeviendra votre objectif actif et guidera la nutrition.';

  @override
  String get resumeGoalConfirmButton => 'Réactiver';

  @override
  String get goalResumedSuccessSnack =>
      'L\'objectif a été réactivé avec succès.';

  @override
  String get goalStatusActive => 'Actif';

  @override
  String get goalStatusRetired => 'Terminé';

  @override
  String get goalStatusSuperseded => 'Remplacé';

  @override
  String goalStartedOnLabel(String date) {
    return 'Démarré le $date';
  }

  @override
  String get goalDrivesNutritionBadge => 'Pilote la nutrition';

  @override
  String get goalDocumentationOnlyBadge => 'Documentation uniquement';

  @override
  String get goalWaitingForBaselineCalloutTitle => 'Mesure de départ requise';

  @override
  String get goalWaitingForBaselineCalloutDescription =>
      'Aucune pesée n\'existe à la date de départ pour cet objectif. Enregistrez votre première pesée pour calculer la progression.';

  @override
  String get recordFirstMeasurementButton => 'Enregistrer la 1ère pesée';

  @override
  String get goalWeightHistoryChartTitle => 'Évolution du poids & Ligne cible';

  @override
  String get goalPersonalMotivationTitle => 'Votre motivation personnelle';

  @override
  String get retireGoalButton => 'Terminer l\'objectif';

  @override
  String get resumeGoalButton => 'Réactiver l\'objectif';

  @override
  String get myGoalsOperativeTargetsBanner =>
      'Accéder aux cibles quotidiennes (Calories, Macros & Eau)';

  @override
  String get myGoalsActiveGoalSectionHeader => 'Objectif actif';

  @override
  String get myGoalsHistorySectionHeader => 'Historique des objectifs';

  @override
  String get goalsScreenToMyGoalsBannerTitle =>
      'Vous cherchez vos objectifs à long terme ?';

  @override
  String get goalsScreenToMyGoalsBannerSubtitle =>
      'Gérez vos trajectoires de poids et bilans dans \'Mes objectifs\'.';

  @override
  String get dailyOperatingTargetsTitle => 'Cibles du jour';

  @override
  String get dailyOperatingTargetsSubtitle => 'Calories, Macronutriments & Eau';

  @override
  String get adjustDailyTargetsButton => 'Ajuster les cibles';

  @override
  String get targetCaloriesLabel => 'Cible quotidienne';

  @override
  String get goalNotificationSettingsTitle =>
      'Notifications d\'objectifs & bilans';

  @override
  String get goalNotificationWeeklyReviewTitle => 'Bilan hebdomadaire prêt';

  @override
  String get goalNotificationWeeklyReviewSubtitle =>
      'Vous avertit dès qu\'une analyse sur 7 jours est prête.';

  @override
  String get goalNotificationAdaptiveDueTitle =>
      'Recommandation adaptative due';

  @override
  String get goalNotificationAdaptiveDueSubtitle =>
      'Vous informe des ajustements possibles de vos cibles.';

  @override
  String get goalNotificationTargetDateTitle => 'Rappels de date cible';

  @override
  String get goalNotificationTargetDateSubtitle =>
      'Rappels discrets à l\'approche de la date fixée (sans pression).';

  @override
  String get goalNotificationPrivacyNotice =>
      'Toutes les notifications sont gérées localement. Aucune donnée privée de poids ou de calories n\'apparaît sur l\'écran verrouillé.';

  @override
  String get goalMaintainCorridor => '± 1,0 kg (Maintien)';

  @override
  String get goalNeedsFirstMeasurementPrompt =>
      'Enregistrez votre première pesée pour afficher la progression et la tendance.';

  @override
  String goalRemainingDistanceText(String distance) {
    return 'Encore $distance restant';
  }

  @override
  String get goalMaintenanceStable => 'Stable dans le corridor cible';

  @override
  String get goalMaintenanceDrifting => 'Léger écart par rapport au corridor';

  @override
  String get goalJourneyInProgress => 'Votre objectif est en bonne voie';

  @override
  String get goalExtendAction => 'Prolonger l’objectif';

  @override
  String get goalTapToContinue => 'Touchez pour continuer';

  @override
  String get goalJourneyTargetReached => 'Vous avez atteint votre objectif';

  @override
  String get goalNotifyWeeklyReviewTitle => 'Bilan hebdomadaire prêt';

  @override
  String get goalNotifyWeeklyReviewSubtitle =>
      'Vous avertit dès qu\'une analyse sur 7 jours est prête.';

  @override
  String get goalNotifyRecommendationDueTitle =>
      'Recommandation adaptative due';

  @override
  String get goalNotifyRecommendationDueSubtitle =>
      'Vous informe des ajustements possibles de vos cibles.';

  @override
  String get goalNotifyTargetDateTitle => 'Rappels de date cible';

  @override
  String get goalNotifyTargetDateSubtitle =>
      'Rappels discrets à l\'approche de la date fixée (sans pression).';

  @override
  String get goalNotifyPrivacyTitle => 'Confidentialité & Données locales';

  @override
  String get goalNotifyPrivacyBody =>
      'Les notifications d’objectif et de bilan sont traitées localement et peuvent contenir des informations utiles sur l’objectif, le poids ou les calories. Gérez les aperçus sur écran verrouillé et les heures silencieuses dans les réglages du système.';

  @override
  String get goalNotificationSettingsSubtitle =>
      'Notifications locales pour les bilans et les dates cibles';

  @override
  String get notificationSettingsTitle => 'Notifications';

  @override
  String get notificationSettingsSubtitle =>
      'Entraînement, journal et objectifs';

  @override
  String get notificationExactAlarmTitle => 'Autoriser les minuteurs précis';

  @override
  String get notificationExactAlarmSubtitle =>
      'Autorisez les alarmes et rappels dans les réglages Android pour que le son de pause retentisse à temps en arrière-plan.';

  @override
  String get notificationLiveWorkoutSectionTitle => 'Entraînement en cours';

  @override
  String get notificationRestTimerTitle => 'Notifications de pause';

  @override
  String get notificationRestTimerSubtitle =>
      'Afficher une notification système à la fin du repos.';

  @override
  String get notificationIgnoreSilentTitle => 'Ignorer le mode silencieux';

  @override
  String get notificationIgnoreSilentSubtitle =>
      'Émettre le son de pause dans l’app même en mode silencieux. Les notifications en arrière-plan suivent les réglages système.';

  @override
  String get notificationWorkoutSectionTitle => 'Plan d’entraînement';

  @override
  String get notificationGoalsSectionTitle => 'Objectifs et bilans';

  @override
  String get workoutPlanNotifyTitle => 'Rappel les jours d’entraînement';

  @override
  String get workoutPlanNotifySubtitle =>
      'Uniquement les jours prévus. Aucun rappel de rattrapage ni culpabilisant.';

  @override
  String get workoutPlanNotifyTimeTitle => 'Heure du rappel';

  @override
  String get workoutPlanNotifyNoActivePlan =>
      'Les rappels s’activent lorsqu’un plan d’entraînement est actif.';

  @override
  String get notificationPermissionDenied =>
      'Les notifications sont désactivées dans les réglages système.';

  @override
  String get notificationPrivacyTitle => 'Local et sous votre contrôle';

  @override
  String get notificationPrivacyBody =>
      'Les rappels sont programmés localement et actualisés à l’ouverture de l’appli ou lors de modifications du journal.';

  @override
  String get workoutPlanReminderTitle => 'Votre entraînement est prévu';

  @override
  String workoutPlanReminderBody(String routineName, String planName) {
    return '$routineName est la prochaine séance de $planName.';
  }

  @override
  String get weeklyGoalReviewNotificationTitle => 'Bilan hebdomadaire prêt';

  @override
  String get weeklyGoalReviewNotificationBody =>
      'Votre analyse des 7 derniers jours est disponible dans le pôle Nutrition.';

  @override
  String weeklyGoalReviewNotificationDetailedBody(
    String goalTitle,
    int calories,
  ) {
    return '$goalTitle : votre recommandation actualisée est de $calories kcal par jour. Ouvrez le bilan pour consulter le raisonnement complet.';
  }

  @override
  String get goalTargetDateReminderTitle => 'Date cible d\'objectif';

  @override
  String goalTargetDateReachedBody(String goalTitle) {
    return 'La date cible pour \'$goalTitle\' est aujourd\'hui.';
  }

  @override
  String goalTargetDateApproachingBody(String goalTitle) {
    return 'La date cible pour \'$goalTitle\' approche.';
  }

  @override
  String get back => 'Retour';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get retry => 'Réessayer';

  @override
  String get saving => 'Enregistrement...';

  @override
  String get emptyStateMeasurements =>
      'Aucune mesure enregistrée pour le moment.';

  @override
  String get goalTrackingModeTitle => 'Comment souhaitez-vous planifier ?';

  @override
  String get goalTrackingModeDescription =>
      'Choisissez ce qui définit votre objectif nutritionnel.';

  @override
  String get goalTrackingModeOpen => 'Objectif ouvert';

  @override
  String get goalTrackingModeOpenDescription =>
      'Sans poids cible, date ni rythme hebdomadaire personnalisé.';

  @override
  String get goalTrackingModeWeeklyRate => 'Rythme hebdomadaire';

  @override
  String get goalTrackingModeWeeklyRateDescription =>
      'Définissez l’évolution de poids souhaitée par semaine.';

  @override
  String get goalTrackingModeTargetWeight => 'Poids cible';

  @override
  String get goalTrackingModeTargetWeightDescription =>
      'Définissez un poids cible et, si vous le souhaitez, une date.';

  @override
  String goalTrackingModeDefaultRateInfo(String rate) {
    return 'La valeur sûre par défaut de $rate est utilisée et affichée dans les recommandations.';
  }

  @override
  String get goalTrackingOpenReady =>
      'Votre objectif ouvert est prêt. Les recommandations utilisent la valeur sûre par défaut correspondant à cette direction.';

  @override
  String get goalTargetDateOptional => 'Date cible (facultative)';

  @override
  String get goalReplaceActiveTitle =>
      'Remplacer l’objectif nutritionnel actif ?';

  @override
  String get goalReplaceActiveBody =>
      'Votre objectif nutritionnel actuel sera terminé et remplacé. Les objectifs quotidiens ne changent que lorsqu’une recommandation est appliquée.';

  @override
  String get goalReplaceActiveConfirm => 'Remplacer l’objectif';

  @override
  String goalCreateError(String error) {
    return 'Impossible d’enregistrer l’objectif : $error';
  }

  @override
  String goalAdjustError(String error) {
    return 'Impossible de modifier l’objectif : $error';
  }

  @override
  String reviewActionError(String error) {
    return 'L’action de bilan a échoué : $error';
  }

  @override
  String get calculationBasisTitle => 'Base de calcul';

  @override
  String get calculationBasisSubtitle =>
      'Activité quotidienne et cardio supplémentaire';

  @override
  String get estimatedOneRepMaxInfoTitle =>
      'Estimation du 1RM (formule de Brzycki)';

  @override
  String get estimatedOneRepMaxInfoExplanation =>
      'Estime la force à partir d\'une série terminée pour suivre la progression.';

  @override
  String get estimatedOneRepMaxInfoPoints =>
      '1RM ≈ charge effective × (36 / (37 − répétitions)), pour 1 à 12 répétitions.\nIl s\'agit d\'une estimation à partir d\'une série terminée, pas d\'un test maximal direct.\nPour les exercices au poids du corps ou assistés, la charge effective tient compte du poids du corps et de l\'assistance.';

  @override
  String get estimatedOneRepMaxInfoDetailsTitle =>
      'Détails de la formule de Brzycki';

  @override
  String get estimatedOneRepMaxInfoDetails =>
      'Train Libre estime le maximum sur une répétition (1RM) à partir de la charge effective de la série avec la formule de Brzycki : 1RM = charge effective × (36 / (37 − répétitions)). Les séries de plus de 12 répétitions ne sont pas prises en compte. Cela reste une estimation ; la technique et la performance individuelles peuvent différer du résultat.';

  @override
  String get setTimerStart => 'Démarrer le minuteur';

  @override
  String get setTimerRunning => 'Minuteur en cours';

  @override
  String get setTimerStop => 'Arrêter le minuteur';

  @override
  String get aiScanLogsTitle => 'Journaux de reconnaissance des repas';

  @override
  String get aiScanLogsPrivacy =>
      'Stockés uniquement sur cet appareil. Sans texte de repas, photos ni clés. Jusqu’à 20 scans.';

  @override
  String get aiScanLogsEmpty => 'Aucune analyse de repas enregistrée.';

  @override
  String aiScanLogsCount(int count) {
    return '$count analyses';
  }

  @override
  String get aiScanLogsCopyAll => 'Tout copier';

  @override
  String get aiScanLogsClear => 'Effacer les journaux';

  @override
  String get aiScanLogsCopy => 'Copier le journal';

  @override
  String get aiScanLogsCopied => 'Journal copié dans le presse-papiers';

  @override
  String get aiScanLogsPhotos => 'Photos';

  @override
  String get aiScanLogsFirstPass => 'Première validation réussie';

  @override
  String get aiScanLogsValidations => 'Validations sélectionnées / total';

  @override
  String get aiScanLogsRepairs => 'Corrections automatiques';

  @override
  String get aiScanLogsHedge => 'Requête parallèle';

  @override
  String get aiScanLogsTokens => 'Jetons totaux (entrée / sortie)';

  @override
  String get aiScanLogsUnknown => 'Inconnu';

  @override
  String get aiScanLogsCalls => 'Requêtes au fournisseur';

  @override
  String get aiScanLogsReview => 'Résultat de la vérification';

  @override
  String get aiScanLogsCorrections => 'Corrections IA demandées';

  @override
  String get aiScanLogsTimeline => 'Chronologie';

  @override
  String get aiScanLogsInputText => 'Texte';

  @override
  String get aiScanLogsInputPhoto => 'Photo';

  @override
  String get aiScanLogsInputMixed => 'Photo + texte';

  @override
  String get aiScanLogsRunning => 'En cours';

  @override
  String get aiScanLogsAccepted => 'Accepté';

  @override
  String get aiScanLogsNeedsRepair => 'Correction nécessaire';

  @override
  String get aiScanLogsFailed => 'Échec';

  @override
  String get aiScanLogsCancelled => 'Annulé';

  @override
  String get aiScanLogsSavedUnchanged => 'Enregistré sans modification';

  @override
  String get aiScanLogsSavedEdited => 'Enregistré après modification';

  @override
  String get aiScanLogsSavedCorrected => 'Enregistré après correction IA';

  @override
  String get aiScanLogsDiscarded => 'Rejeté';

  @override
  String get aiScanLogsStageRequested => 'Analyse démarrée';

  @override
  String get aiScanLogsStagePrepared => 'Préparation terminée';

  @override
  String get aiScanLogsStagePrimary => 'Première requête IA lancée';

  @override
  String get aiScanLogsStageHedge => 'Requête IA parallèle lancée';

  @override
  String get aiScanLogsStageProvider => 'Réponse IA reçue';

  @override
  String get aiScanLogsStageValidation => 'Validation locale terminée';

  @override
  String get aiScanLogsStageRepairStart => 'Correction IA lancée';

  @override
  String get aiScanLogsStageRepairEnd => 'Réponse de correction IA reçue';

  @override
  String get aiScanLogsStageReview => 'Vérification affichée';

  @override
  String get aiScanLogsStagePreliminaryNutrition =>
      'Première estimation nutritionnelle disponible';

  @override
  String get aiScanLogsStageReviewReady => 'Vérification prête à enregistrer';

  @override
  String get aiScanLogsStageCorrectionStart => 'Correction utilisateur lancée';

  @override
  String get aiScanLogsStageCorrectionEnd => 'Correction utilisateur terminée';

  @override
  String get aiScanLogsClearConfirm =>
      'Supprimer tous les journaux d’analyse IA enregistrés localement ?';

  @override
  String get aiScanLogsStageSelected => 'Candidat sélectionné';

  @override
  String get aiScanLogsCandidatePrimary => 'Première requête';

  @override
  String get aiScanLogsCandidateHedge => 'Requête parallèle';

  @override
  String get aiScanLogsScore => 'Score';

  @override
  String get aiScanLogsIssueSemantic => 'Choix du catalogue';

  @override
  String get aiScanLogsIssueCatalog => 'Correspondance catalogue';

  @override
  String get aiScanLogsIssueQuantity => 'Quantité';

  @override
  String get aiScanLogsIssueNutrition => 'Référence nutritionnelle';

  @override
  String get aiScanLogsIssuePreparation => 'État de préparation';

  @override
  String get aiScanLogsIssueConfidence => 'Confiance';

  @override
  String get aiScanLogsIssueOther => 'Autre validation';

  @override
  String get aiScanLogsStageUsage => 'Utilisation du fournisseur reçue';

  @override
  String get aiScanLogsCall => 'Appel';

  @override
  String get blsModificationsDetail =>
      'Ajouts de Train Libre : traductions, alias de recherche et catégories.';

  @override
  String get nutritionCatalogBls => 'Catalogue des aliments de base (BLS)';

  @override
  String get blsCatalogManagementDescription =>
      'Téléchargez et mettez à jour le catalogue hors ligne BLS 4.0 (25,6 Mo).';

  @override
  String get blsCatalogRefresh => 'Rechercher des mises à jour du catalogue';

  @override
  String get blsCatalogUpdated => 'Catalogue BLS mis à jour.';

  @override
  String get blsCatalogCurrent => 'Le catalogue BLS est à jour.';

  @override
  String get blsCatalogRefreshFailed =>
      'Impossible de mettre à jour le catalogue BLS. Réessayez plus tard.';

  @override
  String get blsCompleteNutrientProfile => 'Profil nutritionnel complet (BLS)';

  @override
  String blsNutrientCount(int count) {
    return '$count valeurs nutritionnelles pour 100 g';
  }

  @override
  String get blsNutrientsUnavailable =>
      'Les détails nutritionnels sont disponibles après l’installation du catalogue BLS.';

  @override
  String get blsNutrientDetails => 'Détails';

  @override
  String get blsNutrientOrigin => 'Mesure ou calcul';

  @override
  String get blsNutrientReference => 'Référence';

  @override
  String get blsFoodSourceLabel => 'Source et licence';

  @override
  String get blsFoodSource =>
      'Bundeslebensmittelschlüssel (BLS) 4.0 — Max Rubner-Institut';

  @override
  String get blsFoodLicense => 'Données BLS : CC BY 4.0';

  @override
  String get blsFoodModifications => 'Traductions et catégories de Train Libre';

  @override
  String get developerAiOverlayDemoTitle => 'AI Overlay';

  @override
  String get developerAiOverlayDemoSubtitle =>
      'Aperçu défilant de l’interface avec des exemples';

  @override
  String get aiOverlayDemoGlobalEnabledTitle =>
      'Afficher l’assistant IA dans toute l’application';

  @override
  String get aiOverlayDemoGlobalEnabledSubtitle =>
      'Afficher le nuage IA flottant sur tous les écrans.';

  @override
  String get aiOverlayDemoScreenTitle => 'Démo de l’interface AI Overlay';

  @override
  String get aiOverlayDemoIntroTitle => 'Aperçu de l’assistant';

  @override
  String get aiOverlayDemoIntroBody =>
      'Parcourez des exemples inspirés de l’application et essayez l’aperçu d’autorisation.';

  @override
  String get aiOverlayDemoPreviewNote =>
      'Données fictives uniquement. Aucun appel à l’IA ni accès aux vraies données d’entraînement ou de nutrition.';

  @override
  String get aiOverlayDemoTodaySection => 'Votre journée';

  @override
  String get aiOverlayDemoNutritionSection => 'Nutrition';

  @override
  String get aiOverlayDemoActivitySection => 'Activité';

  @override
  String get aiOverlayDemoWorkoutTitle => 'Musculation';

  @override
  String get aiOverlayDemoWorkoutSubtitle =>
      'Haut du corps A · il y a 2 heures';

  @override
  String get aiOverlayDemoWorkoutMeta => '47 min · 6 exercices · 12 séries';

  @override
  String get aiOverlayDemoExerciseOne => 'Développé couché';

  @override
  String get aiOverlayDemoExerciseTwo => 'Rowing à la poulie';

  @override
  String get aiOverlayDemoStepsValue => '7 842 sur 10 000 pas';

  @override
  String get aiOverlayDemoWaterValue => '1,6 sur 2,5 l';

  @override
  String get aiOverlayDemoAssistantSection => 'Action avec autorisation';

  @override
  String get aiOverlayNewChat => 'Nouvelle discussion';

  @override
  String get aiOverlayChatHistory => 'Historique des discussions';

  @override
  String get aiOverlayAutoApprove =>
      'Approuver automatiquement les demandes de données';

  @override
  String get aiOverlayDemoAssistantMessage =>
      'Vous vous êtes entraîné trois fois cette semaine. Voulez-vous comparer votre charge d’entraînement ?';

  @override
  String get aiOverlayDemoRequestLabel => 'Données nécessaires';

  @override
  String get aiOverlayDemoScope => 'Séances des 7 derniers jours';

  @override
  String get aiOverlayDemoScopeDetails => 'Durée et volume des séances';

  @override
  String get aiOverlayDemoPurpose =>
      'Objectif : comparer la charge d’entraînement';

  @override
  String get aiOverlayDemoDeny => 'Refuser';

  @override
  String get aiOverlayDemoAllowOnce => 'Autoriser une fois';

  @override
  String get aiOverlayDemoApprovedFeedback =>
      'Autorisation simulée dans cette démo.';

  @override
  String get aiOverlayDemoDeniedFeedback => 'Demande refusée dans cette démo.';

  @override
  String get aiOverlayDemoCloudHint =>
      'Faites glisser le nuage horizontalement. Sa position est enregistrée.';

  @override
  String get aiOverlayDemoAssistantHint => 'Ouvrir l’assistant IA';

  @override
  String get aiOverlayDemoColorSectionTitle => 'Noir et blanc';

  @override
  String get aiOverlayDemoColorWhite => 'Blanc';

  @override
  String get aiOverlayDemoColorBlack => 'Noir';

  @override
  String get aiOverlayDemoLivelinessTitle => 'Animation du nuage';

  @override
  String get aiOverlayDemoLivelinessDescription =>
      'Règle le mouvement du nuage IA développé.';

  @override
  String get aiOverlayDemoSafeSpaceTitle =>
      'Afficher les points de la zone sûre';

  @override
  String get aiOverlayDemoSafeSpaceSubtitle =>
      'Afficher les coins permettant de redimensionner la zone';

  @override
  String get aiOverlayDemoFullscreenTitle =>
      'Ouvrir directement en plein écran';

  @override
  String get aiOverlayDemoFullscreenSubtitle =>
      'Ignorer l’écran intermédiaire à l’ouverture du nuage';

  @override
  String get developerNutritionLabSubtitle =>
      'Examiner la logique nutritionnelle et les recommandations adaptatives';

  @override
  String get appleFoundationReadyTitle => 'Disponible sur cet appareil';

  @override
  String get appleFoundationEnableTitle => 'Activer dans les réglages iOS';

  @override
  String get appleFoundationNoTransferSubtitle =>
      'Aucun transfert de données ni frais d’API.';

  @override
  String get telemetryDeleteSuccess =>
      'La réinitialisation de la télémétrie a été tentée. La suppression sur le serveur n’a pas été confirmée.';

  @override
  String aiAssistantAskModelHint(String model) {
    return 'Demander à $model';
  }

  @override
  String get aiStarterCheckNutritionTitle =>
      'Vérifier la nutrition d\'aujourd\'hui';

  @override
  String get aiStarterCheckNutritionPrompt =>
      'Quel est mon bilan nutritionnel et macro pour aujourd\'hui ? Montre-moi les calories, protéines, glucides et lipides déjà consommés par rapport à mes objectifs quotidiens et ce qu\'il me reste.';

  @override
  String get aiStarterCheckRecoveryTitle => 'Consulter l\'état de récupération';

  @override
  String get aiStarterCheckRecoveryPrompt =>
      'Quel est mon état de récupération actuel ? Quels groupes musculaires sont totalement récupérés et lesquels ont encore besoin de repos avant le prochain entraînement ?';

  @override
  String get aiStarterSuggestMealTitle => 'Suggérer un repas selon les macros';

  @override
  String get aiStarterSuggestMealPrompt =>
      'Consulte mon journal alimentaire d\'aujourd\'hui et mes macros restantes : quels repas ai-je déjà enregistrés et que puis-je manger au prochain repas pour couvrir au mieux mes objectifs restants ?';

  @override
  String get aiAssistantThinking => 'Réflexion en cours…';

  @override
  String get aiAssistantProcessingData => 'Analyse des données approuvées…';

  @override
  String get macroEntryButton => 'Macros';

  @override
  String get macroEntryTitle => 'Saisir les macros';

  @override
  String get macroEntryName => 'Nom (facultatif)';

  @override
  String get macroEntryAmount => 'Quantité (facultative)';

  @override
  String get macroEntryAmountTotalHint =>
      'Laisser vide pour saisir les valeurs de l’entrée entière.';

  @override
  String get macroEntryAmountPer100GramHint =>
      'Avec une quantité, les valeurs sont pour 100 g.';

  @override
  String get macroEntryAmountPer100MlHint =>
      'Avec une quantité, les valeurs sont pour 100 ml.';

  @override
  String get macroEntryCalculate => 'Calculer automatiquement';

  @override
  String get macroEntryInvalidValues =>
      'Ces valeurs ne permettent pas de calculer une macro valide.';

  @override
  String get macroEntryLogAsFluid => 'Enregistrer aussi comme boisson';

  @override
  String get macroEntryFluidAmountRequired =>
      'Saisissez une quantité en ml pour une boisson.';

  @override
  String get macroEntryExtraNutrients => 'Ajouter d’autres nutriments';

  @override
  String get macroEntrySugar => 'Sucres';

  @override
  String get macroEntryFiber => 'Fibres';

  @override
  String get macroEntrySalt => 'Sel';

  @override
  String get macroEntryCaffeine => 'Caféine';

  @override
  String get macroEntryPer100 => 'Pour 100';

  @override
  String get macroEntryPortion => 'Portion';

  @override
  String get macroEntrySaved => 'Macros enregistrées.';

  @override
  String get macroEntryDefaultName => 'Entrée macro';

  @override
  String get macroEntryDetailTitle => 'Nutriments';

  @override
  String get macroEntryFillThreeValues =>
      'Saisissez exactement trois des quatre valeurs macro.';

  @override
  String get macroEntryDeleteConfirm =>
      'Cette boisson est liée à une entrée macro. Sa suppression supprimera aussi l’entrée macro.';

  @override
  String get recoveryMixedReadyZoneTitle => 'Mixte / prêt';

  @override
  String get feedbackReportDirectRequiresTelemetry =>
      'L’envoi direct nécessite l’activation des statistiques d’utilisation pseudonymes. Activez-les dans les réglages ou utilisez plutôt l’e-mail ou le partage.';

  @override
  String get feedbackReportDirectSent =>
      'PostHog a accepté le rapport. Merci !';

  @override
  String get feedbackReportConfirmTitle => 'Envoyer le rapport de diagnostic ?';

  @override
  String get feedbackReportConfirmBody =>
      'L’ensemble de l’aperçu peut contenir des informations personnelles et des données de santé. Avec votre accord, il sera envoyé au développeur via PostHog pour examiner votre problème. Vérifiez l’aperçu et évitez les noms, adresses, coordonnées et autres informations personnelles dans votre note. L’envoi est facultatif.';

  @override
  String get feedbackReportConfirmSend => 'Je consens et envoie';

  @override
  String get feedbackReportDirectFailed =>
      'La réception n’a pas pu être confirmée. Votre rapport reste disponible. Vérifiez votre connexion ou utilisez copier, enregistrer, partager ou e-mail. Les rapports très volumineux ne peuvent pas être envoyés directement.';

  @override
  String get feedbackReportPolicyDisclosure =>
      'Un rapport de diagnostic peut être envoyé volontairement en intégralité au développeur via PostHog, uniquement après confirmation explicite pour chaque envoi. L’aperçu, y compris une note facultative, peut contenir des informations personnelles et des données de santé et sert à examiner les problèmes. Vous pouvez vérifier le contenu sélectionné ou annuler avant l’envoi.';

  @override
  String get feedbackReportDirectSend => 'Envoyer directement au développeur';

  @override
  String get aiAssistantUpdateIntroTitle => 'Découvrez le chat IA';

  @override
  String get aiAssistantUpdateIntroBody =>
      'Posez des questions sur l’entraînement et la nutrition ou préparez des brouillons. Votre message et vos images sont transmis au modèle lorsque vous les envoyez. L’accès aux données enregistrées nécessite une autorisation, sauf si l’approbation automatique est activée. Le fournisseur peut changer en cas de repli.';

  @override
  String get aiAssistantUpdateIntroDemoLabel => 'Exemple de chat';

  @override
  String get aiAssistantUpdateIntroExampleQuestion =>
      'Que peut faire le nouveau chat IA de Train Libre ?';

  @override
  String get aiAssistantUpdateIntroExampleAnswer =>
      'L’assistant peut préparer des routines, plans et recettes sous forme de brouillons. Vérifiez les suggestions et repas avant de les appliquer ou de les enregistrer.';

  @override
  String get aiAssistantUpdateIntroAiEnabled => 'Activer les fonctions IA';

  @override
  String get aiAssistantUpdateIntroAiEnabledHint =>
      'Contrôle le chat IA et les autres fonctions d’IA.';

  @override
  String get aiAssistantUpdateIntroLauncherEnabled =>
      'Afficher le chat IA flottant';

  @override
  String get aiAssistantUpdateIntroLauncherEnabledHint =>
      'Afficher ou masquer la bulle du chat. Le chat reste accessible depuis le menu Ajouter.';

  @override
  String get aiAssistantIntroAboutRow => 'Découvrir le chat IA';

  @override
  String get aiAssistantIntroAboutRowSubtitle =>
      'Rouvrez à tout moment la présentation du nouveau chat IA.';

  @override
  String get aiFailureTitle => 'Échec de l’analyse';

  @override
  String get aiFailureEmptyTitle => 'Aucun aliment reconnu';

  @override
  String get aiFailureTimeoutTitle => 'La demande prend trop de temps';

  @override
  String get aiFailureUnavailableTitle => 'IA indisponible';

  @override
  String get aiFailureNetworkTitle => 'Échec de connexion';

  @override
  String get aiFailureSetupTitle => 'Configuration de l’IA requise';

  @override
  String get aiFailureRateTitle => 'Limite de demandes atteinte';

  @override
  String get aiFailureGenericBody =>
      'La réponse de l’IA n’a pas pu être traitée. Réessaie ou choisis un autre modèle.';

  @override
  String get aiFailureEmptyBody =>
      'Aucun aliment n’a été renvoyé. L’image ou la description peut manquer de clarté, ou le modèle a pu se tromper.';

  @override
  String get aiFailureTimeoutBody =>
      'Le délai configuré est écoulé. Augmente-le dans les réglages IA ou essaie un autre modèle.';

  @override
  String get aiFailureNetworkBody =>
      'Le fournisseur IA est inaccessible. Vérifie ta connexion ou ton serveur.';

  @override
  String get aiFailureSetupBody =>
      'Vérifie le fournisseur IA et tes identifiants dans les réglages.';

  @override
  String get aiFailureRateBody => 'Attends un instant et réessaie.';

  @override
  String get aiFailureUnavailableBody =>
      'Vérifie qu’Apple Intelligence est activé et disponible, ou choisis un autre fournisseur.';

  @override
  String get aiFailureAppleHint =>
      'Apple Intelligence peut ne pas reconnaître les repas de façon fiable. Un autre modèle peut donner un meilleur résultat.';

  @override
  String get aiFailureEdit => 'Modifier la saisie';

  @override
  String get aiFailureSettings => 'Ouvrir les réglages IA';

  @override
  String get aiFailureSlowHint =>
      'Cela peut prendre un peu plus de temps selon l’appareil et le modèle.';

  @override
  String get aiFailureUnsupportedImage =>
      'Apple Intelligence ne peut pas utiliser de photos sur cet appareil ou cette version d’iOS. Décris le repas ou choisis un autre fournisseur.';

  @override
  String get aiFailureAppleTimeoutBody =>
      'Le délai configuré est écoulé. Augmente-le dans les réglages IA ou choisis un autre fournisseur.';

  @override
  String get glassCustomizationTitle => 'Apparence du verre';

  @override
  String get glassTint => 'Teinte du verre';

  @override
  String get glassTintClear => 'Clair';

  @override
  String get glassTintTinted => 'Teinté';

  @override
  String get glassBlur => 'Flou';

  @override
  String get glassBlurOff => 'Désactivé';

  @override
  String get glassOpacity => 'Opacité';

  @override
  String get glassOpacityClear => '0 % (Transparent)';

  @override
  String get glassReset => 'Réinitialiser';

  @override
  String get glassCustomizationDescription =>
      'Réglez le verre de clair à teinté.';

  @override
  String get sessionMusclesTitle => 'Muscles de cette séance';

  @override
  String get sessionMusclesWorked => 'Déjà sollicités';

  @override
  String get sessionMusclesRemaining => 'À venir';

  @override
  String get discardWorkoutAction => 'Abandonner la séance';

  @override
  String get sleepDashboardScore => 'Score de sommeil';

  @override
  String get sleepDashboardGoal => 'Objectif de sommeil';

  @override
  String get sleepDashboardGoalEight => 'Objectif de 8 h';

  @override
  String sleepDashboardSevenDays(int count) {
    return '$count derniers jours';
  }

  @override
  String get sleepDashboardRecordedNights => 'Nuits enregistrées';

  @override
  String get sleepDashboardStageEstimate =>
      'Les phases de sommeil sont des estimations.';

  @override
  String get sleepDashboardStageHint =>
      'Touchez le graphique pour examiner une phase.';

  @override
  String get sleepDashboardEfficiency => 'Efficacité';

  @override
  String get sleepDashboardStart => 'Début';

  @override
  String get sleepDashboardEnd => 'Fin';

  @override
  String get sleepDashboardEmpty => 'Aucune donnée de sommeil pour ce jour.';

  @override
  String get sleepDashboardNightHeartRate => 'Pouls pendant le sommeil';

  @override
  String get sleepDashboardNightHrv => 'VFC pendant le sommeil';

  @override
  String get sleepDashboardSamples => 'Mesures disponibles';

  @override
  String get sleepDashboardContributors => 'Facteurs du score';

  @override
  String get sleepDashboardInsufficient => 'Données insuffisantes';

  @override
  String get sleepDashboardAsleep => 'Temps de sommeil';

  @override
  String get hrvTitle => 'Variabilité de la fréquence cardiaque';

  @override
  String get hrvUnavailable => 'Aucune donnée VFC';

  @override
  String get hrvMethodNote =>
      'Moyenne des mesures SDNN disponibles dans Apple Santé, en millisecondes.';

  @override
  String get hrvNoData => 'Aucune donnée VFC';

  @override
  String get sleepDashboardDebtNote =>
      'Nuits enregistrées uniquement ; ce n’est pas une mesure physiologique de la dette de sommeil.';

  @override
  String get sleepDashboardEstimate => 'Estimation · données limitées';

  @override
  String get sleepDashboardDurationCap => 'La durée limite le score';

  @override
  String get sleepDashboardHrvError => 'Impossible de charger les mesures VFC.';

  @override
  String get pulseSettingsEnableSubtitleIos =>
      'Lit le pouls, le pouls au repos et la VFC dans Apple Santé lorsque l’analyse du pouls est activée.';

  @override
  String get pulseSettingsPermissionSubtitleIos =>
      'Autorisez l’accès au pouls, au pouls au repos et à la VFC dans Apple Santé.';

  @override
  String get pulseHealthStatusIos =>
      'Apple Santé ne révèle pas les autorisations de lecture. Vérifiez les accès si les valeurs manquent.';

  @override
  String get sleepDashboardTonightDelta =>
      'Cette nuit par rapport à l’objectif';

  @override
  String get sleepDashboardMinimum => 'Minimum';

  @override
  String get sleepDashboardAverage => 'Moyenne';

  @override
  String get sleepDashboardPersonalBaseline =>
      'Référence personnelle (30 jours précédents)';

  @override
  String get sleepDashboardBaselineUnavailable =>
      'Pas assez de nuits comparables';

  @override
  String get hrvQueryFailed => 'Impossible de charger la VFC. Réessayez.';

  @override
  String get statisticsOverviewTitle => 'Aperçu';

  @override
  String get statisticsOverviewWorkouts => 'Entraînements';

  @override
  String get statisticsOverviewAllTime => 'Depuis le début';

  @override
  String get statisticsOverview30Days => '30 derniers jours';

  @override
  String get statisticsOverviewWeightChange => 'Variation de poids';

  @override
  String get statisticsOverviewVolume => 'Volume';

  @override
  String get statisticsOverviewSets => 'séries';

  @override
  String get statisticsOverviewCalories => 'Calories / jour';

  @override
  String get statisticsOverviewProtein => 'Protéines / jour';

  @override
  String get statisticsOverviewTrackedDays => '30 jours · jours suivis';

  @override
  String statisticsOverviewSince(String date) {
    return 'Depuis le $date';
  }

  @override
  String get statisticsEmptySteps =>
      'Aucun pas enregistré ces 7 derniers jours.';

  @override
  String get statisticsEmptySleep =>
      'Aucun sommeil enregistré ces 7 derniers jours.';

  @override
  String get statisticsEmptyPulse =>
      'Aucune donnée de pouls ces 7 derniers jours.';

  @override
  String get statisticsEmptyTraining =>
      'Terminez un entraînement pour voir votre rythme.';

  @override
  String get statisticsEmptyRecords =>
      'Aucun nouveau record ces 30 derniers jours.';

  @override
  String get statisticsEmptyMuscles =>
      'Terminez des séries de force pour voir vos groupes musculaires.';

  @override
  String get statisticsEmptyBody =>
      'Enregistrez votre poids ou votre alimentation pour voir vos tendances.';

  @override
  String get statisticsEmptyNutrition =>
      'Aucune alimentation enregistrée ces 7 derniers jours.';

  @override
  String get analyticsDailyBreakdown => 'Détail journalier';

  @override
  String get analyticsCarbsShort => 'Gluc.';

  @override
  String get analyticsCalorieTargetLine => 'Objectif calorique';

  @override
  String get analyticsWeightSlopePerWeek => 'Rythme pondéral';

  @override
  String analyticsSlopePerWeekUnit(String value, String unit) {
    return '$value $unit/sem';
  }

  @override
  String analyticsThisWeekSummary(int count) {
    return 'Cette semaine : $count';
  }

  @override
  String analyticsTrainingDaysCompact(String days) {
    return 'Jours actifs : $days/sem';
  }

  @override
  String get analyticsAtLeast2PerWeekCompact => '≥ 2 séances / sem';

  @override
  String get analyticsConsecutiveWeeks => 'Semaines consécutives';

  @override
  String get analyticsSelectWorkout => 'Choisir une séance';

  @override
  String get analyticsNoWorkoutsOnDay => 'Aucune séance ce jour-là';

  @override
  String get analyticsPrImprovementsWindowHint =>
      'Progression vs record précédent';

  @override
  String get analyticsAllTimeBadge => 'Tout le temps';

  @override
  String get stepsModuleGoalProgress => 'Objectif atteint';

  @override
  String get analyticsWaterTargetLabel => 'Objectif quotidien';

  @override
  String get analyticsWaterLoggedDays => 'Jours saisis';

  @override
  String get statisticsOverviewTotalWorkouts => 'Séances totales';

  @override
  String get statisticsOverviewWorkouts30d => 'Séances (30j)';

  @override
  String sleepHubNightsLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuits enregistrées',
      one: '1 nuit enregistrée',
    );
    return '$_temp0';
  }

  @override
  String statisticsMicronutrientsHubSummary(int days, int count) {
    return '$days jours · $count nutriments';
  }

  @override
  String get statisticsResetDefaults => 'Rétablir par défaut';

  @override
  String statisticsBestPerformancesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux records',
      one: '1 nouveau record',
      zero: 'Aucun nouveau record',
    );
    return '$_temp0';
  }

  @override
  String get diaryNutritionDayOptions =>
      'Options du journal alimentaire du jour';

  @override
  String get diaryMarkNutritionDayIncomplete => 'Marquer comme incomplet';

  @override
  String get diaryIncludeNutritionDay => 'Réintégrer dans les statistiques';

  @override
  String get diaryIncompleteDayTitle => 'Journée incomplète';

  @override
  String get diaryIncompleteDayDetail =>
      'Exclue des statistiques nutritionnelles';

  @override
  String get diaryNutritionDayIncompleteStatus =>
      'Incomplet · Exclu des statistiques nutritionnelles';

  @override
  String nutritionStatisticsDayCoverage(int included, int incomplete) {
    String _temp0 = intl.Intl.pluralLogic(
      included,
      locale: localeName,
      other: '$included jours analysés',
      one: '1 jour analysé',
    );
    return '$_temp0 · $incomplete incomplets';
  }

  @override
  String get rpeEffortTitle => 'Effort perçu';

  @override
  String get rpeQuestion => 'Cette série était-elle difficile ?';

  @override
  String get rpeNoReps => 'Aucune répétition restante';

  @override
  String rpeRepsLeft(Object count) {
    return 'Environ $count répétitions restantes';
  }

  @override
  String get rpeFourPlus => '4 répétitions ou plus restantes';

  @override
  String get rpeClear => 'Effacer';

  @override
  String get rpeSave => 'Enregistrer';

  @override
  String get rpeHelpTitle => 'Qu’est-ce que le RPE ?';

  @override
  String get rpeHelpBody =>
      'Le RPE décrit la difficulté ressentie. Estimez combien de répétitions vous auriez encore pu faire.';

  @override
  String get rpeInvalid => 'Saisissez un RPE de 6 à 10 par pas de 0,5.';

  @override
  String get rpeMaximumEffort => 'Effort maximal';

  @override
  String get rpeHardEffort => 'Difficile';

  @override
  String get rpeModerateEffort => 'Modéré';

  @override
  String get wbTitle => 'Bien-être';

  @override
  String get wbAdd => 'Ajouter';

  @override
  String get wbEdit => 'Modifier';

  @override
  String get wbSave => 'Enregistrer';

  @override
  String get wbDelete => 'Supprimer';

  @override
  String get wbKind => 'Que souhaitez-vous suivre ?';

  @override
  String get wbComplaint => 'Symptôme';

  @override
  String get wbBowel => 'Selles';

  @override
  String get wbAppetite => 'Faim et satiété';

  @override
  String get wbEnergy => 'Énergie';

  @override
  String get wbSleep => 'Qualité du sommeil';

  @override
  String get wbSymptom => 'Quel symptôme ?';

  @override
  String get wbCustom => 'Symptôme personnalisé';

  @override
  String get wbMore => 'Autres symptômes';

  @override
  String get wbStrength => 'Intensité';

  @override
  String get wbUnknown => 'Non indiqué';

  @override
  String get wbMild => 'Légère';

  @override
  String get wbModerate => 'Modérée';

  @override
  String get wbSevere => 'Forte';

  @override
  String get wbStart => 'Début';

  @override
  String get wbStatus => 'Statut';

  @override
  String get wbOngoing => 'En cours';

  @override
  String get wbEnded => 'Terminé';

  @override
  String get wbDetails => 'Plus de détails';

  @override
  String get wbNote => 'Note';

  @override
  String get wbDuration => 'Durée en minutes';

  @override
  String get wbEnd => 'Fin';

  @override
  String get wbConsistency => 'Consistance';

  @override
  String get wbUrgent => 'Urgence';

  @override
  String get wbStraining => 'Effort';

  @override
  String get wbExact => 'Exact';

  @override
  String get wbApproximate => 'Approximatif';

  @override
  String get wbPartOfDay => 'Moment de la journée';

  @override
  String get wbDateOnly => 'Date uniquement';

  @override
  String get wbMorning => 'Matin';

  @override
  String get wbNoon => 'Midi';

  @override
  String get wbAfternoon => 'Après-midi';

  @override
  String get wbEvening => 'Soir';

  @override
  String get wbNight => 'Nuit';

  @override
  String get wbHunger => 'Faim';

  @override
  String get wbFullness => 'Satiété';

  @override
  String get wbNoHunger => 'Pas faim';

  @override
  String get wbLittle => 'Faible';

  @override
  String get wbHigh => 'Élevée';

  @override
  String get wbVeryHigh => 'Très élevée';

  @override
  String get wbVeryLow => 'Très faible';

  @override
  String get wbNotRested => 'Pas reposé';

  @override
  String get wbSlightlyRested => 'Peu reposé';

  @override
  String get wbPartlyRested => 'Partiellement reposé';

  @override
  String get wbWellRested => 'Bien reposé';

  @override
  String get wbVeryRested => 'Très reposé';

  @override
  String get wbHard => 'Dure';

  @override
  String get wbFormed => 'Formée';

  @override
  String get wbSoft => 'Molle';

  @override
  String get wbLiquid => 'Liquide';

  @override
  String get wbBloating => 'Ballonnements';

  @override
  String get wbAbdominalPain => 'Douleur abdominale';

  @override
  String get wbDiscomfort => 'Sensation de plénitude';

  @override
  String get wbNausea => 'Nausées';

  @override
  String get wbHeartburn => 'Brûlures d’estomac';

  @override
  String get wbDiarrhea => 'Diarrhée';

  @override
  String get wbConstipation => 'Constipation';

  @override
  String get wbHeadache => 'Mal de tête';

  @override
  String get wbError => 'Enregistrement impossible';

  @override
  String get wbRequired => 'Sélectionnez une valeur';

  @override
  String get wbInvalidEnd => 'La fin doit suivre le début';

  @override
  String get wellbeingTitle => 'Bien-être';

  @override
  String get wellbeingActiveTitle => 'Symptômes en cours';

  @override
  String get wellbeingAdd => 'Ajouter';

  @override
  String get wellbeingHistory => 'Voir l’historique';

  @override
  String get wellbeingEmpty => 'Aucune entrée';

  @override
  String get wellbeingOngoing => 'En cours';

  @override
  String get wellbeingEnded => 'Terminé';

  @override
  String get wellbeingEndNow => 'Terminer maintenant';

  @override
  String get wellbeingUndo => 'Annuler';

  @override
  String get wellbeingEdit => 'Modifier';

  @override
  String get wellbeingAll => 'Tous';

  @override
  String get wellbeingPeriod => 'Période';

  @override
  String get wellbeingType => 'Type d’entrée';

  @override
  String get wellbeingAllTime => 'Toute la période';

  @override
  String get wellbeingNoResults => 'Aucune entrée pour cette sélection';

  @override
  String wellbeingSince(String date) {
    return 'Depuis $date';
  }

  @override
  String wellbeingFinishSuccess(String name) {
    return '$name terminé';
  }

  @override
  String get wellbeingLoadError =>
      'Impossible de charger les entrées de bien-être.';

  @override
  String get wellbeingSaveError => 'Impossible d’enregistrer';

  @override
  String get wellbeingDelete => 'Supprimer';

  @override
  String get wbSleepAlreadyExists =>
      'Une entrée de sommeil existe déjà pour ce jour. Modifiez l’entrée existante.';

  @override
  String get wbEditConflict => 'Cette entrée a changé. Ouvrez-la à nouveau.';

  @override
  String get wbFutureDate => 'Choisissez une date passée ou présente.';

  @override
  String get wbLogTitle => 'Enregistrer le bien-être';

  @override
  String get wbNow => 'Maintenant';

  @override
  String get wbTime => 'Heure';

  @override
  String get wbWholeDay => 'Toute la journée';

  @override
  String get wbQuestionHunger => 'Quelle est ta faim ?';

  @override
  String get wbQuestionSatiety => 'À quel point es-tu rassasié ?';

  @override
  String get wbQuestionEnergy => 'Quel est ton niveau d’énergie ?';

  @override
  String get wbQuestionSleep => 'Comment t’es-tu réveillé ?';

  @override
  String get wbSelectRating => 'Choisissez un niveau';

  @override
  String get wbWhenBowel => 'Quand êtes-vous allé à la selle ?';

  @override
  String get wbWhenFeeling => 'Quand vous êtes-vous senti ainsi ?';

  @override
  String get wbWhenSleep => 'Quand vous êtes-vous réveillé ?';

  @override
  String get wbTapToChange => 'Toucher pour modifier';

  @override
  String get wbQuestionWhen => 'Quand cela a-t-il commencé ?';

  @override
  String wbQuestionWhenItem(String name) {
    return 'Quand $name a-t-il commencé ?';
  }

  @override
  String get wbQuestionSeverity => 'Quelle est l’intensité de votre symptôme ?';

  @override
  String get wbQuestionStatus => 'Votre symptôme est-il toujours présent ?';

  @override
  String get wbQuestionBowel => 'Quelle était la consistance de vos selles ?';

  @override
  String get wbQuestionKind => 'Que souhaitez-vous noter sur votre ressenti ?';

  @override
  String get wbRecent => 'Récents';

  @override
  String get wbSearchSymptom => 'Rechercher ou saisir un symptôme…';

  @override
  String wbCreateSymptom(String name) {
    return '+ Créer « $name »';
  }

  @override
  String get wbNone => 'Aucune';

  @override
  String get wbAssociatedFeatures => 'Caractéristiques';

  @override
  String get wbRating => 'Évaluation';

  @override
  String get wbAddNote => 'Ajouter une note…';

  @override
  String get wbPartShort => 'Période';

  @override
  String get wbApply => 'Terminé';

  @override
  String get wbApproximateShort => 'env.';

  @override
  String get exerciseDetailTabSummary => 'Résumé';

  @override
  String get exerciseDetailTabHistory => 'Historique';

  @override
  String get exerciseDetailTabHowTo => 'Instructions';

  @override
  String get repModeReps => 'Répétitions';

  @override
  String get repModeRange => 'Plage de rép.';

  @override
  String get repRangeShortLabel => 'Plage';

  @override
  String get repRangeSeparator => 'à';

  @override
  String get repRangeInvalidError =>
      'Le minimum de répétitions ne peut pas dépasser le maximum.';

  @override
  String get curatedFilterType => 'Type';

  @override
  String get curatedDiscover => 'Découvrir les modèles';

  @override
  String get curatedPlans => 'Plans d’entraînement';

  @override
  String get curatedRoutines => 'Routines';

  @override
  String curatedBy(String author) {
    return 'Sélectionné par $author';
  }

  @override
  String get curatedSavePlan => 'Enregistrer le plan';

  @override
  String get curatedSaveRoutine => 'Enregistrer la routine';

  @override
  String get curatedOpenPlan => 'Ouvrir le plan enregistré';

  @override
  String get curatedOpenRoutine => 'Ouvrir la routine enregistrée';

  @override
  String get curatedPlanSaved => 'Enregistré dans vos plans d’entraînement.';

  @override
  String get curatedRoutineSaved => 'Enregistré dans vos routines.';

  @override
  String get curatedSaveError =>
      'Impossible d’enregistrer ce modèle. Réessayez.';

  @override
  String get curatedEmpty => 'Aucun modèle disponible.';

  @override
  String get curatedCopySaved => 'Copie enregistrée';

  @override
  String get curatedSaveAnother => 'Enregistrer une autre copie';

  @override
  String get curatedPlanInactive =>
      'Ce plan est enregistré inactif. Vous pouvez le modifier et l’activer dans vos plans.';

  @override
  String get curatedEquipment => 'Équipement';

  @override
  String get curatedSource => 'Source';

  @override
  String get curatedSchedule => 'Planning';

  @override
  String get curatedExercises => 'Exercices';

  @override
  String get curatedUpdateAvailable =>
      'Une nouvelle édition est disponible. Vous pouvez l’enregistrer comme nouvelle copie.';

  @override
  String get curatedActivatePlanTitle => 'Activer le plan d’entraînement ?';

  @override
  String get curatedActivatePlanBody =>
      'Le plan a été enregistré. Voulez-vous le définir dès maintenant comme plan d’entraînement actif ?';

  @override
  String curatedActivatePlanReplaceBody(String planName) {
    return 'Le plan a été enregistré. L’activer maintenant mettra en pause votre plan actuel « $planName ».';
  }

  @override
  String get curatedActivateNow => 'Activer maintenant';

  @override
  String get curatedNotNow => 'Plus tard';

  @override
  String get curatedPlanActivated => 'Plan d’entraînement activé.';

  @override
  String get workoutMyRoutines => 'Mes routines';

  @override
  String get workoutNewFolder => 'Nouveau dossier';

  @override
  String get workoutCreateFolderTitle => 'Créer un nouveau dossier';

  @override
  String get workoutRenameFolderTitle => 'Renommer le dossier';

  @override
  String get workoutNewFolderHint => 'Nouveau dossier';

  @override
  String get workoutFolderNameExists =>
      'Un dossier portant ce nom existe déjà.';

  @override
  String get workoutFolderAddRoutine => 'Ajouter une routine';

  @override
  String get workoutRenameFolder => 'Renommer le dossier';

  @override
  String get workoutDeleteFolder => 'Supprimer le dossier';

  @override
  String get workoutDeleteFolderTitle => 'Supprimer le dossier';

  @override
  String get workoutDeleteFolderConfirmContent =>
      'La suppression de ce dossier déplacera toutes les routines dans « Mes routines ».';

  @override
  String get suppSchedule => 'Programme';

  @override
  String get suppScheduleDaily => 'Tous les jours';

  @override
  String get suppScheduleWeekdays => 'Jours sélectionnés';

  @override
  String get suppScheduleInterval => 'Tous les N jours';

  @override
  String get suppScheduleAsNeeded => 'Selon les besoins';

  @override
  String get suppScheduleEveryDays => 'Répéter tous les (jours)';

  @override
  String get suppScheduleStartDate => 'Date de début';

  @override
  String get suppScheduleSelectDay => 'Sélectionnez au moins un jour';

  @override
  String get suppSchedulePositiveInteger =>
      'Saisissez un entier supérieur à zéro';

  @override
  String get suppRecommendationUnverified =>
      'Le statut légal ou l’adéquation médicale n’a pas été vérifié pour votre lieu de résidence. Ne prenez pas ce produit sans avis médical. Aucune dose automatique n’est proposée.';

  @override
  String get suppCreatineCalculate => 'Calculate creatine dose (0.1 g/kg)';

  @override
  String get suppCreatineNoWeight =>
      'Please record your body weight in measurements first.';

  @override
  String get suppMedicalAdvice =>
      'Utilisez cette substance uniquement sur avis et sous suivi médical. Aucune dose automatique n’est proposée.';

  @override
  String get suppAdviceUnknown =>
      'Les informations disponibles ne permettent pas de classer cette substance. Demandez un avis médical avant utilisation.';

  @override
  String get suppExtraSettings => 'Paramètres supplémentaires';

  @override
  String get suppOverviewGoal => 'Objectif quotidien';

  @override
  String get suppOverviewLimit => 'Limite quotidienne';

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
  String get suppStack => 'Ma sélection';

  @override
  String get suppAllCatalog => 'Tous les compléments';

  @override
  String get suppAddStack => 'Ajouter à ma sélection';

  @override
  String get suppRemoveConfirm =>
      'Retirer ce complément de votre sélection ? Vos entrées précédentes seront conservées.';

  @override
  String get liveReplaceExercise => 'Remplacer l’exercice';

  @override
  String get checkWeightTitle => 'Vérifier le poids';

  @override
  String checkWeightMessage(String previous, String current) {
    return 'Poids précédent $previous, nouveau poids $current. Enregistrer cette valeur ?';
  }

  @override
  String get reminderTest => 'Envoyer une notification de test';

  @override
  String get reminderTestBody => 'Les notifications sont activées.';

  @override
  String get reminderQuiet => 'Heures silencieuses';

  @override
  String get reminderQuietHint =>
      'Suspend les rappels pendant ces heures. Le minuteur de repos reste actif.';

  @override
  String get reminderQuietConflict => 'Pendant les heures silencieuses';

  @override
  String get reminderFrom => 'De';

  @override
  String get reminderUntil => 'À';

  @override
  String get reminderSpacing => 'Intervalle minimum';

  @override
  String reminderMinutes(int count) {
    return '$count min';
  }

  @override
  String get reminderWindowError => 'Vérifiez les heures de début et de fin.';

  @override
  String get reminderWater => 'Rappels d’hydratation';

  @override
  String get reminderWaterHint =>
      'Uniquement s’il manque au moins un verre pour atteindre l’objectif à cette heure.';

  @override
  String get reminderWaterBody => 'Un verre d’eau ?';

  @override
  String get reminderFood => 'Rappel du soir';

  @override
  String get reminderFoodHint => 'Seulement les jours sans repas enregistré.';

  @override
  String get reminderFoodBody => 'Envie de noter tes repas du jour ?';

  @override
  String get reminderWeight => 'Pesée du matin';

  @override
  String get reminderWeightHint => 'Seulement si le poids du jour manque.';

  @override
  String get reminderWeightBody => 'Envie de noter ton poids ?';

  @override
  String get reminderProtein => 'Bilan des protéines le soir';

  @override
  String get reminderProteinHint =>
      'Seulement si tu as enregistré des aliments et es encore loin de ton objectif de protéines.';

  @override
  String get reminderProteinBody => 'Vérifie ton total de protéines du jour.';

  @override
  String get drinkSparkling => 'Gazeuse';

  @override
  String get drinkTea => 'Thé';

  @override
  String get drinkCoffee => 'Café';

  @override
  String get drinkSoda => 'Soda';

  @override
  String get drinkZero => 'Zéro';

  @override
  String get drinkJuice => 'Jus';

  @override
  String get drinkEnergy => 'Énergie';

  @override
  String get drinkBeer => 'Bière';

  @override
  String get drinkWine => 'Vin';

  @override
  String get drinkSpirits => 'Alcool fort';

  @override
  String get drinkCustom => 'Autre';

  @override
  String get drinkAlcohol => 'Alcool';

  @override
  String get drinkEstimate => 'Valeurs estimées';

  @override
  String drinkLogAmount(String amount) {
    return 'Ajouter $amount';
  }

  @override
  String get drinkEdit => 'Modifier la boisson';

  @override
  String drinkInvalidVolume(String amount) {
    return 'Saisis une quantité de $amount maximum.';
  }

  @override
  String get aiFailureServerOverloadedTitle =>
      'Fournisseur d’IA temporairement saturé';

  @override
  String get aiFailureServerOverloadedBody =>
      'Le fournisseur d’IA est momentanément surchargé ou indisponible. Patiente un instant et réessaie, ou choisis un autre modèle.';

  @override
  String get aiFailureProviderUnsupportedImage =>
      'Le fournisseur d’IA sélectionné ne prend pas en charge l’analyse de photos. Décris le repas par texte ou choisis un autre fournisseur.';

  @override
  String get developerInternalDeviceTitle => 'Appareil de test interne';

  @override
  String get developerInternalDeviceSubtitle =>
      'Marque tous les événements de télémétrie de cet appareil comme internes afin de les filtrer dans les analyses.';

  @override
  String get feedbackReportDirectAlreadySent => 'Rapport envoyé';

  @override
  String get statisticsStrengthTitle => 'Force';

  @override
  String get bigThreeActual => 'Soulevé';

  @override
  String get bigThreeSquat => 'Squat';

  @override
  String get bigThreeBench => 'Développé couché';

  @override
  String get bigThreeDeadlift => 'Soulevé de terre';

  @override
  String get bigThreePair => 'Poids par main (×2)';

  @override
  String get bigThreeInvalid =>
      'Choisis un autre exercice avec charge et répétitions.';

  @override
  String get bigThreeInfo =>
      'Tes meilleures séries de travail toutes séances confondues. Le e1RM estime ton maximum sur 1 à 12 répétitions avec Brzycki. Le DOTS utilise le dernier poids corporel connu à chaque date. Le graphique de chaque exercice affiche la meilleure série de chaque jour d’entraînement.';

  @override
  String get bigThreeMissing =>
      'Le DOTS nécessite les trois mouvements, ton poids et la mention homme ou femme dans ton profil.';

  @override
  String get bigThreeSelection => 'Sélection personnalisée';

  @override
  String get bigThreeCustom =>
      'Sélection personnalisée · Compare uniquement les mêmes exercices.';

  @override
  String get bigThreeBest => 'Record';

  @override
  String get anyChartTitle => 'Any-Chart';

  @override
  String get anyChartCategoryExplore => 'Explorer';

  @override
  String get anyChartEmptyStateHint =>
      'Enregistrez des données pour les métriques sélectionnées afin de les comparer ici.';

  @override
  String get anyChartAddSecondMetric => 'Ajouter une 2e métrique';

  @override
  String get anyChartRemoveSecondMetric => 'Une seule métrique';

  @override
  String get anyChartSwapMetrics => 'Inverser les métriques';

  @override
  String get anyChartPrimaryMetric => 'Métrique 1';

  @override
  String get anyChartSecondaryMetric => 'Métrique 2';

  @override
  String get anyChartSelectMetricTitle => 'Choisir une métrique';

  @override
  String get anyChartSearchMetricsHint => 'Rechercher une métrique...';

  @override
  String get anyChartCategoryAll => 'Toutes';

  @override
  String get anyChartCategorySleep => 'Sommeil';

  @override
  String get anyChartCategoryPulse => 'Pouls & VFC';

  @override
  String get anyChartCategoryNutrition => 'Nutrition';

  @override
  String get anyChartCategoryBody => 'Corps';

  @override
  String get anyChartCategoryActivity => 'Activité';

  @override
  String get anyChartCategoryTraining => 'Entraînement';

  @override
  String get anyChartCategoryWellbeing => 'Bien-être';

  @override
  String get anyChartCategorySupplements => 'Compléments';

  @override
  String get anyChartCategoryMicronutrients => 'Micronutriments';

  @override
  String get anyChartOnlyWithData => 'Avec données uniquement';

  @override
  String get anyChartNoMatchingMetrics => 'Aucune métrique correspondante.';

  @override
  String get anyChartProfilesTitle => 'Profils';

  @override
  String anyChartProfileDefaultName(int number) {
    return 'Profil $number';
  }

  @override
  String get anyChartPresetRecovery => 'Récupération';

  @override
  String get anyChartPresetBodyNutrition => 'Corps & Nutrition';

  @override
  String get anyChartPresetActivitySleep => 'Activité & Sommeil';

  @override
  String get anyChartNewProfile => 'Nouveau profil';

  @override
  String get anyChartRenameProfile => 'Renommer le profil';

  @override
  String get anyChartDeleteProfile => 'Supprimer le profil';

  @override
  String get anyChartProfileNameHint => 'Nom du profil';

  @override
  String get anyChartResetProfiles => 'Réinitialiser les profils par défaut';

  @override
  String get anyChartOptionsTitle => 'Options du graphique';

  @override
  String get anyChartTimeline => 'Évolution';

  @override
  String get anyChartAreaHint => 'Aire colore la zone sous la courbe.';

  @override
  String get anyChartModeLabel => 'Type de graphique';

  @override
  String get anyChartModeAuto => 'Auto';

  @override
  String get anyChartModeLine => 'Ligne';

  @override
  String get anyChartModeBar => 'Barres';

  @override
  String get anyChartModeScatter => 'Corrélation';

  @override
  String get anyChartSeriesStyleLabel => 'Style par métrique';

  @override
  String get anyChartStyleArea => 'Aire';

  @override
  String get anyChartSmoothingTitle => 'Lisser la tendance';

  @override
  String get anyChartSmoothingSubtitle =>
      'Moyenne mobile sur 7 jours ou tendance EWMA';

  @override
  String get anyChartShowPointsTitle => 'Afficher les points';

  @override
  String get anyChartLagTitle => 'Décalage de la 2e métrique';

  @override
  String anyChartLagSubtitle(String offset) {
    return 'Compare le jour J de la métrique 1 avec le jour J$offset de la métrique 2';
  }

  @override
  String anyChartLagChip(String offset) {
    return 'Décalage ${offset}j';
  }

  @override
  String get anyChartSmoothedChip => 'Lissé';

  @override
  String get anyChartCorrelationSection => 'Corrélation';

  @override
  String get anyChartSummarySection => 'Résumé';

  @override
  String anyChartOverlapDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours en commun',
      one: '1 jour en commun',
    );
    return '$_temp0';
  }

  @override
  String get anyChartCorrelationInsufficient =>
      'Au moins 7 jours en commun sont nécessaires pour évaluer une corrélation.';

  @override
  String get anyChartCorrelationStrongPositive => 'Forte corrélation positive';

  @override
  String get anyChartCorrelationModeratePositive =>
      'Corrélation positive modérée';

  @override
  String get anyChartCorrelationWeakPositive => 'Légère corrélation positive';

  @override
  String get anyChartCorrelationNeutral => 'Aucune corrélation claire';

  @override
  String get anyChartCorrelationWeakNegative => 'Légère corrélation négative';

  @override
  String get anyChartCorrelationModerateNegative =>
      'Corrélation négative modérée';

  @override
  String get anyChartCorrelationStrongNegative => 'Forte corrélation négative';

  @override
  String anyChartSplitInsight(
    String threshold,
    String metricA,
    String metricB,
    String highValue,
    String lowValue,
  ) {
    return 'Quand $metricA atteignait au moins $threshold, la moyenne de $metricB était de $highValue, contre $lowValue sous ce seuil.';
  }

  @override
  String anyChartIncompleteDaysExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de nutrition incomplets exclus',
      one: '1 jour de nutrition incomplet exclu',
    );
    return '$_temp0';
  }

  @override
  String get anyChartAvgLabel => 'Moyenne';

  @override
  String get anyChartLatestLabel => 'Dernier';

  @override
  String get anyChartRangeLabel => 'Min – Max';

  @override
  String get anyChartTrackedDaysLabel => 'Jours enregistrés';

  @override
  String get anyChartScatterNeedsTwoMetrics =>
      'Sélectionnez une deuxième métrique pour voir le nuage de corrélation.';

  @override
  String get anyChartScatterInsufficientPoints =>
      'Au moins 2 jours en commun sont nécessaires pour le nuage de points.';

  @override
  String get anyChartMetricSleepScore => 'Score de sommeil';

  @override
  String get anyChartMetricSleepDuration => 'Durée de sommeil';

  @override
  String get anyChartMetricSleepEfficiency => 'Efficacité du sommeil';

  @override
  String get anyChartMetricSleepRegularity => 'Régularité du sommeil';

  @override
  String get anyChartMetricSleepDeep => 'Sommeil profond';

  @override
  String get anyChartMetricSleepRem => 'Sommeil paradoxal (REM)';

  @override
  String get anyChartMetricSleepLight => 'Sommeil léger';

  @override
  String get anyChartMetricSleepAwake => 'Temps éveillé';

  @override
  String get anyChartMetricSleepInterruptions => 'Interruptions du sommeil';

  @override
  String get anyChartMetricSleepRestingHr => 'Pouls au repos (sommeil)';

  @override
  String get anyChartMetricPulseResting => 'Pouls au repos';

  @override
  String get anyChartMetricPulseAvg => 'Pouls moyen';

  @override
  String get anyChartMetricPulseMin => 'Pouls minimal';

  @override
  String get anyChartMetricPulseMax => 'Pouls maximal';

  @override
  String get anyChartMetricPulseHrv => 'VFC (SDNN)';

  @override
  String get anyChartMetricCalories => 'Calories';

  @override
  String get anyChartMetricProtein => 'Protéines';

  @override
  String get anyChartMetricCarbs => 'Glucides';

  @override
  String get anyChartMetricFat => 'Lipides';

  @override
  String get anyChartMetricWater => 'Hydratation';

  @override
  String get anyChartMetricCaffeine => 'Caféine';

  @override
  String get anyChartMetricSugar => 'Sucre';

  @override
  String get anyChartMetricFiber => 'Fibres';

  @override
  String get anyChartMetricSalt => 'Sel';

  @override
  String get anyChartMetricCalorieDelta => 'Calories vs objectif';

  @override
  String get anyChartMetricWeight => 'Poids corporel';

  @override
  String get anyChartMetricWeightTrend => 'Tendance du poids';

  @override
  String get anyChartMetricBodyFat => 'Masse grasse';

  @override
  String get anyChartMetricSteps => 'Pas';

  @override
  String get anyChartMetricCardioDuration => 'Durée de cardio';

  @override
  String get anyChartMetricCardioDistance => 'Distance de cardio';

  @override
  String get anyChartMetricCardioCalories => 'Calories de cardio';

  @override
  String get anyChartMetricTrainingVolume => 'Volume d\'entraînement';

  @override
  String get anyChartMetricTrainingSets => 'Séries effectuées';

  @override
  String get anyChartMetricTrainingReps => 'Répétitions totales';

  @override
  String get anyChartMetricTrainingDuration => 'Durée de séance';

  @override
  String get anyChartMetricTrainingWorkouts => 'Séances';

  @override
  String get anyChartMetricTrainingRpe => 'RPE moyen';

  @override
  String get anyChartMetricTrainingRir => 'RIR moyen';

  @override
  String get anyChartMetricTrainingMaxE1rm => 'e1RM maximal du jour';

  @override
  String get anyChartMetricWellbeingEnergy => 'Niveau d\'énergie';

  @override
  String get anyChartMetricWellbeingSleep => 'Repos ressenti';

  @override
  String get anyChartMetricWellbeingHunger => 'Faim';

  @override
  String get anyChartMetricWellbeingSatiety => 'Satiété';

  @override
  String get anyChartMetricWellbeingComplaints => 'Symptômes';

  @override
  String get anyChartMetricWellbeingSeverity => 'Intensité des symptômes';

  @override
  String get anyChartMetricWellbeingBowel => 'Selles';

  @override
  String get anyChartMetricSupplementsLogs => 'Prises de compléments';

  @override
  String get surveyTitle => 'Ton avis';

  @override
  String get surveyInvite => 'Que souhaites-tu pour la suite ?';

  @override
  String get surveyLetter =>
      'Merci d’utiliser Train Libre ! Qu’est-ce qui t’aide au quotidien et que te manque-t-il ? Je lis chaque réponse et je m’en inspire pour choisir les prochaines améliorations.';

  @override
  String get surveyTime => 'Environ 2 minutes';

  @override
  String get surveyStart => 'Donner mon avis';

  @override
  String get surveyLater => 'Plus tard';

  @override
  String get surveyNo => 'Non merci';

  @override
  String get surveyUses => 'Pourquoi utilises-tu Train Libre ?';

  @override
  String get surveyMultiple => 'Plusieurs réponses possibles.';

  @override
  String get surveyPrimary => 'Quel est ton usage principal ?';

  @override
  String get surveyUseOptions =>
      'Entraînement · Nutrition · Perte de poids · Prise de muscle · Force · Statistiques · Sommeil et récupération · Santé · Compléments · Assistant IA · Planification · Habitudes · Autre';

  @override
  String get surveyLayout => 'Que veux-tu mettre en avant ?';

  @override
  String get surveyLayoutHint =>
      'Demain, à l’ouverture de Train Libre, que voudrais-tu voir ?';

  @override
  String get surveyLayoutOptions =>
      'Entraînement seul · Nutrition seule · Tout ensemble · À la carte';

  @override
  String get surveyLayoutDetail =>
      'Séances, plans et force · Repas, nutriments et objectifs · Entraînement et nutrition côte à côte · Je choisis les rubriques visibles';

  @override
  String get surveyPriorities => 'Que dois-je développer ensuite ?';

  @override
  String get surveyRankHint =>
      'Classe autant de choix que tu veux. Touche le numéro pour remonter un choix ou la ligne pour le retirer.';

  @override
  String get surveyFeatures =>
      'Montre connectée · Exercices animés · Amis et communauté · Plans publics · Plus de statistiques · Comparaison de force · Interface personnalisée · Appli tablette · Planification des repas · IA sans clé API · Synchronisation et sauvegardes privées · Séries et succès · Raccourcis et automatisation · Améliorer les fonctions actuelles';

  @override
  String get surveyWatch => 'Utiliserais-tu Train Libre au poignet ?';

  @override
  String get surveyWatchOptions =>
      'Apple Watch · Wear OS · Garmin · Autre montre · Peut-être plus tard · Non';

  @override
  String get surveyWatchActions => 'Que ferais-tu avec ta montre ?';

  @override
  String get surveyWatchTasks =>
      'Valider les séries · Modifier charge et répétitions · Chronométrer les pauses · Voir le rythme cardiaque · M’entraîner sans téléphone · Noter repas et eau';

  @override
  String get surveySocial => 'Quelle place pour la communauté ?';

  @override
  String get surveySocialItems =>
      'Suivre des amis · Partager mes progrès · Découvrir des programmes · Découvrir des personnes';

  @override
  String get surveyImportance => 'Aucune · Faible · Importante · Essentielle';

  @override
  String get surveyPublish => 'Partagerais-tu tes programmes ?';

  @override
  String get surveyPublishing =>
      'En public · Avec mes amis · Peut-être · Je préfère consulter · Pas intéressé';

  @override
  String get surveyAi => 'Comment aimerais-tu utiliser l’IA ?';

  @override
  String get surveyAiHint =>
      'Une IA intégrée sans clé personnelle me coûterait de l’argent. Seule cette option serait payante. Les fonctions de base resteraient gratuites.';

  @override
  String get surveyAiOptions =>
      'Garder ma clé API · Payer pour une IA intégrée · Seulement si gratuite · IA locale de préférence · Je n’utilise pas d’IA · Configuration difficile';

  @override
  String get surveyPrice => 'Quel tarif mensuel te paraît juste ?';

  @override
  String get surveyPrices => 'Jusqu’à 2 € · 3–5 € · 6–8 € · 9 € ou plus';

  @override
  String get surveyStyle => 'Quel style préfères-tu ?';

  @override
  String get surveyStats => 'Quantité de statistiques';

  @override
  String get surveyStatsOptions => 'Moins · Comme ça · Plus';

  @override
  String get surveyDesign => 'Présentation';

  @override
  String get surveyDesignOptions =>
      'Sobre et axée sur les données · Personnelle et motivante · Ludique et animée · Personnalisable';

  @override
  String get surveyMotivation => 'Qu’est-ce qui te motiverait ?';

  @override
  String get surveyRewards =>
      'Séries · Badges · Bilans hebdomadaires · Bilan annuel · Couleurs et thèmes · Ne rien changer';

  @override
  String get surveyRating => 'Que penses-tu de Train Libre ?';

  @override
  String get surveyLow => 'Pas satisfait';

  @override
  String get surveyHigh => 'Très satisfait';

  @override
  String get surveyWrite => 'Si tu pouvais changer une chose, ce serait quoi ?';

  @override
  String get surveyHint => 'Que manque-t-il ? Que garder ?';

  @override
  String get surveyPrivate =>
      'Évite toute information personnelle ou médicale.';

  @override
  String get surveyOnce =>
      'Seules tes réponses sont envoyées à PostHog UE avec un identifiant aléatoire à usage unique. Aucun profil, historique d’entraînement ou identifiant d’appareil. L’analyse d’utilisation reste désactivée.';

  @override
  String get surveySend => 'Envoyer mon avis';

  @override
  String get surveySendOnce => 'Envoyer une seule fois';

  @override
  String get surveyDecline => 'Ne pas envoyer';

  @override
  String get surveySure => 'Tu confirmes ?';

  @override
  String get surveyHelp => 'Ton avis m’aiderait beaucoup.';

  @override
  String get surveyOnceShort =>
      'Un seul envoi à PostHog UE. L’analyse reste désactivée.';

  @override
  String get surveySendInstead => 'Non, envoyer mon avis';

  @override
  String get surveyDiscard => 'Supprimer tes réponses ?';

  @override
  String get surveyConfirm =>
      'Tes réponses sont envoyées avec un identifiant unique sans profil ni historique d’entraînement. Ton réglage d’analyse reste inchangé.';

  @override
  String get surveyStay => 'Oui, supprimer';

  @override
  String get surveyReassure => 'Continuer à modifier';

  @override
  String get surveyThanks => 'Merci pour ton aide !';

  @override
  String get surveySent =>
      'J’ai bien reçu ton avis. Je le lirai personnellement pour préparer la suite de Train Libre.';

  @override
  String get surveyError =>
      'Envoi non confirmé. Tes réponses sont toujours ici. Réessaie.';

  @override
  String get surveyOptional => 'Toutes les questions sont facultatives.';

  @override
  String get surveySkip => 'Passer';

  @override
  String get surveyEmpty =>
      'Choisis une réponse ou écris un commentaire avant l’envoi.';
}
