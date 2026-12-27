# Manage app support and privacy settings

Find the app tour, send a diagnostic report, manage optional usage statistics, review legal information, or reset Train Libre’s local data.

## Change the app color and icon

1. Open **Profile** > **Settings** > **Appearance** > **App color**. Choose a preset, set a custom color or use **System colors** on Android. A custom accent applies in both light and dark modes.
2. On supported iOS and Android devices, turn on **Sync with app color** under **App icon**. Presets use their matching icon. Custom and Android system colors use the closest available icon.
3. To pick an icon independently, turn off sync and tap **Choose app icon**. Select one of the included designs.

You can also adjust the glass tint in **Appearance** and check the preview against the background.

## Reopen the app tour

1. Open **Profile** and tap **Settings**.
2. Under **Support / About**, tap **View App Tour**. Train Libre returns to the start of the app and runs the short in-app walkthrough again.

## Answer the roadmap survey

Open **Profile > Settings > Your feedback** and choose **Give feedback**. In version 1.8.1, returning users can also receive an invitation after updating. New users become eligible after using the app on seven different days. Choose **Later** to postpone the invitation for seven days or **No thanks** to stop automatic invitations. You can still open the survey in Settings until you submit it.

- Skip questions you do not want to answer. Rank as many feature requests as you like. For community features, tap one dot per row. Tap the selected dot again to clear it.
- Enter at least one answer or a comment to submit. **Send feedback once** sends your answers to PostHog EU when usage statistics are off and leaves that setting off. With usage statistics on, the button reads **Send feedback**.
- To discard the answers, tap **Don’t send feedback** and confirm **Yes, discard**. The other option, **No, send feedback**, submits your answers.

The survey uses a random ID for this response. Avoid including identifying or sensitive details in free text. The 1–10 satisfaction score is feedback for the developer. It does not publish an App Store rating. The survey is unavailable in the web demo and builds with telemetry compiled out.

## App Store ratings on iOS

After you finish a workout or save a food entry, Train Libre can ask Apple to show its rating sheet the next time you open the app. A new request requires another activity and at least 30 days since the previous request. There is no preliminary satisfaction question. Android has no automatic rating request.

Apple decides whether to show the sheet. Train Libre cannot tell whether you saw it, dismissed it, rated the app or wrote a review. If you enable usage statistics, the app records the request or a technical failure, the triggering activity type and the screen where it tried.

## Send a feedback report

1. In **Profile > Settings**, under **Support / About**, tap **Send feedback**.
2. In **Feedback report**, optionally enter a note describing what happened and what you expected.
3. Under **Include in report**, switch off any sections you do not want to include: **Adaptive nutrition diagnostics**, **Backup / restore diagnostics**, **Performance log (frame timings)**, or **User note**.
4. Tap **Show preview** to review the current report. The preview updates when you change the note or selected sections; nothing is sent automatically.
5. Choose **Copy**, **Save**, **Share**, or **Email**. Email opens a draft addressed to the developer so you can review or edit it before sending. **Send directly to developer** requires **Share pseudonymised usage statistics** to be enabled. It sends the selected report contents as structured fields through PostHog only after you confirm the warning for that submission; otherwise, use one of the other options. The available actions use the latest note and section selections even if the preview is hidden.

The preview shows what will be included. Reports can contain app and device details, selected diagnostic information, and your note. Copying, saving, sharing, and emailing are actions you control; review the preview before using them.

## Manage optional usage statistics

1. Open **Profile > Settings** and find **Share pseudonymised usage statistics** under **Support / About**.
2. Turn the switch on or off. The setting is optional and can be changed later.
3. To request deletion of telemetry identifiers and past telemetry data, tap **Delete telemetry data**, review the confirmation, and choose **Delete data now**. This resets local telemetry identifiers and counters and attempts to send a deletion request to PostHog in the EU. The app cannot verify server-side deletion. It does not delete your workouts, food logs, or other app records.

Usage events may include pseudonymous technical and health-related indicators. A directly submitted feedback report can additionally contain personal or health information in its selected preview. See **Privacy Policy** in the Legal screen for the full privacy terms.

## Review app and legal information

1. Open **Profile**.
2. Tap **About Train Libre** to see the app version, build number, release notes, used libraries, licensing information, project website, repository, and data attributions.
3. Return to **Profile** and tap **Legal** to read the **Legal Notice**, **Privacy Policy**, and **Terms of Service**. Tap **View in browser** to open the privacy page on the project website.

## Delete all local app data

This reset removes local workouts, nutrition logs, measurements, supplements, settings and cached analytics. It also cancels scheduled reminders, clears widget snapshots and removes local personal media, private notes, chat attachments and saved AI credentials. Bundled assets and catalogs are kept or recreated.

The app clears temporary export files. Backups and exports you saved separately remain available. Resetting the app leaves records already sent to Apple Health, Health Connect or other providers in place. To request deletion of past usage statistics, use **Delete telemetry data** before resetting the app.

1. Open **Profile > Settings** and scroll to **Local app data**.
2. Tap **Delete all local app data** and read the confirmation carefully.
3. Type **DELETE** in the confirmation field, then tap **Delete**.
4. After the reset completes, acknowledge the success message. Train Libre restarts and returns to its initial setup state.

This action cannot be undone. Export or back up anything you want to keep first; see [Export and back up data](exporting_and_backing_up.md).

## Developer tools

The **Developer** entry in **Profile > Settings** opens diagnostics and experimental options intended for troubleshooting and app development. These controls can expose diagnostic data or change experimental behavior, so they are not part of the regular setup workflow.
