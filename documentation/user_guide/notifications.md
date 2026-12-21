# Manage notifications and reminders

Choose which local reminders Train Libre can send, and use your device settings to control notification access and previews.

## Open notification settings

1. Tap your profile button, then open **Settings** > **Notifications**.
2. Under **Goals & reviews**, turn on or off **Weekly review ready**, **Adaptive recommendation due**, or **Target date guidance**.
3. Under **Workout plan**, turn on **Remind me on workout days** and set **Reminder time** if you want a reminder for planned sessions. For how workout-day reminders follow a plan, see [Create and follow a training plan](training_plans.md#set-workout-reminders).

Workout-plan reminders are scheduled only for upcoming planned workout days in the active plan. Rest days, past sessions, and sessions already resolved do not generate reminders. The app keeps upcoming reminders synchronized when the active plan or reminder settings change.

## Set diary reminders and quiet hours

Under **Diary**, enable the reminders you want and choose their times. Allow notifications when prompted. Use **Send test notification** to check delivery.

| Reminder | When it appears |
| --- | --- |
| **Water reminders** | You are at least 250 ml behind the target for that time of day. Set **From**, **Until** and a **Minimum interval** of 60, 90, 120 or 180 minutes. |
| **Evening reminder** | You have no food entry for the day. Drinks alone do not count as a meal. |
| **Morning weigh-in** | You have no weight measurement for the day. |
| **Evening protein check** | You logged food, are below 80% of your protein goal and still have at least 15 g to go. |

For example, with a 2,000 ml water goal and a window from 09:00 to 21:00, the halfway target at 15:00 is 1,000 ml. At that check, a total of 750 ml or less qualifies for a reminder. Choose a two-hour interval to include this check.

Train Libre updates upcoming reminders on your device when you add, change or remove relevant entries or change a goal. It schedules a limited number in advance. Open the app regularly to refresh them.

Turn on **Quiet hours** and set the start and end times. The window can span midnight. Reminders inside it are skipped, so move a time marked **Falls within quiet hours** if you want to receive it. Rest timers stay active.

## Control workout alerts

Under **Live workout**, use **Rest timer notifications** to choose whether a rest ends with a visible system alert. **Ignore silent mode** controls playback of the timer sound. On iOS, the app can play the chime during an active rest even with banners off. If background audio is interrupted, the fallback sound depends on system notification settings. On Android, check the alarm access option if the app reports missing permission. See [Workout Live Activity](../features/live_activity_workout.md#rest-timer-and-notification-sound).

## Goal and review reminders

- **Weekly review ready** alerts you when a 7-day goal review is available.
- **Adaptive recommendation due** alerts you when an update to daily targets is due.
- **Target date guidance** schedules a reminder seven days before an active goal's target date and another on the target date, both at 9:00 a.m. local time. A reminder is only scheduled if its date is still in the future.

Train Libre preloads weekly goal-review reminders for the next eight check-in dates on the device. iOS can deliver these while the app is closed. The review details are calculated from the app's local data when Train Libre is opened; without a server, the app cannot recalculate them while it is closed. If you change a goal or its reminder setting, the queue is refreshed the next time that change is saved in the app.

## Allow notifications on your device

Train Libre's switches control individual reminders inside the app. Your operating system also controls whether Train Libre may display notifications. If workout reminders cannot be enabled, or reminders do not appear, allow notifications for Train Libre in your device's system settings. The app requests notification permission, but a denied system permission can prevent notifications even when an in-app option is on.

Goal and review reminder switches do not prompt for permission themselves. Weekly reviews that become available while their reminder is off or system notifications are denied are not sent later if you turn notifications on; the setting applies to future reviews. Device settings can also restrict delivery and lock-screen previews.
