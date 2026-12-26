// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String goalDistanceToTarget(String distance, String target) {
    return '目標 $target まであと $distance';
  }

  @override
  String get goalTrendLegend => '体重の推移';

  @override
  String get goalTargetLegend => '目標ライン';

  @override
  String get goalNewAction => '新しい目標';

  @override
  String get goalPrevious => '過去の目標';

  @override
  String get suppRemovedItems => '削除したサプリメント';

  @override
  String get suppRemove => 'マイサプリメントから削除';

  @override
  String get suppRemoved => 'マイサプリメントから削除しました';

  @override
  String get suppRestore => 'もう一度追加';

  @override
  String get suppNotListedNote => 'リストに記載がなくても、使用が認められているとは限りません。';

  @override
  String get suppInformation => '情報';

  @override
  String get suppFuture => '今後';

  @override
  String get suppExpired => '期限切れ';

  @override
  String get suppCurrent => '現在';

  @override
  String get suppExplorerTitle => 'サプリメントを追加';

  @override
  String get suppSearch => 'サプリメントを検索';

  @override
  String get suppFilters => 'フィルター';

  @override
  String get suppCategory => 'カテゴリー';

  @override
  String get suppAll => 'すべて';

  @override
  String get suppMyFilter => 'マイサプリメント';

  @override
  String get suppAdded => '追加済み';

  @override
  String get suppNotAdded => '未追加';

  @override
  String get suppAuthority => '競技団体';

  @override
  String get suppSportStatus => 'スポーツでの使用可否';

  @override
  String get suppUnknown => '不明';

  @override
  String get suppApply => '適用';

  @override
  String get suppReset => 'リセット';

  @override
  String get suppCreateCustom => '独自のサプリメントを作成';

  @override
  String get suppMySupplement => 'マイサプリメント';

  @override
  String get suppAddMine => '追加';

  @override
  String get suppAbout => '概要';

  @override
  String get suppEffects => '効果と科学的根拠';

  @override
  String get suppMedicalUse => '医療用途';

  @override
  String get suppAmounts => '研究で用いられた量';

  @override
  String get suppSafety => '安全性';

  @override
  String get suppEvidence => '根拠の質と出典';

  @override
  String get suppLegal => '競技規則と法的な扱い';

  @override
  String get suppRelated => '関連物質';

  @override
  String get suppEvidenceCertainty => '根拠の確実性';

  @override
  String get suppPopulation => '研究対象者';

  @override
  String get suppLastReviewed => '最終レビュー日';

  @override
  String get suppSourceList => '出典';

  @override
  String get suppOpenSource => '出典を開く';

  @override
  String get suppReviewAi => 'AIが生成・人による確認は未実施';

  @override
  String get suppNoMedicalAdvice => '情報提供のみを目的としています。医学的な助言ではありません。';

  @override
  String get suppLinkExisting => '既存のサプリメントにリンク';

  @override
  String get suppAlreadyLinked => 'このカタログ項目はすでにリンクされています。';

  @override
  String get suppNoCandidates => 'リンクできるサプリメントがありません。';

  @override
  String get suppLinked => 'サプリメントをリンクしました。';

  @override
  String get suppLinkError => 'サプリメントをリンクできませんでした。';

  @override
  String get suppNoResults => '検索結果がありません';

  @override
  String get suppCatalogError => 'カタログを開けませんでした。';

  @override
  String get suppNoValue => '未設定';

  @override
  String get suppOn => 'オン';

  @override
  String get suppOff => 'オフ';

  @override
  String get suppLastChecked => '最終確認日';

  @override
  String get suppEffective => '発効日';

  @override
  String get suppConditions => '条件';

  @override
  String get suppContentLanguage => 'コンテンツの言語';

  @override
  String get suppAllSources => 'すべての出典';

  @override
  String get suppSourceUnavailable => '出典の詳細を確認できません';

  @override
  String get suppOther => 'その他の情報';

  @override
  String get suppFormulations => '関連物質';

  @override
  String get suppAddedAction => 'サプリメントを追加しました';

  @override
  String get settingsWorkoutDisplay => 'ワークアウト表示';

  @override
  String get settingsShowWorkoutE1rm => '推定1回最大重量を表示';

  @override
  String get settingsShowWorkoutE1rmSubtitle => 'セットごとの推定1回最大重量とセッション比較を表示します。';

  @override
  String get selectDateTitle => '日付を選択';

  @override
  String get selectTimeTitle => '時間を選択';

  @override
  String get selectDateTimeTitle => '日付と時刻を選択';

  @override
  String get mealDetailChangeDateTime => '日付と時刻を変更';

  @override
  String mealMovedToDate(String date) {
    return '食事を$dateに移動しました';
  }

  @override
  String get removeTimer => 'タイマーを削除';

  @override
  String get connectSuperset => 'スーパーセットとして連結';

  @override
  String get disconnectSuperset => 'スーパーセットを解除';

  @override
  String get connectSupersetShort => 'スーパーセット';

  @override
  String get disconnectSupersetShort => '連結解除';

  @override
  String get noTimerLabel => 'タイマーなし';

  @override
  String get appTitle => 'Train Libre';

  @override
  String get bannerText => '推奨事項 / 現在のトレーニング';

  @override
  String get calories => 'カロリー';

  @override
  String get water => '水分';

  @override
  String get protein => 'タンパク質';

  @override
  String get carbs => '炭水化物';

  @override
  String get fat => '脂質';

  @override
  String get steps => '歩数';

  @override
  String get daily => '毎日';

  @override
  String get nowLabel => 'Now';

  @override
  String get today => '今日';

  @override
  String get workoutSection => 'ワークアウトセクション - まだ実装されていません';

  @override
  String get addMenuTitle => '何を追加したいですか?';

  @override
  String get addFoodOption => '食べ物を追加する';

  @override
  String get addLiquidOption => '液体を追加します';

  @override
  String get searchHintText => '検索...';

  @override
  String get mealtypeBreakfast => '朝食';

  @override
  String get mealtypeLunch => 'ランチ';

  @override
  String get mealtypeDinner => '夕食';

  @override
  String get mealtypeSnack => 'スナック';

  @override
  String get waterHeader => '水と飲み物';

  @override
  String get openFoodFactsSource => 'オープンな食品事実から得たデータ';

  @override
  String get tabRecent => '関連度';

  @override
  String get tabSearch => '検索';

  @override
  String get tabFavorites => 'お気に入り';

  @override
  String get fabCreateOwnFood => 'カスタムフード';

  @override
  String get recentEmptyState => '日記に基づいた食品がここに表示されます。';

  @override
  String get favoritesEmptyState =>
      'まだお気に入りがありません。\n食べ物にハートのアイコンを付けると、ここに表示されます。';

  @override
  String get searchInitialHint => '検索語を入力してください。';

  @override
  String get searchNoResults => '結果が見つかりませんでした。';

  @override
  String get createFoodScreenTitle => 'カスタムフードの作成';

  @override
  String get formFieldName => '食べ物の名前';

  @override
  String get formFieldBrand => 'ブランド (オプション)';

  @override
  String get formSectionMainNutrients => '主な栄養成分（100gあたり）';

  @override
  String get formFieldCalories => 'カロリー(kcal)';

  @override
  String get formFieldProtein => 'たんぱく質(g)';

  @override
  String get formFieldCarbs => '炭水化物(g)';

  @override
  String get formFieldFat => '脂肪(g)';

  @override
  String get formSectionOptionalNutrients => '追加の栄養素（オプション、100gあたり）';

  @override
  String get formFieldSugar => 'うち糖質(g)';

  @override
  String get formFieldFiber => '食物繊維(g)';

  @override
  String get formFieldKj => 'キロジュール (kJ)';

  @override
  String get formFieldSalt => '食塩(g)';

  @override
  String get formFieldSodium => 'ナトリウム(mg)';

  @override
  String get formFieldCalcium => 'カルシウム(mg)';

  @override
  String get buttonSave => '保存';

  @override
  String get validatorPleaseEnterName => '名前を入力してください。';

  @override
  String get validatorPleaseEnterNumber => '有効な番号を入力してください。';

  @override
  String snackbarSaveSuccess(String foodName) {
    return '$foodName は正常に保存されました。';
  }

  @override
  String get foodDetailSegmentPortion => '部分';

  @override
  String get foodDetailSegment100g => '100g';

  @override
  String get foodDetailEnergyGroup => 'エネルギー';

  @override
  String get foodDetailMacronutrientsGroup => '主要栄養素';

  @override
  String get foodDetailOtherNutrientsGroup => 'その他の栄養素';

  @override
  String get sugar => '砂糖';

  @override
  String get fiber => 'ファイバ';

  @override
  String get salt => '塩';

  @override
  String get caffeine => 'カフェイン';

  @override
  String get nutritionScreenTitle => '栄養分析';

  @override
  String get entriesForDateRangeLabel => 'のエントリー';

  @override
  String get noEntriesForPeriod => 'この期間にはまだエントリーがありません。';

  @override
  String get waterEntryTitle => '水';

  @override
  String get profileScreenTitle => 'プロフィール';

  @override
  String get profileDailyGoals => '毎日の目標';

  @override
  String get profileDailyGoalsCL => '毎日の目標';

  @override
  String get snackbarGoalsSaved => '目標は正常に保存されました!';

  @override
  String get measurementsScreenTitle => '測定';

  @override
  String get measurementsEmptyState => 'まだ測定値は記録されていません。\n「+」ボタンから始めます。';

  @override
  String get addMeasurementDialogTitle => '新しい測定値を追加';

  @override
  String get formFieldMeasurementType => '測定の種類';

  @override
  String formFieldMeasurementValue(Object unit) {
    return '値 ($unit)';
  }

  @override
  String get validatorPleaseEnterValue => '値を入力してください';

  @override
  String get measurementWeight => '体重';

  @override
  String get measurementFatPercent => '体脂肪';

  @override
  String get measurementNeck => 'ネック';

  @override
  String get measurementShoulder => 'ショルダー';

  @override
  String get measurementChest => '胸';

  @override
  String get measurementLeftBicep => '左上腕二頭筋';

  @override
  String get measurementRightBicep => '右上腕二頭筋';

  @override
  String get measurementLeftForearm => '左前腕';

  @override
  String get measurementRightForearm => '右前腕';

  @override
  String get measurementAbdomen => '腹部';

  @override
  String get measurementWaist => 'ウエスト';

  @override
  String get measurementHips => 'ヒップ';

  @override
  String get measurementLeftThigh => '左太もも';

  @override
  String get measurementRightThigh => '右太もも';

  @override
  String get measurementLeftCalf => '左ふくらはぎ';

  @override
  String get measurementRightCalf => '右ふくらはぎ';

  @override
  String get drawerMenuTitle => 'トレインリブレメニュー';

  @override
  String get drawerDashboard => 'ダッシュボード';

  @override
  String get drawerDataManagement => 'データのバックアップ';

  @override
  String get drawerMeasurements => '測定';

  @override
  String get dataManagementTitle => 'データのバックアップ';

  @override
  String get exportCardTitle => 'データのエクスポート';

  @override
  String get exportCardDescription =>
      'すべての日記エントリ、お気に入り、カスタム食品を 1 つのバックアップ ファイルに保存します。';

  @override
  String get exportCardButton => 'バックアップの作成';

  @override
  String get importCardTitle => 'データのインポート';

  @override
  String get importCardDescription =>
      '以前に作成したバックアップ ファイルからデータを復元します。警告: 現在アプリに保存されているデータはすべて上書きされます。';

  @override
  String get importCardButton => 'バックアップを復元する';

  @override
  String get recommendationDefault => '初めての食事の記録をしましょう！';

  @override
  String recommendationOverTarget(Object count, Object difference) {
    return '過去 $count 日間: +$difference kcal が目標を上回りました';
  }

  @override
  String recommendationUnderTarget(Object count, Object difference) {
    return '過去 $count 日間: $difference kcal が目標を下回りました';
  }

  @override
  String recommendationOnTarget(Object count) {
    return '過去 $count 日間: 目標を達成しました ✅';
  }

  @override
  String get recommendationFirstEntry => '完了しました。最初のエントリが記録されました。';

  @override
  String get dialogConfirmTitle => '確認が必要です';

  @override
  String get dialogConfirmImportContent =>
      '本当にこのバックアップからデータを復元しますか?\n\n警告: 現在のエントリ、お気に入り、カスタム フードはすべて完全に削除され、置き換えられます。';

  @override
  String get dialogButtonCancel => 'キャンセル';

  @override
  String get dialogButtonOverwrite => 'はい、すべて上書きします';

  @override
  String get snackbarNoFileSelected => 'ファイルが選択されていません。';

  @override
  String get snackbarImportSuccessTitle => 'インポートが成功しました。';

  @override
  String get snackbarImportSuccessContent =>
      'データが復元されました。正しく表示するためにアプリを再起動することをお勧めします。';

  @override
  String get snackbarButtonOK => 'わかりました';

  @override
  String get snackbarImportError => 'データのインポート中にエラーが発生しました。';

  @override
  String get snackbarExportSuccess =>
      'バックアップ ファイルがシステムに渡されました。保存する場所を選択してください。';

  @override
  String get snackbarExportFailed => 'エクスポートがキャンセルされたか失敗しました。';

  @override
  String get profileUserHeight => '身長(cm)';

  @override
  String get workoutRoutinesTitle => 'ルーチン';

  @override
  String get workoutHistoryTitle => 'トレーニング履歴';

  @override
  String get workoutHistoryButton => '歴史';

  @override
  String get emptyRoutinesTitle => 'ルーチンが見つかりません';

  @override
  String get emptyRoutinesSubtitle => '最初のルーチンを作成するか、空のワークアウトを開始します。';

  @override
  String get createFirstRoutineButton => '最初のルーチンを作成する';

  @override
  String get startEmptyWorkoutButton => '無料のトレーニング';

  @override
  String get editRoutineSubtitle => 'タップして編集するか、ワークアウトを開始します。';

  @override
  String get startButton => '始める';

  @override
  String get addRoutineButton => '新しいルーチン';

  @override
  String get freeWorkoutTitle => '無料のトレーニング';

  @override
  String get finishWorkoutButton => '仕上げる';

  @override
  String get addSetButton => 'セットの追加';

  @override
  String get addExerciseToWorkoutButton => 'ワークアウトにエクササイズを追加';

  @override
  String get lastTimeLabel => '前回';

  @override
  String get setLabel => 'セット';

  @override
  String kgLabel(String unit) {
    return 'Weight ($unit)';
  }

  @override
  String get repsLabel => '担当者';

  @override
  String cardioDistanceLabel(String unit) {
    return '距離 ($unit)';
  }

  @override
  String get cardioTimeLabel => '時間';

  @override
  String get cardioIntensityLabel => 'インテンス。';

  @override
  String get cardioIntensityShortLabel => '内部。';

  @override
  String get restTimerLabel => '休む';

  @override
  String get pauseTimerLabel => '休憩タイマー';

  @override
  String get timerOffLabel => 'オフ';

  @override
  String get skipButton => 'スキップ';

  @override
  String get appInitStarting => 'アプリを起動しています...';

  @override
  String get appInitFailed =>
      'Train Libreを起動できませんでした。保存済みのデータは削除されていません。もう一度お試しください。';

  @override
  String get appInitInitializing => '初期化中...';

  @override
  String get appInitFinalizing => 'ファイナライズ中';

  @override
  String get appInitCheckingBackups => 'バックアップを確認しています...';

  @override
  String get appInitSkipDownload => 'ダウンロードをスキップする';

  @override
  String get appInitSkippingRemoteDownload => 'リモートダウンロードをスキップしています...';

  @override
  String get emptyHistory => 'まだ完了したワークアウトはありません。';

  @override
  String get workoutDetailsTitle => 'トレーニングの詳細';

  @override
  String get workoutHeartRateSectionTitle => '心拍';

  @override
  String get workoutHeartRateAverageLabel => '平均';

  @override
  String get workoutHeartRateMaxLabel => 'マックス';

  @override
  String get workoutHeartRateMinLabel => '分';

  @override
  String get workoutHeartRateQualityReady => '良好なカバレッジ';

  @override
  String get workoutHeartRateQualityLimited => '限られたデータ';

  @override
  String get workoutHeartRateQualityInsufficient => '非常にまばら';

  @override
  String get workoutHeartRateQualityNoData => 'データなし';

  @override
  String get workoutHeartRateNoDataGeneral =>
      'このワークアウト ウィンドウでは心拍数サンプルが見つかりませんでした。';

  @override
  String get workoutHeartRateNoDataPermission =>
      'ワークアウトの HR を表示するには、心拍数の許可が必要です。';

  @override
  String get workoutHeartRateNoDataUnavailable => '現在、このデバイスでは心拍数データを利用できません。';

  @override
  String get workoutHeartRateNoDataWorkoutNotFinished =>
      'ワークアウト終了後に心拍数の概要が表示されます。';

  @override
  String get workoutHeartRateNoDataInvalidWindow =>
      'ワークアウトの時間枠が無効であるため、HR を分析できません。';

  @override
  String get workoutHeartRateNoDataQueryFailed =>
      'このワークアウトの心拍数データを読み取ることができませんでした。';

  @override
  String get workoutHeartRateLimitedChartHint =>
      '信頼できるグラフを作成するには、一貫したサンプルが十分ではありません。';

  @override
  String workoutHeartRateSampleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count サンプル',
      one: '1',
      zero: '',
    );
    return '$_temp0';
  }

  @override
  String get workoutNotFound => 'ワークアウトが見つかりません。';

  @override
  String get totalVolumeLabel => '総量';

  @override
  String get notesLabel => '注意事項';

  @override
  String get workoutImportTitle => '外部ワークアウトのインポート';

  @override
  String get workoutImportDescription =>
      'CSV または Excel エクスポート ファイルからトレーニング履歴をインポートします。';

  @override
  String workoutImportPreviewSummary(int workouts, int sets, int duplicates) {
    return '$workouts 件のワークアウト、$sets セットを読み込みます。既存の $duplicates 件はスキップします。';
  }

  @override
  String get workoutImportHevyInstructions =>
      'Hevy のエクスポートを検出しました。プロフィール > 設定 > Export & Import Data > Export Data > Export Workouts から書き出してください。';

  @override
  String get workoutImportStrongInstructions =>
      'Strong のエクスポートを検出しました。設定から iOS は Export Strong Data、Android は Export Data を選択してください。';

  @override
  String get workoutImportGenericInstructions =>
      'CSV または Excel ファイルを検出しました。インポート前に重量単位を確認してください。';

  @override
  String workoutImportPreviewInvalidRows(int count) {
    return '日付がない、または無効な $count 行をスキップします。';
  }

  @override
  String get onboardingWorkoutImportHint =>
      '別のアプリで記録した履歴は、次のステップまたは後から設定 > データとバックアップでインポートできます。';

  @override
  String get onboardingWorkoutImportTitle => 'ワークアウト履歴を引き継ぎますか？';

  @override
  String get onboardingWorkoutImportDescription =>
      'Hevy、Strong、または CSV ファイルから履歴をインポートできます。追加する前にプレビューを確認できます。';

  @override
  String get onboardingWorkoutImportButton => 'エクスポートファイルを選択';

  @override
  String get onboardingWorkoutImportLater => '後で行う';

  @override
  String get onboardingWorkoutImportPrivacy =>
      'エクスポートはこの端末上で処理されます。仮名化された利用統計が有効な場合、インポートの状態が記録されることがありますが、ワークアウトの詳細は含まれません。';

  @override
  String get workoutImportButton => 'ワークアウトデータのインポート';

  @override
  String workoutImportSuccess(Object count) {
    return '$count 個のワークアウトを正常にインポートしました。';
  }

  @override
  String get workoutImportFailed => 'インポートに失敗しました。ファイルを確認してください。';

  @override
  String get importUnitSelectionTitle => '輸入単位';

  @override
  String get importUnitSelectionDescription => '提供されるファイルのデータはどの単位で表示されますか?';

  @override
  String get unitMetricLabel => 'メートル法(kg)';

  @override
  String get unitImperialLabel => 'インペリアル (ポンド)';

  @override
  String get excelExportButton => 'すべてのデータをエクスポート (.xlsx)';

  @override
  String get exportWorkoutHistory => 'トレーニング履歴';

  @override
  String get exportNutritionDiary => '栄養日記';

  @override
  String get exportMeasurements => '測定';

  @override
  String get startWorkout => 'ワークアウトを開始する';

  @override
  String get addMeasurement => '測定の追加';

  @override
  String get filterToday => '今日';

  @override
  String get filter7Days => '7日間';

  @override
  String get filter30Days => '30日';

  @override
  String get filter30DaysShort => '30日';

  @override
  String get filter90DaysShort => '90日';

  @override
  String get filter180DaysShort => '180日';

  @override
  String get filter1DayShort => '1日';

  @override
  String get filter7DaysShort => '7日';

  @override
  String get filter1MonthShort => '1ヶ月';

  @override
  String get filter3MonthsShort => '3ヶ月';

  @override
  String get filter6MonthsShort => '6ヶ月';

  @override
  String get filter1YearShort => '1年';

  @override
  String get filterMax => '最大';

  @override
  String get filterAll => '全て';

  @override
  String get showLess => '表示を少なくする';

  @override
  String get showMoreDetails => 'さらに詳細を表示';

  @override
  String get deleteConfirmTitle => '削除の確認';

  @override
  String get deleteConfirmContent => '本当にこのエントリを削除してもよろしいですか?';

  @override
  String get cancel => 'キャンセル';

  @override
  String get delete => '削除';

  @override
  String get save => '保存';

  @override
  String get unsavedChangesTitle => '未保存の変更';

  @override
  String get unsavedChangesContent => '未保存の変更があります。出発する前に保存しますか?';

  @override
  String get share => '共有';

  @override
  String get shareWorkout => 'ワークアウトを共有する';

  @override
  String get shareRoutine => 'ルーチンを共有する';

  @override
  String get shareAsImage => '画像として共有';

  @override
  String get shareAsText => 'テキストとして共有する';

  @override
  String get shareWebLink => 'ウェブリンクを共有';

  @override
  String get shareFormattedText => '整形済みテキストで共有';

  @override
  String get sharePortableJson => 'JSON・データとして書き出す';

  @override
  String get shareCopyJson => 'JSONをコピー';

  @override
  String get shareJsonCopied => 'JSONをクリップボードにコピーしました';

  @override
  String get shareJsonFile => 'JSONファイルを共有';

  @override
  String get shareImportFile => '共有JSONファイルを読み込む';

  @override
  String get shareImportSectionTitle => '共有コンテンツを読み込む';

  @override
  String get shareImportSectionDescription =>
      'JSONファイルからルーティン、トレーニングプラン、レシピ、ワークアウトを読み込むか、AIの回答などからJSONテキストを貼り付けます。読み込み前に内容を確認できます。';

  @override
  String get shareImportPasteButton => 'JSONテキストを貼り付け';

  @override
  String get shareImportPasteTitle => 'JSONテキストを読み込む';

  @override
  String get shareImportPasteDescription =>
      'Train LibreのJSON全体をここに貼り付けてください。保存前に内容を確認できます。';

  @override
  String get shareImportPasteHint => 'ここにJSONを貼り付け';

  @override
  String get shareImportReplaceWarning =>
      '現在開いている内容はすべて置き換えられます。完了済みのワークアウトと過去のプラン履歴は保持されます。';

  @override
  String get shareImportAddWarning =>
      'この内容は新しい項目として読み込まれます。既存のルーティン、プラン、レシピ、ワークアウトは変更されません。';

  @override
  String get shareImportPreview => '共有アイテムを読み込む';

  @override
  String get shareImportConfirm => 'Train Libreに読み込む';

  @override
  String get shareImportSuccess => '読み込みが完了しました';

  @override
  String get shareImportInvalid => 'この共有アイテムを読み込めませんでした。';

  @override
  String get shareImportRetry => '再試行';

  @override
  String get sharePlanWeekly => '週間プラン';

  @override
  String get sharePlanSequence => 'トレーニング順序';

  @override
  String get shareRestDay => '休息日';

  @override
  String get shareDay => '日目';

  @override
  String get shareDays => '日間';

  @override
  String get sharePortions => '人数分';

  @override
  String get shareIngredients => '材料';

  @override
  String get shareRestSeconds => '休憩（秒）';

  @override
  String get shareTargetMuscles => '対象の筋肉';

  @override
  String get shareTotal => '合計';

  @override
  String get sharedFromTrainLibre => 'トレイン・リブレから共有';

  @override
  String get sharedWithTrainLibre => 'トレイン・リブレと共用';

  @override
  String get shareImageSummary => 'まとめ';

  @override
  String get shareImageExercises => '演習';

  @override
  String get shareImageMuscleFocus => '筋肉の集中';

  @override
  String get shareImageMinimal => '最小限';

  @override
  String get volume => '音量';

  @override
  String moreExercises(int count) {
    return '+ $count 個以上のエクササイズ';
  }

  @override
  String shareSetNumber(int number) {
    return '$number を設定します';
  }

  @override
  String get repsShort => '担当者';

  @override
  String get shareFailed => '共有に失敗しました';

  @override
  String get workoutShareTitle => 'いい結果';

  @override
  String get routineShareTitle => 'ルーティーン';

  @override
  String get setTypeWarmup => '準備し始める';

  @override
  String get setTypeWork => 'ワークセット';

  @override
  String get setTypeFailure => '失敗';

  @override
  String get setTypeDropset => 'ドロップセット';

  @override
  String get setTypeSuperset => 'スーパーセット';

  @override
  String get setTypeOther => '他の';

  @override
  String get setTypeWarmupSuffix => '準備し始める';

  @override
  String get setTypeFailureSuffix => '失敗';

  @override
  String get setTypeDropsetSuffix => 'ドロップセット';

  @override
  String get setTypeSupersetSuffix => 'スーパーセット';

  @override
  String get setTypeOtherSuffix => '他の';

  @override
  String warmupSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ウォームアップ セット',
      one: '1',
    );
    return '$_temp0';
  }

  @override
  String workSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ワークセット',
      one: '1',
    );
    return '$_temp0';
  }

  @override
  String failureSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 障害セット',
      one: '1 ',
    );
    return '$_temp0';
  }

  @override
  String dropsetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ドロップセット',
      one: '1',
    );
    return '$_temp0';
  }

  @override
  String supersetSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count スーパーセット',
      one: '1 ',
    );
    return '$_temp0';
  }

  @override
  String otherSetCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 他のセット',
      one: '1',
    );
    return '$_temp0';
  }

  @override
  String warmupCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ウォームアップ',
      one: '1 ',
    );
    return '$_temp0';
  }

  @override
  String workCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count の作業',
      one: '1',
    );
    return '$_temp0';
  }

  @override
  String failureCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count の失敗',
      one: '1 ',
    );
    return '$_temp0';
  }

  @override
  String dropsetCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ドロップセット',
      one: '1',
    );
    return '$_temp0';
  }

  @override
  String supersetCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count スーパーセット',
      one: '1 ',
    );
    return '$_temp0';
  }

  @override
  String otherCompactCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count その他',
      one: '1',
    );
    return '$_temp0';
  }

  @override
  String get shareExercisesLabel => '演習';

  @override
  String get shareSetsLabel => 'セット';

  @override
  String get shareSetLabel => 'セット';

  @override
  String get tabBaseFoods => 'ベースフード';

  @override
  String get baseFoodsEmptyState =>
      'このセクションには、果物、野菜などの基本的な食品の厳選されたリストが間もなく追加される予定です。';

  @override
  String get noBrand => 'ノーブランド';

  @override
  String get unknown => '未知';

  @override
  String backupFileSubject(String timestamp) {
    return 'Libre アプリのバックアップを訓練する - $timestamp';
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
  String get exerciseCatalogTitle => 'エクササイズカタログ';

  @override
  String get filterByMuscle => '筋肉グループによるフィルター';

  @override
  String get noExercisesFound => '演習が見つかりません。';

  @override
  String get noDescriptionAvailable => '説明はありません。';

  @override
  String get filterByCategory => 'カテゴリでフィルタリングする';

  @override
  String get edit => '編集';

  @override
  String get repsLabelShort => '担当者';

  @override
  String get titleNewRoutine => '新しいルーチン';

  @override
  String get titleEditRoutine => 'ルーチンの編集';

  @override
  String get editRoutine => 'ルーチンの編集';

  @override
  String get validatorPleaseEnterRoutineName => 'ルーチンの名前を入力してください。';

  @override
  String get snackbarRoutineCreated => 'ルーチンが作成されました。次に、いくつかの演習を追加します。';

  @override
  String get snackbarRoutineSaved => 'ルーチンが保存されました。';

  @override
  String get saveAsRoutineButton => 'ルーチンとして保存';

  @override
  String get saveAsRoutineTitle => 'ルーチンとして保存';

  @override
  String get saveAsRoutinePrompt => '新しいルーチンの名前を入力してください:';

  @override
  String get saveAsRoutineSuccess => 'ルーティンができました！';

  @override
  String get snackbarRoutineSavedAction => 'ビュー';

  @override
  String get formFieldRoutineName => 'ルーチンの名前';

  @override
  String get emptyStateAddFirstExercise => '最初の演習を追加します。';

  @override
  String setCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count セット',
      one: '1',
    );
    return '$_temp0';
  }

  @override
  String get fabAddExercise => 'エクササイズを追加';

  @override
  String get drawerExerciseCatalog => 'エクササイズカタログ';

  @override
  String get lastWorkoutTitle => '最後のトレーニング';

  @override
  String get repeatButton => '繰り返す';

  @override
  String get weightHistoryTitle => '体重履歴';

  @override
  String get hideSummary => '概要を隠す';

  @override
  String get showSummary => '概要を表示';

  @override
  String get exerciseDataAttribution => 'OpenExerciseDB からの運動データ';

  @override
  String get exerciseDataLicense => '運動データのライセンス';

  @override
  String get exerciseDataUpstream => '一部は wger に由来';

  @override
  String get duplicate => '重複';

  @override
  String deleteRoutineConfirmContent(String routineName) {
    return 'ルーチン「$routineName」を完全に削除してもよろしいですか?';
  }

  @override
  String get editPauseTimeTitle => '一時停止時間を編集する';

  @override
  String get pauseInSeconds => '数秒で一時停止します';

  @override
  String get editPauseTime => '編集一時停止';

  @override
  String pauseDuration(int seconds) {
    return '$seconds秒の一時停止';
  }

  @override
  String maxPauseDuration(int seconds) {
    return '最大 $seconds秒まで一時停止します';
  }

  @override
  String get deleteWorkoutConfirmContent => 'このワークアウト ログを完全に削除してもよろしいですか?';

  @override
  String get removeExercise => 'エクササイズを削除する';

  @override
  String get deleteExerciseConfirmTitle => 'エクササイズを削除しますか?';

  @override
  String deleteExerciseConfirmContent(String exerciseName) {
    return 'このルーチンから「$exerciseName」を削除してもよろしいですか?';
  }

  @override
  String get doneButtonLabel => '終わり';

  @override
  String get setRestTimeButton => '休憩時間を設定する';

  @override
  String get deleteExerciseButton => '練習の削除';

  @override
  String get deleteCustomExerciseTitle => 'カスタムエクササイズを削除';

  @override
  String deleteCustomExerciseBody(String name) {
    return '「$name」を完全に削除します。この操作は元に戻せません。';
  }

  @override
  String get deleteCustomExerciseWithLogsWarning =>
      'このエクササイズはトレーニング履歴に記録されています。ログデータは保持されますが、エクササイズへのリンクは削除されます。';

  @override
  String get deleteCustomExerciseWithRoutinesWarning =>
      'このエクササイズは1つ以上のルーティンで使用されています。それらのルーティンから削除されます。';

  @override
  String get deleteCustomExerciseSuccess => 'エクササイズを削除しました。';

  @override
  String get restOverLabel => '一時停止が終わりました';

  @override
  String get workoutRunningLabel => 'トレーニングはアクティブです…';

  @override
  String get continueButton => '続く';

  @override
  String get discardButton => '破棄';

  @override
  String get workoutStatsTitle => '研修（7日間）';

  @override
  String get workoutsLabel => 'トレーニング';

  @override
  String get durationLabel => '間隔';

  @override
  String get clearDuration => '時間をクリア';

  @override
  String get volumeLabel => '音量';

  @override
  String get setsLabel => 'セット';

  @override
  String get muscleSplitLabel => '筋肉の分割';

  @override
  String get snackbar_could_not_open_open_link => 'リンクを開けませんでした';

  @override
  String get chart_no_data_for_period => 'この期間のチャート データはありません';

  @override
  String get amount_in_milliliters => '量';

  @override
  String get amount_in_grams => 'グラム単位の量';

  @override
  String get meal_label => '食事';

  @override
  String get add_to_water_intake => '水分摂取量に加える';

  @override
  String get create_exercise_screen_title => 'カスタム演習の作成';

  @override
  String get exercise_name_label => 'エクササイズ名';

  @override
  String get category_label => 'カテゴリ';

  @override
  String get description_optional_label => '説明 (オプション)';

  @override
  String get primary_muscles_label => '一次筋肉';

  @override
  String get primary_muscles_hint => '例えば胸、上腕三頭筋';

  @override
  String get secondary_muscles_label => '二次筋肉 (オプション)';

  @override
  String get secondary_muscles_hint => '例えば肩';

  @override
  String get fluidNameLabel => '名前';

  @override
  String get sugarPer100mlLabel => '砂糖(g/100ml)';

  @override
  String get set_type_normal => '普通';

  @override
  String get set_type_warmup => '準備し始める';

  @override
  String get set_type_failure => '失敗';

  @override
  String get set_type_dropset => 'ドロップセット';

  @override
  String get set_type_info => '情報と説明';

  @override
  String get set_type_normal_help =>
      '通常のワーキングセットです。ウォームアップ後の最初のセットは、通常は重いメインセットです。漸進に反映されます。';

  @override
  String get set_type_warmup_help => '負荷を徐々に上げてウォームアップします。漸進には反映されません。';

  @override
  String get set_type_failure_help =>
      'きれいな反復をこれ以上できなくなるまで行うワーキングセットです。漸進に反映されます。';

  @override
  String get set_type_dropset_help => 'ワーキングセット直後に負荷を下げて続けます。漸進には反映されません。';

  @override
  String get set_reps_hint => '8-12';

  @override
  String get data_export_button => '輸出';

  @override
  String get data_import_button => '輸入';

  @override
  String get snackbar_button_ok => 'わかりました';

  @override
  String get measurement_session_detail_view => '測定セッションの詳細図';

  @override
  String get unit_grams => 'g';

  @override
  String get unit_kcal => 'kcal';

  @override
  String get delete_profile_picture_button => 'プロフィール写真を削除する';

  @override
  String get attribution_title => '帰属';

  @override
  String get add_liquid_title => '飲み物を記録';

  @override
  String get add_button => '追加';

  @override
  String get discard_button => '破棄';

  @override
  String get continue_workout_button => '続く';

  @override
  String get minimizeWorkoutButton => '最小化';

  @override
  String get soon_available_snackbar => 'この画面は近日公開予定です';

  @override
  String get start_button => '始める';

  @override
  String get today_overview_text => '一目で';

  @override
  String get quick_add_text => 'クイック追加';

  @override
  String get scann_barcode_capslock => 'バーコードをスキャンする';

  @override
  String get protocol_today_capslock => 'プロトコル';

  @override
  String get my_plans_capslock => '私の計画';

  @override
  String get overview_capslock => '概要';

  @override
  String get manage_all_plans => 'すべての計画を管理する';

  @override
  String get workoutSectionStart => '始める';

  @override
  String get workoutSectionMyPlans => '私の計画';

  @override
  String get emptyStateWorkoutRoutinesCallout =>
      'ジムでのワークアウトを体系的に記録するために、最初のルーティンを作成しましょう。';

  @override
  String get workoutSectionHistoryLibrary => '歴史と図書館';

  @override
  String get workoutAllRoutines => 'すべてのルーチン';

  @override
  String get workoutEntryWorkouts => 'トレーニング';

  @override
  String get free_training => '無料のトレーニング';

  @override
  String get my_consistency => '私の一貫性';

  @override
  String get calendar_currently_not_available =>
      'カレンダー ビューは近日中に利用できるようになる予定です。';

  @override
  String get datePickerCalendar => 'カレンダー表示';

  @override
  String get datePickerWheel => 'ホイール表示';

  @override
  String get in_depth_analysis => '徹底した分析';

  @override
  String get body_measurements => '身体測定';

  @override
  String get measurements_description => '体重、体脂肪率、周囲径を分析します。';

  @override
  String get nutrition_description => 'マクロ、カロリー、トレンドを評価します。';

  @override
  String get training_analysis => 'トレーニング分析';

  @override
  String get training_analysis_description => 'ボリューム、強さ、進行状況を追跡します。';

  @override
  String get load_dots => '読み込み中...';

  @override
  String get profile_capslock => 'プロフィール';

  @override
  String get settings_capslock => '設定';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsUpdateFoodDatabase => 'データベースを更新';

  @override
  String get settingsUpdateFoodDatabaseSubtitle =>
      '食品およびエクササイズデータベースの更新を手動で確認します。';

  @override
  String get settingsUpdateFoodDatabaseSuccess => 'データベースが正常に更新されました。';

  @override
  String settingsUpdateFoodDatabaseError(String error) {
    return 'データベースの更新中にエラーが発生しました: $error';
  }

  @override
  String get settingsGuidedTourSectionTitle => 'ガイド付きツアー';

  @override
  String get settingsRestartAppTourTitle => 'アプリツアーを再開する';

  @override
  String get settingsRestartAppTourSubtitle => 'アプリ内の短いウォークスルーを再度実行します。';

  @override
  String get my_goals => '私の目標';

  @override
  String get my_goals_description => 'カロリー、マクロ、水を調整します。';

  @override
  String get backup_and_import => 'データのバックアップとインポート';

  @override
  String get backup_and_import_description => 'データのバックアップ、復元、インポートを作成します。';

  @override
  String get feedbackReportSettingsSectionTitle => 'サポート';

  @override
  String get feedbackReportSettingsEntryTitle => 'フィードバックを送信する';

  @override
  String get feedbackReportSettingsEntrySubtitle =>
      'ローカル診断レポートを作成し、それを共有する方法を選択します。';

  @override
  String get about_and_legal_capslock => '概要と法的事項';

  @override
  String get feedbackReportScreenTitle => 'フィードバックレポート';

  @override
  String get feedbackReportPrivacyTitle => 'プライバシー第一';

  @override
  String get feedbackReportPrivacyBody =>
      'このレポートはデバイス上でローカルに生成されます。何も自動的には送信されません。コピー、保存、共有、または電子メールを選択した場合、プレビューに表示されている内容のみが含まれます。電子メールを送信すると、feedback@schotte.me 宛ての下書きが開かれるため、送信前に確認、編集、またはキャンセルできます。';

  @override
  String get feedbackReportOptionalNoteTitle => 'オプションのメモ';

  @override
  String get feedbackReportOptionalNoteLabel => 'あなたのメモ (オプション)';

  @override
  String get feedbackReportOptionalNoteHint => '何が起こったのか、予想される動作、再現手順を説明します。';

  @override
  String get feedbackReportIncludeSectionTitle => 'レポートに含める';

  @override
  String get feedbackReportIncludeAdaptiveNutrition => '適応栄養診断';

  @override
  String get feedbackReportIncludeBackupRestore => 'バックアップ/復元診断';

  @override
  String get feedbackReportIncludePerformance => 'パフォーマンスログ（フレームタイミング）';

  @override
  String get settingsPerformanceLogTitle => 'パフォーマンスログ';

  @override
  String get settingsPerformanceLogSubtitle => 'どの画面でフレーム落ちが起きているかを表示します';

  @override
  String get performanceLogIntro =>
      'この端末上でリフレッシュレートとフレーム落ちを記録します。バックグラウンドで動作し、ログを共有したときにのみ端末の外に出ます。';

  @override
  String get performanceLogDeviceLabel => '端末';

  @override
  String get performanceLogDisplayLabel => 'ディスプレイ';

  @override
  String get performanceLogFramesLabel => 'フレーム';

  @override
  String get performanceLogJankLabel => 'フレーム落ち';

  @override
  String get performanceLogStallsLabel => '停止';

  @override
  String get performanceLogCopyButton => 'コピー';

  @override
  String get performanceLogShareButton => '共有';

  @override
  String get performanceLogCopiedSnack => 'パフォーマンスログをコピーしました。';

  @override
  String get performanceLogScreensSection => '画面';

  @override
  String get performanceLogEmpty => 'まだフレームは記録されていません。';

  @override
  String get performanceLogStallsSection => '停止（UIスレッドのブロック）';

  @override
  String get performanceLogStartupSection => '起動と復帰';

  @override
  String get performanceLogStartupEmpty => 'まだ起動が計測されていません。';

  @override
  String get performanceLogStartupCold => 'コールドスタート';

  @override
  String get performanceLogStartupResume => 'バックグラウンドからの復帰';

  @override
  String get performanceLogStartupUnattributed => 'フレームワークと初回描画';

  @override
  String get performanceLogSevereLabel => '重度';

  @override
  String get performanceLogPauseTitle => '計測を一時停止';

  @override
  String get performanceLogResetTitle => '計測値をリセット';

  @override
  String get performanceLogResetDialogBody =>
      '記録されたフレーム統計と停止はすべて削除されます。計測はゼロから再開されます。';

  @override
  String get performanceLogResetConfirm => 'リセット';

  @override
  String get performanceLogResetDoneSnack => '計測値をリセットしました。';

  @override
  String get feedbackReportIncludeUserNote => 'ユーザーメモ';

  @override
  String get feedbackReportGeneratePreview => 'プレビューを表示';

  @override
  String get feedbackReportHidePreview => 'プレビューを非表示';

  @override
  String get feedbackReportPreviewTitle => 'プレビュー';

  @override
  String get feedbackReportActionCopy => 'コピー';

  @override
  String get feedbackReportActionSave => '保存';

  @override
  String get feedbackReportActionShare => '共有';

  @override
  String get feedbackReportActionEmail => '電子メール';

  @override
  String get feedbackReportCopied => 'レポートがクリップボードにコピーされました。';

  @override
  String get feedbackReportSavedToTemporaryFile => '一時レポート ファイルに保存されます。';

  @override
  String get feedbackReportShareCompleted => '共有シートが開きました。';

  @override
  String get feedbackReportShareCanceled => '共有がキャンセルされました。';

  @override
  String get feedbackReportEmailOpenFailed => 'メールアプリを開けませんでした。';

  @override
  String get feedbackReportEmailSubject => 'Train Libre フィードバック レポート';

  @override
  String get feedbackReportReportTitle => 'Train Libre フィードバック レポート';

  @override
  String get feedbackReportReportGeneratedAt => '生成された';

  @override
  String get feedbackReportReportAppVersion => 'アプリのバージョン';

  @override
  String get feedbackReportReportBuildNumber => 'ビルド番号';

  @override
  String get feedbackReportReportPlatform => 'プラットフォーム';

  @override
  String get feedbackReportReportOsVersion => 'OSバージョン';

  @override
  String get feedbackReportUnavailable => '利用不可';

  @override
  String get feedbackReportSectionUserNote => 'ユーザーメモ';

  @override
  String get feedbackReportSectionAdaptiveNutrition => '適応栄養診断';

  @override
  String get feedbackReportSectionBackupRestore => 'バックアップ/復元診断';

  @override
  String get attribution_and_license => '帰属とライセンス';

  @override
  String get data_from_off_and_wger => 'Open Food Facts と調査からのデータ。';

  @override
  String get app_version => 'アプリのバージョン';

  @override
  String get all_measurements => 'すべての測定値';

  @override
  String get all_measurements_no_cap => 'すべての測定値';

  @override
  String get date_and_time_of_measurement => '測定日時';

  @override
  String get onbWelcomeTitle => 'トレイン・リブレへようこそ';

  @override
  String get onbWelcomeBody => 'まずはトレーニングと栄養の指針となる個人的な目標を設定しましょう。';

  @override
  String get onbTrackTitle => 'すべてを追跡する';

  @override
  String get onbTrackBody => '栄養、トレーニング、測定値をすべて 1 か所で記録します。';

  @override
  String get onbPrivacyTitle => 'オフラインファーストとプライバシー';

  @override
  String get onbPrivacyBody =>
      'Train Libreはデータを主に端末内に保存します。任意の機能により端末外に送信またはコピーされる場合があります。';

  @override
  String get onbFinishTitle => '準備完了';

  @override
  String get onbFinishBody => 'アプリを探索する準備ができました。いつでも設定を調整できます。';

  @override
  String get onbFinishCta => 'さあ行こう！';

  @override
  String get onbShowTutorialAgain => 'オンボーディングを再度表示する';

  @override
  String get appTourOfferTitle => '簡単なアプリ ツアーに参加しますか?';

  @override
  String get appTourOfferBody =>
      'アプリの主要な領域について簡単に説明します。ここでスキップして、後で [設定] で再起動することができます。';

  @override
  String get appTourOfferStart => 'ツアーを開始します';

  @override
  String get appTourOfferSkip => 'たぶん後で';

  @override
  String get appTourSkip => 'スキップ';

  @override
  String get appTourNext => '次';

  @override
  String get appTourDone => '終わり';

  @override
  String get appTourStepNavigationTitle => 'メインナビゲーション';

  @override
  String get appTourStepNavigationBody => '下部のタブを使用して、日記、ワークアウト、統計、栄養の間を移動します。';

  @override
  String get appTourStepQuickActionsTitle => 'クイックアクション';

  @override
  String get appTourStepQuickActionsBody =>
      'プラスボタンをタップすると、食事、水分、測定値、トレーニングなどをすぐに追加できます。';

  @override
  String get appTourStepDiaryTitle => '日記';

  @override
  String get appTourStepDiaryBody =>
      '日記はあなたの毎日の概要です。食事、水分補給、サプリメント、一日の記録を一目で確認できます。';

  @override
  String get appTourStepWorkoutTitle => 'いい結果';

  @override
  String get appTourStepWorkoutBody =>
      'ワークアウトでは、セッションを開始し、ルーチンを管理し、トレーニング履歴を確認します。';

  @override
  String get appTourStepNutritionTitle => '栄養';

  @override
  String get appTourStepNutritionBody =>
      'Nutrition は、食事を計画し、目標を確認し、食事テンプレートなどのツールにアクセスするのに役立ちます。';

  @override
  String get appTourStepStatisticsTitle => '統計';

  @override
  String get appTourStepStatisticsBody =>
      '統計は傾向と進捗状況を示すため、時間の経過とともにデータがどのように変化するかを理解できます。';

  @override
  String get appTourRestartTitle => 'アプリツアーを見る';

  @override
  String get appTourRestartSubtitle => '主要な機能と導入ガイドをもう一度確認する';

  @override
  String get onbSetGoalsCta => '目標を設定する';

  @override
  String get onbHeaderTitle => 'チュートリアル';

  @override
  String get onbHeaderSkip => 'スキップ';

  @override
  String get onbBack => '戻る';

  @override
  String get onbNext => '次';

  @override
  String get onbGuideTitle => 'このチュートリアルの仕組み';

  @override
  String get onbGuideBody =>
      'スライド間をスワイプするか、「次へ」を使用します。各スライドのボタンをタップして機能を試してください。スキップでいつでも終了できます。';

  @override
  String get onbCtaOpenNutrition => 'オープン栄養学';

  @override
  String get onbCtaLearnMore => 'もっと詳しく知る';

  @override
  String get onbBadgeDone => '終わり';

  @override
  String get onbTipSetGoals => 'ヒント: 最初にターゲットを調整します';

  @override
  String get onbTipAddEntry => 'ヒント: 今すぐエントリーを 1 つ追加してください';

  @override
  String get onbTipLocalControl => 'すべてのデータをローカルで管理します';

  @override
  String get onbTrackHowBody =>
      '栄養を記録する方法:\n• [食品]タブを開きます。\n• ＋ボタンをタップします。\n• 製品を検索するか、バーコードをスキャンします。\n• 分量と時間を調整します。\n• 日記に保存します。';

  @override
  String get onbMeasureTitle => '測定を追跡する';

  @override
  String get onbMeasureBody =>
      '測定値を追加する方法:\n• [統計] タブを開きます。\n• ＋ボタンをタップします。\n• 測定基準 (体重、ウエスト、体脂肪など) を選択します。\n• 値と時間を入力します。\n• 履歴に保存します。';

  @override
  String get onbTipMeasureToday => 'ヒント: 今日の体重を追加してグラフを開始します';

  @override
  String get onbTrainTitle => 'ルーチンでトレーニングする';

  @override
  String get onbTrainBody =>
      'ルーチンを作成してワークアウトを開始します。\n• [トレイン] タブを開きます。\n• [ルーチンの作成] をタップして、エクササイズとセットを追加します。\n• ルーチンを保存します。\n• [開始] をタップして開始するか、[空のワークアウトを開始] を使用します。';

  @override
  String get onbTipStartWorkout => 'ヒント: 空のワークアウトを開始して、簡単なセッションを記録します。';

  @override
  String get unitsSection => '単位';

  @override
  String get weightUnit => '重量単位';

  @override
  String get lengthUnit => '長さの単位';

  @override
  String get comingSoon => '近日公開';

  @override
  String get noFavorites => 'お気に入りがありません';

  @override
  String get nothingTrackedYet => 'まだ何も追跡されていません';

  @override
  String snackbarBarcodeNotFound(String barcode) {
    return 'バーコード「$barcode」に対応する商品が見つかりませんでした。';
  }

  @override
  String get categoryHint => '例えば胸、背中、脚…';

  @override
  String get validatorPleaseEnterCategory => 'カテゴリを入力してください。';

  @override
  String get dialogEnterPasswordImport => 'バックアップをインポートするにはパスワードを入力してください';

  @override
  String get dataManagementBackupTitle => 'トレイン リブレ データ バックアップ';

  @override
  String get dataManagementBackupDescription =>
      'Train Libreの記録とプレビュー画像をバックアップまたは復元します。元の写真はこの端末に残ります。';

  @override
  String get exportEncrypted => '暗号化してエクスポート';

  @override
  String get dialogPasswordForExport => '暗号化エクスポート用のパスワード';

  @override
  String get snackbarEncryptedBackupShared => '暗号化されたバックアップが共有されました。';

  @override
  String get exportFailed => 'エクスポートに失敗しました。';

  @override
  String get csvExportTitle => 'データエクスポート';

  @override
  String get csvExportDescription =>
      '選択したデータをCSVファイルで、または個人の表形式データすべてを1つのExcelブックでエクスポートできます。データの復元にはバックアップを使用してください。';

  @override
  String get snackbarSharingNutrition => '栄養日記を共有...';

  @override
  String get snackbarExportFailedNoEntries =>
      'エクスポートに失敗しました。まだエントリーがない可能性があります。';

  @override
  String get snackbarSharingMeasurements => '測定値を共有しています...';

  @override
  String get snackbarSharingWorkouts => 'ワークアウト履歴を共有しています...';

  @override
  String get mapExercisesTitle => '地図演習';

  @override
  String get mapExercisesDescription => 'ログから未知の名前を wger 演習にマッピングします。';

  @override
  String get mapExercisesButton => 'マッピングの開始';

  @override
  String get autoBackupTitle => '自動バックアップ';

  @override
  String get autoBackupDescription => '定期的にバックアップをフォルダーに保存します。現在のフォルダー:';

  @override
  String get autoBackupDefaultFolder => 'アプリ - ドキュメント/バックアップ (デフォルト)';

  @override
  String get autoBackupChooseFolder => 'フォルダーの選択';

  @override
  String get autoBackupCopyPath => 'パスのコピー';

  @override
  String get autoBackupRunNow => '今すぐチェック＆自動バックアップを実行';

  @override
  String get icloudAutoBackupTitle => 'iCloud自動バックアップ';

  @override
  String get icloudAutoBackupDescription =>
      'アプリがバックグラウンドになると、データベースを自動的にiCloud Driveに同期します。新しいデバイスや再インストール時にデータを復元できます。';

  @override
  String get icloudBackupNow => '今すぐiCloudにバックアップ';

  @override
  String get icloudBackupUploading => 'アップロード中…';

  @override
  String get icloudBackupSuccess => 'バックアップが正常にアップロードされました。';

  @override
  String get icloudBackupFailed => 'バックアップに失敗しました。iCloud接続を確認してください。';

  @override
  String get autoBackupRequestAccessSubtitle =>
      'データを自動的にバックアップするには、Train Libre は選択したフォルダーにアクセスする必要があります。バックアップはそこに保存されます。';

  @override
  String get snackbarAutoBackupSuccess => '自動バックアップが完了しました。';

  @override
  String get snackbarAutoBackupFailed => '自動バックアップが失敗したか、キャンセルされました。';

  @override
  String get localDataDeletionCardTitle => 'ローカルアプリデータ';

  @override
  String get localDataDeletionCardDescription =>
      'この端末の記録、添付ファイル、設定、リマインダーを削除します。';

  @override
  String get deleteAllLocalAppData => 'ローカルアプリのデータをすべて削除する';

  @override
  String get localDataDeletionConfirmTitle => 'ローカルアプリのデータをすべて削除しますか?';

  @override
  String get localDataDeletionConfirmBody =>
      'この端末の記録、写真、添付ファイル、設定、保存済みのAPIキーが完全に削除され、リマインダーが解除されます。保存済みのバックアップ、エクスポートしたファイル、ヘルスケアサービスやその他の外部サービスに保存されたデータは残ります。';

  @override
  String get localDataDeletionTypeDeleteLabel => '「DELETE」と入力して確認します';

  @override
  String get localDataDeletionSuccessTitle => 'ローカルデータが削除されました';

  @override
  String get localDataDeletionSuccessBody => 'Train Libre は初期設定状態に戻ります。';

  @override
  String get localDataDeletionFailed => 'ローカルデータを削除できませんでした。もう一度試してください。';

  @override
  String get noUnknownExercisesFound => '不明な演習は見つかりませんでした';

  @override
  String snackbarAutoBackupFolderSet(String path) {
    return '自動バックアップフォルダーセット:\n$path';
  }

  @override
  String get snackbarPathCopied => 'コピーされたパス';

  @override
  String get passwordLabel => 'パスワード';

  @override
  String get descriptionLabel => '説明';

  @override
  String get involvedMuscles => '関与する筋肉';

  @override
  String get primaryLabel => '主要な：';

  @override
  String get secondaryLabel => '二次:';

  @override
  String get noMusclesSpecified => '筋肉の指定はありません。';

  @override
  String get frontLabel => 'フロント';

  @override
  String get backLabel => '戻る';

  @override
  String get noSelection => '選択なし';

  @override
  String get selectButton => '選択';

  @override
  String get applyingChanges => '変更を適用しています...';

  @override
  String get applyMapping => 'マッピングを適用する';

  @override
  String get mappingSuggestions => '提案';

  @override
  String get mappingSuggestionsEmpty => '一致する演習が見つかりませんでした';

  @override
  String get personalData => '個人データ';

  @override
  String get personalDataCL => '個人データ';

  @override
  String get macroDistribution => '主要栄養素の分布';

  @override
  String get dialogFinishWorkoutBody => 'このワークアウトを終了してもよろしいですか?';

  @override
  String get attributionText =>
      'このアプリは外部ソースのデータを使用しています:\n\n● OpenExerciseDB (github.com/rfivesix/OpenExerciseDB) の運動データ。CC BY-SA 4.0 ライセンス。一部は wger プロジェクト (wger.de) に由来します。\n\n● Open Food Facts (openfoodfacts.org) の食品データベース。Open Database License (ODbL) のもとで利用可能です。\n\n● Max Rubner-Institut が公開する Bundeslebensmittelschlüssel（BLS）4.0 の基本食品栄養データ。DOI 10.25826/Data20251217-134202-0、CC BY 4.0 ライセンス。Train Libre は翻訳、検索エイリアス、カテゴリを追加しています。';

  @override
  String get errorRoutineNotFound => 'ルーチンが見つかりません';

  @override
  String get workoutHistoryEmptyTitle => 'あなたの履歴は空です';

  @override
  String get workoutSummaryTitle => 'ワークアウト完了';

  @override
  String get workoutSummaryExerciseOverview => '演習の概要';

  @override
  String get nutritionDiary => '日記';

  @override
  String get detailedNutrientGoals => '詳しい栄養素';

  @override
  String get detailedNutrientGoalsCL => '詳しい栄養素';

  @override
  String get supplementTrackerTitle => 'サプリメントトラッカー';

  @override
  String get supplementTrackerDescription => '目標、制限、摂取量を追跡します。';

  @override
  String get createSupplementTitle => 'サプリメントの作成';

  @override
  String get supplementNameLabel => 'サプリメント名';

  @override
  String get defaultDoseLabel => 'デフォルトの投与量';

  @override
  String get unitLabel => 'ユニット';

  @override
  String get dailyGoalLabel => '毎日の目標 (オプション)';

  @override
  String get dailyLimitLabel => '1 日あたりの制限 (オプション)';

  @override
  String get dailyProgressTitle => '日々の進歩';

  @override
  String get todaysLogTitle => '今日のログ';

  @override
  String get logIntakeTitle => 'ログの取り込み';

  @override
  String get emptySupplementGoals => 'ここでサプリメントの目標または制限を設定して、進捗状況を確認します。';

  @override
  String get emptySupplementLogs => '今日の摂取量はまだ記録されていません。';

  @override
  String get doseLabel => '用量';

  @override
  String get settingsDescription => 'テーマ、単元、データなど';

  @override
  String get settingsAppearance => '外観';

  @override
  String get themeSystem => 'システム';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => '暗い';

  @override
  String get caffeinePrompt => 'カフェイン (オプション)';

  @override
  String get caffeineUnit => '100mlあたりmg';

  @override
  String get profile => 'プロフィール';

  @override
  String get measurementWeightCapslock => '体重';

  @override
  String get diary => '日記';

  @override
  String get analysis => '分析';

  @override
  String get yesterday => '昨日';

  @override
  String get dayBeforeYesterday => '2日前';

  @override
  String get statistics => '統計';

  @override
  String get workout => 'いい結果';

  @override
  String get addFoodTitle => '食べ物を追加する';

  @override
  String get nutritionExplorerTitle => '栄養探検家';

  @override
  String get myMeals => 'マイレシピ';

  @override
  String get myMealsCL => 'マイレシピ';

  @override
  String get nutritionSectionTodayInFocus => '今日の焦点';

  @override
  String get nutritionSectionMyMeals => 'マイレシピ';

  @override
  String get emptyStateNutritionRecipesCallout =>
      'お気に入りの食事をすばやく記録するために、最初のレシピを作成しましょう。';

  @override
  String get nutritionSectionToolsAndLibrary => 'ツールとライブラリ';

  @override
  String get supplement_caffeine => 'カフェイン';

  @override
  String get supplement_creatine_monohydrate => 'クレアチン一水和物';

  @override
  String get manageSupplementsTitle => 'サプリメントの管理';

  @override
  String get deleted => '削除されました';

  @override
  String get operationNotAllowed => 'この操作は許可されていません';

  @override
  String get emptySupplements => 'サプリメントは利用できません';

  @override
  String get undo => '元に戻す';

  @override
  String get deleteSupplementConfirm =>
      'この補足を削除してもよろしいですか?すべての履歴データは失われます。\n\nヒント: 代わりにサプリメントを編集することで、追跡を解除することができます。';

  @override
  String get editSupplementLogTitle => '入力を編集';

  @override
  String get deleteSupplementLogConfirm => 'この入力を削除してもよろしいですか？';

  @override
  String get fieldRequired => '必須';

  @override
  String get unitNotSupported => 'ユニットはサポートされていません。';

  @override
  String get caffeineUnitLocked => 'カフェインの場合、単位は mg に固定されています。';

  @override
  String get caffeineMustBeMg => 'カフェインはmg単位で記録する必要があります。';

  @override
  String get tabCatalogSearch => 'カタログ';

  @override
  String get tabMeals => 'レシピ';

  @override
  String get emptyCategory => 'エントリはありません';

  @override
  String get searchSectionBase => 'ベースフード';

  @override
  String get searchSectionOther => 'その他の結果';

  @override
  String get mealsComingSoonTitle => 'レシピ（近日公開予定）';

  @override
  String get mealsComingSoonBody => 'すぐに、複数の食品から独自のレシピを作成できるようになります。';

  @override
  String get mealsEmptyTitle => 'レシピテンプレートが保存されていません';

  @override
  String get mealsEmptyBody => 'レシピを作成して、複数の食品を一度にすばやく記録します。';

  @override
  String get mealsEmptyBodyWithShortcut =>
      '日記で、朝食または夕食の下にある「レシピとして保存」オプションを使用して、一般的な食事の組み合わせを簡単なテンプレートとして保存します。';

  @override
  String get mealsCreateManually => 'レシピを手動で作成する';

  @override
  String get saveMealTemplateShortcut => 'レシピとして保存';

  @override
  String get mealsCreate => 'レシピを作る';

  @override
  String get mealsEdit => 'レシピを編集する';

  @override
  String get mealsDelete => 'レシピを削除する';

  @override
  String get mealsAddToDiary => '食べ物を追加する';

  @override
  String get mealNameLabel => 'レシピ名';

  @override
  String get mealNotesLabel => '注意事項';

  @override
  String get mealIngredientsTitle => '材料';

  @override
  String get mealAddIngredient => '成分を追加する';

  @override
  String get mealIngredientAmountLabel => '額';

  @override
  String get mealTotalAmountLabel => 'レシピ全体の量';

  @override
  String get aiMealRawEquivalent => '生の状態の換算量';

  @override
  String get aiMealServed => '提供量';

  @override
  String get mealWeightBasisLabel => '状態';

  @override
  String get mealWeightBasisRaw => '調理前';

  @override
  String get mealWeightBasisCooked => '調理後';

  @override
  String get mealPreviewBasisLabel => 'プレビューの基準';

  @override
  String get mealTotalNutrientsLabel => '合計';

  @override
  String mealTotalAmountHint(int grams) {
    return 'レシピ全体: $grams g。材料は比例して調整されます。';
  }

  @override
  String get mealServingCountLabel => 'レシピの分量数';

  @override
  String get mealServingCountHint => 'レシピ全体で何人分できるかを入力します。';

  @override
  String get mealCookedWeightLabel => '調理後の完成重量';

  @override
  String get mealCookedWeightHint => '任意: 完成したレシピを量ると、グラム単位の分量を正確に調整できます。';

  @override
  String mealServingsSummary(String count) {
    return '$count人分';
  }

  @override
  String mealCookedWeightSummary(String weight) {
    return '調理後 $weight g';
  }

  @override
  String get mealPortionAmountLabel => '食べた分量';

  @override
  String get mealDecreasePortion => '0.5人前減らす';

  @override
  String get mealIncreasePortion => '0.5人前増やす';

  @override
  String mealPortionAmountHint(int count) {
    return '保存したレシピ: $count人分';
  }

  @override
  String get mealDuplicate => 'レシピを複製';

  @override
  String get mealCopySuffix => '(コピー)';

  @override
  String get mealDeleteConfirmTitle => 'レシピを削除する';

  @override
  String mealDeleteConfirmBody(Object name) {
    return 'レシピ「$name」を削除してもよろしいですか?その成分もすべて除去されます。';
  }

  @override
  String mealAddedToDiary(Object name) {
    return 'レシピ「$name」が日記に追加されました。';
  }

  @override
  String get mealSaved => 'レシピを保存しました。';

  @override
  String get mealDeleted => 'レシピを削除しました。';

  @override
  String get confirm => '確認する';

  @override
  String get addMealToDiaryTitle => '日記に追加';

  @override
  String get mealTypeLabel => 'レシピ';

  @override
  String get amountLabel => '額';

  @override
  String get mealAddedToDiarySuccess => '日記にレシピを追加しました';

  @override
  String get error => 'エラー';

  @override
  String get mealsViewTitle => 'レシピ';

  @override
  String get noNotes => 'メモはありません';

  @override
  String get ingredientsCapsLock => '材料';

  @override
  String get nutritionSectionLabel => '栄養成分表';

  @override
  String get nutritionCalculatedForCurrentAmounts => '現在の数量について';

  @override
  String get startCapsLock => '始める';

  @override
  String get nutritionHubSubtitle => 'ここですぐに洞察を発見し、食事を追跡し、栄養計画を立てましょう。';

  @override
  String get nutritionHubTitle => '栄養';

  @override
  String get nutrition => '栄養';

  @override
  String get changeSetTypTitle => 'セットタイプの変更';

  @override
  String get settingsVisualStyleTitle => 'ビジュアルスタイル';

  @override
  String get settingsVisualStyleStandard => 'すりガラス';

  @override
  String get settingsVisualStyleLiquid => '液体ガラス（液体）';

  @override
  String get settingsVisualStyleLiquidDesc => '丸みを帯びたフローティング UI 要素';

  @override
  String get settingsMaterialColorsTitle => '素材の色';

  @override
  String get settingsMaterialColorsSubtitle =>
      'Train Libre ブランド アクセントの代わりにシステムのダイナミック カラー (マテリアル ユー) を使用する';

  @override
  String get settingsAppColorTitle => 'アプリの色';

  @override
  String get settingsAppColorSubtitle => 'ライトモードとダークモードに合うアクセントカラーを選択します。';

  @override
  String get appColorPresetTrainLibre => 'Train Libre';

  @override
  String get appColorPresetMonochrome => '白黒';

  @override
  String get appColorPresetBlue => 'ブルー';

  @override
  String get appColorPresetTeal => 'ティール';

  @override
  String get appColorPresetPurple => 'パープル';

  @override
  String get appColorPresetOrange => 'オレンジ';

  @override
  String get appColorPresetRose => 'ローズ';

  @override
  String get appColorPresetCustom => 'カスタム';

  @override
  String get appColorPresetSystem => 'システムカラー';

  @override
  String get appColorCustomDialogTitle => '色を選択';

  @override
  String get appColorHexLabel => '16進数カラーコード';

  @override
  String get appColorHexInvalid => '6桁の16進数カラーコードを入力してください。';

  @override
  String get appColorHexOutOfRange => '明るさが40～82%の色を選択してください。';

  @override
  String get appColorHueLabel => '色相';

  @override
  String get appColorSaturationLabel => '彩度';

  @override
  String get appColorBrightnessLabel => '明るさ';

  @override
  String get appColorCancel => 'キャンセル';

  @override
  String get appColorApply => '適用';

  @override
  String get settingsAppIconSectionTitle => 'アプリアイコン';

  @override
  String get settingsAppIconSyncTitle => 'アプリカラーと同期';

  @override
  String get settingsAppIconSyncSubtitle => '選択したアプリカラーにアイコンを自動で合わせます。';

  @override
  String get settingsAppIconChooseTitle => 'アプリアイコンを選択';

  @override
  String get settingsAppIconPickerTitle => 'アプリアイコンを選択';

  @override
  String get settingsAppIconDefaultBadge => 'デフォルト';

  @override
  String get settingsAppIconSwitchFailed => 'アプリアイコンを更新できませんでした。もう一度お試しください。';

  @override
  String get appIconVariantWhite => 'ホワイト';

  @override
  String get appIconVariantRed => 'レッド';

  @override
  String get appIconVariantGold => 'ゴールド';

  @override
  String get appIconVariantGray => 'グレー';

  @override
  String get settingsFoodDbSectionTitle => '食品データベース';

  @override
  String get settingsFoodDbRegionTitle => '食品データベース地域';

  @override
  String get settingsFoodDbRegionSubtitle =>
      '検索に使用するOpen Food Facts製品カタログの地域を選択します。';

  @override
  String get settingsFoodDbRegionCurrent => '現在の地域';

  @override
  String get settingsFoodDbRegionDialogTitle => '食品データベース地域を選択';

  @override
  String get settingsFoodDbRegionDialogSubtitle =>
      '製品検索で使用されるOpen Food Factsカタログソースが変更されます。';

  @override
  String get settingsFoodDbRegionSearchPlaceholder => '地域を検索...';

  @override
  String get settingsFoodDbRegionNoResults => '地域が見つかりません';

  @override
  String get settingsFoodDbRegionIssueHint =>
      'あなたの国がまだリストされていない場合は、お気軽に GitHub の問題を開いてサポートをリクエストしてください。';

  @override
  String get settingsFoodDbRegionGermany => 'ドイツ (DE)';

  @override
  String get settingsFoodDbRegionSwitzerland => 'スイス (CH)';

  @override
  String get settingsFoodDbRegionUnitedStates => '米国 (US)';

  @override
  String get settingsFoodDbRegionFrance => 'フランス (FR)';

  @override
  String get settingsFoodDbRegionItaly => 'イタリア (IT)';

  @override
  String get settingsFoodDbRegionJapan => '日本 (JP)';

  @override
  String get settingsFoodDbRegionAustria => 'オーストリア (AT)';

  @override
  String get settingsFoodDbRegionNetherlands => 'オランダ (NL)';

  @override
  String get settingsFoodDbRegionSpain => 'スペイン (ES)';

  @override
  String get settingsFoodDbRegionAustralia => 'オーストラリア (AU)';

  @override
  String get settingsFoodDbRegionSweden => 'スウェーデン (SE)';

  @override
  String get settingsColorfulMacroBadgesTitle => 'カラフルなマクロバッジ';

  @override
  String get settingsColorfulMacroBadgesSubtitle =>
      'AI検証による色分けされたバッジデザインをダイアリーにも採用。';

  @override
  String get settingsFoodDbRegionUnitedKingdom => '英国 (UK)';

  @override
  String settingsFoodDbRegionChanged(String region) {
    return 'データベースの地域を $region に設定しました。変更は次回のインポート時に適用されます。';
  }

  @override
  String get searchBaseFoodHint => 'ベースとなる食品を探す';

  @override
  String get searchNoHits => 'ヒットはありません。';

  @override
  String get onbSubtitleWelcome => 'フィットネス、栄養、進歩のための中心的なツール。';

  @override
  String get onbBodyWelcome =>
      '私たちはあなたの目標の設定と追跡をお手伝いします。ワークアウト、栄養、サプリメント、身体測定値を効率的に記録します。';

  @override
  String get onbBodyNutritionVisual =>
      '数回クリックするだけで食事を記録できます。カロリー、主要栄養素、水分に注目して、目標を簡単に追跡しましょう。';

  @override
  String get onbBodyMeasurementsVisual =>
      '自分の進歩を視覚化します。体重と周囲長のグラフにより、成功が目に見えるようになり、モチベーションが維持されます。';

  @override
  String get onbBodyWorkoutVisual =>
      'ルーチンを作成して、数秒でトレーニングを開始できます。最大限の進歩のために、セット、ウェイト、休憩を記録します。';

  @override
  String get onbTitleAppLayout => 'ナビゲーションとクイック追加';

  @override
  String get onbBodyAppLayout =>
      '下部のバーを使用すると、エリアをすばやく切り替えることができます。大きな [+] ボタンを使用すると、すべてを即座に記録できます。';

  @override
  String get dataHubTitle => 'データハブ';

  @override
  String get resumeButton => '再開する';

  @override
  String get onboardingWelcomeTitle => 'トレイン・リブレへようこそ';

  @override
  String get onboardingWelcomeSubtitle => '最良の結果を得るためにプロフィールを設定しましょう。';

  @override
  String get onboardingMissionTitle => '私たちの使命';

  @override
  String get onboardingMissionBody =>
      'Train Libreは、科学的根拠に基づいたデータ主導の進歩を求める、熱心なナチュラル・ボディビルダーのためのものです。';

  @override
  String get onboardingFeatureWorkoutTitle => 'ワークアウトトラッカー';

  @override
  String get onboardingFeatureWorkoutBody => 'セット（RPE）を記録し、筋肉の回復を追跡します。';

  @override
  String get onboardingFeatureTdeeTitle => '適応型TDEE';

  @override
  String get onboardingFeatureTdeeBody => '統合されたカルマンフィルターが実際の消費カロリーを計算します。';

  @override
  String get onboardingFeatureNutritionTitle => '栄養と水分';

  @override
  String get onboardingFeatureNutritionBody => 'マクロ、水分、任意のAI画像認識を記録します。';

  @override
  String get onboardingFeaturePrivacyTitle => 'ローカル優先とプライバシー';

  @override
  String get onboardingFeaturePrivacyBody => 'アカウント不要、クラウド強制なし。データはあなたのものです。';

  @override
  String get onboardingSettingsHint => 'すべての設定は後からいつでも設定画面で変更できます。';

  @override
  String get adaptiveRatePerWeekLabel => '週次目標レート';

  @override
  String get customTargetRateOption => 'カスタム';

  @override
  String get customTargetRateDialogTitle => 'カスタム目標レートを設定';

  @override
  String get onboardingNameTitle => 'あなたの名前は何ですか？';

  @override
  String get onboardingNameLabel => 'あなたの名前';

  @override
  String get onboardingProfilePhotoSubtitle =>
      '任意でプロフィール写真を追加して、最初から自分らしいプロフィールにしましょう。';

  @override
  String get onboardingProfilePhotoAdd => 'プロフィール写真を追加';

  @override
  String get onboardingNameError => 'あなたの名前を入力してください';

  @override
  String get onboardingDobTitle => '生年月日は何ですか？';

  @override
  String get onboardingAgeTitle => '何歳ですか？';

  @override
  String get onboardingDobLabel => '生年月日';

  @override
  String get onboardingDobPlaceholder => '生年月日を選択';

  @override
  String get onboardingDobError => '生年月日を選択してください';

  @override
  String get onboardingDobUnderageError => 'Train Libreを利用するには16歳以上である必要があります。';

  @override
  String get onboardingWeightTitle => '現在の体重';

  @override
  String get onboardingWeightLabel => '重さ';

  @override
  String get onboardingWeightError => '有効な体重を入力してください';

  @override
  String get onboardingGoalsTitle => 'あなたの栄養目標';

  @override
  String get onboardingGoalsSubtitle => 'これらは後で設定で変更できます。';

  @override
  String get onboardingGoalCalories => '1日のカロリー(kcal)';

  @override
  String get onboardingGoalProtein => 'たんぱく質(g)';

  @override
  String get onboardingGoalCarbs => '炭水化物 (g)';

  @override
  String get onboardingGoalFat => '脂肪(g)';

  @override
  String get onboardingGoalWater => '水';

  @override
  String get onboardingExperienceLevelTitle => 'トレーニングの経験はどのくらいですか？';

  @override
  String get onboardingExperienceLevelSubtitle =>
      '知識レベルに合わせて、筋肉用語の表示やワークアウト画面のオプションを調整します。';

  @override
  String get onboardingNext => '次';

  @override
  String get onboardingBack => '戻る';

  @override
  String get onboardingFinish => '追跡を開始する';

  @override
  String get onboardingAiHealthTitle => 'AIと健康';

  @override
  String get onboardingAiHealthSubtitle =>
      '任意設定: BYOK (Bring Your Own Key) でAI食事認識を設定し、Train Libreが読み取れる健康データを選択します。';

  @override
  String get onboardingOpenSettings => '開く';

  @override
  String get onboardingUnitSystemTitle => '単位系を選択してください';

  @override
  String get onboardingUnitSystemSubtitle => 'これは後から「設定」で変更できます。';

  @override
  String get onboardingUnitMetric => 'メトリック';

  @override
  String get onboardingUnitMetricSubtitle => 'kg、cm、ml';

  @override
  String get onboardingUnitImperial => 'インペリアル';

  @override
  String get onboardingUnitImperialSubtitle => 'ポンド、インチ、液量オンス';

  @override
  String get onboardingHeightLabel => '身長';

  @override
  String get onboardingHeightTitle => '身長はどのくらいですか？';

  @override
  String get onboardingHeightSubtitle => 'ルーラーを上下にドラッグして身長を設定します。';

  @override
  String get onboardingGenderLabel => '性別';

  @override
  String get onboardingBioDataInfo =>
      '年齢と生物学的性別は、筋肉回復モデルの基礎回復ウィンドウを決定し、Sleep Health Engineのアルゴリズムにも反映されます。';

  @override
  String get onboardingFieldCannotBeEmpty => 'このフィールドは必須です。';

  @override
  String get onboardingPhysiologicalRangeWarning =>
      '警告：この値は想定される生理学的範囲外です。当社のスポーツ科学分析およびヒューリスティックエンジンは、極端な測定値には対応していません。この値が意図的なものである場合は、もう一度「次へ」をクリックして続行してください。';

  @override
  String get onboardingMeasurementsTitle => '測定値とベースライン';

  @override
  String get onboardingMeasurementsSubtitle => '適応型レコメンドのために現在の基準値を設定します。';

  @override
  String get onboardingMeasurementsDisclaimer =>
      '体重、体脂肪、その他の測定値は、ダッシュボードでいつでも入力して記録できます。';

  @override
  String get onboardingActivityTitle => '現在どのくらい活動的ですか？';

  @override
  String get onboardingActivitySubtitle =>
      '日頃の活動量と有酸素運動から基礎消費エネルギーを推定します。今後計画しているトレーニングはここでは考慮されません。';

  @override
  String get onboardingGoalDecisionTitle => '個人の栄養・体重目標を設定しますか？';

  @override
  String get onboardingGoalDecisionSubtitle =>
      '目標の方向性、目標体重、ペースを設定します。スキップして現在の体重を維持することもできます。';

  @override
  String get onboardingGoalDecisionSetupNow => '今すぐ設定する';

  @override
  String get onboardingGoalDecisionSetupLater => '後で設定する';

  @override
  String onboardingWaterNeedLabel(String unit) {
    return '水分目標 ($unit)';
  }

  @override
  String get genderMale => '男';

  @override
  String get genderFemale => '女性';

  @override
  String get genderDiverse => '多様な';

  @override
  String get vegan => 'ビーガン';

  @override
  String get vegetarian => 'ベジタリアン';

  @override
  String get ingredients => '材料';

  @override
  String get aiSettingsTitle => 'AI機能';

  @override
  String get aiSettingsDescription => 'チャットや食事認識などのAI機能を設定します。';

  @override
  String get aiProviderSection => 'AIプロバイダー';

  @override
  String get aiProviderLabel => 'プロバイダー';

  @override
  String get aiApiKeySection => 'APIキー';

  @override
  String get aiApiKeyLabel => 'APIキー';

  @override
  String get aiApiKeyHint => 'ここに API キーを貼り付けてください';

  @override
  String get aiSaveKey => 'キーの保存';

  @override
  String get aiTestConnection => 'テスト';

  @override
  String get aiTestSuccess => '接続成功！';

  @override
  String get aiStoredKeyHint => '保存済み。空欄で変更なし。';

  @override
  String get foodOftenPaired => 'よく一緒に食べる食品';

  @override
  String get foodViewSuggestion => '見る';

  @override
  String get aiKeySaved => 'API キーは安全に保存されています。';

  @override
  String get aiPrivacySection => 'プライバシー';

  @override
  String get aiPrivacyDisclosure =>
      'AI機能はテキスト、画像、関連する文脈を使用するモデルに送信する場合があります。チャットは設定済みの別のプロバイダーに切り替わる場合があります。保存済みデータの読み取りには、自動承認が有効でない限り承認が必要です。プロバイダーの条件を確認してください。APIキーはプラットフォームの安全な保存領域に保存されます。';

  @override
  String get aiMealCapture => 'AIミール';

  @override
  String get aiChatAction => 'AIチャット';

  @override
  String get aiCaptureTitle => 'AI 食事キャプチャ';

  @override
  String get aiCaptureTabPhoto => '写真';

  @override
  String get aiCaptureTabText => '文章';

  @override
  String get aiCapturePhotoHint => '食事の写真を最大 4 枚まで撮影または選択します。';

  @override
  String get aiCaptureTextHint => '食事について説明してください (例: 「グリルチキンとライスとサラダ」)...';

  @override
  String get aiAnalyzeButton => '分析する';

  @override
  String get aiAnalyzing => '食事を分析中...';

  @override
  String get aiReviewTitle => '提案を確認する';

  @override
  String aiReviewFoundItems(int count) {
    return 'AI が $count 個のアイテムを見つけました';
  }

  @override
  String get aiReviewNoMatch => '一致しません — タップして検索します';

  @override
  String get aiValidationCandidateSelectionRequired => '保存する前に食材を確認して編集してください。';

  @override
  String aiReviewUncertain(int percent) {
    return '不確か（$percent%）';
  }

  @override
  String get aiReviewConfidence => '自信';

  @override
  String get aiReviewAddItem => '項目を手動で追加する';

  @override
  String get aiReviewReplaceItem => 'アイテムを交換する';

  @override
  String get aiReviewSaveToDiary => '日記に保存';

  @override
  String aiReviewTokensUsed(int count) {
    return '$countトークン';
  }

  @override
  String get aiReviewTokensPending => '更新中…';

  @override
  String get aiReviewTokensUnknown => 'AI使用量: 取得できません';

  @override
  String get aiReviewPreliminaryNutrition => '栄養値は暫定です。確認を続けています。';

  @override
  String get aiReviewScanFailed => 'スキャンを完了できませんでした。戻ってもう一度お試しください。';

  @override
  String get aiReviewScanTimedOut =>
      'AIへのリクエストがタイムアウトしたため、スキャンを終了しました。戻ってもう一度お試しください。';

  @override
  String get aiReviewAdjustPortions => '推定を調整';

  @override
  String get aiReviewPortionsLarger => '量を増やす';

  @override
  String get aiReviewPortionsSmaller => '量を減らす';

  @override
  String get aiReviewFeedbackHint => 'AI が何を間違えたのか説明してください...';

  @override
  String get aiReviewRetryButton => 'フィードバック付きで再試行';

  @override
  String get aiReviewFeedbackSection => '修正';

  @override
  String get aiErrorNoKey => 'API キーが設定されていません。「設定」→「AI機能」で設定してください。';

  @override
  String get aiErrorNetwork => 'ネットワークエラー。接続を確認して、もう一度試してください。';

  @override
  String get aiErrorAuth => '認証に失敗しました。 API キーを確認してください。';

  @override
  String get aiErrorParse => 'AIの反応が理解できなかった。もう一度試してください。';

  @override
  String get aiErrorRateLimit => 'リクエストが多すぎます。しばらくお待ちください。';

  @override
  String get aiEnableTitle => 'AI 機能を有効にする';

  @override
  String get aiEnableSubtitle =>
      'チャットや食事認識などのAI機能を有効にします。無効にすると、アプリ内のAIへの入口がすべて非表示になります。';

  @override
  String get aiNutritionEngineLabel => '栄養推定方法';

  @override
  String get aiNutritionEngineSubtitle =>
      '直接推定では食品データベースを検索せずに栄養情報を記録します。カタログモードでは従来どおりローカル食品カタログを検索します。';

  @override
  String get aiNutritionEngineEstimate => 'AI による直接推定';

  @override
  String get aiNutritionEngineCatalog => 'ローカル食品カタログ';

  @override
  String get aiDirectEstimateLabel => 'AI 推定';

  @override
  String get aiFloatingAssistantTitle => 'フローティングAIアシスタントを表示';

  @override
  String get aiFloatingAssistantSubtitle =>
      'アプリの上にAIクラウドを表示します。クラウドを非表示にしても、追加メニューからAIチャットを利用できます。';

  @override
  String get aiStatusAndFeaturesSectionTitle => 'ステータスと機能';

  @override
  String get aiProviderSectionTitle => 'AIモデルとプロバイダー';

  @override
  String get aiAdvancedOptionsTitle => '詳細設定';

  @override
  String get aiCustomInstructionsTitle => 'グローバル AI 命令';

  @override
  String get aiCustomInstructionsSubtitle =>
      'AI に固定ルール (アレルギー、「ボウル禁止」などの持ち込み禁止の食品、不耐性など) を与え、キャプチャごとに従うようにします。';

  @override
  String get aiValidationNoMatchedItemsSaveYet => '一致するアイテムはまだ保存できません。';

  @override
  String get aiValidationNoMatchedIngredientsSaveYet => '一致する材料はまだ保存できません。';

  @override
  String get aiValidationSomeItemsNeedReviewTitle => '一部の項目はレビューが必要です';

  @override
  String get aiValidationSomeIngredientsNeedReviewTitle => '一部の成分は見直しが必要です';

  @override
  String get aiValidationSaveMatchedItemsButton => '一致したアイテムを保存する';

  @override
  String get aiValidationSaveMatchedIngredientsButton => '一致した材料を保存する';

  @override
  String get aiValidationValidationPassedTitle => '検証に合格しました';

  @override
  String get aiValidationReviewSuggestedTitle => 'レビューの提案';

  @override
  String get aiValidationMacroFitValidatedTitle => 'マクロフィットが検証されました';

  @override
  String get aiValidationNeedsReviewTitle => '見直しが必要';

  @override
  String get aiValidationRepairLimitReachedReview =>
      '自動修復の制限に達しました。保存する前に確認してください。';

  @override
  String get aiValidationRecentMealContextIncluded => '最近の食事の内容も含まれていました。';

  @override
  String get aiValidationGeneratedWithoutRecentMealHistory =>
      '最近の食事履歴なしで生成されました。';

  @override
  String get aiValidationApiKeyRequiredTitle => 'APIキーが必要です';

  @override
  String aiValidationScoreLabel(int score) {
    return 'スコア $score/100';
  }

  @override
  String aiValidationDeltaSummary(
    int kcalDelta,
    int proteinDelta,
    int carbsDelta,
    int fatDelta,
  ) {
    return 'デルタ: $kcalDelta kcal · ${proteinDelta}g タンパク質 · ${carbsDelta}g 炭水化物 · ${fatDelta}g 脂肪';
  }

  @override
  String aiValidationPartialSaveItemsMessage(
    int unmatchedCount,
    int matchedCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      unmatchedCount,
      locale: localeName,
      other: '$unmatchedCount 項目はローカル データベースに一致しないため、保存されません。',
      one: '1  ',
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
      other: '$unmatchedCount 成分はローカル データベースに一致しないため、保存されません。',
      one: '1  ',
    );
    return '$_temp0';
  }

  @override
  String get aiValidationEmptyItemName => 'アイテムには食べ物の名前がありません。';

  @override
  String aiValidationDuplicateItemMerged(String name) {
    return '重複した「$name」エントリは検証前にマージされました。';
  }

  @override
  String get aiValidationInvalidQuantity => '量は 0g より大きくなければなりません。';

  @override
  String get aiValidationTinyQuantity => '量は非常に少ないです。グラム量を見直してください。';

  @override
  String get aiValidationExtremeQuantity => '1品の量としては信じられないほど多いです。';

  @override
  String get aiValidationLargeQuantity => '量が異常に多い。グラム量を見直してください。';

  @override
  String get aiValidationLowAiConfidence => 'この項目に対する AI の信頼度は低いです。';

  @override
  String get aiValidationUnmatchedItem => 'ローカル データベースに一致するものが見つかりませんでした。';

  @override
  String get aiValidationWeakDbMatch => 'ローカルデータベースの一致は弱いです。';

  @override
  String get aiValidationPartialDbMatch => 'ローカル データベースの一致は部分的です。';

  @override
  String get aiValidationAmbiguousDbMatch =>
      'いくつかのローカル データベースの一致も同様に妥当であるように見えます。';

  @override
  String get aiValidationStateMismatch =>
      'AI アイテムの状態がデータベース エントリと一致しない可能性があります。';

  @override
  String get aiValidationZeroNutritionMatch =>
      '一致したデータベース エントリには、使用できる栄養データがありません。';

  @override
  String get aiValidationImplausibleFoodDensity =>
      'マッチした食べ物は100gあたりのkcalが異常に高いです。';

  @override
  String get aiValidationMacroEnergyMismatch => '一致する食品マクロは kcal とうまく一致しません。';

  @override
  String get aiValidationImplausibleItemNutrition => 'この量の栄養価は異常に高いです。';

  @override
  String get aiValidationEmptyMeal => 'AI は食事アイテムを返しませんでした。';

  @override
  String get aiValidationAllItemsUnmatched => '地元の食品データベースと一致する項目はありませんでした。';

  @override
  String aiValidationPartialUnmatchedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 項目は一致するまで保存できません。',
      one: '1 ',
    );
    return '$_temp0';
  }

  @override
  String get aiValidationZeroTotalKcal => '一致するアイテムの消費カロリーは0kcalです。';

  @override
  String get aiValidationCaptureTotalKcalExtreme =>
      '摂取した 1 回の食事の総 kcal は信じられないほど高くなります。';

  @override
  String get aiValidationCaptureTotalKcalHigh => '総カロリーが異常に高い。部分を見直します。';

  @override
  String get aiValidationMacroTotalExtreme => 'マクロの合計は信じられないほど多くなります。';

  @override
  String get aiValidationMacroTotalHigh => 'マクロの合計が異常に多い。部分を見直します。';

  @override
  String aiValidationTargetKcalMismatch(int delta) {
    return 'カロリーは目標を $delta kcal も下回っています。';
  }

  @override
  String aiValidationTargetProteinMismatch(int delta) {
    return 'タンパク質は、${delta}g だけターゲットを外します。';
  }

  @override
  String aiValidationTargetCarbsMismatch(int delta) {
    return '炭水化物は目標値を ${delta}g 逃します。';
  }

  @override
  String aiValidationTargetFatMismatch(int delta) {
    return '脂肪は ${delta}g だけターゲットを外します。';
  }

  @override
  String aiValidationUnknownIssue(String code) {
    return '検証の問題: $code';
  }

  @override
  String get currentlyTracking => '現在';

  @override
  String get currentlyTrackingDesc => 'デイリートラッカーハブに表示';

  @override
  String get filter3Months => '3ヶ月';

  @override
  String get filter6Months => '6ヶ月';

  @override
  String get sectionConsistency => '一貫性と頻度';

  @override
  String get metricsWorkoutsWeek => 'ワークアウト (週)';

  @override
  String get metricsCurrentStreak => '現在の連続数';

  @override
  String get metricsActiveWeeks => 'アクティブな週';

  @override
  String get placeholderCalendarHeatmap => 'カレンダーヒートマップビジュアル';

  @override
  String get consistencyTrackerTitle => 'トレーニングリズム';

  @override
  String get consistencyTrackerComingSoon => '一貫性と習慣のトラッカー (近日公開予定)';

  @override
  String get sectionMuscleVolume => '筋肉群と体積';

  @override
  String get metricsTopTrained => 'トップトレーニング済み';

  @override
  String get metricsMostNeglected => '最も無視されている';

  @override
  String get placeholderMuscleHeatmap => 'マッスルヒートマップビジュアル';

  @override
  String get muscleAnalyticsTitle => '筋肉グループの分析';

  @override
  String get muscleAnalyticsComingSoon => '筋肉量とヒートマップ (近日公開予定)';

  @override
  String get sectionPerformance => 'パフォーマンスとPR';

  @override
  String get metricsRecentPrs => '最近のPR';

  @override
  String get metricsVolumeLifted => 'ボリューム';

  @override
  String get metricsMostImproved => '最も改善された';

  @override
  String get exerciseAnalyticsTitle => '運動分析';

  @override
  String get exerciseAnalyticsSubtitle => '特定の演習を検索して分析する';

  @override
  String get prDashboardTitle => 'PRダッシュボード';

  @override
  String get prDashboardComingSoon => '記録と進捗状況 (近日公開予定)';

  @override
  String get exerciseAnalyticsComingSoon => 'エクササイズの検索と特定のトレンド (近日公開)';

  @override
  String get sectionRecovery => '回復';

  @override
  String get metricsMuscleReadiness => '筋肉の準備状態';

  @override
  String get recoveryTrackerTitle => '回復トラッカー';

  @override
  String get recoveryTrackerComingSoon => '筋肉の準備と疲労 (近日公開予定)';

  @override
  String get recoveryOverallInsufficientData => '回復に関する洞察を得るにはまだ十分なデータがありません';

  @override
  String recoveryHubCountsSummary(int recovering, int ready, int fresh) {
    return '回復中: $recovering 準備完了: $ready 新鮮: $fresh';
  }

  @override
  String get recoveryHubNoDataSummary => 'ワークアウトを記録し続けて、回復に関する洞察を引き出します。';

  @override
  String get recoveryByMuscleTitle => '筋肉による回復';

  @override
  String get recoveryStateRecovering => '回復';

  @override
  String get recoveryStateReady => '準備ができて';

  @override
  String get recoveryStateFresh => '新鮮な';

  @override
  String get recoveryStateUnknown => '未知';

  @override
  String recoveryReadyInHours(int hours) {
    return 'あと約$hours時間でトレーニング可能';
  }

  @override
  String recoveryFreshInHours(int hours) {
    return 'あと約$hours時間でフレッシュな状態';
  }

  @override
  String get recoveryStillRecovering => '回復中';

  @override
  String get recoveryReadyForNormalTraining => '通常のトレーニングが可能';

  @override
  String get recoveryFreshForFullTraining => 'フレッシュ・十分な負荷でトレーニング可能';

  @override
  String get recoveryDetailLastSession => '直近のセッション';

  @override
  String get recoveryNoRecentLoad => '記録された有意な負荷はありません';

  @override
  String get recoveryDetailEquivalentSets => '相当セット';

  @override
  String get recoveryDataConfidence => 'データ信頼度';

  @override
  String get recoveryDetailEligibleSets => '対象セット';

  @override
  String get recoveryDetailResidualLoad => '残存負荷';

  @override
  String get recoveryDetailDirectLoad => '直接負荷';

  @override
  String get recoveryDetailIndirectLoad => '間接負荷';

  @override
  String get recoveryDetailAverageRir => '平均RIR';

  @override
  String get recoveryDetailAverageRpe => '平均RPE';

  @override
  String get recoveryMovementPatterns => '動作パターン';

  @override
  String get recoveryDetailForecast => '見通し';

  @override
  String get recoveryDetailRirData => 'RPEデータ';

  @override
  String recoveryCompactHours(int hours) {
    return '約$hours時間';
  }

  @override
  String recoverySessionLoadAndAge(String load, int hours) {
    return '負荷 $load 単位・$hours時間前';
  }

  @override
  String recoveryLastSessionDetails(String load, int hours) {
    return '直近のセッション: 負荷 $load 単位・$hours時間前';
  }

  @override
  String recoveryRirCoverage(int covered, int total) {
    return 'RPEを記録したセット: $covered/$total';
  }

  @override
  String recoveryLastLoadedHours(int hours) {
    return '最後に大幅に読み込まれた: $hours 時間前';
  }

  @override
  String get recoveryFatigueContextHigh => '疲労の状況: 高いセッション疲労';

  @override
  String get recoveryFatigueContextBaseline => '疲労のコンテキスト: ベースラインセッション疲労';

  @override
  String recoveryExplanationWithHighFatigue(String muscle, int hours) {
    return '$muscle: 最後に大幅にロードされたのは $hours 時間前で、セッション疲労が高くなっています。';
  }

  @override
  String recoveryExplanationBasic(String muscle, int hours) {
    return '$muscle: 最後に大幅にロードされたのは $hours 時間前です。';
  }

  @override
  String get recoveryHeuristicDisclaimer =>
      'これは、最近の大幅な読み込みとセッションの労力に基づいた保守的なヒューリスティックです。これは医学的な回復測定ではありません。';

  @override
  String get recoveryReadinessLabel => '準備完了';

  @override
  String recoveryRecentLoad(String sets) {
    return '最終ロード: $sets 個の同等のセット';
  }

  @override
  String recoveryLastLoadPressure(String level) {
    return '最終負荷圧力: $level';
  }

  @override
  String get recoveryPressureLow => '低い';

  @override
  String get recoveryPressureModerate => '適度';

  @override
  String get recoveryPressureHigh => '高い';

  @override
  String get recoveryPressureVeryHigh => '非常に高い';

  @override
  String recoveryCurrentWindow(int recoveringUpper, int readyUpper) {
    return '現在のウィンドウ: 約 $recoveringUpper 時間まで回復中、約 $readyUpper 時間まで準備完了。';
  }

  @override
  String recoveryWindowHeuristic(int from, int to) {
    return '現在の時間枠: 約 $from 時間まで回復中、約 $to 時間まで準備完了。';
  }

  @override
  String get recoveryRadarHeuristicCaption =>
      '筋肉ごとの現在の準備状態のレーダー概要。ステータス バッジは依然として主要なシグナルです。';

  @override
  String get recoveryNoDataBody => '筋肉の回復を推定するには、十分なトレーニング負荷がまだ記録されていません。';

  @override
  String get sectionBodyNutrition => '身体と栄養';

  @override
  String get statisticsSectionTraining => 'トレーニング';

  @override
  String get statisticsSectionBody => '体';

  @override
  String get statisticsEditCardsTitle => '統計を編集';

  @override
  String get statisticsPinnedTitle => 'ピン留め済み';

  @override
  String get statisticsAddCardsTitle => 'その他の統計';

  @override
  String get statisticsMicronutrientsTitle => '微量栄養素';

  @override
  String get statisticsMicronutrientsCoverage => 'BLS食品の記録のみが対象です';

  @override
  String get statisticsMicronutrientsPreviewSubtitle => 'ビタミン、ミネラルなどの栄養素';

  @override
  String get statisticsMicronutrientsNoData => 'BLS食品の記録はまだありません';

  @override
  String get statisticsAveragePerLoggedDay => '記録日の平均';

  @override
  String get statisticsMicronutrientsLoggedDays => '記録日';

  @override
  String statisticsMicronutrientsNutrientCoverage(int count) {
    return '$count日分のデータ';
  }

  @override
  String get diaryMicronutrientsAction => 'この日の微量栄養素を見る';

  @override
  String get statisticsWaterDailyAverage => '1日平均';

  @override
  String get statisticsWaterNoData => '飲み物の記録はまだありません';

  @override
  String statisticsWaterGoalProgress(int percent) {
    return '1日の目標の$percent%';
  }

  @override
  String get statisticsActivityCategory => 'アクティビティ';

  @override
  String get statisticsPinnedEmptyHint => 'ここに表示する統計を下から追加してください。';

  @override
  String get statisticsAllDataTitle => 'すべてのデータ';

  @override
  String get statisticsAllDataAction => 'すべてのデータを表示';

  @override
  String get statisticsRemoveCard => '統計を削除';

  @override
  String get statisticsEnableStepTrackingHint => '設定で歩数追跡を有効にする';

  @override
  String get statisticsNoStepDataYet => 'まだ歩数データが​​ありません';

  @override
  String get statisticsTotalSteps => '総ステップ数';

  @override
  String get statisticsLast7Days => '過去 7 日間';

  @override
  String get statisticsLast30Days => '過去 30 日間';

  @override
  String get statisticsLast3Months => '過去 3 か月';

  @override
  String get statisticsLast6Months => '過去6ヶ月';

  @override
  String get metricsCurrentWeight => '現在の体重';

  @override
  String get metricsAvgCalories => '平均カロリー';

  @override
  String get placeholderWeightTrend => '重量傾向折れ線グラフ';

  @override
  String get exerciseAnalyticsPrsLabel => '個人記録';

  @override
  String get exerciseAnalyticsTrendsLabel => 'トレンド';

  @override
  String get exerciseAnalyticsNoData => 'この演習には追跡データがありません。';

  @override
  String get exerciseAnalyticsNotEnoughData => 'データが不十分です';

  @override
  String get exerciseAnalyticsChartWeight => '経時的な重量 (kg)';

  @override
  String get exerciseAnalyticsChartVolume => '経時的な体積 (kg)';

  @override
  String get exerciseAnalyticsChartSets => '時間の経過に伴うセット';

  @override
  String get exerciseMetricMaxWeight => '最大重量';

  @override
  String get exerciseMetricVolume => '音量';

  @override
  String get exerciseMetricEst1RM => 'EST（東部基準時。 1RM';

  @override
  String get exerciseMetricDistance => '距離';

  @override
  String get exerciseMetricDuration => '時間';

  @override
  String get exerciseMetricPace => 'ペース';

  @override
  String get prBannerBestMaxWeight => 'ベスト最大体重';

  @override
  String get prBannerBestVolumeSet => 'ベストボリュームセット';

  @override
  String get prBannerBest1RM => 'ベスト 1-Rep Max';

  @override
  String get newPersonalRecordLabel => '新しい自己記録';

  @override
  String get prBadgeTooltip => '自己新記録更新！';

  @override
  String get workoutSummaryNewRecordsTitle => '新しい記録';

  @override
  String get workoutRecordsTitle => '記録';

  @override
  String get allTimeRecordsLabel => '歴代記録';

  @override
  String get recentActivityLabel => '最近の活動';

  @override
  String get prsByRepRangeLabel => '担当範囲別のベストセット';

  @override
  String get volumeAnalyticsTitle => 'ボリューム分析';

  @override
  String get weeklyTonnageLabel => '週間トン数';

  @override
  String get volumeByMuscleLabel => '筋肉グループ別';

  @override
  String get topExercisesLabel => 'トップのエクササイズ';

  @override
  String get thisWeekLabel => '今週';

  @override
  String get avgPerWeekLabel => '平均/週';

  @override
  String get streakLabel => 'ストリーク';

  @override
  String get trainingCalendarLabel => 'トレーニングカレンダー';

  @override
  String get workoutsPerWeekLabel => '週あたりのワークアウト数';

  @override
  String get totalWorkoutsLabel => '合計';

  @override
  String get weeksLabel => '週間';

  @override
  String get tonnageKgLabel => 'トン数(kg)';

  @override
  String get noWorkoutDataLabel => 'まだトレーニングデータがありません。ログを開始して統計を確認します。';

  @override
  String get analyticsSectionVolumeMuscles => 'ボリュームと筋肉グループ';

  @override
  String get analyticsSectionPerformanceRecords => 'パフォーマンスと記録';

  @override
  String get analyticsTopVolume => 'トップトレーニング済み';

  @override
  String get analyticsLowestVolume => '最低音量';

  @override
  String get analyticsRecentRecords => '最近の記録';

  @override
  String get analyticsNewBestPerformances => '新しい自己ベスト';

  @override
  String get analyticsTop => 'トップ';

  @override
  String analyticsLastWeeks(int weeks) {
    return '直近$weeks週間';
  }

  @override
  String get analyticsMuscleGroups => '筋肉グループ';

  @override
  String get analyticsStrongestBreakthrough => '最大の進歩';

  @override
  String get analyticsRecordOverview => '記録の概要';

  @override
  String get analyticsRecentlySet => '最近達成';

  @override
  String get analyticsByRepetitionRange => '回数別';

  @override
  String analyticsPerfWithReps(String weight, int reps, Object unit) {
    return '$weight $unit x $reps';
  }

  @override
  String get analyticsKgThisWeek => 'kg（今週）';

  @override
  String get analyticsRecoverySummary => '3 回復中、8 準備完了';

  @override
  String get analyticsViewDetails => '詳細を見る';

  @override
  String get analyticsRepRangeSuffix => '担当者';

  @override
  String get analyticsNoRecordYet => 'まだ記録がありません';

  @override
  String get analyticsNoRecordsInPeriod => 'この期間に自己ベストはありません';

  @override
  String get analyticsNotableImprovements => '注目すべき改善点';

  @override
  String get analyticsNoPrTrendInWindow => 'この分野ではまだ明確な PR 傾向はありません。';

  @override
  String analyticsE1rmProgress(String previous, String recent, Object unit) {
    return 'e1RM $previous -> $recent $unit';
  }

  @override
  String get analyticsUnitKg => 'kg';

  @override
  String get analyticsUnitSets => 'セット';

  @override
  String get analyticsViewLabel => 'ビュー';

  @override
  String get analyticsViewChart => 'グラフ';

  @override
  String get analyticsViewOverview => '概要';

  @override
  String get analyticsVolumeWeeklyAverage => '週平均';

  @override
  String get analyticsVolumeTotal => '合計';

  @override
  String get analyticsSwitchToChart => 'グラフを表示';

  @override
  String get analyticsSwitchToOverview => '概要を表示';

  @override
  String get analyticsViewWeek => '週';

  @override
  String get analyticsViewMonth => '月';

  @override
  String get analyticsViewByExercise => '運動による';

  @override
  String get analyticsViewByMuscle => '筋肉グループ別';

  @override
  String get analyticsMetricLabel => 'メトリック';

  @override
  String get analyticsMovedWeightKg => '移動重量(kg)';

  @override
  String get analyticsWorkSets => 'ワークセット';

  @override
  String get analyticsVolumeContextWithSets =>
      '移動重量 = 重量 x 回数カウントベースのロードのワークセットに切り替えます。';

  @override
  String get analyticsVolumeContextTonnageOnly =>
      'このビューでは、移動した重量 (重量 x 回数) を使用します。';

  @override
  String get analyticsKpisHeader => 'KPI';

  @override
  String get analyticsTrainingDaysPerWeek => 'トレーニング日 / 週';

  @override
  String get analyticsLast4Weeks => '過去4週間';

  @override
  String get analyticsRhythm => 'リズム';

  @override
  String get analyticsVsPrior4Weeks => '過去 4 週間との比較';

  @override
  String get analyticsRollingConsistency => 'ローリング一貫性';

  @override
  String get analyticsWeeksAtLeast2Workouts => '少なくとも2回のセッションで週に1回';

  @override
  String get analyticsInTimeframe => '対象期間内';

  @override
  String get analyticsVsPriorPeriod => '前期間比';

  @override
  String get analyticsCalendarExplainer => '色の濃さが1日あたりのセッション数を示します。';

  @override
  String get analyticsSelectDayPrompt => 'セッション数を検査する日を選択します。';

  @override
  String analyticsSelectedDayWorkouts(String date, int count) {
    return '$date: $count セッション';
  }

  @override
  String get analyticsTotalSessions => '合計セッション数';

  @override
  String get analyticsPlaceholderWeightValue => '体重値';

  @override
  String get analyticsPlaceholderWeightTrend => '体重傾向';

  @override
  String get analyticsPlaceholderCaloriesValue => 'カロリー値';

  @override
  String get analyticsPlaceholderCaloriesUnit => 'kcal/日';

  @override
  String get analyticsMuscleWeeklySets => 'ウィークリーセット';

  @override
  String get analyticsMuscleTopFrequency => 'トップ周波数';

  @override
  String get analyticsPerWeekAbbrev => '週';

  @override
  String get analyticsKeepTrackingUnlockInsights => '追跡を続けて洞察を引き出します。';

  @override
  String get analyticsGuidanceNoClearWeakPoint => 'ガイダンス: この時期に明確な弱点はありません。';

  @override
  String analyticsGuidanceLowerEmphasis(String muscles) {
    return 'ガイダンス: 最近では $muscles に重点を置きます。';
  }

  @override
  String get analyticsPeriodLabel => '期間';

  @override
  String get analyticsCoverageMuscles => '筋肉';

  @override
  String get analyticsCoverageMovementPatterns => '動作パターン';

  @override
  String get analyticsWorkingSetsByMuscle => '筋肉別ワーキングセット';

  @override
  String get analyticsWorkingSetsByPattern => '動作パターン別ワーキングセット';

  @override
  String get analyticsPrimaryMuscleCoverageCaption =>
      '主働筋に対する完了済みの通常セットと限界セットのみを表示します。';

  @override
  String get analyticsMovementPatternCoverageCaption =>
      '動作パターン別の完了済み通常セットと限界セットを表示します。';

  @override
  String get analyticsUnclassified => '未分類';

  @override
  String get analyticsPatternOther => 'その他';

  @override
  String analyticsAverageWorkingSetsPerWeek(String value) {
    return '週平均 $value ワーキングセット';
  }

  @override
  String get analyticsFrequencyWorkingSetFooter =>
      '頻度は、その筋肉に対して少なくとも1つのワーキングセットを行った日を数えます。';

  @override
  String analyticsAverageFrequencyPerWeek(String value) {
    return '平均頻度: 週 $value 回';
  }

  @override
  String analyticsTotalWorkingSets(String value) {
    return '$value ワーキングセット';
  }

  @override
  String get analyticsEquivalentSetsExplainer =>
      '同等のハード セットでは、プライマリ x1.0 とセカンダリ x0.3 の重み付けが使用されます。頻度は、同等のセットが 1.0 以上に達した日のみをカウントします。';

  @override
  String get analyticsWeeklySetsByMuscle => 'Ø 筋肉別週次セット';

  @override
  String get analyticsFrequencyByMuscle => '筋肉別の頻度';

  @override
  String get analyticsRecentDistributionHeatmap => '最近の配布ヒートマップ';

  @override
  String get analyticsRadarOverviewTitle => 'レーダーの概要';

  @override
  String get analyticsRadarVolumeCaption => '筋肉全体の相対的な体積分布を表示して、一目でわかる概要を示します。';

  @override
  String get analyticsGuidanceTitle => 'ガイダンス';

  @override
  String get analyticsGuidanceDirectionalDisclaimer =>
      'これは、最新のセット分布に基づいた方向性のガイダンスであり、絶対的な診断ではありません。';

  @override
  String get analyticsGuidanceSoftenedDisclaimer =>
      '十分なデータが利用可能になるまで、洞察は意図的に緩和されます。';

  @override
  String analyticsWeekTotalEquivalentSets(String value) {
    return 'Ø 1週当たり $value 相当セット';
  }

  @override
  String get analyticsFrequencyRuleFooter =>
      '頻度は、筋肉が同等のセット数 >= 1.0 に達した日のみをカウントします。';

  @override
  String liveWorkoutE1rmCurrentSet(String value, Object unit) {
    return 'e1RM $value $unit';
  }

  @override
  String liveWorkoutE1rmBestSession(String value, Object unit) {
    return 'このセッションの最高の e1RM: $value $unit';
  }

  @override
  String liveWorkoutE1rmVsLastSession(String delta, Object unit) {
    return '前回のセッションとの比較: $delta $unit';
  }

  @override
  String get bodyNutritionCorrelationTitle => '身体と栄養のトレンド';

  @override
  String get metricsWeightChange => '体重の変化';

  @override
  String get analyticsKcalPerDay => 'kcal/日';

  @override
  String get analyticsDaysWithWeightData => '体重が重い日々';

  @override
  String get analyticsDayUnitLabel => '日';

  @override
  String get analyticsPerDayLabel => '1日あたり';

  @override
  String get analyticsEffectiveRangeLabel => '有効範囲';

  @override
  String get analyticsAxisXLabel => '×';

  @override
  String get analyticsAxisYLabel => 'Y';

  @override
  String get analyticsHighConfidenceLabel => 'より信頼性の高いパターン';

  @override
  String get analyticsLowConfidenceLabel => '信頼度の低いパターン';

  @override
  String get analyticsObservedPatternLabel => '観察されたパターン';

  @override
  String get analyticsBodyNutritionTrendContext => '経時的な体重とカロリー';

  @override
  String analyticsBodyNutritionTrendContextHint(Object unit) {
    return 'グラフは、同じ空間に収まるように各系列を拡大縮小します。ツールチップには生の $unit と kcal の値が表示されます。';
  }

  @override
  String analyticsBodyNutritionNormalizedHint(Object unit) {
    return 'グラフは、同じスペースに収まるように体重とカロリーをスケールします。ツールチップには生の $unit と kcal の値が表示されます。';
  }

  @override
  String analyticsBodyNutritionTotalWeightLabel(Object unit) {
    return '総重量($unit)';
  }

  @override
  String get analyticsBodyNutritionTotalCaloriesLabel => '総カロリー（kcal）';

  @override
  String analyticsWeightTrendLabel(String unit) {
    return '重量($unit)';
  }

  @override
  String get analyticsCaloriesTrendLabel => 'カロリー(kcal)';

  @override
  String get analyticsInterpretationTitle => '解釈';

  @override
  String get analyticsBodyNutritionConfidenceHighHint =>
      'この範囲のデータ カバレッジは、より信頼性の高いパターン読み取りに十分な強度を持っています。';

  @override
  String get analyticsBodyNutritionConfidenceModerateHint =>
      'データ範囲は中程度です。傾向は便利なコンテキストですが、より強い確信を得るためにログを記録し続けてください。';

  @override
  String get analyticsBodyNutritionConfidenceLowHint =>
      'この範囲のデータ範囲はまだ限られているため、これを初期のコンテキストとして扱ってください。';

  @override
  String get analyticsBodyNutritionLowConfidenceNudge =>
      '自信を高めるために、体重とカロリーを定期的に記録してください。';

  @override
  String get analyticsBodyNutritionInterpretationConfidenceHigh =>
      '解釈の信頼度: 高い。これは、直接の原因を説明するものではなく、傾向のコンテキストとして使用してください。';

  @override
  String get analyticsBodyNutritionInterpretationConfidenceLow =>
      '解釈の信頼度: 低い。これを初期のパターン信号として使用し、追跡を続けます。';

  @override
  String get analyticsCorrelationDisclaimer =>
      'このビューはトレンドのコンテキストを提供します。カロリーの変化が体重の変化を直接引き起こしたということは証明されていません。';

  @override
  String get analyticsInsightStableWeightCaloriesUp =>
      '体重の傾向は安定していますが、平均カロリーは増加しています。';

  @override
  String get analyticsInsightWeightUpCaloriesUp =>
      '平均摂取カロリーの増加に伴い、体重も増加傾向にあります。';

  @override
  String get analyticsInsightCaloriesDownWeightStable =>
      '最近のカロリー削減では、体重の傾向はまだ明確に変化していません。';

  @override
  String get analyticsInsightWeightDownCaloriesDown =>
      '平均摂取カロリーの低下に伴い、体重も減少傾向にあります。';

  @override
  String get analyticsInsightMixedPattern => '体重とカロリーの傾向は混在しており、まだ明確な関係はありません。';

  @override
  String get analyticsInsightNotEnoughData =>
      '意味のある傾向を読み取るには、まだ十分な一貫したデータがありません。';

  @override
  String get analyticsModerateConfidenceLabel => '中程度の信頼パターン';

  @override
  String get analyticsInsufficientConfidenceLabel => 'データの信頼性が不十分';

  @override
  String get analyticsTrendRising => '上昇中';

  @override
  String get analyticsTrendFalling => '落ちる';

  @override
  String get analyticsTrendStable => '安定した';

  @override
  String get analyticsTrendUnclear => '不明瞭';

  @override
  String get analyticsRelationshipAlignedCut => '摂取量の低下と体重の減少は一致します。';

  @override
  String get analyticsRelationshipAlignedBulk => '摂取量の増加と体重の増加は一致しています。';

  @override
  String get analyticsRelationshipStableMaintenance => '体重と摂取量は概ね安定しているようだ。';

  @override
  String get analyticsRelationshipMixed => '信号が混在しているか遅延しています。';

  @override
  String get analyticsRelationshipInsufficient =>
      'パターンを分類するにはまだ十分な一貫した重複がありません。';

  @override
  String analyticsBasedOnDataCoverage(int weightDays, int calorieDays) {
    return '$weightDays 回の体重測定と $calorieDays 回のカロリー日数に基づきます';
  }

  @override
  String get restTimerNotificationTitle => '休憩終了';

  @override
  String get restTimerNotificationBody => '一時停止タイマーが終了しました。次のセットに向けて準備完了。';

  @override
  String get onboardingContinueSetup => 'プロファイルのセットアップ';

  @override
  String get onboardingRestoreFromBackup => 'バックアップから復元';

  @override
  String get onboardingRestoreImporting => 'バックアップをインポートしています...';

  @override
  String get onboardingRestoreSuccess => 'バックアップが正常に復元されました。';

  @override
  String get onboardingRestoreFailed => 'インポートに失敗しました。ファイルを確認して再試行してください。';

  @override
  String get onboardingRestoreFromICloud => 'iCloudから復元';

  @override
  String get onboardingRestoreICloudSuccess => 'iCloudバックアップが正常に復元されました。';

  @override
  String get onboardingRestoreICloudFailed =>
      'iCloudの復元に失敗しました。接続を確認して再試行してください。';

  @override
  String get finishWorkoutTitleLabel => 'ワークアウトのタイトル';

  @override
  String get finishWorkoutNotesLabel => '注記 (オプション)';

  @override
  String get finishWorkoutNotesHint => 'トレーニングはどうでしたか？';

  @override
  String get sleepSectionTitle => '寝る';

  @override
  String get sleepSectionSubtitleDayEntry => '一日の概要と詳細のドリルダウン';

  @override
  String get sleepSectionSubtitleAllEntry => '睡眠の日、週、月のビューはこのエントリから利用できます';

  @override
  String get sleepScopeDay => '日';

  @override
  String get sleepScopeWeek => '週';

  @override
  String get sleepScopeMonth => '月';

  @override
  String get sleepWeekSummaryTitle => '週の概要';

  @override
  String get sleepMonthSummaryTitle => '月の概要';

  @override
  String get sleepSleepWindowTitle => 'スリープウィンドウ';

  @override
  String get sleepDailyScoreTitle => '毎日のスコア';

  @override
  String get sleepMonthDailyScoreStatesTitle => '毎日のスコアの状態';

  @override
  String sleepMeanScoreLabel(String value) {
    return '平均スコア: $value';
  }

  @override
  String get sleepHubScoreLabel => '睡眠スコア';

  @override
  String get sleepHubAverageLabel => '平均';

  @override
  String get sleepHubBedtimeLabel => '就寝時間';

  @override
  String get sleepHubInterruptionsLabel => '中断';

  @override
  String sleepHubInterruptionsSummary(int count, String duration) {
    return '$count 回の目覚め、合計 $duration';
  }

  @override
  String sleepWeekdayAvgDurationLabel(String value) {
    return '平日の平均所要時間: $value';
  }

  @override
  String sleepWeekendAvgDurationLabel(String value) {
    return '週末の平均所要時間: $value';
  }

  @override
  String get sleepWeekNoScoredNights => '今週はまだ獲得可能な睡眠日数がありません。';

  @override
  String get sleepMonthNoScoredNights => '今月はまだスコア付き睡眠を利用できません。';

  @override
  String get sleepSettingsSectionTitle => '寝る';

  @override
  String get sleepEnableTrackingTitle => '睡眠追跡を有効にする';

  @override
  String get sleepEnableTrackingSubtitle =>
      'Health Connect / HealthKit から睡眠と夜間の心拍数を読み取る';

  @override
  String get sleepHealthConnectionStatusTitle => 'ヘルス接続ステータス';

  @override
  String get sleepRequestAccessTitle => 'アクセスをリクエストする';

  @override
  String get sleepRequestAccessSubtitle => '睡眠/心拍数の許可をリクエストまたは再リクエストする';

  @override
  String get sleepImportNowTitle => '今すぐ睡眠データをインポートする';

  @override
  String get sleepImportNowSubtitle => '利用可能なすべての睡眠データをインポートします (常時)';

  @override
  String get sleepRawImportsTitle => '未加工の睡眠インポートを表示する';

  @override
  String get sleepRawImportsSubtitle => '最近のヘルスコネクト ペイロードを表示する';

  @override
  String get sleepDataStatusTitle => 'データステータス';

  @override
  String get sleepDataStatusSubtitle =>
      '許可が付与されました。まだスリープが表示されない場合は、以下の手動インポートを実行します。';

  @override
  String get sleepDataStatusSubtitleIos =>
      '接続はアクティブです。データが見つからない場合（インポートされたセッションが 0 の場合）、Apple Health アプリで手動で読み取り権限を確認してください。';

  @override
  String get sleepNoPermissionSubtitle => '睡眠データをインポートするには、睡眠と心拍数の権限が必要です。';

  @override
  String get sleepFeatureUnavailableTitle => '利用できない機能';

  @override
  String get sleepFeatureUnavailableSubtitle =>
      'このデバイスでは睡眠のインポートが利用できないか、ヘルスコネクトがインストールされていません。';

  @override
  String get sleepNoRawImportsFound => '未加工の睡眠インポートはまだ見つかりません。';

  @override
  String get sleepRawImportsSheetTitle => 'Raw 睡眠インポート (最新)';

  @override
  String sleepImportFinishedSessions(int count) {
    return '睡眠のインポートが完了しました ($count セッション)。';
  }

  @override
  String get sleepImportUnavailableCheckPermissions =>
      '睡眠インポートは利用できません。権限を確認してください。';

  @override
  String get sleepStatusChecking => '許可ステータスを確認しています…';

  @override
  String get sleepStatusReady => '準備ができて';

  @override
  String get sleepStatusDenied => '拒否されました';

  @override
  String get sleepStatusPartial => '部分的なアクセス';

  @override
  String get sleepStatusUnavailable => 'このデバイスでは利用できません';

  @override
  String get sleepStatusNotInstalled => 'ヘルスコネクトがインストールされていません';

  @override
  String get sleepStatusTechnicalError => '技術的なエラー';

  @override
  String get sleepConnectHealthDataTitle => '健康データを接続する';

  @override
  String get sleepConnectHealthDataMessage =>
      'HealthKit または Health Connect に接続して睡眠記録をインポートします。';

  @override
  String get sleepPermissionDeniedTitle => '許可が拒否されました';

  @override
  String get sleepPermissionDeniedMessage => 'スリープ許可が拒否されます。設定を開いてアクセスを許可します。';

  @override
  String get sleepSourceUnavailableTitle => 'ソースが利用できません';

  @override
  String get sleepSourceUnavailableMessage =>
      '睡眠データ ソースが利用できないか、このデバイスにインストールされていません。';

  @override
  String get sleepEmptyDayNoData => 'この日の睡​​眠データはありません。';

  @override
  String get sleepEmptyDayConnectMessage =>
      '設定で Health Connect/HealthKit に接続し、最近の睡眠データをインポートします。';

  @override
  String get sleepOpenSettingsButton => '設定を開く';

  @override
  String get sleepImportNowButton => '今すぐインポート';

  @override
  String get sleepImportFinishedRefreshing => '睡眠のインポートが完了しました。爽やかな...';

  @override
  String get sleepImportUnavailableSettingsHint =>
      '睡眠インポートは利用できません。設定で権限を確認してください。';

  @override
  String get sleepTimelineTitle => 'タイムライン';

  @override
  String get sleepTimelineUnavailable => 'この夜のステージタイムラインはありません。';

  @override
  String get sleepSessionTypeCore => 'コアスリープ';

  @override
  String get sleepSessionTypeNap => '昼寝';

  @override
  String get sleepIntervalsDrawerTitle => '睡眠間隔';

  @override
  String get sleepStageDeepLabel => '深い';

  @override
  String get sleepStageLightLabel => 'ライト';

  @override
  String get sleepStageRemLabel => 'レム';

  @override
  String get sleepStageAwakeLabel => '起きている';

  @override
  String get sleepScoreCardTitle => '睡眠の質';

  @override
  String get sleepScoreUnavailableForNight => 'この夜のスコアは利用できません。';

  @override
  String sleepScoreCompletenessLabel(String value) {
    return 'スコアの完全性: $value';
  }

  @override
  String get sleepQualityGood => '良い';

  @override
  String get sleepQualityAverage => '平均';

  @override
  String get sleepQualityPoor => '貧しい';

  @override
  String get sleepQualityUnavailable => '利用不可';

  @override
  String get sleepQualitySubtitleGood => '一夜にして回復は堅調に見えた。';

  @override
  String get sleepQualitySubtitleAverage => '睡眠はまあまあでしたが、改善の余地がありました。';

  @override
  String get sleepQualitySubtitlePoor => '今夜の回復シグナルは弱かった。';

  @override
  String get sleepQualitySubtitleUnavailable => '今夜得点するにはデータが足りません。';

  @override
  String get sleepQualityRegularityNotContributing =>
      '規則性は寄与しませんでした (有効日が 5 日未満)。';

  @override
  String get sleepQualityRegularityPreliminary => '定期性は暫定的なものです (5 ～ 6 日間有効)。';

  @override
  String sleepQualityRegularityStable(int days) {
    return '規則性は安定しています ($days 日)。';
  }

  @override
  String sleepRegularityNightView(int count) {
    return '$count-夜景';
  }

  @override
  String get sleepMetricUnavailable => '利用不可';

  @override
  String get sleepMetricDurationTitle => '間隔';

  @override
  String get sleepMetricHeartRateTitle => '心拍';

  @override
  String get sleepMetricRegularityTitle => '規則性';

  @override
  String get sleepMetricDepthTitle => '深さ';

  @override
  String get sleepMetricInterruptionsTitle => '中断';

  @override
  String get sleepMetricDepthLowConfidence => '低い信頼性';

  @override
  String get sleepMetricDepthStagesAvailable => '利用可能なステージ';

  @override
  String get sleepDurationUnavailable => '期間データは利用できません。';

  @override
  String get sleepDurationStatusWithinTarget => '目標内';

  @override
  String get sleepDurationStatusBelowTarget => '目標を下回る';

  @override
  String get sleepDurationSubtitle => 'この夜の合計睡眠時間。';

  @override
  String get sleepDurationBenchmarkHint =>
      '成人の場合、通常は約 7 ～ 9 時間で最も効果が得られます。このベンチマークは、あなたの夜がその範囲内に位置するかを確認するのに役立ちます。';

  @override
  String get sleepDepthUnavailable => '深度データは利用できません。';

  @override
  String get sleepDepthConfidenceTooLow =>
      'ステージの信頼性が低すぎるため、信頼性の高い深さの内訳が得られません。';

  @override
  String get sleepDepthBreakdownUnavailable => 'この夜のステージ時間の内訳は表示されません。';

  @override
  String get sleepDepthRatingRestorative => '回復力のある';

  @override
  String get sleepDepthRatingLightLeaning => 'ライト寄り';

  @override
  String sleepDepthStageConfidenceLabel(String value) {
    return 'ステージの信頼度: $value';
  }

  @override
  String get sleepDepthSubtitle => '派生したタイムライン セグメントに基づいたステージ配信。';

  @override
  String get sleepInterruptionsUnavailable => '中断データは利用できません。';

  @override
  String get sleepInterruptionsStatusNoneDetected => '何も検出されませんでした';

  @override
  String get sleepInterruptionsStatusDetected => '検出されました';

  @override
  String get sleepInterruptionsSubtitle => '予選のウェイク中断は一晩中。';

  @override
  String get sleepInterruptionsTotalWakeDuration => '合計ウェイク持続時間';

  @override
  String get sleepInterruptionsFootnote => 'このビューには、派生解析出力からの適格な割り込みのみが含まれます。';

  @override
  String get sleepRegularityUnavailable => '規則性データは利用できません。';

  @override
  String sleepRegularityNightRange(int count) {
    return '$count 泊の範囲';
  }

  @override
  String get sleepRegularityStatusSufficientTrend => '十分なトレンドデータ';

  @override
  String get sleepRegularityStatusLimitedTrend => '限られたトレンドデータ';

  @override
  String get sleepRegularitySubtitle => '最近の夜の就寝時間と起床時間帯。';

  @override
  String get sleepRegularityAverageBedtime => '平均就寝時間';

  @override
  String get sleepRegularityAverageWake => '平均航跡';

  @override
  String get sleepHeartRateUnavailable => '睡眠時の心拍数データは利用できません。';

  @override
  String get sleepHeartRateStatusNoSampleSeries => 'この夜のサンプル シリーズはありません';

  @override
  String get sleepHeartRateStatusBaselineNotEstablished => 'ベースラインが確立されていない';

  @override
  String get sleepHeartRateStatusComparisonUnavailable => 'ベースライン比較は利用できません';

  @override
  String get sleepHeartRateStatusBelowBaseline => 'ベースラインを下回る';

  @override
  String get sleepHeartRateStatusAboveBaseline => 'ベースラインより上';

  @override
  String get sleepHeartRateNoSamplesText => 'この夜の持続睡眠心拍数サンプルは利用できません。';

  @override
  String get sleepHeartRateBaselineNotEstablishedText =>
      'ベースラインはまだ確立されていません。これは中立的なものであり、早い段階で予想されています。';

  @override
  String get sleepHeartRateComparisonUnavailableText =>
      '現在、今夜のベースライン比較は利用できません。';

  @override
  String sleepHeartRateDeltaText(String direction, String delta, String unit) {
    return 'あなたの睡眠心拍数は、$delta $unit による $direction ベースラインです。';
  }

  @override
  String get sleepHeartRateDirectionBelow => '下に';

  @override
  String get sleepHeartRateDirectionAbove => 'その上';

  @override
  String get sleepHeartRateComparedBaselineSubtitle => '確立された睡眠ベースラインと比較します。';

  @override
  String get sleepHeartRateNoBaselineSubtitle => 'ベースラインはまだ確立されていません。これは中立です。';

  @override
  String get sleepHeartRateSamplesUnavailable =>
      'この夜の心拍数サンプルは保存されませんでした。トレンドチャートは使用できません。';

  @override
  String sleepHeartRateDashedLineHint(String value, String unit) {
    return '破線はベースライン ($value $unit) を示します。';
  }

  @override
  String get sleepBpmUnit => 'BPM';

  @override
  String get sleepRawImportImportedAt => '輸入先';

  @override
  String get sleepRawImportStatus => '状態';

  @override
  String get sleepRawImportSource => 'ソース';

  @override
  String get sleepRawImportApp => 'アプリ';

  @override
  String get sleepRawImportConfidence => '自信';

  @override
  String get sleepRawImportPayload => 'ペイロード';

  @override
  String get adaptiveBodyweightTargetSectionTitle => '適応体重目標';

  @override
  String get adaptiveRecommendationSettingsSectionTitle => 'おすすめ設定';

  @override
  String get adaptiveGoalDirectionLabel => '目標の方向性';

  @override
  String get adaptiveGoalLose => '体重を減らす';

  @override
  String get adaptiveGoalMaintain => '体重を維持する';

  @override
  String get adaptiveGoalGain => '体重が増える';

  @override
  String adaptiveRatePerWeek(String value, Object unit) {
    return '$value $unit/週';
  }

  @override
  String get adaptivePriorActivityLabel => 'ベースラインの毎日の活動';

  @override
  String get adaptivePriorActivityLow => '低活性';

  @override
  String get adaptivePriorActivityModerate => '中程度の活動';

  @override
  String get adaptivePriorActivityHigh => '高い活性';

  @override
  String get adaptivePriorActivityVeryHigh => '非常に高い活性';

  @override
  String get adaptivePriorActivityHelpIntro =>
      'ベースラインの毎日のアクティビティのみ (追加の有酸素運動とは別に):';

  @override
  String get adaptivePriorActivityHelpLowLine =>
      '低: ほとんどが座って、学生/生徒またはオフィスでの日常生活。';

  @override
  String get adaptivePriorActivityHelpModerateLine => '中程度: 座る、歩く、立つの混合。';

  @override
  String get adaptivePriorActivityHelpHighLine =>
      '高: 立ったり歩いたりすることが多い、または身体を動かす仕事。';

  @override
  String get adaptivePriorActivityHelpVeryHighLine =>
      '非常に高い: 非常に動きの多い日常/仕事で、毎日の活動量が一貫して多い。';

  @override
  String get adaptiveExtraCardioLabel => 'アプリ外での追加の有酸素運動/持久力';

  @override
  String get adaptiveExtraCardioOption0 => '0時間/週';

  @override
  String get adaptiveExtraCardioOption1 => '1時間/週';

  @override
  String get adaptiveExtraCardioOption2 => '2時間/週';

  @override
  String get adaptiveExtraCardioOption3 => '3時間/週';

  @override
  String get adaptiveExtraCardioOption5 => '5時間/週';

  @override
  String get adaptiveExtraCardioOption7Plus => '週7時間以上';

  @override
  String get adaptiveExtraCardioHelp =>
      'Train Libre ワークアウトとして記録されないジョギング、ランニング、サイクリング、水泳、またはその他の持久力セッションを含めます。';

  @override
  String get onboardingAdaptiveGoalTitle => '適応型栄養学の推奨事項';

  @override
  String get onboardingAdaptiveGoalSubtitle =>
      '方向性と週次レートを設定します。控えめな開始推奨事項を作成し、それをログに合わせて調整します。';

  @override
  String get adaptiveRecommendationGenerating => '生成中...';

  @override
  String get adaptiveRecommendationRefresh => '更新の推奨';

  @override
  String get onboardingAdaptiveSummaryEmpty =>
      '目標入力を設定し、更新をタップして開始時の推奨事項をプレビューします。';

  @override
  String get onboardingAdaptiveSummaryTitle => '推奨事項のプレビュー';

  @override
  String onboardingAdaptiveSummaryCalories(int value) {
    return 'カロリー: $value kcal';
  }

  @override
  String onboardingAdaptiveSummaryProtein(int value) {
    return 'タンパク質: $value g';
  }

  @override
  String onboardingAdaptiveSummaryCarbs(int value) {
    return '炭水化物: $value g';
  }

  @override
  String onboardingAdaptiveSummaryFat(int value) {
    return '脂肪: $value g';
  }

  @override
  String onboardingAdaptiveSummaryConfidence(String value) {
    return 'データベース: $value';
  }

  @override
  String get onboardingAdaptiveSummaryApply => '毎日の目標に適用する';

  @override
  String get onboardingAdaptiveSummaryApplied => '毎日の目標に適用される';

  @override
  String get onboardingBodyFatPageTitle => '体脂肪率';

  @override
  String get onboardingBodyFatPageSubtitle =>
      'オプションのステップ: おおよその見積もりがわかっている場合は入力します。';

  @override
  String get onboardingBodyFatOptionalLabel => '体脂肪率 (オプション)';

  @override
  String get onboardingBodyFatOptionalHelper =>
      'オプション: 値がおおよそわかっている場合にのみこれを入力します。空のままでも大丈夫です。最初の推奨事項をパーソナライズするのに役立ちます。';

  @override
  String get onboardingBodyFatHelpAction => 'これはどのように推定すればよいでしょうか?';

  @override
  String get bodyFatGuidanceTitle => '体脂肪率の目安';

  @override
  String get bodyFatGuidanceIntro =>
      '体脂肪率は見た目からは大まかにしか推定できません。これは単なるオリエンテーションであり、正確な診断ではありません。';

  @override
  String get bodyFatGuidanceDisclaimer =>
      '筋肉量、脂肪分布、遺伝、水分保持、姿勢、照明などにより、同じ体脂肪レベルでも外観は大きく異なります。';

  @override
  String get bodyFatGuidanceSexLabel => '参照性別';

  @override
  String bodyFatGuidancePercent(int percent) {
    return '$percent％';
  }

  @override
  String get bodyFatGuidanceMale10 => '非常に無駄がなく、明確な定義。';

  @override
  String get bodyFatGuidanceMale15 => 'アスレチック、目に見えて定義されています。';

  @override
  String get bodyFatGuidanceMale20 => 'スポーティで少し柔らかめ。';

  @override
  String get bodyFatGuidanceMale25 => '鮮明度は低くなり、ウエストとお腹が柔らかくなります。';

  @override
  String get bodyFatGuidanceMale30 => '明らかに柔らかく、丸くなりました。';

  @override
  String get bodyFatGuidanceMale35 => '非常に柔らかく、目に見える鮮明さはほとんどありません。';

  @override
  String get bodyFatGuidanceMale40 => '非常に丸い外観で、目に見える輪郭はありません。';

  @override
  String get bodyFatGuidanceFemale15 => '非常に無駄がなく、非常に明確です。';

  @override
  String get bodyFatGuidanceFemale20 => 'スリムで運動能力が高い。';

  @override
  String get bodyFatGuidanceFemale25 => 'フィット感があり、軽く柔らかい。';

  @override
  String get bodyFatGuidanceFemale30 => '柔らかく、健康的に見える平均的な運動能力から正常範囲。';

  @override
  String get bodyFatGuidanceFemale35 => '明らかに柔らかくなりました。';

  @override
  String get bodyFatGuidanceFemale40 => '全体的に明らかに柔らかく、丸みのある外観になります。';

  @override
  String get adaptiveRecommendationCardTitle => '適応型レコメンデーション';

  @override
  String get adaptiveRecommendationEmptyBody =>
      '約 1 週間体重と栄養を追跡して、週ごとの最初の推奨事項を解除します。';

  @override
  String adaptiveRecommendationGoalLine(String goal, String rate) {
    return '目標: $goal ($rate)';
  }

  @override
  String adaptiveRecommendationMaintenanceLine(int value) {
    return 'メンテナンスの推定値: $value kcal';
  }

  @override
  String adaptiveRecommendationMaintenanceRangeLine(int lower, int upper) {
    return '推定範囲: $lower～$upper kcal';
  }

  @override
  String get adaptiveRecommendationUncertaintyHintNarrow =>
      'おそらくメンテナンス範囲はかなり狭いと思われます。少人数の日勤は通常のことです。';

  @override
  String get adaptiveRecommendationUncertaintyHintModerate =>
      '現時点ではおそらくメンテナンス範囲は中程度です。毎週ある程度の動きは正常です。';

  @override
  String get adaptiveRecommendationUncertaintyHintWide =>
      'おそらくメンテナンスの範囲はまだ広いです。より安定したデータを収集している間は、これは正常な現象です。';

  @override
  String get adaptiveRecommendationStabilizingHint =>
      '私たちはお客様の最近の段階にまだ適応している段階であるため、この見積もりは通常よりも変動する可能性があります。';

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
    return 'データベース: $value';
  }

  @override
  String adaptiveRecommendationDataBasisLine(
    int windowDays,
    int weightLogs,
    int intakeDays,
  ) {
    return 'データ基準: $windowDays 日、$weightLogs 体重ログ、$intakeDays 摂取日';
  }

  @override
  String adaptiveRecommendationActiveCaloriesLine(int value) {
    return '現在のアクティブカロリー: $value kcal';
  }

  @override
  String adaptiveRecommendationCalculatedAtLine(String value) {
    return '計算値: $value';
  }

  @override
  String adaptiveRecommendationNextDueLine(String value) {
    return '次回の適応推奨事項の期限: $value';
  }

  @override
  String adaptiveRecommendationNextDueShort(String value) {
    return '次の $value';
  }

  @override
  String get adaptiveRecommendationDueNowLine => '新しい適応推奨事項は今週発表される予定です。';

  @override
  String get adaptiveRecommendationDueNowShort => '今週締め切り';

  @override
  String get adaptiveRecommendationMaintenanceLabel => 'メンテナンスの目安';

  @override
  String get adaptiveRecommendationWhyTitle => 'この提案の理由';

  @override
  String get adaptiveRecommendationWhySubtitle => '維持カロリー、データ品質、計算の詳細';

  @override
  String get adaptiveRecommendationMaintenanceSourceLabel =>
      'プロファイルの以前のログと最近のログ';

  @override
  String get adaptiveRecommendationMaintenanceUnit => 'kcal/日';

  @override
  String get adaptiveRecommendationMacroTargetsLabel => '推奨ターゲット';

  @override
  String get adaptiveRecommendationAlreadyActive => '適用済み';

  @override
  String adaptiveRecommendationTargetChange(String value) {
    return '現在値から $value';
  }

  @override
  String get adaptiveRecommendationTargetCaloriesLabel => '目標kcal';

  @override
  String get adaptiveRecommendationDataQualityLabel => 'データ品質';

  @override
  String adaptiveRecommendationTrajectoryCorrectionLine(String value) {
    return '軌道調整: $value kcal/日';
  }

  @override
  String get adaptiveRecommendationTrajectoryCorrectionExplanation =>
      '上限付きの調整により、最近の体重変化率を目標へ近づけます。';

  @override
  String get adaptiveRecommendationRecalculateNowAction => '今すぐ再計算してください';

  @override
  String get adaptiveRecommendationRecalculating => '再計算中...';

  @override
  String get adaptiveRecommendationApplying => '申請中...';

  @override
  String get adaptiveRecommendationApplyAction => '推奨事項をアクティブな目標に適用する';

  @override
  String get adaptiveRecommendationWarningCalorieFloor =>
      '推奨事項は、最小カロリー安全下限によって制限されます。申請する前に、プロフィール データと最近のログを確認してください。';

  @override
  String get adaptiveRecommendationWarningUnresolvedFood =>
      '一部の栄養エントリはカロリーを完全に解決できませんでした。適用する前に最近のログを確認してください。';

  @override
  String get adaptiveRecommendationWarningLargeAdjustment =>
      '大きな調整が検出されました。申請する前に、最近のログ記録の完了状況を確認してください。';

  @override
  String get adaptiveRecommendationWarningMacroConstrained =>
      'マクロ分割はカロリー予算によって制約されました。目標レートが強すぎるかどうかを確認してください。';

  @override
  String get adaptiveRecommendationWarningConservative =>
      'レビューの提案: データのばらつきのため、推奨事項は保守的に調整されました。';

  @override
  String get adaptiveRecommendationDataBasisHintDefault =>
      '食事と体重の記録、および推定の安定性を考慮しています。';

  @override
  String get adaptiveRecommendationDataBasisHintPriorOnly =>
      '信頼できる評価に必要なデータが現在不足しています。';

  @override
  String get adaptiveRecommendationDataBasisHintSparseWeight =>
      '最近の体重ログはまばらであるため、傾向の品質は限られています。';

  @override
  String get adaptiveRecommendationDataBasisHintSparseIntake =>
      '最近の取り込みログはまばらであるため、メンテナンスの推論には限界があります。';

  @override
  String get adaptiveRecommendationDataBasisHintSparseWeightAndIntake =>
      '最近の体重と摂取量のログがまばらであるため、この推奨事項はより保守的です。';

  @override
  String get adaptiveConfidenceNotEnoughData => '信頼できるデータが不足';

  @override
  String get adaptiveConfidenceLow => 'データ基盤が限定的';

  @override
  String get adaptiveConfidenceMedium => '使用可能な最近のログ';

  @override
  String get adaptiveConfidenceHigh => '強力な最近のログ';

  @override
  String get adaptiveRecommendationRecalculatedSnack => '推奨事項が再計算されました。';

  @override
  String get adaptiveRecommendationAppliedToGoalsSnack => 'アクティブな目標に適用される推奨事項。';

  @override
  String get adaptiveRecommendationNotAvailableSnack => '申請できる推薦はありません。';

  @override
  String get settingsSectionApp => 'アプリ';

  @override
  String get settingsAppearanceSubtitle => 'テーマ、ビジュアルスタイル、ハプティクスを調整する';

  @override
  String get settingsShowSugarInDiaryOverviewTitle => '日記の概要に砂糖を表示';

  @override
  String get settingsShowSugarInDiaryOverviewSubtitle =>
      '上部の毎日の概要セクションに砂糖が表示されます';

  @override
  String get settingsOverviewExtraNutrientTitle => '概要の追加栄養素';

  @override
  String get settingsOverviewExtraNutrientSubtitle => '毎日の概要に3つ目の栄養素を追加';

  @override
  String get settingsSectionHealthTracking => '健康状態と追跡';

  @override
  String get healthSettingsTitle => 'ヘルスケア';

  @override
  String get onboardingHealthSettingsDescription =>
      '歩数、睡眠、心拍数、AppleヘルスケアまたはHealth Connectを管理します';

  @override
  String get healthSettingsStepActive => '歩数の記録はオンです';

  @override
  String get healthSettingsStepAvailable => '歩数データを利用できます';

  @override
  String get healthSettingsStepUnavailable => '歩数データを利用できません';

  @override
  String get healthSettingsSyncPulse => '心拍数を今すぐ同期';

  @override
  String healthSettingsPulseSyncResult(int count) {
    return '過去1年間の心拍数データを$count件読み込みました';
  }

  @override
  String get healthSettingsSyncSteps => '歩数を今すぐ同期';

  @override
  String get healthSettingsSyncExport => '今すぐエクスポート';

  @override
  String healthSettingsStepsSyncResult(int count) {
    return '歩数データを$count件更新しました';
  }

  @override
  String healthSettingsSleepSyncResult(int count) {
    return '睡眠セッションを$count件読み込みました';
  }

  @override
  String get settingsStepsSubtitle => '追跡、ソースポリシー、およびプロバイダー';

  @override
  String get settingsSleepSubtitle => 'インポート、権限、スリープ状態';

  @override
  String get settingsPulseSubtitle => 'オプトインの脈拍分析と心拍数へのアクセス';

  @override
  String get settingsHealthExportSubtitle =>
      'Apple Health と Health Connect のエクスポートを管理する';

  @override
  String get settingsSectionNutritionAndData => '栄養とデータ';

  @override
  String get settingsSectionSupportAbout => 'サポート / 概要';

  @override
  String get settingsHapticFeedbackTitle => '触覚フィードバック';

  @override
  String get settingsHapticFeedbackSubtitle => '軽い振動で確認とAI待機';

  @override
  String get stepsSettingsEnableTrackingTitle => '歩数追跡を有効にする';

  @override
  String get stepsSettingsEnableTrackingSubtitle =>
      'Apple Health / Health Connect から歩数データを読み取る';

  @override
  String get stepsSettingsSourcePolicyTitle => 'ソースポリシー';

  @override
  String get stepsSettingsSourcePolicyAutoDominant => '自動 (主要なソース)';

  @override
  String get stepsSettingsSourcePolicyAutoDominantSubtitle =>
      '推奨: 重複したインフレを避けるために、1 日あたり 1 つのソースを使用します。';

  @override
  String get stepsSettingsSourcePolicyMaxPerHour => 'マージ (1 時間あたりの最大)';

  @override
  String get stepsSettingsSourcePolicyMaxPerHourSubtitle =>
      '最も高い時間単位のバケットを取得してソースを結合します。';

  @override
  String get stepsSettingsProviderFilterTitle => 'プロバイダーフィルター';

  @override
  String get pulseTitle => '脈';

  @override
  String get pulseChartTitle => '経時的なパルス';

  @override
  String get pulseRangeLabel => '範囲';

  @override
  String get pulseAverageLabel => '平均';

  @override
  String get pulseRestingLabel => '休憩中';

  @override
  String get pulseEstimatedRestingLabel => '安静時心拍数（推定）';

  @override
  String get pulseEstimateLabel => '推定';

  @override
  String get pulseInsufficientData => '信頼できるグラフを作成するにはパルス サンプルが少なすぎます。';

  @override
  String get pulseMethodNote =>
      'Appleヘルスケアまたはヘルスコネクトに安静時心拍数がある場合は、その値を表示します。記録がない場合は、心拍数の測定値から推定します。';

  @override
  String pulseSampleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count サンプル',
      one: '1',
      zero: '',
    );
    return '$_temp0';
  }

  @override
  String get pulseQualityReady => '良好なカバレッジ';

  @override
  String get pulseQualityLimited => '限られたデータ';

  @override
  String get pulseQualityInsufficient => '非常にまばら';

  @override
  String get pulseQualityNoData => 'データなし';

  @override
  String get pulseNoDataDisabled => 'パルス分析は設定で無効になっています。';

  @override
  String get pulseNoDataPermissionDenied => '脈拍分析を表示するには、心拍数の許可が必要です。';

  @override
  String get pulseNoDataUnavailable => '現在、このデバイスではパルス データを利用できません。';

  @override
  String get pulseNoDataQueryFailed => 'パルスデータを読み取れませんでした。';

  @override
  String get pulseNoDataDefault => 'この期間ではパルス サンプルは見つかりませんでした。';

  @override
  String get pulseSettingsEnableTitle => 'パルス分析を有効にする';

  @override
  String get pulseSettingsEnableSubtitle =>
      'これをオンにした場合のみ、パルスビューの心拍数データを読み取ります。';

  @override
  String get pulseSettingsPermissionTitle => '心拍数へのアクセスを許可する';

  @override
  String get pulseSettingsPermissionSubtitle =>
      'ヘルスコネクトで心拍数と安静時心拍数へのアクセスを許可してください。';

  @override
  String get pulseSettingsAnalysisSubtitle => '心拍数の範囲、平均、安静時心拍数を表示します。';

  @override
  String get pulseSettingsPermissionGranted => '心拍数へのアクセスの準備ができました。';

  @override
  String get pulseSettingsPermissionFailed => '心拍数へのアクセスが許可されませんでした。';

  @override
  String get pulseOptInChip => 'オプトイン';

  @override
  String get statisticsPulseDescription => '選択した期間の範囲、時間加重平均、および安静時の脈拍。';

  @override
  String get statisticsPulseOpenCaption => '脈拍分析を開きます';

  @override
  String get healthExportTitle => '健康輸出';

  @override
  String get healthExportAppleHealthTitle => 'Apple Health のエクスポート';

  @override
  String get healthExportHealthConnectTitle => 'ヘルスコネクトのエクスポート';

  @override
  String get healthExportDomainNutritionHydration => '栄養と水分補給';

  @override
  String get healthNutritionImportTitle => '栄養をインポート';

  @override
  String get healthNutritionImportSubtitle =>
      'Apple Health または Health Connect の1日分の合計を日記に取り込みます。';

  @override
  String get healthNutritionImportPolicy =>
      '手動入力は別に保持されます。取り込んだ日の値はローカル編集で上書きされず、削除後に再作成されません。';

  @override
  String get healthExportDomainWorkouts => 'トレーニング';

  @override
  String get healthExportStateIdle => 'アイドル状態';

  @override
  String get healthExportStateExporting => '輸出中';

  @override
  String get healthExportStateSuccess => '成功';

  @override
  String get healthExportStateFailed => '失敗した';

  @override
  String get healthExportStatePermissionRequired => '権限が必要です';

  @override
  String get healthExportStateDisabled => '無効';

  @override
  String get healthExportResultComplete => 'エクスポートが完了しました';

  @override
  String get healthExportResultFailed => 'エクスポートに失敗しました';

  @override
  String get healthExportAppleHealthSubtitle =>
      'Apple ヘルスケアへの一方向エクスポートです。編集時に安全に置き換えるため、Train Libre は自ら書き出したデータのみを読み取ります。';

  @override
  String get healthExportHealthConnectSubtitle =>
      'Train Libre から Health Connect への一方向エクスポート';

  @override
  String get healthExportAppleHealthStatusTitle => 'Apple Health の輸出状況';

  @override
  String get healthExportHealthConnectStatusTitle => 'ヘルスコネクトのエクスポートステータス';

  @override
  String get healthConnectWeightImportTitle => 'Health Connect から身体測定値を読み込む';

  @override
  String get healthConnectWeightImportSubtitle =>
      '体重計や他のアプリが記録した体重と体脂肪を読み込みます。Train Libre の記録は除外されます。';

  @override
  String get appleHealthWeightImportTitle => 'Apple ヘルスケアから身体測定値を読み込む';

  @override
  String get appleHealthWeightImportSubtitle =>
      'Apple ヘルスケアから体重、体脂肪、ウエスト周囲径を読み込みます。Train Libre の記録は除外されます。';

  @override
  String get healthConnectWeightImportReady => '全履歴へのアクセスが有効です';

  @override
  String get healthConnectWeightImportLimited => '利用可能な最近の履歴に限定されています';

  @override
  String get healthConnectWeightImportUnavailable => 'Health Connect を利用できません';

  @override
  String get healthConnectWeightImportNow => '今すぐ読み込む';

  @override
  String healthConnectWeightImportResult(int imported, int updated) {
    return '$imported 件を読み込み、$updated 件を更新しました';
  }

  @override
  String get settingsBaseFoodLanguageTitle => '食品表示言語';

  @override
  String get settingsBaseFoodLanguageSubtitle => '基本食品名に使用する言語を選択します。';

  @override
  String get settingsBaseFoodLanguageFollowApp => 'アプリの言語に合わせる';

  @override
  String get settingsBaseFoodLanguageEnglish => '英語';

  @override
  String get settingsBaseFoodLanguageGerman => 'ドイツ語';

  @override
  String get settingsBaseFoodLanguageFrench => 'フランス語';

  @override
  String get settingsBaseFoodLanguageItalian => 'イタリア語';

  @override
  String get settingsBaseFoodLanguageJapanese => '日本語';

  @override
  String get settingsBaseFoodLanguageSpanish => 'スペイン語';

  @override
  String get settingsBaseFoodLanguageDutch => 'オランダ語';

  @override
  String get settingsBaseFoodLanguageSwedish => 'スウェーデン語';

  @override
  String get aiModelLabel => 'モデル';

  @override
  String get aiModelListFallbackTitle => '組み込みのモデル一覧を表示しています';

  @override
  String get aiModelListRetry => 'モデルを再読み込み';

  @override
  String get aiModelListErrorMissingKey => 'APIキーを保存すると、プロバイダーから最新のモデルを読み込めます。';

  @override
  String get aiModelListErrorNetwork => 'プロバイダーに接続できませんでした。インターネット接続を確認してください。';

  @override
  String get aiModelListErrorTimeout => '設定されたタイムアウト時間内にプロバイダーから応答がありませんでした。';

  @override
  String aiModelListErrorAuth(Object status) {
    return 'プロバイダーがAPIキーを拒否しました (HTTP $status)。キーとその権限を確認してください。';
  }

  @override
  String aiModelListErrorRateLimit(Object status) {
    return 'プロバイダーのレート制限中、または利用枠を使い切っています (HTTP $status)。しばらくしてからもう一度お試しください。';
  }

  @override
  String aiModelListErrorHttp(Object status) {
    return 'プロバイダーが HTTP $status を返しました。';
  }

  @override
  String get aiModelListErrorResponse => 'プロバイダーのモデル一覧を読み取れませんでした。';

  @override
  String get autoBackupStoragePickerUnavailable =>
      'ストレージ ピッカーは使用できません。アップデート後はアプリを完全に再起動/再インストールしてください。';

  @override
  String autoBackupFolderPickerFailed(Object error) {
    return 'フォルダーピッカーが失敗しました: $error';
  }

  @override
  String get healthExportPermissionDenied => '許可が拒否されました';

  @override
  String get healthExportAdapterUnavailable => 'アダプターが使用できません';

  @override
  String get healthExportPlatformUnavailable => 'プラットフォームが利用できません';

  @override
  String get healthExportPlatformNotInstalled => 'プラットフォームがインストールされていません';

  @override
  String get healthExportExportDisabled => 'エクスポートが無効になっています';

  @override
  String get onboardingMacrosStepTitle => '主要栄養素';

  @override
  String get onboardingMacrosStepSubtitle => 'あなたの栄養はどのように構成されていますか？';

  @override
  String get statisticsProviderAppleHealth => 'アップルヘルス';

  @override
  String get statisticsProviderHealthConnect => 'ヘルスコネクト';

  @override
  String get statisticsProviderWithings => 'ウィジングズ';

  @override
  String get statisticsProviderGarmin => 'ガーミン';

  @override
  String get statisticsProviderFitbit => 'フィットビット';

  @override
  String get statisticsProviderLocal => '地元';

  @override
  String get unit_milliliters => 'ミリリットル';

  @override
  String get unit_kilograms => 'kg';

  @override
  String get mealEditorHintExample => '例えばチキン丼';

  @override
  String get mealEditorNoIngredientsYet => 'まだありません - 後で公開します';

  @override
  String get foodDetailSavedBaseDb => '保存済み（ベースDB）';

  @override
  String foodDetailExportError(Object error) {
    return 'エクスポート エラー: $error';
  }

  @override
  String get stepsModulePrevious => '前の';

  @override
  String get stepsModuleNext => '次';

  @override
  String get stepsModuleTotalSteps => '合計ステップ数';

  @override
  String get stepsModuleThisWeek => '今週';

  @override
  String get stepsModuleThisMonth => '今月';

  @override
  String stepsModuleUpdated(String time) {
    return '$time を更新しました';
  }

  @override
  String get stepsModuleScopeSwitcherSemantics => 'ステップスコープの切り替え';

  @override
  String get stepsModuleDay => '日';

  @override
  String get stepsModuleWeek => '週';

  @override
  String get stepsModuleMonth => '月';

  @override
  String get stepsModuleHourlyTimeline => '時間ごとのタイムライン';

  @override
  String get stepsModuleTotal => '合計';

  @override
  String get stepsModuleActiveHours => '活動時間';

  @override
  String get stepsModulePeakHour => 'ピーク時間帯';

  @override
  String get stepsModuleAvgPerDay => '平均/日';

  @override
  String get stepsModuleGoalHit => 'ゴールヒット';

  @override
  String get stepsModuleGoalDays => '目標日';

  @override
  String get diarySyncingSteps => 'ステップを同期しています...';

  @override
  String get diaryLoadingSleep => '睡眠を読み込んでいます...';

  @override
  String get unit_milligrams => 'mg';

  @override
  String get scannerPermissionRequired => 'バーコードをスキャンするにはカメラへのアクセスが必要です。';

  @override
  String get scannerPermissionPermanentlyDenied =>
      'カメラへのアクセスは永久に拒否されます。バーコードをスキャンするには設定で有効にしてください。';

  @override
  String get scannerOpenSettings => '設定を開く';

  @override
  String get scannerGrantPermission => '続行';

  @override
  String get scannerAlignInstruction => '赤いレーザーラインの内側にバーコードを水平に配置します。';

  @override
  String get scannerToggleFlash => 'フラッシュを切り替え';

  @override
  String get about_train_libre => 'トレイン・リブレについて';

  @override
  String get legal_notice => '法的通知';

  @override
  String get privacy_policy => 'プライバシーポリシー';

  @override
  String get terms_of_service => '利用規約';

  @override
  String get view_in_browser => 'ブラウザで表示';

  @override
  String get legal_document_version => 'ドキュメントバージョン';

  @override
  String get legal_document_last_updated => '最終更新日';

  @override
  String get used_libraries => '使用済みライブラリ';

  @override
  String get licensing_info => 'ライセンス情報';

  @override
  String get project_website => 'プロジェクトのウェブサイト';

  @override
  String get github_repository => 'GitHub リポジトリ';

  @override
  String get appleHealthOnboardingPermissions =>
      '使いたい機能を選択してください。Appleのヘルスケアで必要なアクセス権をまとめて確認できます。読み込んだデータはバックアップに含まれたり、AIの使用時にAIと共有されたりする場合があります。アクセス権はデバイスの設定で変更できます。';

  @override
  String get health_permission_dialog_title => '健康データとプライバシー';

  @override
  String get health_permission_dialog_body =>
      'Train Libreは歩数を日別・週別の統計に使用します。取り込んだデータはバックアップに含まれたり、AI機能を使う際に共有されたりすることがあります。ヘルスデータへのアクセスは端末の設定で管理できます。';

  @override
  String get health_permission_continue => '続く';

  @override
  String get health_permission_not_now => '今じゃない';

  @override
  String get welcome_privacy_title => 'ようこそとプライバシー';

  @override
  String get welcome_privacy_body =>
      'ワークアウトの記録や分析機能を提供するために、当社のプライバシーポリシーに記載されているとおり、お客様のフィットネスおよびアクティビティデータを処理します。';

  @override
  String get i_agree_to_privacy_policy =>
      'プライバシーポリシーに記載のとおり、ワークアウトの記録と分析のためにフィットネスおよび健康データを処理することに明示的に同意します。同意の撤回についてはfeedback@schotte.meにお問い合わせください。';

  @override
  String get i_agree_to_optional_telemetry =>
      '(任意) 仮名化された利用統計の共有を希望します。イベントには技術的識別子や利用状況の測定値が含まれる場合があり、氏名がなくても個人データまたは健康関連データとなる可能性があります。';

  @override
  String get welcome_back_updated_legal_title => 'おかえりなさい & 利用規約改定のお知らせ';

  @override
  String legal_update_body(String version) {
    return 'プライバシーポリシーおよび利用規約を更新しました（バージョン $version）。Train Libre を引き続き利用するには、新しい利用規約に同意してください。既存のデータはデバイス内にそのまま保存されます。';
  }

  @override
  String i_agree_to_updated_privacy_policy(String version) {
    return '更新されたプライバシーポリシー（v$version）およびフィットネス・健康データの処理に同意します。';
  }

  @override
  String get accept_and_continue => '同意して続ける';

  @override
  String get by_tapping_accept_continue => '「同意して続ける」をタップすることで、更新された';

  @override
  String get acceptTermsPrompt => '利用規約に同意します';

  @override
  String get viewTermsInline => '利用規約';

  @override
  String get accept_and_get_started => '同意して始めましょう';

  @override
  String get by_tapping_accept => '「同意して始めましょう」をタップすると、当社の';

  @override
  String get and_acknowledge => 'に同意し、';

  @override
  String get about_section => 'について';

  @override
  String get legal_section => '法的通知とプライバシー';

  @override
  String get aiSettingsInstructionTitle => 'AI機能の仕組み';

  @override
  String get aiSettingsInstructionBody =>
      'AI機能にはチャットと食事認識があります。メッセージ、画像、文脈は使用するモデルに送信されます。チャットでは代替プロバイダーを使う場合があります。保存済みデータには、自動承認が有効でない限り承認が必要です。';

  @override
  String get aiSettingsSetupGuideTitle => 'セットアップガイド';

  @override
  String get aiSettingsSetupGuideBody =>
      'この機能を使用するには、AI プロバイダーからの API キーが必要です。現在、開発者とユーザーに無料利用枠を提供している Google Gemini が主な例として使用されています。';

  @override
  String get aiSettingsGetApiKeyButton => 'セットアップガイドを見る';

  @override
  String get legal_document_version_value => '1.2';

  @override
  String get legal_document_last_updated_value => '2026 年 5 月 20 日';

  @override
  String get muscleChest => '胸';

  @override
  String get muscleBack => '背中';

  @override
  String get muscleShoulders => '肩';

  @override
  String get muscleBiceps => '上腕二頭筋';

  @override
  String get muscleTriceps => '上腕三頭筋';

  @override
  String get muscleQuads => '大腿四頭筋';

  @override
  String get muscleHamstrings => 'ハムストリングス';

  @override
  String get muscleLegs => '脚';

  @override
  String get muscleArms => '腕';

  @override
  String get muscleGlutes => '臀部';

  @override
  String get muscleCalves => 'ふくらはぎ';

  @override
  String get muscleLowerBack => '腰';

  @override
  String get muscleAbs => '腹筋';

  @override
  String get muscleAdductors => '内転筋';

  @override
  String get muscleForearms => '前腕';

  @override
  String get sleepDetailAnalysisHeader => '詳細な分析';

  @override
  String get sleepMetricDurationLabel => '睡眠時間';

  @override
  String get sleepMetricContinuityLabel => '継続性 (WASO/SE)';

  @override
  String get sleepMetricDepthLabel => '睡眠段階の深さ';

  @override
  String get sleepMetricTimingLabel => '概日タイミング';

  @override
  String get sleepMetricRegularityLabel => '規則性';

  @override
  String get sleepBannerTstBottleneck =>
      '睡眠時間ペナルティが有効です: 合計睡眠量が、同化ホルモンの放出を制限する最適再生時間である 6.5 時間を下回りました。';

  @override
  String get sleepBannerRemBottleneck =>
      'レム睡眠不足ペナルティ: レム睡眠が 60 分未満でした。これにより、神経細胞の回復と精神的な新鮮さが損なわれます。';

  @override
  String get sleepBannerN3Bottleneck =>
      '深い睡眠不足のペナルティ: N3 の深い睡眠が重大に欠如している (<70 分)。物理的な筋肉組織の修復は最適ではありません。';

  @override
  String get sleepBannerTimingBottleneck =>
      '概日位相シフトのペナルティ: 睡眠中は午前 5 時 30 分を過ぎていました。体内時計に逆らって眠ると、睡眠の質が低下し、インスリン感受性が低下します。';

  @override
  String get sleepBannerDefaultPenalty =>
      '臨床的保護ブレーキが作動中: 睡眠量が最適ではなかった (6 時間未満) か、概日タイミング (入眠) が大きくずれていました。合計スコアには制限があります。';

  @override
  String get infoTdeeTitle => '適応型カロリーと TDEE 推定ツール';

  @override
  String get infoTdeeExplanation =>
      'プロフィール、記録された食事、体重の変化に基づいて、1 日の総エネルギー消費量 (TDEE) を推定します。';

  @override
  String get infoTdeeKeyPoints =>
      '• 直近14日間の体重と摂取量の記録から維持カロリーを推定します。\n• フェーズ変更直後の体重変動は追加の不確実性として扱います。\n• 変化率が継続的に目標から外れた場合は、別の上限付き調整を使用します。';

  @override
  String get infoTdeeTechnicalTitle => 'ベイジアン再帰フィルタリングと代謝平滑化';

  @override
  String get infoTdeeTechnicalExplanation =>
      'Train Libre は、再帰カルマンフィルターを使って維持カロリーを動的な隠れ状態として推定します。週ごとのプロセス不確実性により実際の代謝変化へ追従し、観測不確実性により水分体重や不完全な記録への過剰反応を抑えます。同じ方向の変化率エラーが2回続いた場合、別の上限付きコントローラーが維持カロリー推定を変えずに目標カロリーを調整できます。';

  @override
  String get infoRecoveryTitle => '筋肉回復推定ツール';

  @override
  String get infoRecoveryExplanation =>
      'トレーニング量、強度、失敗への近さに基づいて、筋肉固有の準備状況と回復曲線を推定します。';

  @override
  String get infoRecoveryKeyPoints =>
      '• 重複する筋肉ストレスを考慮します (胸部、上腕三頭筋、肩のベンチプレス数など)。\n• RIR/RPE に基づいて回復速度を調整し、障害が発生するセットのウィンドウを拡張します。\n• 筋肉グループのサイズと代謝特性に基づいてベースライン回復ウィンドウを調整します。';

  @override
  String get infoRecoveryTechnicalTitle => '等価集合疲労および区分的減衰モデル';

  @override
  String get infoRecoveryTechnicalExplanation =>
      '非線形減衰曲線を介して動的準備状況を計算します。ボリューム追跡により、一次筋群と二次筋群の間で負荷が自動的に分散されます。回復速度は障害近接度 (RIR) に基づいて調整され、絶対的な障害に至るまでのセットに対して厳密なタイムライン延長が適用されます。';

  @override
  String get infoScientificReferencesButton => '科学的参考文献とソースを表示';

  @override
  String get infoScientificDisclaimer =>
      'この機能は、確立されたスポーツ科学および代謝モデリングの文献に基づいています。査読付き文献の完全なリストは当社ウェブサイトでご覧いただけます。';

  @override
  String get infoAiMealTitle => 'AIミールキャプチャハブ';

  @override
  String get infoAiMealExplanation =>
      'カタログモードではAIの提案をローカルの食品データと照合します。直接推定モードではAIが推定した栄養値を使用する場合があります。保存前に結果を確認してください。';

  @override
  String get infoAiMealKeyPoints =>
      'カタログモードではAIの提案をローカルの食品データと照合します。直接推定モードではAIが推定した栄養値を使用する場合があります。保存前に結果を確認してください。';

  @override
  String get infoAiMealTechnicalTitle => 'ハイブリッド BYOK AI と Jaro-Winkler マッチング';

  @override
  String get infoAiMealTechnicalExplanation =>
      'カタログモードではAIの提案をローカルの食品データと照合します。直接推定モードではAIが推定した栄養値を使用する場合があります。保存前に結果を確認してください。';

  @override
  String get infoSleepTitle => '睡眠スコア';

  @override
  String get infoSleepExplanation => '利用可能なデータに基づく推定値です。';

  @override
  String get infoSleepKeyPoints =>
      '睡眠時間、連続性、深い睡眠、REM、規則性を使用します。\n欠損項目は除外されます。\n睡眠段階は推定値です。';

  @override
  String get infoSleepTechnicalTitle => '計算方法';

  @override
  String get infoSleepTechnicalExplanation =>
      '睡眠時間45%、連続性25%、深い睡眠10%、REM 10%、規則性10%。短い睡眠時間はスコアの上限となる場合があります。臨床測定値ではありません。';

  @override
  String get tdeeRecalculationNotificationTitle => 'TDEEの再計算';

  @override
  String tdeeRecalculationNotificationBody(
    int calories,
    int protein,
    int carbs,
    int fat,
  ) {
    return '新しい 1 日の目標: $calories kcal | ${protein}g プロテイン | ${carbs}g 炭水化物 | ${fat}g 脂肪';
  }

  @override
  String recommendationBannerText(String delta) {
    return '新しい目標が利用可能です ($delta kcal)。';
  }

  @override
  String get recommendationBannerApply => '適用する';

  @override
  String get cancelingAndRollingBack => 'キャンセル中、安全にロールバックしています...';

  @override
  String get sleepSyncTitle => '睡眠履歴を同期中...';

  @override
  String get backupExportTitle => 'バックアップをエクスポート中...';

  @override
  String get backupImportTitle => 'バックアップをインポート中...';

  @override
  String progressImportingNight(int index, int total) {
    return '夜間のデータ $index/$total をインポート中...';
  }

  @override
  String progressExportingTable(String table) {
    return '$table をエクスポート中...';
  }

  @override
  String progressImportingTable(String table) {
    return '$table を復元中...';
  }

  @override
  String get shareDailyLogTitle => '一日の記録';

  @override
  String get shareSleepStartTime => '就寝時刻';

  @override
  String get shareSleepEndTime => '起床時刻';

  @override
  String get shareSleepDeep => '深い睡眠';

  @override
  String get shareSleepLight => '浅い睡眠';

  @override
  String get shareSleepRem => 'レム睡眠';

  @override
  String get shareSleepAwake => '覚醒/中途覚醒';

  @override
  String get shareTotalWater => '水分摂取量合計';

  @override
  String get shareNutritionSummary => '栄養サマリー';

  @override
  String get shareSleepEfficiency => '効率';

  @override
  String get shareSleepRestingHeartRate => '安静時心拍数';

  @override
  String get shareAsTextOrCopy => 'テキストとして共有・コピーする';

  @override
  String get editExercise => 'エクササイズを編集';

  @override
  String exerciseCopyCreated(String exerciseName) {
    return '「$exerciseName」のコピーが作成されました。';
  }

  @override
  String get copySystemExerciseTitle => 'システムエクササイズをコピー';

  @override
  String get copySystemExerciseBody =>
      'このエクササイズはシステム提供のものであるため、直接編集できません。編集するためにカスタムコピーを作成しますか？';

  @override
  String get createCopyAndEdit => 'コピーを作成して編集';

  @override
  String get profileEdit => 'プロフィールを編集';

  @override
  String get selectBirthday => '生年月日を選択';

  @override
  String get exerciseNoteTitle => 'エクササイズのメモ';

  @override
  String get exerciseNoteHint => 'メモやヒントを入力...';

  @override
  String get editExerciseNotes => 'メモを追加/編集';

  @override
  String get workoutNoteAddHint => 'ここにメモを追加...';

  @override
  String get noteTypeTitle => 'メモの種類';

  @override
  String get pinnedExerciseNoteTitle => '固定エクササイズメモ';

  @override
  String get pinnedExerciseNoteDescription => 'このエクササイズを記録するたびに入力欄に表示されます。';

  @override
  String get pinnedRoutineNoteTitle => '固定ルーティンメモ';

  @override
  String get pinnedRoutineNoteDescription => 'このルーティン内のこのエクササイズだけに表示されます。';

  @override
  String get workoutExerciseNotesLimit =>
      'このエクササイズのメモが長すぎます。メモを短くしてもう一度お試しください。';

  @override
  String get workoutExerciseNoteTitle => 'ワークアウトメモ';

  @override
  String get workoutExerciseNoteDescription => 'このワークアウト内のこのエクササイズだけに適用されます。';

  @override
  String get deleteNoteTooltip => 'メモを削除';

  @override
  String get emptyStateAddFirstExerciseSubtitle =>
      'ログの記録を開始するにはエクササイズを追加してください。';

  @override
  String get syncRoutineTitle => 'ルーティンを更新しますか？';

  @override
  String get syncRoutineSubtitle => '構造または順序の変更が検出されました。';

  @override
  String syncRoutineBody(String routineName) {
    return '現在のワークアウトデータ（エクササイズ、順序、セット）でルーティン「$routineName」を更新しますか？';
  }

  @override
  String get discard => '破棄する';

  @override
  String get updateNow => '今すぐ更新';

  @override
  String get syncRoutineSuccess => 'ルーティンが正常に更新されました！';

  @override
  String syncRoutineError(String error) {
    return 'ルーティンの更新エラー: $error';
  }

  @override
  String createRoutineError(String error) {
    return 'ルーティン作成エラー: $error';
  }

  @override
  String nutritionPerQuantity(String quantity) {
    return '${quantity}gあたりの栄養成分';
  }

  @override
  String get settingsLocalModelName => 'ローカルモデル名';

  @override
  String get settingsCustomBaseUrl => 'カスタムベースURL';

  @override
  String get settingsCustomModelName => 'カスタムモデル名';

  @override
  String get settingsAiFoodNameLanguage => 'AI食品名の言語';

  @override
  String get settingsRequestTimeout => 'リクエストタイムアウト';

  @override
  String settingsSeconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String get semanticsApplyRecommendation => '推奨事項を適用する';

  @override
  String get semanticsDismissBanner => 'バナーを閉じる';

  @override
  String get importedWorkout => 'インポートされたワークアウト';

  @override
  String get unknownExercise => '不明なエクササイズ';

  @override
  String get devExportBaseDb => '基本データベースをエクスポート';

  @override
  String get initCheckingExercises => 'エクササイズを確認中...';

  @override
  String get initLoadingRemoteManifest => 'リモートマニフェストを読み込み中...';

  @override
  String get initExercisesUpToDate => 'エクササイズは最新です';

  @override
  String get initNoDownloadRequired => 'リモートダウンロードは不要です';

  @override
  String get initLoadingExercises => 'エクササイズを読み込み中...';

  @override
  String initDownloadingRemoteCatalog(String version) {
    return 'リモートエクササイズカタログ$versionをダウンロード中...';
  }

  @override
  String get initPreparingImport => 'インポート用ダウンロードを準備中...';

  @override
  String get initExercisesReady => 'エクササイズの準備完了';

  @override
  String initImportingRemoteCatalog(String version) {
    return 'リモートエクササイズカタログ$versionをインポート中...';
  }

  @override
  String initCheckingProductDatabase(String country) {
    return '製品データベースを確認中（$country）...';
  }

  @override
  String get initProductDatabaseUpToDate => '製品データベースは最新です';

  @override
  String get initLoadingProductDatabase => '製品データベースを読み込み中...';

  @override
  String initDownloadingProductBundle(String version) {
    return 'リモート製品バンドル$versionをダウンロード中...';
  }

  @override
  String get initProductDatabaseReady => '製品データベース의準備完了';

  @override
  String initImportingProductBundle(String version) {
    return 'リモート製品バンドル$versionをインポート中...';
  }

  @override
  String get initNoOffBundle =>
      '利用可能なOFFバンドル/リモートがありません。既存のローカルOFFデータは変更されません。';

  @override
  String initEntriesProgress(String processed, String totalCount) {
    return '$processed / $totalCount 件のエントリ';
  }

  @override
  String initUpdateTask(String task) {
    return '$taskを更新';
  }

  @override
  String initCheckingTask(String task) {
    return '$taskを確認中...';
  }

  @override
  String initTaskUpToDate(String task) {
    return '$taskは最新です';
  }

  @override
  String get initInitializing => '初期化中...';

  @override
  String get initPreparation => '準備中...';

  @override
  String get initReady => '準備完了';

  @override
  String yearsOld(int age) {
    return '$age歳';
  }

  @override
  String get customFoodsTitle => 'カスタムフード';

  @override
  String get deleteFoodConfirmTitle => '食品の削除';

  @override
  String get deleteFoodConfirmBody => 'このカスタム食品を削除してもよろしいですか？過去の履歴には影響しません。';

  @override
  String get foodItemDeleted => '食品が削除されました';

  @override
  String get copySystemFoodTitle => 'システム食品のコピー';

  @override
  String get copySystemFoodBody => 'システム食品は直接編集できません。カスタムコピーを作成して編集しますか？';

  @override
  String foodCopyCreated(String name) {
    return 'コピー作成完了: $name';
  }

  @override
  String get nutritionPer100g => '100gあたりの栄養成分';

  @override
  String nutritionPerPortion(int grams) {
    return '1食分（${grams}g）あたりの栄養成分';
  }

  @override
  String get workoutConflictTitle => 'ワークアウトが進行中';

  @override
  String get workoutConflictContent =>
      '現在進行中のワークアウトがあります。再開しますか？それとも破棄して新しいワークアウトを開始しますか？';

  @override
  String get resumeWorkoutButton => 'ワークアウトを再開';

  @override
  String get discardAndStartButton => '破棄して新しく開始';

  @override
  String get profileTapToSetUp => 'タップして設定';

  @override
  String get customLabel => 'カスタム';

  @override
  String get noData => 'データなし';

  @override
  String get languageAuto => '自動';

  @override
  String aiValidationCostEstimation(num tokenCount) {
    return 'コスト: 約$tokenCountトークン';
  }

  @override
  String showAllWithCount(num count) {
    return 'すべて表示 ($count)';
  }

  @override
  String repsCount(num count) {
    return '$count回';
  }

  @override
  String get offDownloadTitle => 'データベースカタログをダウンロード';

  @override
  String get offDownloadBody =>
      '基本食品、商品検索、バーコード、エクササイズ、AI 食事認識をオフラインで使うには、ローカルカタログをダウンロードしてください。BLS 4.0 カタログは約 25.6 MB です。商品とエクササイズのカタログは別途ダウンロードされます。';

  @override
  String get offDownloadConfirm => '今すぐダウンロード';

  @override
  String get offDownloadCancel => '後で';

  @override
  String get offDownloadCTA => 'データベースをダウンロード';

  @override
  String get offPlaceholderText => '栄養機能を使用するにはローカルデータベースカタログが必要です。';

  @override
  String get backupImportLockedTitle => 'データベースカタログが必要です';

  @override
  String get backupImportLockedBody =>
      'バックアップをインポートする前に、データの不整合を防ぐため、エクササイズカタログと栄養カタログの両方を完全にダウンロードして初期化する必要があります。まず必要なデータベースをダウンロードしてください。';

  @override
  String get wgerPlaceholderText => 'エクササイズカタログ機能を使用するにはローカルデータベースカタログが必要です。';

  @override
  String get onboardingRegionTitle => '地域の選択';

  @override
  String get onboardingRegionExplanation =>
      '食料品を購入する国を選択してください。これにより、地域の製品に適した正しいOpen Food Factsデータベースがダウンロードされます。';

  @override
  String get onboardingRegionSettingsHint =>
      'これは後でいつでも「設定 → 栄養 → データベース地域」で変更できます。';

  @override
  String get clearSearch => '検索をクリア';

  @override
  String rollingDaysLabel(int days) {
    return '過去 $days 日間（ローリング）';
  }

  @override
  String get muscleTraps => '僧帽筋';

  @override
  String get muscleObliques => '腹斜筋';

  @override
  String get icloudSyncErrorTitle => 'iCloud同期エラー';

  @override
  String get icloudSyncErrorHelp =>
      'iOSの「設定」->「[名前]」->「iCloud」->「iCloud Drive」でiCloud Driveが有効になっていることを確認してください。';

  @override
  String get icloudSyncErrorCopyLog => '技術エラーログをコピー';

  @override
  String get icloudSyncErrorClose => '閉じる';

  @override
  String get icloudSyncErrorCopied => 'エラーログをクリップボードにコピーしました！';

  @override
  String icloudLastSynced(String date) {
    return '最終同期：$date';
  }

  @override
  String get icloudNeverSynced => '未同期';

  @override
  String get emptyStateDiaryColdStartTitle => '日記へようこそ！';

  @override
  String get emptyStateDiaryColdStartSubtitle => 'ここで栄養と水分の摂取を記録しましょう。';

  @override
  String get emptyStateActiveGapOverlay => 'この期間に利用可能なデータはありません';

  @override
  String get emptyStateDiaryColdStartCallToAction => '最初の記録をここに追加しましょう';

  @override
  String get statisticsColdStartTitle => '分析へようこそ！';

  @override
  String get statisticsColdStartSubtitle =>
      '最初のワークアウトや食事を記録するか、歩数や睡眠を追跡すると、進行状況がここに視覚化されます。';

  @override
  String get statisticsActiveGapTitle => 'データがありません';

  @override
  String get reviewPromptTitle => 'Train Libreを気に入っていただけましたか？';

  @override
  String get reviewPromptSubtitle => 'フィードバックは広告やトラッカーなしでのアプリ改善に役立ちます。';

  @override
  String get reviewPromptYes => 'はい、気に入っています';

  @override
  String get reviewPromptNo => 'いいえ、あまり';

  @override
  String get reviewPromptLater => '後で通知';

  @override
  String get updateAvailableTitle => 'アップデート利用可能';

  @override
  String get statusReady => '準備完了';

  @override
  String get statusRequired => '必須';

  @override
  String get updatesAvailableBody => 'ローカルカタログの新しいアップデートが利用可能です。今すぐアップデートしますか？';

  @override
  String get exerciseCatalogWger => '運動カタログ (OpenExerciseDB)';

  @override
  String get nutritionCatalogOff => '栄養カタログ (OFF)';

  @override
  String get workoutImportZeroNew => '0件の新しいワークアウトがインポートされました（すべて既に存在しています）。';

  @override
  String get telemetryDeleteDialogTitle => 'テレメトリデータを削除しますか？';

  @override
  String get telemetryDeleteDialogBody =>
      'Train Libreは端末内のテレメトリー識別子とカウンターのリセット、およびPostHogへの削除依頼を試みます。依頼が失敗する場合があり、サーバー側での削除完了は確認されません。過去の識別子やバックアップは対象外となる場合があります。';

  @override
  String get telemetryDeleteConfirmButton => '今すぐデータを削除';

  @override
  String get telemetryConsentTitle => 'Train Libre の改善に協力しますか？';

  @override
  String get telemetryConsentBody =>
      'Train Libre は個人開発者によって独立して作られており、ユーザーアカウントも広告もありません。よろしければ、仮名化された利用統計を共有してください。どの機能が使われ、どこを改善できるかを把握するのに役立ちます。';

  @override
  String get telemetryConsentPointAnonymous =>
      '仮名化されていますが、イベントには技術的識別子、アプリと端末の情報、画面や機能の利用、正確なトレーニング回数と時間、食事記録数、AIリクエストの状態、栄養や体重に関連する指標が含まれる場合があります。氏名がなくても個人データまたは健康関連データとなる場合があります。';

  @override
  String get telemetryConsentPointNotSold =>
      'アプリ内広告なし：Train Libreは広告を表示しません。利用イベントはアプリ統計のため送信され、処理とホスティングはサービス設定に依存します。';

  @override
  String get telemetryConsentPointRevocable =>
      '任意：設定から今後の送信を停止できます。削除操作はローカル識別子とカウンターをリセットし、削除リクエストを試みますが、サーバー側の削除完了を確認するものではありません。';

  @override
  String get telemetryConsentAccept => 'はい、利用データを共有する';

  @override
  String get telemetryConsentDecline => 'いいえ';

  @override
  String get settingsTelemetryToggleTitle => '仮名化された利用統計を共有';

  @override
  String get settingsTelemetryToggleSubtitle =>
      '任意の利用統計には技術的識別子や測定値が含まれる場合があり、氏名がなくても個人データまたは健康関連データとなることがあります。';

  @override
  String get settingsTelemetryDeleteTitle => 'テレメトリーデータを削除';

  @override
  String get settingsTelemetryDeleteSubtitle =>
      'ローカル識別子をリセットし、削除リクエストを試みます。サーバー側の削除完了は確認されません。';

  @override
  String liveActivitySetPosition(int index, int total) {
    return '$total セット中 $index';
  }

  @override
  String get liveActivityOverdueLabel => '経過';

  @override
  String get liveActivityRirLabel => 'RIR';

  @override
  String get liveActivityRpeLabel => 'RPE';

  @override
  String get liveActivityAddExercise => '種目を追加';

  @override
  String get liveActivityOpenApp => 'アプリを開く';

  @override
  String get unit_pounds => 'lbs';

  @override
  String get unit_kilometers => 'km';

  @override
  String get unit_miles => 'mi';

  @override
  String get liveActivitySkipShort => 'スキップ';

  @override
  String get whatsNewTitle => '新機能';

  @override
  String get whatsNewSubtitle => '前回のアップデートからの変更点です。';

  @override
  String whatsNewVersionHeader(String version) {
    return 'バージョン $version';
  }

  @override
  String get whatsNewCta => 'はじめる';

  @override
  String get whatsNewAboutRow => '新機能';

  @override
  String get whatsNewAboutRowSubtitle => 'このバージョンと以前のバージョンの主な変更点';

  @override
  String get mealAnalysisPreparing => '撮影を準備しています';

  @override
  String get mealAnalysisAnalyzing => '食事を解析しています';

  @override
  String get mealAnalysisMatching => '食材を照合しています';

  @override
  String get mealAnalysisRepairing => '結果を改善しています';

  @override
  String get mealAnalysisFailed => 'うまくいきませんでした';

  @override
  String get mealAnalysisProcessingTag => 'AI VISION PROCESSING';

  @override
  String get aiScannerTitle => 'AIスキャナー';

  @override
  String get aiCaptureAnalyzing => '解析中…';

  @override
  String aiCaptureAnalyzeMeal(int count) {
    return '食事を解析（$count）';
  }

  @override
  String get aiCaptureAnalyzeText => 'テキストを解析';

  @override
  String get aiCaptureDescribeHint => '食事を説明してください（例：卵2個とトースト）…';

  @override
  String get aiCaptureBarcodeDetected => 'バーコードを検出';

  @override
  String get aiCaptureLogBarcode => '記録';

  @override
  String aiCaptureBarcodeFallback(String code) {
    return 'バーコード $code';
  }

  @override
  String get aiCaptureMoveCloser => 'もう少し近づいてください';

  @override
  String get aiCaptureMoveAway => '少し離れてください';

  @override
  String get aiCaptureOpenSettings => '設定を開く';

  @override
  String get voiceDictationTitle => '食事を音声入力';

  @override
  String get voiceHoldToTalk => '押しながら話してください';

  @override
  String get voiceSpeakNow => '話してください — 離すと終了します';

  @override
  String get voiceExampleStandalone => '例：「フラットブレッドとガーリックソースの野菜ケバブ」';

  @override
  String get voiceExampleWithPhoto =>
      '写真ではわからないことを補ってください — 例：「オリーブオイル大さじ2で炒めた」';

  @override
  String get voiceNetworkNotice =>
      'この端末は音声をローカルで認識できません。録音は文字起こしのためシステムの音声認識に送信されます。';

  @override
  String get voiceTapToRecord => 'タップして録音';

  @override
  String get voiceTapToFinish => '認識中 — タップで終了';

  @override
  String get aiChatAddImage => '画像を追加';

  @override
  String get aiChatTakePhoto => '写真を撮る';

  @override
  String get aiChatChoosePhoto => 'ライブラリから選択';

  @override
  String get aiChatRemoveImage => '画像を削除';

  @override
  String get aiChatCameraUnavailable => 'このデバイスではカメラを利用できません。';

  @override
  String get aiChatCameraPermission => '写真を撮るにはカメラへのアクセスを許可してください。';

  @override
  String get aiChatCapture => '写真を撮る';

  @override
  String get aiChatCameraOptions => 'カメラオプション';

  @override
  String get aiChatFlash => 'フラッシュ';

  @override
  String get aiChatSwitchCamera => 'カメラを切り替え';

  @override
  String get aiChatImageLimit => '画像は最大4枚まで添付できます。';

  @override
  String get aiChatImageQuestion =>
      'この画像に食べ物や飲み物が写っている場合は、栄養価を推定して、確認できる食事記録を作成してください。そうでなければ、画像の内容を簡潔に説明してください。';

  @override
  String get aiChatImageUnsupported => '選択したAIモデルは画像に対応していません。下書きは入力欄に残ります。';

  @override
  String get voiceStarting => '準備中…';

  @override
  String get voiceTidyingUp => 'テキストを整えています…';

  @override
  String get voiceNothingHeard => '認識できませんでした。もう一度試すか、入力してください。';

  @override
  String get voiceLanguage => '言語';

  @override
  String get voiceLanguageTitle => '音声入力の言語';

  @override
  String get voiceLanguageSystem => 'デバイスに合わせる';

  @override
  String get voiceLanguageHint => 'アプリの言語ではなく、話す言語を選んでください。';

  @override
  String get voiceCleanedNotice => 'フィラーを削除しました';

  @override
  String get voiceRetake => '録音し直す';

  @override
  String voiceTidiedIn(String seconds) {
    return 'AI が $seconds 秒で整理しました';
  }

  @override
  String get aiDepthImageTitle => '深度マップも送信';

  @override
  String get aiDepthImageSubtitle =>
      '食事の擬似カラー起伏を 2 枚目の画像として添付し、輪郭だけでなく高さも判断できるようにします。1 回の解析につき画像が 1 枚増えます。';

  @override
  String get aiVoiceTidyTitle => '音声入力を AI で整える';

  @override
  String get aiVoiceTidySubtitle =>
      '話し終わると、テキストが修正され箇条書きに分割されます。1 回のリクエストと数秒かかります。';

  @override
  String get voicePermissionTitle => 'マイクと音声認識';

  @override
  String get voicePermissionBody =>
      '食事を音声入力するには、録音中のマイクと、話した内容を文字にする音声認識が必要です。可能な場合は端末内で認識します。録音は保存されません。';

  @override
  String get voicePermissionContinue => '続ける';

  @override
  String get voiceApplyText => 'このテキストを使う';

  @override
  String get voiceTranscriptHint => '認識されたテキスト — ここで修正できます';

  @override
  String get voiceUnavailablePermission =>
      '音声入力にはマイクと音声認識の許可が必要です。テキストを入力することもできます。';

  @override
  String get voiceUnavailableUnsupported =>
      'この端末は音声認識に対応していません。代わりにテキストを入力してください。';

  @override
  String get voiceUnavailableFailed => '音声認識を開始できませんでした。代わりにテキストを入力してください。';

  @override
  String get mealFallbackTitle => '食事';

  @override
  String mealIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '食材$count品',
    );
    return '$_temp0';
  }

  @override
  String get mealDetailOptions => 'オプション';

  @override
  String get mealDetailViewMode => '表示';

  @override
  String get mealDetailAddIngredient => '食材を追加';

  @override
  String get mealDetailSaveAsTemplate => 'テンプレートとして保存';

  @override
  String get mealDetailSavedAsTemplate => '食事テンプレートとして保存しました。';

  @override
  String get mealDetailChangeMealType => '食事の種類を変更';

  @override
  String get mealDetailSelectMealType => '食事の種類を選択';

  @override
  String get mealDetailAmountInGrams => '量（グラム）';

  @override
  String get mealDetailApply => '適用';

  @override
  String get mealDeleteQuestion => 'この食事をどうしますか？';

  @override
  String get mealDeleteUngroupTitle => 'グループ化だけを解除';

  @override
  String mealDeleteUngroupBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '写真とグループ化を削除します。$count件の記録は個別に日記に残り、1日の合計は変わりません。',
    );
    return '$_temp0';
  }

  @override
  String get mealDeleteAllTitle => '食事と記録をすべて削除';

  @override
  String mealDeleteAllBody(int count, int kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '写真・グループ化・$count件の記録が日記から消えます。$kcal kcal がその日の合計から差し引かれます。',
    );
    return '$_temp0';
  }

  @override
  String get reanalysisTitle => '新しい結果';

  @override
  String get reanalysisSubtitle => '保存する内容はあなたが決めます。';

  @override
  String get reanalysisPrevious => '現在';

  @override
  String get reanalysisNew => '新規';

  @override
  String get reanalysisKeepPrevious => '現在のものを保持';

  @override
  String get reanalysisApplyNew => '新しいものを使う';

  @override
  String get reanalysisDiffHint => '印付き＝保存済みの内容と異なります';

  @override
  String get aiReviewDiscardTitle => 'この食事を破棄しますか？';

  @override
  String get aiReviewDiscardBody => '解析結果は保存されておらず、失われます。';

  @override
  String get aiLidarScaleTitle => 'LiDARスケールを送信';

  @override
  String get aiLidarScaleSubtitle =>
      '距離と画角をセンチメートルで測定し、AIに渡します。推定が実際に良くなるか比べるにはオフにしてください。';

  @override
  String get mealPhotoStorageSection => '食事の写真（保存容量）';

  @override
  String get mealPhotoRetentionTitle => '保存期間';

  @override
  String get mealPhotoRetentionBody => '期間が過ぎると写真は自動的に削除されます。日記の栄養記録は残ります。';

  @override
  String mealPhotoRetentionDays(int days) {
    return '$days日';
  }

  @override
  String get mealPhotoRetentionDefaultSuffix => '（既定）';

  @override
  String get mealPhotoRetentionUnlimited => '無制限';

  @override
  String get mealPhotoRetentionSaved => '保存期間を保存しました。';

  @override
  String get mealPhotoDeleteAll => 'ローカルの写真をすべて削除';

  @override
  String get mealPhotoDeleteAllTitle => '食事の写真をすべて削除しますか？';

  @override
  String get mealPhotoDeleteAllBody =>
      '端末から画像ファイルだけが削除されます。日記の記録とカロリーはそのまま残ります。';

  @override
  String get mealPhotoDeleted => '写真を削除しました。';

  @override
  String get speechSectionTitle => '音声入力・口述';

  @override
  String get speechOnDeviceActive => '端末内の音声認識が有効';

  @override
  String get speechOnDeviceBody =>
      '話した食事（「卵2個とトーストとコーヒー」）は端末内でテキストに変換され、外部に出ません。';

  @override
  String get aiCaptureTourStepShutterTitle => '食事を撮影';

  @override
  String get aiCaptureTourStepShutterDesc =>
      'シャッターボタンで異なる角度から最大4枚の写真を撮影できます。対応端末ではLiDARが自動で深度データを取得し、より正確に量を推定します。';

  @override
  String get aiCaptureTourStepBarcodeTitle => '自動バーコード認識';

  @override
  String get aiCaptureTourStepBarcodeDesc =>
      'パッケージ食品をカメラに向けるとバーコードをリアルタイムで自動認識します。このボタンでスキャナーをオン/オフできます。';

  @override
  String get aiCaptureTourBarcodeDemoProduct => '有機オートミール 500g';

  @override
  String get aiCaptureTourBarcodeDemoHint => 'バーコードをスキャンするとこのように表示されます！';

  @override
  String get aiCaptureTourStepGalleryTitle => 'ライブラリから選択';

  @override
  String get aiCaptureTourStepGalleryDesc =>
      'すでに撮影済みの写真がありますか？フォトライブラリから最大4枚を直接選択できます。';

  @override
  String get aiCaptureTourStepVoiceTitle => '音声入力・口述';

  @override
  String get aiCaptureTourStepVoiceDesc =>
      'マイクをタップして材料と分量を話してください。停止ボタンをタップすると、分析の前にテキストを確認できます。';

  @override
  String get aiCaptureTourStepTextTitle => 'テキスト・メモ入力';

  @override
  String get aiCaptureTourStepTextDesc =>
      '写真の代わりにテキストだけで食事内容を入力したり、補足メモを追加できます。';

  @override
  String get aiCaptureTourStepAnalyzeTitle => 'スマートAI解析';

  @override
  String get aiCaptureTourStepAnalyzeDesc =>
      '写真・音声・テキストが揃ったら「解析」をタップ。AIが食品を特定し、栄養目標と照合します。';

  @override
  String get aiCaptureTourReplayTooltip => '案内をもう一度見る';

  @override
  String get workoutPhotoAdd => '写真を追加';

  @override
  String get workoutPhotoTake => '写真を撮る';

  @override
  String get workoutPhotoFromLibrary => 'ライブラリから選択';

  @override
  String get workoutPhotoRemove => '写真を削除';

  @override
  String get workoutPhotoRemoveConfirm => 'この写真を削除してもよろしいですか？';

  @override
  String get workoutPhotoLimitReached => '写真の上限（4枚）に達しました';

  @override
  String workoutPhotoPagination(int current, int total) {
    return '$current / $total';
  }

  @override
  String get catalogFilterTitle => 'フィルター';

  @override
  String get catalogFilterBodyRegion => '部位';

  @override
  String get catalogFilterEquipment => '器具';

  @override
  String get catalogFilterUsage => '用途';

  @override
  String get catalogFilterReset => 'リセット';

  @override
  String get catalogFilterCombineHint =>
      '同じセクション内で複数選ぶと結果が広がり、別のセクションで選ぶと絞り込まれます。';

  @override
  String get catalogFilterDifficulty => '難易度';

  @override
  String get catalogFilterMechanic => '動作の種類';

  @override
  String get catalogFilterLaterality => '左右';

  @override
  String get catalogFilterAlreadyDone => '実施済み';

  @override
  String get catalogTrainedBadge => '履歴あり';

  @override
  String get catalogLastTrainedToday => '今日実施';

  @override
  String get catalogLastTrainedYesterday => '昨日実施';

  @override
  String catalogLastTrainedDaysAgo(int days) {
    return '$days日前';
  }

  @override
  String catalogLastTrainedOn(String date) {
    return '$dateに実施';
  }

  @override
  String get noTrainedExercisesFound => '実施済みの種目が見つかりません。';

  @override
  String get exerciseDifficultyBeginner => '初級';

  @override
  String get exerciseDifficultyIntermediate => '中級';

  @override
  String get exerciseDifficultyAdvanced => '上級';

  @override
  String get exerciseMechanicCompound => 'コンパウンド';

  @override
  String get exerciseMechanicIsolation => 'アイソレーション';

  @override
  String get exerciseLateralityBilateral => '両側';

  @override
  String get exerciseLateralityUnilateral => '片側';

  @override
  String get exerciseLateralityAlternating => '交互';

  @override
  String get exerciseClassificationTitle => '分類';

  @override
  String get exerciseMovementPatternLabel => '動作パターン';

  @override
  String get exerciseForceVectorLabel => '力の方向';

  @override
  String get exerciseMechanicLabel => '種目タイプ';

  @override
  String get exerciseLateralityLabel => '左右の使い方';

  @override
  String get exerciseDifficultyLabel => '難易度';

  @override
  String get exerciseClassificationNotSpecified => '未指定';

  @override
  String get exercisePatternOther => 'その他';

  @override
  String get exerciseUsageWarmup => 'ウォームアップ';

  @override
  String get exerciseUsageActivation => 'アクティベーション';

  @override
  String get exerciseUsageMainLift => 'メイン種目';

  @override
  String get exerciseUsageAccessory => '補助種目';

  @override
  String get exerciseUsageConditioning => 'コンディショニング';

  @override
  String get exerciseUsageFinisher => 'フィニッシャー';

  @override
  String get exerciseUsageCooldown => 'クールダウン';

  @override
  String get exerciseUsagePrehab => '予防トレーニング';

  @override
  String get exerciseForcePush => 'プッシュ';

  @override
  String get exerciseForcePull => 'プル';

  @override
  String get exerciseForceStatic => '静的';

  @override
  String get exercisePatternHorizontalPush => '水平プッシュ';

  @override
  String get exercisePatternHorizontalPull => '水平プル';

  @override
  String get exercisePatternVerticalPush => '垂直プッシュ';

  @override
  String get exercisePatternVerticalPull => '垂直プル';

  @override
  String get exercisePatternSquat => 'スクワット';

  @override
  String get exercisePatternHinge => 'ヒップヒンジ';

  @override
  String get exercisePatternLunge => 'ランジ';

  @override
  String get exercisePatternGait => '歩行・走行';

  @override
  String get exercisePatternCarry => 'キャリー';

  @override
  String get exercisePatternRotation => '回旋';

  @override
  String get exercisePatternAntiRotation => '抗回旋';

  @override
  String get exercisePatternAntiExtension => '抗伸展';

  @override
  String get exercisePatternAntiFlexion => '抗屈曲';

  @override
  String get exercisePatternAntiLateralFlexion => '抗側屈';

  @override
  String get exercisePatternSpinalFlexion => '体幹屈曲';

  @override
  String get exercisePatternSpinalExtension => '体幹伸展';

  @override
  String get exercisePatternElbowFlexion => '肘屈曲';

  @override
  String get exercisePatternElbowExtension => '肘伸展';

  @override
  String get exercisePatternShoulderFlexion => '肩屈曲';

  @override
  String get exercisePatternShoulderAbduction => '肩外転';

  @override
  String get exercisePatternScapularElevation => '肩甲骨挙上';

  @override
  String get exercisePatternHipExtension => '股関節伸展';

  @override
  String get exercisePatternHipAbduction => '股関節外転';

  @override
  String get exercisePatternHipAdduction => '股関節内転';

  @override
  String get exercisePatternKneeFlexion => '膝屈曲';

  @override
  String get exercisePatternKneeExtension => '膝伸展';

  @override
  String get exercisePatternPlantarFlexion => '底屈';

  @override
  String get exercisePatternDorsiflexion => '背屈';

  @override
  String get exercisePatternWristFlexion => '手首屈曲';

  @override
  String get exercisePatternWristExtension => '手首伸展';

  @override
  String get settingsDeveloperTitle => '開発者';

  @override
  String get settingsDeveloperSubtitle => '診断と実験的なオプション';

  @override
  String get developerLabExperienceSection => '経験レベル';

  @override
  String get developerLabExperienceLabel => '経験レベル';

  @override
  String get developerLabExperienceHint => 'テスト用です — レベルはまだ初期設定では尋ねられません。';

  @override
  String get experienceLevelBeginner => '初心者';

  @override
  String get experienceLevelAdvanced => '上級者';

  @override
  String get experienceLevelPro => 'プロ';

  @override
  String get experienceLevelBeginnerDescription =>
      'トレーニング入門に最適：重量と回数の基本に集中。筋肉名も「肩」など日常的で分かりやすい表現です。';

  @override
  String get experienceLevelAdvancedDescription =>
      '定期的に鍛えている方向け：カタログや種目で詳細な解剖学的部位（三角筋前部・中部・後部など）を表示します。';

  @override
  String get experienceLevelProDescription =>
      '運動強度を正確に判断できる経験者向け：RPEと有酸素運動の強度ゾーンを追加します。';

  @override
  String get diaryWeightLabel => '体重';

  @override
  String get diaryWeightPitch => '体重の記録を続けると推奨カロリーがより正確になります';

  @override
  String get diaryWeightStaleNudge => 'しばらく記録がありません。定期的な記録で推奨カロリーの精度を保てます';

  @override
  String get diaryWeightLog => '記録';

  @override
  String get diaryWeightLogLong => '体重を記録';

  @override
  String diaryWeightDaysAgo(int days) {
    return '$days日前';
  }

  @override
  String get diaryWeightToday => '今日';

  @override
  String get diaryWeightRange => '通常の範囲外の値です';

  @override
  String get diaryWeightLoadError => '体重を読み込めませんでした。';

  @override
  String get diaryWeightSaveError => '体重を保存できませんでした。もう一度お試しください。';

  @override
  String get diaryWeightRetry => '再試行';

  @override
  String get settingsTrainingExperienceTitle => 'トレーニング経験';

  @override
  String get settingsTrainingExperienceSubtitle => '筋肉の専門用語の詳細度と強度列の表示';

  @override
  String get settingsTrainingProgressionTitle => 'トレーニングの進捗';

  @override
  String get settingsTrainingProgressionSubtitle => '履歴に基づいた重量の提案';

  @override
  String get progressionPromptTitle => 'Progressive Engine を有効にしますか？';

  @override
  String get progressionPromptDescription =>
      'Train Libre でトレーニングの以前の記録が見つかりました。Progressive Engine は過去のセットから次のセットの適切な重量を自動提案できます。';

  @override
  String get progressionPromptFeatureSmartWeights => '直近のセットに基づいた自動重量提案';

  @override
  String get progressionPromptFeatureStayInControl =>
      'いつでもすべての数値を手動で変更・上書きできます';

  @override
  String get progressionPromptEnableAction => '提案を有効にする';

  @override
  String get progressionPromptDismissAction => '後で';

  @override
  String get trainingProgressionOff => 'オフ';

  @override
  String get trainingProgressionSuggest => '提案';

  @override
  String get progressionTogether => 'セットを一緒に伸ばす';

  @override
  String get progressionIndividually => 'セットを個別に伸ばす';

  @override
  String get progressionPolicy => 'セットの進行方法';

  @override
  String get progressionToggleEnabled => '自動進行をオン';

  @override
  String get progressionToggleDisabled => '自動進行をオフ';

  @override
  String get workoutKeyboardNextField => '次の入力欄へ移動';

  @override
  String get workoutKeyboardClose => 'キーボードを閉じる';

  @override
  String get progressionSetOutcome => 'セットの扱い';

  @override
  String get progressionDetails => '進歩と器具';

  @override
  String get progressionLargeStep => '次の利用可能な重量は大きな増減です。確認して試すか、現在の重量を維持できます。';

  @override
  String get progressionBridge =>
      '任意の一時目標：範囲の上限より2回多い回数。設定した範囲は変わりません。達成すると次の実際の重量が再提示されます。';

  @override
  String get progressionUnavailable =>
      '次の重量がありません。維持するか、利用可能な重量を修正するか、新しい基準を選べます。';

  @override
  String get progressionOvershoot =>
      'この記録は上限より3回以上多くなっています。記録を確認してから次の重量か新しい基準を選んでください。';

  @override
  String get progressionStall =>
      '比較可能な3回のセッションでこのセットが範囲を下回りました。提案された軽い負荷を選ぶか、計画を維持するか、範囲を編集できます。自動変更はありません。';

  @override
  String get progressionBoundary =>
      '新しい測定方式と基準です。この種目の移行を確認してください。補助、自重、追加重量は別の測定方式です。';

  @override
  String get progressionAccept => '目標を確認';

  @override
  String get progressionDecline => '現在の重量を維持';

  @override
  String get progressionDismiss => '提案を閉じる';

  @override
  String get progressionRecalibrate => '新しい基準を選ぶ';

  @override
  String get progressionConfirmLog => '記録を確認して次の重量を検討';

  @override
  String get progressionLoads => '利用可能な重量（セミコロン区切り）';

  @override
  String get progressionEquipment => '器具の識別名（任意）';

  @override
  String get progressionContext => '状況や一時的な理由（任意）';

  @override
  String get progressionCompleted => '通常どおり完了';

  @override
  String get progressionAbandoned => '途中で中止';

  @override
  String get progressionPain => '痛みのため中止';

  @override
  String get progressionEquipmentInterrupted => '器具または設定に問題があった';

  @override
  String get progressionPainGuidance =>
      'このセットを中止してください。続ける前に適切な評価を検討してください。重量の提案は行いません。';

  @override
  String get progressionUserLadder => '設定した利用可能な重量';

  @override
  String get progressionEquipmentLadder => '器具の重量段階';

  @override
  String get progressionFallback => '器具の既定刻みを使用';

  @override
  String get progressionHold => '重量を維持し、この位置の範囲と履歴に合わせて回数を提案します。';

  @override
  String get progressionOrdinary => '上限達成：次の利用可能な重量に進み、回数は範囲の下限から始めます。';

  @override
  String get progressionAnchor => '連動するセットは前回の重量差を今日の重量に反映します。';

  @override
  String get progressionNewPosition =>
      '新しい位置：今日の完了セットからの暫定基準であり、過去の進歩の証拠ではありません。';

  @override
  String get progressionWithheld => '提案に使える比較可能な記録がありません。';

  @override
  String get progressionOffered => '提示済み';

  @override
  String get progressionAccepted => '承認済み';

  @override
  String get progressionRejected => '辞退済み';

  @override
  String get progressionInvalidLoads => '0以上の重量を1つ以上入力してください。';

  @override
  String get progressionBodyweight => '自重';

  @override
  String get progressionWeighted => '追加重量ありの自重';

  @override
  String get progressionAssisted => '補助';

  @override
  String get createGoalTitle => '新しい目標を設定';

  @override
  String get goalConfirmCreateButton => '目標を開始する';

  @override
  String get goalStep1Question => 'どのような目標ですか？';

  @override
  String get goalStep1Description => '方向性を選択するか、自分の言葉で自由に目標を記述してください。';

  @override
  String goalStepProgress(int current, int total) {
    return '$total ステップ中 $current';
  }

  @override
  String get goalStartingPointAndTargetTitle => 'スタート地点と目標';

  @override
  String get goalStartingPointAndTargetDescription =>
      '開始時点を確認し、方向性に合った目標を選びます。';

  @override
  String get goalTargetDirectionLoseError => '減量目標では、開始体重より低い目標を選んでください。';

  @override
  String get goalTargetDirectionGainError => '増量目標では、開始体重より高い目標を選んでください。';

  @override
  String get goalDriverSettingDescription =>
      'Train Libre はこの目標をもとに、毎日のカロリーとマクロ目標を調整します。';

  @override
  String get goalPresetLoseWeight => '減量';

  @override
  String get goalPresetLoseWeightDescription => '体脂肪を減らし、計画的に体重を落とします。';

  @override
  String get goalPresetGainWeight => '増量';

  @override
  String get goalPresetGainWeightDescription => '筋肉量を増やし、着実に体重を増やします。';

  @override
  String get goalPresetMaintainWeight => '体重維持';

  @override
  String get goalPresetMaintainWeightDescription => '安定した許容範囲内で現在の体重をキープします。';

  @override
  String get goalPresetRecomposition => 'ボディリポジション';

  @override
  String get goalPresetRecompositionDescription => '体脂肪を落としながら同時に筋肉をつけます。';

  @override
  String get goalPresetCustom => 'カスタム目標';

  @override
  String get goalPresetCustomDescription => '自由な言葉でオリジナルの目標を設定します。';

  @override
  String get goalCustomTitleLabel => '目標のタイトル';

  @override
  String get goalCustomTitleHint => '例: 夏に向けたシェイプアップ、ハーフマラソン完走';

  @override
  String get goalStep2Question => 'どのように進捗を測りますか？';

  @override
  String get goalStep2Description => '目標に最適な測定指標を選択してください。';

  @override
  String get goalMetricWeightTitle => '体重';

  @override
  String get goalMetricWeightSubtitle => '定期的な測定によりkgまたはlbsで記録します。';

  @override
  String get goalMetricBodyFatTitle => '体脂肪率（%）';

  @override
  String get goalMetricBodyFatSubtitle => '体脂肪率の推移を記録します。';

  @override
  String get goalMetricCircumferenceTitle => '周囲径 / ウエストサイズ';

  @override
  String get goalMetricCircumferenceSubtitle => 'ウエストなどのサイズ変化を追跡します。';

  @override
  String get goalMetricDirectionalOnlyTitle => '方向性のみ指定';

  @override
  String get goalMetricDirectionalOnlySubtitle => '具体的な数値目標を決めず、プロセスを継続します。';

  @override
  String get goalStep3Question => 'ペースと詳細設定';

  @override
  String get goalStep3Description => '目標値や希望の週間ペースを任意で設定できます。';

  @override
  String get goalCustomDirectionPrompt => 'この目標で毎日の食事目標を自動調整しますか？';

  @override
  String get goalCustomDirectionNone => '記録・ドキュメントのみ';

  @override
  String get goalTargetValueOptionalLabel => '目標値（任意）';

  @override
  String get goalWeeklyRateLabel => '計画された週間ペース';

  @override
  String get goalStep4Question => '目標期日はありますか？';

  @override
  String get goalStep4Description => '期日の設定は完全に任意です。焦る必要はありません。';

  @override
  String get goalNoDeadlineOption => '期日なし';

  @override
  String get goalSelectDatePrompt => '日付を選択';

  @override
  String get goalRemoveDeadlineChip => '期日を削除';

  @override
  String get goalStep5Question => '開始日と基準値';

  @override
  String get goalStep5Description => 'この目標はいつから始めますか？基準となる測定値を自動検索します。';

  @override
  String get goalStartDateLabel => '開始日';

  @override
  String get goalBaselineFoundTitle => '基準測定値が見つかりました';

  @override
  String get goalBaselineNotFoundTitle => '基準測定値がありません';

  @override
  String get goalBaselineNotFoundDescription =>
      '最初の体重を記録するまで、この目標は「測定待ち」状態で開始されます。';

  @override
  String get goalStep6Question => 'なぜこの目標を目指しますか？';

  @override
  String get goalStep6Description =>
      '自分だけの動機を記録しておくことで、意欲を維持できます。端末内のみに保存されます。';

  @override
  String get goalStepBaselineQuestion => '開始日と開始体重';

  @override
  String get goalStepBaselineDescription => 'この目標はいつ開始しますか？その日の体重を開始値として使用します。';

  @override
  String get goalStepTargetWeightQuestion => '目標体重は？';

  @override
  String get goalStepTargetWeightDescription => '希望する目標体重を入力してください。';

  @override
  String get goalStepTrajectoryQuestion => 'ペースと目標日を計画';

  @override
  String get goalStepTrajectoryDescription =>
      '目標日または週間変化量を選ぶと、もう一方がリアルタイムで計算されます。';

  @override
  String goalEnterBaselineWeightPrompt(String unit) {
    return '開始体重を入力（$unit）';
  }

  @override
  String goalTargetWeightLabel(String unit) {
    return '目標体重（$unit）';
  }

  @override
  String get goalWeightDifferenceLabel => '予定変化量';

  @override
  String get goalPlanByDate => '目標日から計画';

  @override
  String get goalPlanByRate => '週間ペースから計画';

  @override
  String get goalEstimatedDailyDelta => '1日のカロリー調整量';

  @override
  String goalEstimatedDuration(int weeks) {
    return '期間：$weeks週間';
  }

  @override
  String get goalRateGentle => '緩やか（0.25 kg/週）';

  @override
  String get goalRateModerate => '標準（0.50 kg/週）';

  @override
  String get goalRateAthletic => 'アスリート向け（0.75 kg/週）';

  @override
  String get goalRateAggressive => '積極的（1.00 kg/週）';

  @override
  String get goalRateCustom => 'カスタムペース（スライダー）';

  @override
  String get goalDurationCustom => 'カレンダーで期日を選択...';

  @override
  String get goalPaceFeedbackSafe => '推奨される持続可能なペースです（体重の0.5%〜1.0%/週）。';

  @override
  String get goalPaceFeedbackAggressive => '積極的なペースです。十分なたんぱく質と回復を特に意識してください。';

  @override
  String get goalPaceFeedbackGentle => '非常に緩やかで、長期間続けやすいペースです。';

  @override
  String get goalPaceFeedbackMaintain => 'バランスの取れたエネルギー摂取で体重を維持します。';

  @override
  String get goalReasonSuggestionHealth => '健康と活力';

  @override
  String get goalReasonSuggestionFitness => 'フィットネスとパフォーマンス';

  @override
  String get goalReasonSuggestionShape => '理想の体型とスタイル';

  @override
  String get goalReasonSuggestionEvent => '大会やイベントに向けて';

  @override
  String get goalReasonSuggestionEnergy => '日々の活力を高める';

  @override
  String get goalReasonSuggestionStrength => '筋力と筋肥大';

  @override
  String get goalReasonSuggestionConfidence => '自信とウェルビーイング';

  @override
  String get goalReasonSuggestionLongevity => '長寿と健康維持';

  @override
  String get goalReasonSuggestionHabits => '健康的な習慣と自制心';

  @override
  String get goalReasonSuggestionClothing => '服をすっきりと着こなす';

  @override
  String get goalReasonPlaceholder => '例: 体を軽くして、もっと軽快に動けるようになりたい...';

  @override
  String get goalReasonPrivacyNotice =>
      'メモはアプリに保存され、バックアップまたは承認済みのAIリクエストに含まれる場合があります。';

  @override
  String get goalStep7Question => '確認と開始';

  @override
  String get goalStep7Description => '内容を確認し、目標をアクティブにしてください。';

  @override
  String get goalAreaLabel => '目標カテゴリ';

  @override
  String get goalStartLabel => '開始時の基準値';

  @override
  String get goalWaitingForMeasurementShort => '測定待ち';

  @override
  String get goalTargetLabel => '目標値';

  @override
  String get goalDirectionalOnly => 'プロセス重視';

  @override
  String get goalTargetDateLabel => '目標期日';

  @override
  String get goalDriverSettingLabel => '栄養プランに連動';

  @override
  String get noActiveGoalTitle => 'アクティブな目標はありません';

  @override
  String get noActiveGoalSubtitle => 'Train Libreは目標設定なしでも完全に動作します。';

  @override
  String get noActiveGoalDescription =>
      '体重、体脂肪、またはカスタム目標をいつでも設定して、軌跡追跡と週間レビューを有効にできます。';

  @override
  String get createGoalButton => '目標を設定する';

  @override
  String get goalWaitingForBaselineLabel => '測定待ち';

  @override
  String get goalBaselineHeader => '開始（基準値）';

  @override
  String get goalCurrentHeader => '現在';

  @override
  String get goalTargetHeader => '目標';

  @override
  String get goalProgressSectionTitle => '進捗';

  @override
  String goalRemainingDistanceLabel(String distance) {
    return '残り $distance';
  }

  @override
  String get weekShort => '週';

  @override
  String get goalNoTargetDateShort => '期日なし';

  @override
  String get reviewStatusOnTrack => '順調';

  @override
  String get reviewStatusSlower => '予定より遅れ気味';

  @override
  String get reviewStatusFaster => '予定より早め';

  @override
  String get reviewStatusCalibrating => '測定・調整中';

  @override
  String get reviewStatusBehind => '計画より遅れています';

  @override
  String get reviewStatusAhead => '計画より進んでいます';

  @override
  String get reviewStatusTargetReached => '目標達成';

  @override
  String get reviewStatusTargetDateNeedsReview => '目標日の見直しが必要です';

  @override
  String reviewOverallSummary(String overall, String momentum) {
    return '全体の推移：$overall。直近7日間：$momentum。';
  }

  @override
  String get reviewMomentumMatchingPlan => '計画どおり';

  @override
  String get reviewMomentumCatchingUp => '遅れを取り戻しています';

  @override
  String get reviewMomentumFallingBehind => 'さらに遅れています';

  @override
  String get reviewMomentumMovingFaster => 'より速く進んでいます';

  @override
  String get reviewMomentumMovingSlower => 'よりゆっくり進んでいます';

  @override
  String get reviewMomentumUnclear => 'まだ判断できません';

  @override
  String reviewNextAnalysisScheduled(String date) {
    return '次回のアダプティブ分析: $date（最低3回の測定と4日分の記録が必要）';
  }

  @override
  String get weeklyReviewCardHeaderBadge => '週間レビュー';

  @override
  String get weeklyReviewCardOverallLabel => '全体の進捗';

  @override
  String get weeklyReviewCardRecentLabel => '過去7日間';

  @override
  String get weeklyReviewPendingDefaultExplanation =>
      'アダプティブエンジンが7日間のトレンドと目標の軌跡を比較します。';

  @override
  String get weeklyReviewNutritionSectionTitle => '栄養のおすすめ';

  @override
  String get weeklyReviewCaloriesTitle => '1日のカロリー目標';

  @override
  String get weeklyReviewCaloriesCurrent => '現在';

  @override
  String get weeklyReviewCaloriesRecommended => 'おすすめ';

  @override
  String weeklyReviewCaloriesChange(String change) {
    return '1日あたり $change kcal';
  }

  @override
  String weeklyReviewCaloriesComparison(
    String current,
    String recommended,
    String change,
  ) {
    return '1日 $current → $recommended kcal（$change）';
  }

  @override
  String get weeklyReviewWeightProgressTitle => '体重目標の進捗';

  @override
  String get weeklyReviewWeightPlannedLabel => '現在の予定値';

  @override
  String get weeklyReviewWeightTrendLabel => '最近の傾向';

  @override
  String get weeklyReviewAdjustPlanTitle => '目標プランを調整';

  @override
  String get weeklyReviewAdjustRate => '週間ペースを調整';

  @override
  String get weeklyReviewAdjustDate => '目標日を変更';

  @override
  String get weeklyReviewDetailsTitle => '進捗の詳細';

  @override
  String get weeklyReviewDecisionTitle => '次のステップ';

  @override
  String get weeklyReviewContinueLogging => '記録を続ける';

  @override
  String get weeklyReviewPreviewNoChanges => 'サンドボックスのプレビューです。変更は保存されていません。';

  @override
  String get reviewOpenDetailsButton => 'レビューを見る';

  @override
  String get applyRecommendationButton => '推奨を適用';

  @override
  String get weeklyReviewScreenTitle => '週次目標レビュー';

  @override
  String get reviewSufficiencyGateTitle => '過去7日間のデータ基盤';

  @override
  String get reviewWeighInsCountLabel => '体重測定';

  @override
  String get reviewLoggedDaysCountLabel => '食事記録日数';

  @override
  String get reviewTrajectoryComparisonTitle => '軌跡の比較';

  @override
  String get reviewPlanVsRealityTitle => '計画と実績';

  @override
  String get reviewExpectedByNowLabel => '現時点の計画値';

  @override
  String get reviewSmoothedCurrentLabel => '現在の平滑値';

  @override
  String get reviewTrajectoryGapLabel => '計画との差';

  @override
  String get reviewRequiredRateLabel => '今後必要なペース';

  @override
  String get reviewProjectedDateLabel => '予測目標日';

  @override
  String get reviewNutritionAdjustTargets =>
      '体重の推移が計画したペースと異なっています。記録された日数から、1日の目標を調整する提案ができます。';

  @override
  String get reviewNutritionKeepTargetsIntakeDiffers =>
      '現在の目標は引き続き適切です。記録した摂取量との差が主因なので、計画変更だけでは解決しません。';

  @override
  String get reviewNutritionKeepTargets => '今週は1日の目標を変更する必要はありません。';

  @override
  String get reviewNutritionTrajectoryChangeNeeded =>
      '現在の期日を守るために必要なペースは、適切な栄養調整の範囲ではありません。目標、ペース、または日付を変更してください。';

  @override
  String get reviewNutritionInsufficientData =>
      '通常どおり記録を続けてください。信頼できる栄養調整には、まだ直近のデータが足りません。';

  @override
  String get reviewObservedRateLabel => '観測されたトレンド';

  @override
  String get reviewTargetRateLabel => '計画されたペース';

  @override
  String get reviewEstimatedTDEELabel => '推定維持カロリー（TDEE）';

  @override
  String get reviewRecommendationTitle => '推奨される日次目標';

  @override
  String get reviewActionApplyRecommendation => '推奨される日次目標を適用する';

  @override
  String get weeklyReviewApplyTargetsAction => '目標値を適用';

  @override
  String get weeklyReviewDateExtensionTitle => '目標期日を調整';

  @override
  String weeklyReviewDateExtensionContent(String rate, String date) {
    return '現在の期日を守るために必要なペースは生理学的に過度な負担となります。安全のため、週間ペースを$rateに制限し、目標期日を$dateへ変更しました。';
  }

  @override
  String get weeklyReviewRateTitle => '週のペース';

  @override
  String get weeklyReviewDateTitle => '目標日';

  @override
  String get weeklyReviewRateNoChange => '変更なし';

  @override
  String get weeklyReviewDateOnTrack => '予定通り';

  @override
  String weeklyReviewDateDaysChange(String days) {
    return '$days日';
  }

  @override
  String get weeklyReviewPlanUpdatedSnack => '目標値および目標の軌跡を正常に更新しました。';

  @override
  String get reviewActionAdjustTrajectory => '目標と軌跡を調整する';

  @override
  String get weeklyReviewKeepGoalAction => '目標を維持';

  @override
  String get reviewDismissedSnack => 'レビューを閉じました。現在の目標値が維持されます。';

  @override
  String get adjustGoalTitle => '目標を調整';

  @override
  String get adjustGoalDescription =>
      '目標体重、期日、または週間ペースを調整します。他の変数は同期して再計算されます。';

  @override
  String get adjustGoalFixOptionKeepDate => '期日を固定';

  @override
  String get adjustGoalFixOptionKeepRate => 'ペースを固定';

  @override
  String get adjustGoalExtremeRateWarning =>
      '注意: このペースは生理学的に推奨される一般的な基準から大きく乖離しています。';

  @override
  String get adjustGoalApplyAsSuccessorButton => '後続の目標として適用';

  @override
  String get adjustGoalConfirmTitle => '計画を更新しますか？';

  @override
  String get adjustGoalConfirmContent => 'これまでの進捗と測定値はすべて保持され、新しい軌跡は今日から始まります。';

  @override
  String get adjustGoalUpdatePlanButton => '計画を更新';

  @override
  String get adjustGoalAcceptRecommendationAndUpdatePlan => '推奨案を受け入れて計画を更新';

  @override
  String get adjustGoalRecommendedTitle => '推奨される調整';

  @override
  String adjustGoalRecommendedPlan(String date, String rate) {
    return '現実的なペースを維持し、目標日を$dateに変更します（$rate）。';
  }

  @override
  String adjustGoalRecommendedKeepDatePlan(String date, String rate) {
    return '目標日$dateを維持し、ペースを$rateに調整します。';
  }

  @override
  String get adjustGoalSelectRecommendedPlan => '推奨案を選択';

  @override
  String get adjustGoalConfirmButton => '適用';

  @override
  String get adjustGoalTargetWeightLabel => '目標体重';

  @override
  String get adjustGoalTargetDateLabel => '目標期日';

  @override
  String get adjustGoalWeeklyRateLabel => '計画された週間ペース';

  @override
  String get goalDetailScreenTitle => '目標の詳細';

  @override
  String get retireGoalDialogTitle => '目標を終了しますか？';

  @override
  String get retireGoalDialogContent =>
      '目標はアーカイブされ、アダプティブ栄養の基準としては使用されなくなります。後でいつでも再開できます。';

  @override
  String get retireGoalConfirmButton => '目標を終了';

  @override
  String get goalRetiredSuccessSnack => '目標が終了され、アーカイブされました。';

  @override
  String get resumeGoalDialogTitle => '目標を再開しますか？';

  @override
  String get resumeGoalDialogContent => 'この目標が再びアクティブになり、栄養プランを調整します。';

  @override
  String get resumeGoalConfirmButton => '再開する';

  @override
  String get goalResumedSuccessSnack => '目標が正常に再開されました。';

  @override
  String get goalStatusActive => '進行中';

  @override
  String get goalStatusRetired => '終了';

  @override
  String get goalStatusSuperseded => '更新済';

  @override
  String goalStartedOnLabel(String date) {
    return '$date に開始';
  }

  @override
  String get goalDrivesNutritionBadge => '栄養プランに連動';

  @override
  String get goalDocumentationOnlyBadge => '記録のみ';

  @override
  String get goalWaitingForBaselineCalloutTitle => '基準となる測定値が必要です';

  @override
  String get goalWaitingForBaselineCalloutDescription =>
      'この目標の開始日以前の測定データがありません。進捗と軌跡を計算するために、最初の体重を記録してください。';

  @override
  String get recordFirstMeasurementButton => '最初の測定を記録する';

  @override
  String get goalWeightHistoryChartTitle => '体重の推移と目標ライン';

  @override
  String get goalPersonalMotivationTitle => '設定した動機・理由';

  @override
  String get retireGoalButton => '目標を終了';

  @override
  String get resumeGoalButton => '目標を再開';

  @override
  String get myGoalsOperativeTargetsBanner => '日々の目標値へ（カロリー・マクロ・水分）';

  @override
  String get myGoalsActiveGoalSectionHeader => 'アクティブな目標';

  @override
  String get myGoalsHistorySectionHeader => '過去の目標履歴';

  @override
  String get goalsScreenToMyGoalsBannerTitle => '長期的な目標をお探しですか？';

  @override
  String get goalsScreenToMyGoalsBannerSubtitle => '「マイゴール」で体重の軌跡とレビューを管理できます。';

  @override
  String get dailyOperatingTargetsTitle => '日次目標';

  @override
  String get dailyOperatingTargetsSubtitle => 'カロリー、主要栄養素、水分';

  @override
  String get adjustDailyTargetsButton => '日次目標を変更';

  @override
  String get targetCaloriesLabel => '日次目標';

  @override
  String get goalNotificationSettingsTitle => '目標とレビューの通知';

  @override
  String get goalNotificationWeeklyReviewTitle => '週間レビューの準備完了';

  @override
  String get goalNotificationWeeklyReviewSubtitle => '7日間の分析が利用可能になったときに通知します。';

  @override
  String get goalNotificationAdaptiveDueTitle => '新しい推奨の更新時';

  @override
  String get goalNotificationAdaptiveDueSubtitle => '日次目標の調整が推奨されたときに通知します。';

  @override
  String get goalNotificationTargetDateTitle => '目標期日のリマインダー';

  @override
  String get goalNotificationTargetDateSubtitle => '期日が近づいた際の穏やかな通知（プレッシャーなし）。';

  @override
  String get goalNotificationPrivacyNotice =>
      '通知はすべて端末内で処理されます。体重やカロリーなどのプライベートな数値がロック画面に表示されることはありません。';

  @override
  String get goalMaintainCorridor => '± 1.0 kg (維持範囲)';

  @override
  String get goalNeedsFirstMeasurementPrompt => '最初の体重を記録して、進捗とトレンドを表示しましょう。';

  @override
  String goalRemainingDistanceText(String distance) {
    return '残り $distance';
  }

  @override
  String get goalMaintenanceStable => '目標範囲内で安定';

  @override
  String get goalMaintenanceDrifting => '目標範囲からわずかに乖離';

  @override
  String get goalJourneyInProgress => '目標に向けて進行中です';

  @override
  String get goalExtendAction => '目標を延長';

  @override
  String get goalTapToContinue => 'タップして続ける';

  @override
  String get goalJourneyTargetReached => '目標を達成しました';

  @override
  String get goalNotifyWeeklyReviewTitle => '週間レビューの準備完了';

  @override
  String get goalNotifyWeeklyReviewSubtitle => '7日間の分析が利用可能になったときに通知します。';

  @override
  String get goalNotifyRecommendationDueTitle => '新しい推奨の更新時';

  @override
  String get goalNotifyRecommendationDueSubtitle => '日次目標の調整が推奨されたときに通知します。';

  @override
  String get goalNotifyTargetDateTitle => '目標期日のリマインダー';

  @override
  String get goalNotifyTargetDateSubtitle => '期日が近づいた際の穏やかな通知（プレッシャーなし）。';

  @override
  String get goalNotifyPrivacyTitle => 'プライバシーとローカル処理';

  @override
  String get goalNotifyPrivacyBody =>
      '目標とレビューの通知は端末内で処理され、目標・体重・カロリーに関する有用な詳細を含む場合があります。ロック画面のプレビューと通知を控える時間帯は、OSの設定で管理してください。';

  @override
  String get goalNotificationSettingsSubtitle => 'レビューや期日に関するローカル通知';

  @override
  String get notificationSettingsTitle => '通知';

  @override
  String get notificationSettingsSubtitle => 'トレーニング、日記、目標';

  @override
  String get notificationExactAlarmTitle => '正確なタイマーを許可';

  @override
  String get notificationExactAlarmSubtitle =>
      'Androidの設定でアラームとリマインダーを許可すると、バックグラウンドでも休憩終了音を時間どおりに再生できます。';

  @override
  String get notificationLiveWorkoutSectionTitle => 'ワークアウト中';

  @override
  String get notificationRestTimerTitle => '休憩タイマーの通知';

  @override
  String get notificationRestTimerSubtitle => '休憩タイマーの終了時にシステム通知を表示します。';

  @override
  String get notificationIgnoreSilentTitle => '消音モードを無視';

  @override
  String get notificationIgnoreSilentSubtitle =>
      'アプリ使用中は消音モードでも休憩終了音を再生します。バックグラウンド通知はシステム設定に従います。';

  @override
  String get notificationWorkoutSectionTitle => 'トレーニングプラン';

  @override
  String get notificationGoalsSectionTitle => '目標とレビュー';

  @override
  String get workoutPlanNotifyTitle => 'トレーニング日に通知';

  @override
  String get workoutPlanNotifySubtitle => '予定されたトレーニング日のみ。埋め合わせを促す通知はありません。';

  @override
  String get workoutPlanNotifyTimeTitle => '通知時刻';

  @override
  String get workoutPlanNotifyNoActivePlan => 'トレーニングプランを有効にすると通知が有効になります。';

  @override
  String get notificationPermissionDenied => 'システム設定で通知が無効になっています。';

  @override
  String get notificationPrivacyTitle => '端末内で管理';

  @override
  String get notificationPrivacyBody => '通知は端末内で予約され、アプリの起動時や日記の変更時に更新されます。';

  @override
  String get workoutPlanReminderTitle => 'ワークアウトの予定があります';

  @override
  String workoutPlanReminderBody(String routineName, String planName) {
    return '$planNameの次の予定は$routineNameです。';
  }

  @override
  String get weeklyGoalReviewNotificationTitle => '週間レビューの準備完了';

  @override
  String get weeklyGoalReviewNotificationBody => '新しい7日間の分析が栄養ハブで確認できます。';

  @override
  String weeklyGoalReviewNotificationDetailedBody(
    String goalTitle,
    int calories,
  ) {
    return '$goalTitle：更新後の推奨は1日$calories kcalです。詳しい根拠はレビューで確認できます。';
  }

  @override
  String get goalTargetDateReminderTitle => '目標期日のお知らせ';

  @override
  String goalTargetDateReachedBody(String goalTitle) {
    return '「$goalTitle」の目標期日は本日です。';
  }

  @override
  String goalTargetDateApproachingBody(String goalTitle) {
    return '「$goalTitle」の目標期日が近づいています。';
  }

  @override
  String get back => '戻る';

  @override
  String get yes => 'はい';

  @override
  String get no => 'いいえ';

  @override
  String get retry => '再試行';

  @override
  String get saving => '保存中...';

  @override
  String get emptyStateMeasurements => '測定データがまだ記録されていません。';

  @override
  String get goalTrackingModeTitle => 'どのように計画しますか？';

  @override
  String get goalTrackingModeDescription => '栄養目標を決める方法を選択してください。';

  @override
  String get goalTrackingModeOpen => 'オープン目標';

  @override
  String get goalTrackingModeOpenDescription => '目標体重、期日、独自の週間変化量を設定しません。';

  @override
  String get goalTrackingModeWeeklyRate => '週間変化量';

  @override
  String get goalTrackingModeWeeklyRateDescription => '1週間あたりの体重変化量を設定します。';

  @override
  String get goalTrackingModeTargetWeight => '目標体重';

  @override
  String get goalTrackingModeTargetWeightDescription => '目標体重と、必要に応じて期日を設定します。';

  @override
  String goalTrackingModeDefaultRateInfo(String rate) {
    return '推奨では安全な標準値 $rate が使用され、明示されます。';
  }

  @override
  String get goalTrackingOpenReady =>
      'オープン目標を設定できます。推奨には、この方向に応じた安全な標準値が使われます。';

  @override
  String get goalTargetDateOptional => '目標日（任意）';

  @override
  String get goalReplaceActiveTitle => '有効な栄養目標を置き換えますか？';

  @override
  String get goalReplaceActiveBody =>
      '現在の栄養目標を完了して置き換えます。推奨を適用するまで1日の目標値は変わりません。';

  @override
  String get goalReplaceActiveConfirm => '目標を置き換える';

  @override
  String goalCreateError(String error) {
    return '目標を保存できませんでした：$error';
  }

  @override
  String goalAdjustError(String error) {
    return '目標を調整できませんでした：$error';
  }

  @override
  String reviewActionError(String error) {
    return 'レビュー操作に失敗しました：$error';
  }

  @override
  String get calculationBasisTitle => '計算の基準';

  @override
  String get calculationBasisSubtitle => '日常活動と追加の有酸素運動';

  @override
  String get estimatedOneRepMaxInfoTitle => '推定1RM（Brzycki式）';

  @override
  String get estimatedOneRepMaxInfoExplanation =>
      '完了したセットから筋力を推定し、進捗の記録に役立てます。';

  @override
  String get estimatedOneRepMaxInfoPoints =>
      '1RM ≈ 実効負荷 × (36 / (37 − 回数))、1〜12回の場合。\n完了したセットからの推定値であり、最大重量を直接測定した結果ではありません。\n自重種目や補助ありの種目では、実効負荷に体重と補助量が反映されます。';

  @override
  String get estimatedOneRepMaxInfoDetailsTitle => 'Brzycki式の詳細';

  @override
  String get estimatedOneRepMaxInfoDetails =>
      'Train LibreはBrzycki式を使い、セットの実効負荷から1回最大重量（1RM）を推定します。式は 1RM = 実効負荷 × (36 / (37 − 回数)) です。13回以上のセットは使用しません。あくまで推定値であり、個人のフォームやパフォーマンスによって結果は異なります。';

  @override
  String get setTimerStart => 'タイマーを開始';

  @override
  String get setTimerRunning => 'タイマー実行中';

  @override
  String get setTimerStop => 'タイマーを停止';

  @override
  String get aiScanLogsTitle => 'AI食事認識ログ';

  @override
  String get aiScanLogsPrivacy => 'この端末にのみ保存。食事の文章・写真・キーは含みません。最大20件。';

  @override
  String get aiScanLogsEmpty => 'まだ食事スキャンのログはありません。';

  @override
  String aiScanLogsCount(int count) {
    return '$count件のスキャン';
  }

  @override
  String get aiScanLogsCopyAll => 'すべてコピー';

  @override
  String get aiScanLogsClear => 'ログを消去';

  @override
  String get aiScanLogsCopy => 'ログをコピー';

  @override
  String get aiScanLogsCopied => 'ログをクリップボードにコピーしました';

  @override
  String get aiScanLogsPhotos => '写真';

  @override
  String get aiScanLogsFirstPass => '初回検証に合格';

  @override
  String get aiScanLogsValidations => '選択した検証 / 合計';

  @override
  String get aiScanLogsRepairs => '自動修正';

  @override
  String get aiScanLogsHedge => '並列リクエスト';

  @override
  String get aiScanLogsTokens => '合計トークン（入力 / 出力）';

  @override
  String get aiScanLogsUnknown => '不明';

  @override
  String get aiScanLogsCalls => 'プロバイダーへのリクエスト';

  @override
  String get aiScanLogsReview => 'レビュー結果';

  @override
  String get aiScanLogsCorrections => 'ユーザーによるAI修正';

  @override
  String get aiScanLogsTimeline => 'タイムライン';

  @override
  String get aiScanLogsInputText => 'テキスト';

  @override
  String get aiScanLogsInputPhoto => '写真';

  @override
  String get aiScanLogsInputMixed => '写真＋テキスト';

  @override
  String get aiScanLogsRunning => '実行中';

  @override
  String get aiScanLogsAccepted => '承認';

  @override
  String get aiScanLogsNeedsRepair => '修正が必要';

  @override
  String get aiScanLogsFailed => '失敗';

  @override
  String get aiScanLogsCancelled => 'キャンセル';

  @override
  String get aiScanLogsSavedUnchanged => '変更せず保存';

  @override
  String get aiScanLogsSavedEdited => '編集後に保存';

  @override
  String get aiScanLogsSavedCorrected => 'AI修正後に保存';

  @override
  String get aiScanLogsDiscarded => '破棄';

  @override
  String get aiScanLogsStageRequested => 'スキャン開始';

  @override
  String get aiScanLogsStagePrepared => '準備完了';

  @override
  String get aiScanLogsStagePrimary => '最初のAIリクエスト開始';

  @override
  String get aiScanLogsStageHedge => '並列AIリクエスト開始';

  @override
  String get aiScanLogsStageProvider => 'AI応答受信';

  @override
  String get aiScanLogsStageValidation => 'ローカル検証完了';

  @override
  String get aiScanLogsStageRepairStart => 'AI修正開始';

  @override
  String get aiScanLogsStageRepairEnd => 'AI修正応答受信';

  @override
  String get aiScanLogsStageReview => 'レビュー表示';

  @override
  String get aiScanLogsStagePreliminaryNutrition => '最初の栄養推定値を表示';

  @override
  String get aiScanLogsStageReviewReady => 'レビューの保存準備完了';

  @override
  String get aiScanLogsStageCorrectionStart => 'ユーザー修正開始';

  @override
  String get aiScanLogsStageCorrectionEnd => 'ユーザー修正完了';

  @override
  String get aiScanLogsClearConfirm => '端末に保存されたAIスキャンログをすべて削除しますか？';

  @override
  String get aiScanLogsStageSelected => '候補を選択';

  @override
  String get aiScanLogsCandidatePrimary => '最初のリクエスト';

  @override
  String get aiScanLogsCandidateHedge => '並列リクエスト';

  @override
  String get aiScanLogsScore => 'スコア';

  @override
  String get aiScanLogsIssueSemantic => 'カタログ選択';

  @override
  String get aiScanLogsIssueCatalog => 'カタログ照合';

  @override
  String get aiScanLogsIssueQuantity => '分量';

  @override
  String get aiScanLogsIssueNutrition => '栄養基準';

  @override
  String get aiScanLogsIssuePreparation => '調理状態';

  @override
  String get aiScanLogsIssueConfidence => '確信度';

  @override
  String get aiScanLogsIssueOther => 'その他の検証';

  @override
  String get aiScanLogsStageUsage => 'プロバイダー使用量を受信';

  @override
  String get aiScanLogsCall => 'リクエスト';

  @override
  String get blsModificationsDetail => 'Train Libre による追加：翻訳、検索エイリアス、カテゴリ。';

  @override
  String get nutritionCatalogBls => '基本食品カタログ（BLS）';

  @override
  String get blsCatalogManagementDescription =>
      'オフライン食材カタログ BLS 4.0 をダウンロードして更新します（25.6 MB）。';

  @override
  String get blsCatalogRefresh => 'カタログの更新を確認';

  @override
  String get blsCatalogUpdated => 'BLS カタログを更新しました。';

  @override
  String get blsCatalogCurrent => 'BLS カタログは最新です。';

  @override
  String get blsCatalogRefreshFailed => 'BLS カタログを更新できませんでした。後でもう一度お試しください。';

  @override
  String get blsCompleteNutrientProfile => '完全な栄養素プロファイル（BLS）';

  @override
  String blsNutrientCount(int count) {
    return '100 g あたりの栄養値：$count 件';
  }

  @override
  String get blsNutrientsUnavailable => 'BLS カタログをインストールすると栄養の詳細を表示できます。';

  @override
  String get blsNutrientDetails => '詳細';

  @override
  String get blsNutrientOrigin => '測定または計算方法';

  @override
  String get blsNutrientReference => '出典情報';

  @override
  String get blsFoodSourceLabel => '出典とライセンス';

  @override
  String get blsFoodSource =>
      'Bundeslebensmittelschlüssel（BLS）4.0 — Max Rubner-Institut';

  @override
  String get blsFoodLicense => 'BLS データ：CC BY 4.0';

  @override
  String get blsFoodModifications => 'Train Libre による翻訳とカテゴリ';

  @override
  String get developerAiOverlayDemoTitle => 'AI Overlay';

  @override
  String get developerAiOverlayDemoSubtitle => 'サンプルカードを使ったスクロール可能なUIプレビュー';

  @override
  String get aiOverlayDemoGlobalEnabledTitle => 'アプリ全体でAIアシスタントを表示';

  @override
  String get aiOverlayDemoGlobalEnabledSubtitle =>
      'すべての画面にフローティングAIクラウドを表示します。';

  @override
  String get aiOverlayDemoScreenTitle => 'AI Overlay UIデモ';

  @override
  String get aiOverlayDemoIntroTitle => 'アシスタントのプレビュー';

  @override
  String get aiOverlayDemoIntroBody => 'アプリ風のサンプルをスクロールして、アクセス許可のプレビューを試せます。';

  @override
  String get aiOverlayDemoPreviewNote =>
      'サンプルデータのみを使用します。AIへの接続や実際のトレーニング・栄養データへのアクセスはありません。';

  @override
  String get aiOverlayDemoTodaySection => '今日の概要';

  @override
  String get aiOverlayDemoNutritionSection => '栄養';

  @override
  String get aiOverlayDemoActivitySection => 'アクティビティ';

  @override
  String get aiOverlayDemoWorkoutTitle => '筋力トレーニング';

  @override
  String get aiOverlayDemoWorkoutSubtitle => '上半身 A · 2時間前';

  @override
  String get aiOverlayDemoWorkoutMeta => '47分 · 6種目 · 12セット';

  @override
  String get aiOverlayDemoExerciseOne => 'ベンチプレス';

  @override
  String get aiOverlayDemoExerciseTwo => 'ケーブルロー';

  @override
  String get aiOverlayDemoStepsValue => '7,842 / 10,000 歩';

  @override
  String get aiOverlayDemoWaterValue => '1.6 / 2.5 L';

  @override
  String get aiOverlayDemoAssistantSection => '確認が必要な操作';

  @override
  String get aiOverlayNewChat => '新しいチャット';

  @override
  String get aiOverlayChatHistory => 'チャット履歴';

  @override
  String get aiOverlayAutoApprove => 'データ要求を自動的に承認';

  @override
  String get aiOverlayDemoAssistantMessage =>
      '今週は3回トレーニングしました。トレーニング負荷を比較しますか？';

  @override
  String get aiOverlayDemoRequestLabel => '必要なデータ';

  @override
  String get aiOverlayDemoScope => '過去7日間のトレーニング';

  @override
  String get aiOverlayDemoScopeDetails => 'トレーニングの時間と量';

  @override
  String get aiOverlayDemoPurpose => '目的：トレーニング負荷の比較';

  @override
  String get aiOverlayDemoDeny => '拒否';

  @override
  String get aiOverlayDemoAllowOnce => '今回のみ許可';

  @override
  String get aiOverlayDemoApprovedFeedback => 'このデモでは許可をシミュレートします。';

  @override
  String get aiOverlayDemoDeniedFeedback => 'このデモではリクエストを拒否しました。';

  @override
  String get aiOverlayDemoCloudHint => '雲を左右にドラッグして移動します。位置は保存されます。';

  @override
  String get aiOverlayDemoAssistantHint => 'AIアシスタントを開く';

  @override
  String get aiOverlayDemoColorSectionTitle => '白黒';

  @override
  String get aiOverlayDemoColorWhite => '白';

  @override
  String get aiOverlayDemoColorBlack => '黒';

  @override
  String get aiOverlayDemoLivelinessTitle => 'クラウドの動き';

  @override
  String get aiOverlayDemoLivelinessDescription => '展開したAIクラウドの動きを調整します。';

  @override
  String get aiOverlayDemoSafeSpaceTitle => 'セーフエリアのポイントを表示';

  @override
  String get aiOverlayDemoSafeSpaceSubtitle => 'エリアを調整するための角を表示します';

  @override
  String get aiOverlayDemoFullscreenTitle => '最初から全画面で開く';

  @override
  String get aiOverlayDemoFullscreenSubtitle => 'クラウドを開くときの中間画面を省略します';

  @override
  String get developerNutritionLabSubtitle => '栄養ロジックと適応型の提案を確認';

  @override
  String get appleFoundationReadyTitle => 'このデバイスで利用できます';

  @override
  String get appleFoundationEnableTitle => 'iOSの設定で有効にする';

  @override
  String get appleFoundationNoTransferSubtitle => 'データ転送もAPI費用もありません。';

  @override
  String get telemetryDeleteSuccess => 'テレメトリーのリセットを試みました。サーバー上の削除は確認されていません。';

  @override
  String aiAssistantAskModelHint(String model) {
    return '$modelに質問';
  }

  @override
  String get aiStarterCheckNutritionTitle => '今日の栄養バランスを確認';

  @override
  String get aiStarterCheckNutritionPrompt =>
      '今日の栄養とマクロバランスはどうなっていますか？ 1日の目標と比較して、すでに摂取したカロリー、タンパク質、炭水化物、脂質と、あとどれくらい不足しているかを教えてください。';

  @override
  String get aiStarterCheckRecoveryTitle => '回復状態を確認';

  @override
  String get aiStarterCheckRecoveryPrompt =>
      '現在の回復状態はどうですか？ 完全に回復している筋肉部位と、次のトレーニングまでにまだ休養が必要な筋肉はどれですか？';

  @override
  String get aiStarterSuggestMealTitle => '残りのマクロに応じた食事を提案';

  @override
  String get aiStarterSuggestMealPrompt =>
      '今日の食事記録と残りのマクロを確認してください：今日すでに記録した食事と、残りの目標を達成するために次の食事で何を食べたらよいかを提案してください。';

  @override
  String get aiAssistantThinking => '考えています…';

  @override
  String get aiAssistantProcessingData => '承認済みデータを分析しています…';

  @override
  String get macroEntryButton => 'マクロ';

  @override
  String get macroEntryTitle => 'マクロを記録';

  @override
  String get macroEntryName => '名前（任意）';

  @override
  String get macroEntryAmount => '量（任意）';

  @override
  String get macroEntryAmountTotalHint => '空欄の場合、栄養値は記録全体の値です。';

  @override
  String get macroEntryAmountPer100GramHint => '量を入力すると、栄養値は100 gあたりになります。';

  @override
  String get macroEntryAmountPer100MlHint => '量を入力すると、栄養値は100 mlあたりになります。';

  @override
  String get macroEntryCalculate => '自動計算する項目';

  @override
  String get macroEntryInvalidValues => '入力値から有効なマクロを計算できません。';

  @override
  String get macroEntryLogAsFluid => '飲み物としても記録';

  @override
  String get macroEntryFluidAmountRequired => '飲み物を記録するにはml単位で量を入力してください。';

  @override
  String get macroEntryExtraNutrients => 'その他の栄養素を追加';

  @override
  String get macroEntrySugar => '糖類';

  @override
  String get macroEntryFiber => '食物繊維';

  @override
  String get macroEntrySalt => '塩分';

  @override
  String get macroEntryCaffeine => 'カフェイン';

  @override
  String get macroEntryPer100 => '100あたり';

  @override
  String get macroEntryPortion => '1食分';

  @override
  String get macroEntrySaved => 'マクロを記録しました。';

  @override
  String get macroEntryDefaultName => 'マクロ記録';

  @override
  String get macroEntryDetailTitle => '栄養素';

  @override
  String get macroEntryFillThreeValues => '4つのマクロ値のうち、3つを入力してください。';

  @override
  String get macroEntryDeleteConfirm =>
      'この飲み物はマクロ記録に関連付けられています。削除するとマクロ記録も削除されます。';

  @override
  String get recoveryMixedReadyZoneTitle => '混在／準備完了';

  @override
  String get feedbackReportDirectRequiresTelemetry =>
      '直接送信には仮名化された利用統計を有効にする必要があります。設定で有効にするか、メールまたは共有を利用してください。';

  @override
  String get feedbackReportDirectSent => 'PostHogがレポートを受け付けました。ありがとうございます。';

  @override
  String get feedbackReportConfirmTitle => '診断レポートを送信しますか？';

  @override
  String get feedbackReportConfirmBody =>
      'プレビュー全体には個人情報や健康データが含まれる場合があります。同意すると、問題を調査するためPostHogを通じて開発者に送信されます。プレビューを確認し、メモには氏名、住所、連絡先などの個人情報を記載しないでください。送信は任意です。';

  @override
  String get feedbackReportConfirmSend => '同意して送信';

  @override
  String get feedbackReportDirectFailed =>
      '受信を確認できませんでした。レポートは引き続き利用できます。接続を確認するか、コピー、保存、共有、メールをご利用ください。非常に大きなレポートは直接送信できません。';

  @override
  String get feedbackReportPolicyDisclosure =>
      '診断レポートは任意で、送信のたびに明示的に確認した場合に限り、PostHogを通じて全体が開発者に送信されます。任意のメモを含むプレビューには個人情報や健康データが含まれる場合があり、問題の調査に使用されます。送信前に選択した内容を確認するか、キャンセルできます。';

  @override
  String get feedbackReportDirectSend => '開発者に直接送信';

  @override
  String get aiAssistantUpdateIntroTitle => '新しいAIチャットのご紹介';

  @override
  String get aiAssistantUpdateIntroBody =>
      'トレーニングや栄養について質問したり、下書きを作成したりできます。メッセージと画像は送信時にモデルに渡されます。保存済みデータへのアクセスには、自動承認が有効でない限り承認が必要です。代替プロバイダーへの切り替えにより送信先が変わる場合があります。';

  @override
  String get aiAssistantUpdateIntroDemoLabel => 'チャットの例';

  @override
  String get aiAssistantUpdateIntroExampleQuestion =>
      'Train Libreの新しいAIチャットで何ができますか？';

  @override
  String get aiAssistantUpdateIntroExampleAnswer =>
      'アシスタントはルーティン、プラン、レシピを下書きとして作成できます。適用や保存の前に提案と食事内容を確認してください。';

  @override
  String get aiAssistantUpdateIntroAiEnabled => 'AI機能を有効にする';

  @override
  String get aiAssistantUpdateIntroAiEnabledHint => 'AIチャットとその他のAI機能を切り替えます。';

  @override
  String get aiAssistantUpdateIntroLauncherEnabled => 'フローティングAIチャットを表示';

  @override
  String get aiAssistantUpdateIntroLauncherEnabledHint =>
      'チャットの雲を表示または非表示にします。チャットは追加メニューからも開けます。';

  @override
  String get aiAssistantIntroAboutRow => 'AIチャットを試す';

  @override
  String get aiAssistantIntroAboutRowSubtitle => '新しいAIチャットの紹介をいつでも再表示できます。';

  @override
  String get aiFailureTitle => '分析できませんでした';

  @override
  String get aiFailureEmptyTitle => '食品を認識できませんでした';

  @override
  String get aiFailureTimeoutTitle => 'リクエストに時間がかかりすぎています';

  @override
  String get aiFailureUnavailableTitle => 'AIを利用できません';

  @override
  String get aiFailureNetworkTitle => '接続できませんでした';

  @override
  String get aiFailureSetupTitle => 'AIの設定が必要です';

  @override
  String get aiFailureRateTitle => 'リクエストの上限に達しました';

  @override
  String get aiFailureGenericBody => 'AIの応答を処理できませんでした。再試行するか、別のモデルを選んでください。';

  @override
  String get aiFailureEmptyBody => '食品が返されませんでした。画像や説明が不明瞭か、モデルが誤った可能性があります。';

  @override
  String get aiFailureTimeoutBody =>
      '設定された待機時間を超えました。AI設定で延長するか、別のモデルを試してください。';

  @override
  String get aiFailureNetworkBody => 'AIプロバイダーに接続できませんでした。接続またはサーバーを確認してください。';

  @override
  String get aiFailureSetupBody => 'AI設定でプロバイダーと認証情報を確認してください。';

  @override
  String get aiFailureRateBody => '少し待ってから再試行してください。';

  @override
  String get aiFailureUnavailableBody =>
      'Apple Intelligenceが有効で利用可能か確認するか、別のプロバイダーを選んでください。';

  @override
  String get aiFailureAppleHint =>
      'Apple Intelligenceは食事を正確に認識できない場合があります。別のモデルで改善する可能性があります。';

  @override
  String get aiFailureEdit => '入力を編集';

  @override
  String get aiFailureSettings => 'AI設定を開く';

  @override
  String get aiFailureSlowHint => 'デバイスやモデルによっては時間がかかることがあります。';

  @override
  String get aiFailureUnsupportedImage =>
      'このデバイスまたはiOSバージョンではApple Intelligenceに写真を使用できません。食事を文章で説明するか、別のプロバイダーを選んでください。';

  @override
  String get aiFailureAppleTimeoutBody =>
      '設定された待機時間を超えました。AI設定で延長するか、別のプロバイダーを選んでください。';

  @override
  String get glassCustomizationTitle => 'ガラスの外観';

  @override
  String get glassTint => 'ガラスの色合い';

  @override
  String get glassTintClear => '透明';

  @override
  String get glassTintTinted => '色付き';

  @override
  String get glassBlur => 'ぼかし';

  @override
  String get glassBlurOff => 'オフ';

  @override
  String get glassOpacity => '不透明度';

  @override
  String get glassOpacityClear => '0%（透明）';

  @override
  String get glassReset => 'リセット';

  @override
  String get glassCustomizationDescription => 'ガラスの外観を透明から色付きまで調整します。';

  @override
  String get sessionMusclesTitle => 'このセッションで鍛える筋肉';

  @override
  String get sessionMusclesWorked => 'トレーニング済み';

  @override
  String get sessionMusclesRemaining => 'これから';

  @override
  String get discardWorkoutAction => 'ワークアウトを破棄';

  @override
  String get sleepDashboardScore => '睡眠スコア';

  @override
  String get sleepDashboardGoal => '睡眠目標';

  @override
  String get sleepDashboardGoalEight => '8時間の目標';

  @override
  String sleepDashboardSevenDays(int count) {
    return '過去$count日間';
  }

  @override
  String get sleepDashboardRecordedNights => '記録された夜';

  @override
  String get sleepDashboardStageEstimate => '睡眠段階は推定値です。';

  @override
  String get sleepDashboardStageHint => 'グラフをタップして睡眠段階を確認します。';

  @override
  String get sleepDashboardEfficiency => '効率';

  @override
  String get sleepDashboardStart => '開始';

  @override
  String get sleepDashboardEnd => '終了';

  @override
  String get sleepDashboardEmpty => 'この日の睡眠データはありません。';

  @override
  String get sleepDashboardNightHeartRate => '睡眠中の心拍数';

  @override
  String get sleepDashboardNightHrv => '睡眠中のHRV';

  @override
  String get sleepDashboardSamples => '利用可能な測定値';

  @override
  String get sleepDashboardContributors => 'スコアの内訳';

  @override
  String get sleepDashboardInsufficient => 'データ不足';

  @override
  String get sleepDashboardAsleep => '睡眠時間';

  @override
  String get hrvTitle => '心拍変動';

  @override
  String get hrvUnavailable => 'HRVデータがありません';

  @override
  String get hrvMethodNote => 'Appleヘルスケアの利用可能なSDNN測定値の平均（ミリ秒）。';

  @override
  String get hrvNoData => 'HRVデータがありません';

  @override
  String get sleepDashboardDebtNote => '記録された夜のみ。睡眠負債の生理学的な指標ではありません。';

  @override
  String get sleepDashboardEstimate => '推定値 · データ不足';

  @override
  String get sleepDashboardDurationCap => '睡眠時間によりスコアが制限されます';

  @override
  String get sleepDashboardHrvError => 'HRV測定値を読み込めませんでした。';

  @override
  String get pulseSettingsEnableSubtitleIos =>
      '心拍数分析を有効にすると、Appleヘルスケアから心拍数、安静時心拍数、HRVを読み取ります。';

  @override
  String get pulseSettingsPermissionSubtitleIos =>
      'Appleヘルスケアで心拍数、安静時心拍数、HRVへのアクセスを許可してください。';

  @override
  String get pulseHealthStatusIos =>
      'Appleヘルスケアは読み取り権限を開示しません。値がない場合はヘルスケアでアクセスを確認してください。';

  @override
  String get sleepDashboardTonightDelta => '今夜の目標との差';

  @override
  String get sleepDashboardMinimum => '最低';

  @override
  String get sleepDashboardAverage => '平均';

  @override
  String get sleepDashboardPersonalBaseline => '個人の基準値（過去30日間）';

  @override
  String get sleepDashboardBaselineUnavailable => '比較可能な夜が不足しています';

  @override
  String get hrvQueryFailed => 'HRVを読み込めませんでした。もう一度お試しください。';

  @override
  String get statisticsOverviewTitle => '概要';

  @override
  String get statisticsOverviewWorkouts => 'ワークアウト';

  @override
  String get statisticsOverviewAllTime => '全期間';

  @override
  String get statisticsOverview30Days => '過去30日間';

  @override
  String get statisticsOverviewWeightChange => '体重の変化';

  @override
  String get statisticsOverviewVolume => 'ボリューム';

  @override
  String get statisticsOverviewSets => 'セット';

  @override
  String get statisticsOverviewCalories => 'カロリー / 日';

  @override
  String get statisticsOverviewProtein => 'たんぱく質 / 日';

  @override
  String get statisticsOverviewTrackedDays => '30日間・記録した日';

  @override
  String statisticsOverviewSince(String date) {
    return '$dateから';
  }

  @override
  String get statisticsEmptySteps => '過去7日間の歩数の記録はありません。';

  @override
  String get statisticsEmptySleep => '過去7日間の睡眠の記録はありません。';

  @override
  String get statisticsEmptyPulse => '過去7日間の脈拍データはありません。';

  @override
  String get statisticsEmptyTraining => 'ワークアウトを完了するとトレーニングのリズムが表示されます。';

  @override
  String get statisticsEmptyRecords => '過去30日間の新記録はありません。';

  @override
  String get statisticsEmptyMuscles => '筋力トレーニングのセットを完了すると筋肉群が表示されます。';

  @override
  String get statisticsEmptyBody => '体重や栄養を記録すると傾向が表示されます。';

  @override
  String get statisticsEmptyNutrition => '過去7日間の栄養の記録はありません。';

  @override
  String get analyticsDailyBreakdown => '日別の推移';

  @override
  String get analyticsCarbsShort => '炭水化物';

  @override
  String get analyticsCalorieTargetLine => '目標カロリー';

  @override
  String get analyticsWeightSlopePerWeek => '週間変化率';

  @override
  String analyticsSlopePerWeekUnit(String value, String unit) {
    return '$value $unit/週';
  }

  @override
  String analyticsThisWeekSummary(int count) {
    return '今週: $count';
  }

  @override
  String analyticsTrainingDaysCompact(String days) {
    return '活動日: $days日/週';
  }

  @override
  String get analyticsAtLeast2PerWeekCompact => '週2回以上';

  @override
  String get analyticsConsecutiveWeeks => '連続週数';

  @override
  String get analyticsSelectWorkout => 'ワークアウトを選択';

  @override
  String get analyticsNoWorkoutsOnDay => 'この日のワークアウトはありません';

  @override
  String get analyticsPrImprovementsWindowHint => '自己ベストからの向上';

  @override
  String get analyticsAllTimeBadge => '全期間';

  @override
  String get stepsModuleGoalProgress => '目標達成率';

  @override
  String get analyticsWaterTargetLabel => '1日の目標';

  @override
  String get analyticsWaterLoggedDays => '記録日数';

  @override
  String get statisticsOverviewTotalWorkouts => '合計ワークアウト';

  @override
  String get statisticsOverviewWorkouts30d => 'ワークアウト (30日)';

  @override
  String sleepHubNightsLogged(int count) {
    return '$count晩記録済み';
  }

  @override
  String statisticsMicronutrientsHubSummary(int days, int count) {
    return '$days日記録 · $count栄養素';
  }

  @override
  String get statisticsResetDefaults => 'デフォルトに戻す';

  @override
  String statisticsBestPerformancesCount(int count) {
    return '$count件の新記録';
  }

  @override
  String get diaryNutritionDayOptions => 'この日の食事記録のオプション';

  @override
  String get diaryMarkNutritionDayIncomplete => '未完了にする';

  @override
  String get diaryIncludeNutritionDay => '統計に再度含める';

  @override
  String get diaryIncompleteDayTitle => '記録が不完全な日';

  @override
  String get diaryIncompleteDayDetail => '栄養統計の対象外';

  @override
  String get diaryNutritionDayIncompleteStatus => '未完了 · 栄養統計の対象外';

  @override
  String nutritionStatisticsDayCoverage(int included, int incomplete) {
    return '$included日を集計 · $incomplete日が未完了';
  }

  @override
  String get rpeEffortTitle => '自覚的運動強度';

  @override
  String get rpeQuestion => 'このセットのきつさは？';

  @override
  String get rpeNoReps => 'もう反復できない';

  @override
  String rpeRepsLeft(Object count) {
    return 'あと約$count回可能';
  }

  @override
  String get rpeFourPlus => 'あと4回以上可能';

  @override
  String get rpeClear => 'クリア';

  @override
  String get rpeSave => '保存';

  @override
  String get rpeHelpTitle => 'RPEとは？';

  @override
  String get rpeHelpBody => 'RPEはセットのきつさを示します。あと何回できたかを推定します。';

  @override
  String get rpeInvalid => 'RPEを6から10まで0.5刻みで入力してください。';

  @override
  String get rpeMaximumEffort => '最大の努力';

  @override
  String get rpeHardEffort => 'きつい';

  @override
  String get rpeModerateEffort => '中程度';

  @override
  String get wbTitle => '体調';

  @override
  String get wbAdd => '記録を追加';

  @override
  String get wbEdit => '記録を編集';

  @override
  String get wbSave => '保存';

  @override
  String get wbDelete => '削除';

  @override
  String get wbKind => '何を記録しますか？';

  @override
  String get wbComplaint => '症状';

  @override
  String get wbBowel => '排便';

  @override
  String get wbAppetite => '空腹と満腹';

  @override
  String get wbEnergy => 'エネルギー';

  @override
  String get wbSleep => '睡眠の感じ';

  @override
  String get wbSymptom => 'どの症状ですか？';

  @override
  String get wbCustom => '独自の症状';

  @override
  String get wbMore => 'その他の症状';

  @override
  String get wbStrength => '強さ';

  @override
  String get wbUnknown => '未指定';

  @override
  String get wbMild => '軽い';

  @override
  String get wbModerate => '中程度';

  @override
  String get wbSevere => '強い';

  @override
  String get wbStart => '開始';

  @override
  String get wbStatus => '状態';

  @override
  String get wbOngoing => '継続中';

  @override
  String get wbEnded => '終了';

  @override
  String get wbDetails => '詳細';

  @override
  String get wbNote => 'メモ';

  @override
  String get wbDuration => '継続時間（分）';

  @override
  String get wbEnd => '終了';

  @override
  String get wbConsistency => '便の状態';

  @override
  String get wbUrgent => '切迫感';

  @override
  String get wbStraining => 'いきみ';

  @override
  String get wbExact => '正確';

  @override
  String get wbApproximate => 'おおよそ';

  @override
  String get wbPartOfDay => '時間帯';

  @override
  String get wbDateOnly => '日付のみ';

  @override
  String get wbMorning => '朝';

  @override
  String get wbNoon => '昼';

  @override
  String get wbAfternoon => '午後';

  @override
  String get wbEvening => '夕方';

  @override
  String get wbNight => '夜';

  @override
  String get wbHunger => '空腹';

  @override
  String get wbFullness => '満腹';

  @override
  String get wbNoHunger => '空腹なし';

  @override
  String get wbLittle => '少ない';

  @override
  String get wbHigh => '高い';

  @override
  String get wbVeryHigh => '非常に高い';

  @override
  String get wbVeryLow => '非常に低い';

  @override
  String get wbNotRested => '全く休めていない';

  @override
  String get wbSlightlyRested => 'あまり休めていない';

  @override
  String get wbPartlyRested => '少し休めた';

  @override
  String get wbWellRested => 'よく休めた';

  @override
  String get wbVeryRested => '十分に休めた';

  @override
  String get wbHard => '硬い';

  @override
  String get wbFormed => '形がある';

  @override
  String get wbSoft => '柔らかい';

  @override
  String get wbLiquid => '液状';

  @override
  String get wbBloating => '膨満感';

  @override
  String get wbAbdominalPain => '腹痛';

  @override
  String get wbDiscomfort => '満腹感';

  @override
  String get wbNausea => '吐き気';

  @override
  String get wbHeartburn => '胸やけ';

  @override
  String get wbDiarrhea => '下痢';

  @override
  String get wbConstipation => '便秘';

  @override
  String get wbHeadache => '頭痛';

  @override
  String get wbError => '保存できませんでした';

  @override
  String get wbRequired => '値を選択してください';

  @override
  String get wbInvalidEnd => '終了は開始より後にしてください';

  @override
  String get wellbeingTitle => '体調';

  @override
  String get wellbeingActiveTitle => '継続中の症状';

  @override
  String get wellbeingAdd => '記録を追加';

  @override
  String get wellbeingHistory => '履歴を見る';

  @override
  String get wellbeingEmpty => '記録なし';

  @override
  String get wellbeingOngoing => '継続中';

  @override
  String get wellbeingEnded => '終了';

  @override
  String get wellbeingEndNow => '今終了する';

  @override
  String get wellbeingUndo => '元に戻す';

  @override
  String get wellbeingEdit => '編集';

  @override
  String get wellbeingAll => 'すべて';

  @override
  String get wellbeingPeriod => '期間';

  @override
  String get wellbeingType => '記録の種類';

  @override
  String get wellbeingAllTime => '全期間';

  @override
  String get wellbeingNoResults => '該当する記録はありません';

  @override
  String wellbeingSince(String date) {
    return '$dateから';
  }

  @override
  String wellbeingFinishSuccess(String name) {
    return '$nameを終了しました';
  }

  @override
  String get wellbeingLoadError => '体調の記録を読み込めませんでした。';

  @override
  String get wellbeingSaveError => '記録を保存できませんでした';

  @override
  String get wellbeingDelete => '削除';

  @override
  String get wbSleepAlreadyExists => 'この日の睡眠の記録は既にあります。既存の記録を編集してください。';

  @override
  String get wbEditConflict => '記録が変更されました。もう一度開いてください。';

  @override
  String get wbFutureDate => '現在または過去の時刻を選択してください。';

  @override
  String get wbLogTitle => '体調を記録';

  @override
  String get wbNow => '今';

  @override
  String get wbTime => '時刻';

  @override
  String get wbWholeDay => '終日';

  @override
  String get wbQuestionHunger => '空腹感はどのくらいですか？';

  @override
  String get wbQuestionSatiety => '満腹感はどのくらいですか？';

  @override
  String get wbQuestionEnergy => 'エネルギーはどのくらいですか？';

  @override
  String get wbQuestionSleep => '目覚めのすっきり感は？';

  @override
  String get wbSelectRating => 'レベルを選択';

  @override
  String get wbWhenBowel => '排便はいつでしたか？';

  @override
  String get wbWhenFeeling => 'いつそのように感じましたか？';

  @override
  String get wbWhenSleep => 'いつ目が覚めましたか？';

  @override
  String get wbTapToChange => 'タップして変更';

  @override
  String get wbQuestionWhen => 'いつ始まりましたか？';

  @override
  String wbQuestionWhenItem(String name) {
    return '$nameはいつ始まりましたか？';
  }

  @override
  String get wbQuestionSeverity => '症状の強さはどのくらいですか？';

  @override
  String get wbQuestionStatus => '症状はまだ続いていますか？';

  @override
  String get wbQuestionBowel => '便の硬さはどのくらいでしたか？';

  @override
  String get wbQuestionKind => '体調について何を記録しますか？';

  @override
  String get wbRecent => '最近';

  @override
  String get wbSearchSymptom => '検索または入力…';

  @override
  String wbCreateSymptom(String name) {
    return '+「$name」を作成';
  }

  @override
  String get wbNone => 'なし';

  @override
  String get wbAssociatedFeatures => '関連する特徴';

  @override
  String get wbRating => '評価';

  @override
  String get wbAddNote => 'メモを追加…';

  @override
  String get wbPartShort => '時間帯';

  @override
  String get wbApply => '完了';

  @override
  String get wbApproximateShort => '約';

  @override
  String get exerciseDetailTabSummary => '概要';

  @override
  String get exerciseDetailTabHistory => '履歴';

  @override
  String get exerciseDetailTabHowTo => 'やり方';

  @override
  String get repModeReps => 'レップ数';

  @override
  String get repModeRange => 'レップ範囲';

  @override
  String get repRangeShortLabel => 'レップ範囲';

  @override
  String get repRangeSeparator => '〜';

  @override
  String get repRangeInvalidError => '最小レップ数は最大レップ数を超えることはできません。';

  @override
  String get curatedFilterType => '種類';

  @override
  String get curatedDiscover => 'テンプレートを探す';

  @override
  String get curatedPlans => 'トレーニングプラン';

  @override
  String get curatedRoutines => 'ルーティン';

  @override
  String curatedBy(String author) {
    return '$author が選定';
  }

  @override
  String get curatedSavePlan => 'プランを保存';

  @override
  String get curatedSaveRoutine => 'ルーティンを保存';

  @override
  String get curatedOpenPlan => '保存したプランを開く';

  @override
  String get curatedOpenRoutine => '保存したルーティンを開く';

  @override
  String get curatedPlanSaved => 'トレーニングプランに保存しました。';

  @override
  String get curatedRoutineSaved => 'ルーティンに保存しました。';

  @override
  String get curatedSaveError => 'テンプレートを保存できませんでした。もう一度お試しください。';

  @override
  String get curatedEmpty => 'テンプレートはありません。';

  @override
  String get curatedCopySaved => 'コピーを保存しました';

  @override
  String get curatedSaveAnother => '別のコピーを保存';

  @override
  String get curatedPlanInactive => 'プランは無効な状態で保存されます。プラン画面で編集して有効にできます。';

  @override
  String get curatedEquipment => '器具';

  @override
  String get curatedSource => '出典';

  @override
  String get curatedSchedule => 'スケジュール';

  @override
  String get curatedExercises => 'エクササイズ';

  @override
  String get curatedUpdateAvailable => '新しいバージョンがあります。新しいコピーとして保存できます。';

  @override
  String get curatedActivatePlanTitle => 'トレーニングプランを有効化しますか？';

  @override
  String get curatedActivatePlanBody => 'プランを保存しました。今すぐアクティブなトレーニングプランに設定しますか？';

  @override
  String curatedActivatePlanReplaceBody(String planName) {
    return 'プランを保存しました。今すぐ有効化すると、現在のプラン「$planName」は一時停止されます。';
  }

  @override
  String get curatedActivateNow => '今すぐ有効化';

  @override
  String get curatedNotNow => 'あとで';

  @override
  String get curatedPlanActivated => 'トレーニングプランを有効化しました。';

  @override
  String get workoutMyRoutines => 'マイルーチン';

  @override
  String get workoutNewFolder => '新しいフォルダ';

  @override
  String get workoutCreateFolderTitle => '新しいフォルダを作成';

  @override
  String get workoutRenameFolderTitle => 'フォルダ名を変更';

  @override
  String get workoutNewFolderHint => '新しいフォルダ';

  @override
  String get workoutFolderNameExists => 'この名前のフォルダはすでに存在します。';

  @override
  String get workoutFolderAddRoutine => 'ルーチンを追加';

  @override
  String get workoutRenameFolder => 'フォルダ名を変更';

  @override
  String get workoutDeleteFolder => 'フォルダを削除';

  @override
  String get workoutDeleteFolderTitle => 'フォルダを削除';

  @override
  String get workoutDeleteFolderConfirmContent =>
      'このフォルダを削除すると、すべてのルーチンが「マイルーチン」に移動されます。';

  @override
  String get suppSchedule => '摂取スケジュール';

  @override
  String get suppScheduleDaily => '毎日';

  @override
  String get suppScheduleWeekdays => '指定した曜日';

  @override
  String get suppScheduleInterval => 'N日ごと';

  @override
  String get suppScheduleAsNeeded => '必要に応じて';

  @override
  String get suppScheduleEveryDays => '繰り返す間隔（日）';

  @override
  String get suppScheduleStartDate => '開始日';

  @override
  String get suppScheduleSelectDay => '曜日を1つ以上選択してください';

  @override
  String get suppSchedulePositiveInteger => '1以上の整数を入力してください';

  @override
  String get suppRecommendationUnverified =>
      'お住まいの地域での法的状況または医学的な適合性は確認されていません。医療専門家に相談せずに摂取しないでください。自動的な用量の推奨はありません。';

  @override
  String get suppCreatineCalculate => 'Calculate creatine dose (0.1 g/kg)';

  @override
  String get suppCreatineNoWeight =>
      'Please record your body weight in measurements first.';

  @override
  String get suppMedicalAdvice =>
      'この物質は医師に相談し、医学的管理のもとでのみ使用してください。自動的な用量の推奨はありません。';

  @override
  String get suppAdviceUnknown => 'この物質を分類するための情報が不足しています。使用前に医療専門家に相談してください。';

  @override
  String get suppExtraSettings => '追加設定';

  @override
  String get suppOverviewGoal => '1日の目標';

  @override
  String get suppOverviewLimit => '1日の上限';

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
  String get suppStack => 'マイスタック';

  @override
  String get suppAllCatalog => 'すべてのサプリメント';

  @override
  String get suppAddStack => 'スタックに追加';

  @override
  String get suppRemoveConfirm => 'このサプリメントをスタックから削除しますか？これまでの記録は保持されます。';

  @override
  String get liveReplaceExercise => '種目を変更';

  @override
  String get checkWeightTitle => '体重を確認';

  @override
  String checkWeightMessage(String previous, String current) {
    return '前回は$previous、今回は$currentです。この値を保存しますか？';
  }

  @override
  String get reminderTest => 'テスト通知を送信';

  @override
  String get reminderTestBody => '通知は有効です。';

  @override
  String get reminderQuiet => '通知の休止時間';

  @override
  String get reminderQuietHint => 'この時間帯は通知を休止します。休憩タイマーは動作します。';

  @override
  String get reminderQuietConflict => '通知の休止時間内です';

  @override
  String get reminderFrom => '開始';

  @override
  String get reminderUntil => '終了';

  @override
  String get reminderSpacing => '最短間隔';

  @override
  String reminderMinutes(int count) {
    return '$count 分';
  }

  @override
  String get reminderWindowError => '開始時刻と終了時刻を確認してください。';

  @override
  String get reminderWater => '水分補給';

  @override
  String get reminderWaterHint => 'その時点の目標よりコップ1杯分以上少ない場合のみ。';

  @override
  String get reminderWaterBody => '水を一杯飲みませんか？';

  @override
  String get reminderFood => '夜のリマインダー';

  @override
  String get reminderFoodHint => '食事の記録がない日のみ。';

  @override
  String get reminderFoodBody => '今日の食事を記録しませんか？';

  @override
  String get reminderWeight => '朝の体重測定';

  @override
  String get reminderWeightHint => '今日の体重が未記録の場合のみ。';

  @override
  String get reminderWeightBody => '体重を記録しませんか？';

  @override
  String get reminderProtein => '夜のたんぱく質チェック';

  @override
  String get reminderProteinHint => '食事の記録があり、たんぱく質の目標を大きく下回る場合のみ。';

  @override
  String get reminderProteinBody => '今日のたんぱく質の記録を確認しましょう。';

  @override
  String get drinkSparkling => '炭酸水';

  @override
  String get drinkTea => 'お茶';

  @override
  String get drinkCoffee => 'コーヒー';

  @override
  String get drinkSoda => 'ソーダ';

  @override
  String get drinkZero => 'ゼロ';

  @override
  String get drinkJuice => 'ジュース';

  @override
  String get drinkEnergy => 'エナジー';

  @override
  String get drinkBeer => 'ビール';

  @override
  String get drinkWine => 'ワイン';

  @override
  String get drinkSpirits => '蒸留酒';

  @override
  String get drinkCustom => 'その他';

  @override
  String get drinkAlcohol => 'アルコール';

  @override
  String get drinkEstimate => '推定値';

  @override
  String drinkLogAmount(String amount) {
    return '$amountを記録';
  }

  @override
  String get drinkEdit => '飲み物を編集';

  @override
  String drinkInvalidVolume(String amount) {
    return '$amount以下の量を入力してください。';
  }

  @override
  String get aiFailureServerOverloadedTitle => 'AIプロバイダーが一時的に混雑しています';

  @override
  String get aiFailureServerOverloadedBody =>
      'AIプロバイダーが現在過負荷または利用できない状態です。しばらく待ってから再試行するか、別のモデルを選択してください。';

  @override
  String get aiFailureProviderUnsupportedImage =>
      '選択されたAIプロバイダーは写真分析に対応していません。テキストで食事を説明するか、別のプロバイダーを選択してください。';

  @override
  String get developerInternalDeviceTitle => '社内テストデバイス';

  @override
  String get developerInternalDeviceSubtitle =>
      'このデバイスからのすべてのテレメトリイベントに内部フラグを付け、分析から除外できるようにします。';

  @override
  String get feedbackReportDirectAlreadySent => 'レポート送信済み';

  @override
  String get statisticsStrengthTitle => '筋力';

  @override
  String get bigThreeActual => '実測';

  @override
  String get bigThreeSquat => 'スクワット';

  @override
  String get bigThreeBench => 'ベンチプレス';

  @override
  String get bigThreeDeadlift => 'デッドリフト';

  @override
  String get bigThreePair => '片手あたりの重量（×2）';

  @override
  String get bigThreeInvalid => '重量と反復回数を記録する別の種目を選んでください。';

  @override
  String get bigThreeInfo =>
      '全トレーニング日のベストセットを使用します。e1RM は1～12回の記録から Brzycki 式で推定し、DOTS は各日までの最新の体重を使用します。種目別のグラフは各トレーニング日のベストセットを示します。';

  @override
  String get bigThreeMissing => 'DOTS には3種目の記録、体重、プロフィールでの男性または女性の設定が必要です。';

  @override
  String get bigThreeSelection => 'カスタム種目';

  @override
  String get bigThreeCustom => 'カスタム種目 · 同じ種目の組み合わせでのみ比較できます。';

  @override
  String get bigThreeBest => 'ベスト';

  @override
  String get anyChartTitle => 'Any-Chart';

  @override
  String get anyChartCategoryExplore => '分析・比較';

  @override
  String get anyChartEmptyStateHint => '選択した指標のデータを記録すると、ここで比較できます。';

  @override
  String get anyChartAddSecondMetric => '2つ目の指標を追加';

  @override
  String get anyChartRemoveSecondMetric => '1つの指標のみ表示';

  @override
  String get anyChartSwapMetrics => '指標を入れ替える';

  @override
  String get anyChartPrimaryMetric => '指標 1';

  @override
  String get anyChartSecondaryMetric => '指標 2';

  @override
  String get anyChartSelectMetricTitle => '指標を選択';

  @override
  String get anyChartSearchMetricsHint => '指標を検索...';

  @override
  String get anyChartCategoryAll => 'すべて';

  @override
  String get anyChartCategorySleep => '睡眠';

  @override
  String get anyChartCategoryPulse => '心拍・HRV';

  @override
  String get anyChartCategoryNutrition => '栄養';

  @override
  String get anyChartCategoryBody => '身体';

  @override
  String get anyChartCategoryActivity => 'アクティビティ';

  @override
  String get anyChartCategoryTraining => 'トレーニング';

  @override
  String get anyChartCategoryWellbeing => '体調';

  @override
  String get anyChartCategorySupplements => 'サプリメント';

  @override
  String get anyChartCategoryMicronutrients => '微量栄養素';

  @override
  String get anyChartOnlyWithData => 'データありのみ';

  @override
  String get anyChartNoMatchingMetrics => '一致する指標が見つかりません。';

  @override
  String get anyChartProfilesTitle => 'プロファイル';

  @override
  String anyChartProfileDefaultName(int number) {
    return 'プロファイル $number';
  }

  @override
  String get anyChartPresetRecovery => '回復';

  @override
  String get anyChartPresetBodyNutrition => '身体と栄養';

  @override
  String get anyChartPresetActivitySleep => '活動と睡眠';

  @override
  String get anyChartNewProfile => '新しいプロファイル';

  @override
  String get anyChartRenameProfile => 'プロファイル名を変更';

  @override
  String get anyChartDeleteProfile => 'プロファイルを削除';

  @override
  String get anyChartProfileNameHint => 'プロファイル名';

  @override
  String get anyChartResetProfiles => '初期プロファイルを復元';

  @override
  String get anyChartOptionsTitle => 'チャート設定';

  @override
  String get anyChartTimeline => '推移';

  @override
  String get anyChartAreaHint => '面グラフは線の下を塗りつぶします。';

  @override
  String get anyChartModeLabel => 'チャートタイプ';

  @override
  String get anyChartModeAuto => '自動';

  @override
  String get anyChartModeLine => '折れ線';

  @override
  String get anyChartModeBar => '棒';

  @override
  String get anyChartModeScatter => '相関図';

  @override
  String get anyChartSeriesStyleLabel => '系列の表示形式';

  @override
  String get anyChartStyleArea => '面';

  @override
  String get anyChartSmoothingTitle => 'トレンドを平滑化';

  @override
  String get anyChartSmoothingSubtitle => '7日移動平均またはEWMAトレンド';

  @override
  String get anyChartShowPointsTitle => 'データ点を表示';

  @override
  String get anyChartLagTitle => '指標2の日数シフト';

  @override
  String anyChartLagSubtitle(String offset) {
    return '指標1のT日目と指標2のT$offset日目を比較します';
  }

  @override
  String anyChartLagChip(String offset) {
    return 'シフト $offset日';
  }

  @override
  String get anyChartSmoothedChip => '平滑化';

  @override
  String get anyChartCorrelationSection => '相関関係';

  @override
  String get anyChartSummarySection => 'サマリー';

  @override
  String anyChartOverlapDays(int count) {
    return '共通データ $count日';
  }

  @override
  String get anyChartCorrelationInsufficient => '相関を評価するには少なくとも7日分の共通データが必要です。';

  @override
  String get anyChartCorrelationStrongPositive => '強い正の相関';

  @override
  String get anyChartCorrelationModeratePositive => '中程度の正の相関';

  @override
  String get anyChartCorrelationWeakPositive => '弱い正の相関';

  @override
  String get anyChartCorrelationNeutral => '明確な相関なし';

  @override
  String get anyChartCorrelationWeakNegative => '弱い負の相関';

  @override
  String get anyChartCorrelationModerateNegative => '中程度の負の相関';

  @override
  String get anyChartCorrelationStrongNegative => '強い負の相関';

  @override
  String anyChartSplitInsight(
    String threshold,
    String metricA,
    String metricB,
    String highValue,
    String lowValue,
  ) {
    return '$metricAが$threshold以上のとき、$metricBの平均は$highValue、それ未満では$lowValueでした。';
  }

  @override
  String anyChartIncompleteDaysExcluded(int count) {
    return '不完全な食事記録 $count日を除外';
  }

  @override
  String get anyChartAvgLabel => '平均';

  @override
  String get anyChartLatestLabel => '最新';

  @override
  String get anyChartRangeLabel => '最小 – 最大';

  @override
  String get anyChartTrackedDaysLabel => '記録日数';

  @override
  String get anyChartScatterNeedsTwoMetrics => '相関図を表示するには2つ目の指標を選択してください。';

  @override
  String get anyChartScatterInsufficientPoints =>
      '相関図の表示には少なくとも2日分の共通データが必要です。';

  @override
  String get anyChartMetricSleepScore => '睡眠スコア';

  @override
  String get anyChartMetricSleepDuration => '睡眠時間';

  @override
  String get anyChartMetricSleepEfficiency => '睡眠効率';

  @override
  String get anyChartMetricSleepRegularity => '睡眠規則性';

  @override
  String get anyChartMetricSleepDeep => '深い睡眠';

  @override
  String get anyChartMetricSleepRem => 'レム睡眠';

  @override
  String get anyChartMetricSleepLight => '浅い睡眠';

  @override
  String get anyChartMetricSleepAwake => '中途覚醒時間';

  @override
  String get anyChartMetricSleepInterruptions => '睡眠の中断回数';

  @override
  String get anyChartMetricSleepRestingHr => '睡眠時安静心拍数';

  @override
  String get anyChartMetricPulseResting => '安静時心拍数';

  @override
  String get anyChartMetricPulseAvg => '平均心拍数';

  @override
  String get anyChartMetricPulseMin => '最小心拍数';

  @override
  String get anyChartMetricPulseMax => '最大心拍数';

  @override
  String get anyChartMetricPulseHrv => 'HRV (SDNN)';

  @override
  String get anyChartMetricCalories => 'カロリー';

  @override
  String get anyChartMetricProtein => 'タンパク質';

  @override
  String get anyChartMetricCarbs => '炭水化物';

  @override
  String get anyChartMetricFat => '脂質';

  @override
  String get anyChartMetricWater => '水分摂取';

  @override
  String get anyChartMetricCaffeine => 'カフェイン';

  @override
  String get anyChartMetricSugar => '糖類';

  @override
  String get anyChartMetricFiber => '食物繊維';

  @override
  String get anyChartMetricSalt => '食塩';

  @override
  String get anyChartMetricCalorieDelta => '目標カロリー差';

  @override
  String get anyChartMetricWeight => '体重';

  @override
  String get anyChartMetricWeightTrend => '体重トレンド';

  @override
  String get anyChartMetricBodyFat => '体脂肪率';

  @override
  String get anyChartMetricSteps => '歩数';

  @override
  String get anyChartMetricCardioDuration => '有酸素時間';

  @override
  String get anyChartMetricCardioDistance => '有酸素距離';

  @override
  String get anyChartMetricCardioCalories => '有酸素消費カロリー';

  @override
  String get anyChartMetricTrainingVolume => 'トレーニング量';

  @override
  String get anyChartMetricTrainingSets => '完了セット数';

  @override
  String get anyChartMetricTrainingReps => '総レップ数';

  @override
  String get anyChartMetricTrainingDuration => 'ワークアウト時間';

  @override
  String get anyChartMetricTrainingWorkouts => 'ワークアウト回数';

  @override
  String get anyChartMetricTrainingRpe => '平均RPE';

  @override
  String get anyChartMetricTrainingRir => '平均RIR';

  @override
  String get anyChartMetricTrainingMaxE1rm => '日別最大推定1RM';

  @override
  String get anyChartMetricWellbeingEnergy => 'エネルギー';

  @override
  String get anyChartMetricWellbeingSleep => '熟睡感';

  @override
  String get anyChartMetricWellbeingHunger => '空腹感';

  @override
  String get anyChartMetricWellbeingSatiety => '満腹感';

  @override
  String get anyChartMetricWellbeingComplaints => '不調・症状';

  @override
  String get anyChartMetricWellbeingSeverity => '症状の強さ';

  @override
  String get anyChartMetricWellbeingBowel => '排便回数';

  @override
  String get anyChartMetricSupplementsLogs => 'サプリ摂取回数';

  @override
  String get surveyTitle => 'フィードバック';

  @override
  String get surveyInvite => '次に欲しい機能は？';

  @override
  String get surveyLetter =>
      'Train Libre を使ってくれてありがとう！役立っていることや、まだ足りないことを教えてください。すべての回答に私自身が目を通し、次の開発に活かします。';

  @override
  String get surveyTime => '約2分';

  @override
  String get surveyStart => '回答する';

  @override
  String get surveyLater => '後で';

  @override
  String get surveyNo => '今回は参加しない';

  @override
  String get surveyUses => 'Train Libre を何に使っていますか？';

  @override
  String get surveyMultiple => '当てはまるものをすべて選んでください。';

  @override
  String get surveyPrimary => '一番の目的は何ですか？';

  @override
  String get surveyUseOptions =>
      'トレーニング · 食事管理 · 減量 · 筋肥大 · 筋力 · 統計 · 睡眠と回復 · 健康データ · サプリ · AIアシスタント · トレーニング計画 · 習慣 · その他';

  @override
  String get surveyLayout => '何を中心に表示しますか？';

  @override
  String get surveyLayoutHint => '明日 Train Libre を開いたとき、何が見たいですか？';

  @override
  String get surveyLayoutOptions => 'トレーニングのみ · 食事管理のみ · すべて表示 · 自分で選ぶ';

  @override
  String get surveyLayoutDetail =>
      'ワークアウト・計画・筋力 · 食事・栄養素・目標 · 運動と食事を一緒に表示 · 表示する項目を自分で選択';

  @override
  String get surveyPriorities => '次に開発してほしい機能は？';

  @override
  String get surveyRankHint => '優先順にいくつでも選べます。数字をタップして順位を上げ、行をタップして選択を解除します。';

  @override
  String get surveyFeatures =>
      'スマートウォッチアプリ · 種目のアニメーション · 友達とコミュニティ · トレーニング計画の公開 · 統計の充実 · 筋力の比較 · 表示のカスタマイズ · タブレットアプリ · 献立作成 · APIキー不要のAI · プライベート同期とバックアップ · 継続記録と実績 · ショートカットと自動化 · 既存機能の改善';

  @override
  String get surveyWatch => '腕時計で Train Libre を使いたいですか？';

  @override
  String get surveyWatchOptions =>
      'Apple Watch · Wear OS · Garmin · その他のスマートウォッチ · 将来的には使いたい · いいえ';

  @override
  String get surveyWatchActions => '時計で何をしたいですか？';

  @override
  String get surveyWatchTasks =>
      'セット完了の記録 · 重量と回数の変更 · 休憩タイマー · 心拍数の確認 · スマホなしで運動 · 食事と水分の記録';

  @override
  String get surveySocial => '交流機能はどれくらい重要ですか？';

  @override
  String get surveySocialItems => '友達をフォロー · 進捗を共有 · 新しいプランを探す · ユーザーを見つける';

  @override
  String get surveyImportance => '不要 · 少し · 重要 · とても重要';

  @override
  String get surveyPublish => '自分のプランを共有しますか？';

  @override
  String get surveyPublishing => '一般公開 · 友達のみ · 検討したい · 閲覧のみ · 興味なし';

  @override
  String get surveyAi => 'AIをどう使いたいですか？';

  @override
  String get surveyAiHint =>
      '個人のAPIキーが不要なAIには運用費がかかります。このオプションのみ有料で、基本機能は引き続き無料です。';

  @override
  String get surveyAiOptions =>
      '自分のAPIキーを使う · 内蔵AIに課金する · 無料なら使う · 端末内のAIを希望 · AIは使わない · 設定方法がわからない';

  @override
  String get surveyPrice => '適切な月額料金は？';

  @override
  String get surveyPrices => '2ユーロまで · 3〜5ユーロ · 6〜8ユーロ · 9ユーロ以上';

  @override
  String get surveyStyle => 'どんな使い心地が理想ですか？';

  @override
  String get surveyStats => '統計の量';

  @override
  String get surveyStatsOptions => '少なく · 今のまま · 多く';

  @override
  String get surveyDesign => 'デザイン';

  @override
  String get surveyDesignOptions =>
      'シンプルでデータ重視 · 親しみやすく励ましてくれる · アニメーションで楽しく · 自分で設定したい';

  @override
  String get surveyMotivation => 'やる気につながるものは？';

  @override
  String get surveyRewards => '継続日数 · バッジ · 週間レポート · 年間まとめ · 色とテーマ · 今のまま';

  @override
  String get surveyRating => 'Train Libre に満足していますか？';

  @override
  String get surveyLow => '不満';

  @override
  String get surveyHigh => 'とても満足';

  @override
  String get surveyWrite => '一つだけ変えられるなら何を変えますか？';

  @override
  String get surveyHint => '足りないもの、残してほしいものは？';

  @override
  String get surveyPrivate => '個人情報や医療情報は記入しないでください。';

  @override
  String get surveyOnce =>
      '回答だけをランダムな使い切りIDとともに PostHog EU へ送信します。プロフィール、運動記録、端末IDは含みません。利用分析はオフのままです。';

  @override
  String get surveySend => '回答を送信';

  @override
  String get surveySendOnce => '今回のみ送信';

  @override
  String get surveyDecline => '送信しない';

  @override
  String get surveySure => 'よろしいですか？';

  @override
  String get surveyHelp => '回答は今後の開発にとても役立ちます。';

  @override
  String get surveyOnceShort => 'PostHog EU に一度だけ送信します。利用分析はオフのままです。';

  @override
  String get surveySendInstead => 'いいえ、送信する';

  @override
  String get surveyDiscard => '回答を破棄しますか？';

  @override
  String get surveyConfirm =>
      '使い切りIDと回答を送信します。プロフィールや運動記録は含みません。利用分析の設定は変わりません。';

  @override
  String get surveyStay => 'はい、破棄する';

  @override
  String get surveyReassure => '編集を続ける';

  @override
  String get surveyThanks => 'ご協力ありがとうございます！';

  @override
  String get surveySent => '回答を受け取りました。Train Libre の今後の開発に向けて、私自身が目を通します。';

  @override
  String get surveyError => '送信を確認できませんでした。回答は残っています。もう一度お試しください。';

  @override
  String get surveyOptional => '回答はすべて任意です。';

  @override
  String get surveySkip => 'スキップ';

  @override
  String get surveyEmpty => '回答を選ぶかコメントを書いてください。';
}
