# Connect health data

Connect Apple Health or Health Connect to view steps, sleep, pulse, and supported body measurements in Train Libre.

During initial setup on iOS, select the features you want to use. Train Libre makes one combined Apple Health request for those selections, including after a backup restore. You can skip this step and enable individual features later.

## Connect a health source

1. Open **Profile** > **Settings** > **Health**. On iOS, the page heading is **Apple Health**; on Android, it is **Health Connect**.
2. Turn on the switches for the data you want Train Libre to read. Each switch requests the corresponding permission from Apple Health or Health Connect. Approve access in the system prompt.
3. If a permission was denied or changed later, review Train Libre’s read access in Apple Health or Health Connect settings. Apple Health does not reveal whether read access for a particular type was denied, so an empty result does not establish the reason.
4. To refresh records manually, use the refresh action beside **Enable steps tracking**, **Enable sleep tracking**, or the body-measurement option. The action labels are **Sync steps now** and **Import sleep data now**; body measurements use **Import now**.

Train Libre reads data from the health store on the device. Steps, sleep, pulse, and nutrition are opt-in separately. Enabling body-measurement import requests access and imports available records; it reads weight and body fat on both platforms, and waist measurements from Apple Health. Train Libre skips its own measurement records. Health Connect may provide only recent body-measurement history unless full-history access is available.

## Import nutrition totals

In **Profile > Settings > Health**, enable **Import nutrition** and grant the requested health-store access. Daily nutrition totals are imported as separate Diary entries; pull to refresh in Diary to request updated totals. Manual entries remain separate, so check for overlapping intake before interpreting your daily totals. If you edit an imported day locally, later imports do not overwrite that local edit; deleting it prevents the importer from recreating it. Health export is a separate setting.

## Find imported data

- **Steps:** Open **Diary** and choose a day. The Steps card appears when there are step records for that day. In **Statistics**, the **Steps** card appears when step tracking is enabled. Tapping it opens **Steps** at **Day** for today, regardless of the hub period. In **Steps**, choose **Day**, **7D**, or **1M**; the date controls and picker move this view independently. **Day** shows an hourly timeline, total, active hours, and peak hour. **7D** shows daily steps for the week. **1M** shows daily steps for the month and a summary with average per day and goal progress. The source name and last update may appear below the chart. Step counts and the goal line depend on available records and your step goal.
- **Sleep:** Open **Diary** and choose a day with sleep data, or open **Statistics** > **Recovery** > **Sleep score**. The hub card summarizes the current day; it does not pass the hub’s selected period into Sleep. In **Sleep**, choose **Day**, **Week**, or **Month**, then use the date controls to select a calendar period. The daily view presents the score and available sleep measurements; week and month views let you select a day. Missing records or limited data can leave metrics unavailable. For the calculations and their limitations, see [Sleep scoring](../features/sleep_scoring_engine.md).
- **Pulse:** Open **Statistics** > **Recovery** > **Pulse**. The detail screen opens at **Day** for today. Choose **Day**, **Week**, or **Month** and use the date controls to change the period. Train Libre uses the latest resting pulse reported by Apple Health or Health Connect for each day. Longer periods average the available daily values. If no resting pulse was reported for the selected period, a local fallback is shown as an estimate when pulse measurements are available. To grant resting pulse access, use the shield button next to Pulse in **Settings** > **Health**. On iOS, the screen can also show heart rate variability (HRV) from Apple Health, measured as SDNN in milliseconds.
- **Body measurements:** Imported measurements appear in **Statistics** > **Body measurements**. This opens **Measurements** with its own date range, independent of the hub selection. For charts and editing measurement entries, see [Record body weight and other measurements](measurements.md).

For the full hub range behavior and its other cards, see [Read the Statistics hub](statistics.md). For weight and calorie comparisons, see [Compare weight and nutrition in Any-Chart](body_nutrition_statistics.md).

Train Libre checks for new steps and sleep records when health data is loaded in Diary, and may refresh them when the previous sync is at least six hours old. **Sync steps now** refreshes step records; **Import sleep data now** requests up to 365 days of sleep history. Pulse and supported HRV data are read when **Enable pulse analysis** is on. For workout, sleep, and activity records written from Train Libre to the health store, see [Exporting and backing up data](exporting_and_backing_up.md#exporting-to-apple-health-or-health-connect) and [Health sync and export](../features/health_sync_export.md). For other supported imports, see [Import workout history and other data](importing_data.md#import-health-data).
