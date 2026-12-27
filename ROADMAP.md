# Train Libre Roadmap

This roadmap shows current priorities. The order may change as we learn from users and contributors. Train Libre will remain open source and usable offline without an account.

## What's Next

* **Personalized app experience** — Choose training, nutrition, or both during setup. Navigation, diary cards, statistics, and quick actions adapt to that choice. Switch modes later in Settings without losing any history. [Discussion #736](https://github.com/rfivesix/train-libre/discussions/736)
* **Shortcuts and automation** — Pass amounts and other details directly to iOS Shortcuts so Siri, an NFC tag, or the Action Button can log a drink, supplement, or measurement in the background. Explore equivalent actions for Android. [Issue #794](https://github.com/rfivesix/train-libre/issues/794)

## Mid-term

### Android and wearables

* **Google Play release** — Test installation, updates, widgets, and background notifications across Android devices before a public Play Store release. Keep APK downloads, Obtainium, and the existing F-Droid repository available.
* **Official F-Droid repository** — Verify reproducible builds, prepare the build recipe and metadata, and submit Train Libre for inclusion in the main F-Droid repository. [Issue #668](https://github.com/rfivesix/train-libre/issues/668)
* **Foldable devices** — Use the extra space on an unfolded screen to show a list and its details side by side. Keep controls clear of the hinge and preserve the active workout, timer, and unsaved entries when switching screens or folding the device.
* **Apple Watch and Wear OS** — Follow an active workout from the wrist, adjust weights and reps, complete sets, and feel a vibration when a rest timer ends.

### Training and nutrition

* **External activities and cardio import** — Bring runs, rides, swims, and other activities from Apple Health and Health Connect into the diary. Show available metrics such as distance, duration, and heart rate, skip duplicates, and keep calorie estimates separate from adaptive nutrition targets. [Issue #712](https://github.com/rfivesix/train-libre/issues/712)
* **Flexible calorie and macro targets** — Set different targets for training and rest days. Distribute a weekly calorie budget across the active training plan, including optional higher-calorie or high-carb days, while keeping adaptive goal adjustments.
* **Training plan review** — Evaluate custom plans and templates locally using deterministic rules. Show weekly set volume and training frequency by muscle group, explain how indirect work counts, and suggest specific edits for custom plans.
* **Gym profiles** — Save machines, weights, and increments for each gym or home setup. Suggest exercises that fit the selected location. Optionally publish a gym’s equipment list so others can reuse and update it together.
* **Intermittent fasting** — Choose a fasting and eating schedule such as 12:12, 16:8, or 18:6, or set custom windows. Show the current phase, remaining time, and next transition.
* **Progress photos** — Keep photos locally by default. Use front, side, and back pose guides and compare the same view across dates.
* **Smart import** — Import recipes from links and combine text, links, PDFs, and multiple photos or screenshots in one editable recipe, routine, or training plan draft. Use the existing AI assistant with your own API key, match ingredients and exercises against local catalogs, and review the draft before saving.

## Long-term

### Training and recovery

* **Advanced training progression** — Choose progression rules per exercise, use rep ranges to guide weight increases, and spot plateaus. Use training volume and reps in reserve (RIR) to suggest lighter weeks and plan training cycles.
* **Adaptive training plans** — Adjust upcoming sessions to reflect progress, missed workouts, available time, and equipment. Preview changes before applying them to the plan.
* **Advanced recovery estimates** — Learn on the device how sleep, recent training load, and nutrition relate to each user's performance over time. Show how much personal history supports each estimate.
* **Exercise illustrations and animations** — Use animated 3D models to show starting positions, movement paths, and common mistakes. Switch viewpoints during playback and optionally show cues for each movement phase. This depends on AI-assisted 3D modeling and animation in Blender becoming affordable enough to generate the full library. Review each movement for accuracy before publication.

### Self-hosting, sharing, and larger screens

* **Optional self-hosted server** — Run a private Train Libre instance with Docker and manage access for the people who use it.
  * **Community template library** — Include a shared library with the server so members can publish selected recipes, routines, and plans for others on the same instance to browse and copy. Personal logs stay private.
* **Web dashboard** — Connect to a private server to explore historical trends, edit training plans and recipes, and manage profile settings in a browser.
* **Desktop and tablet layouts** — Make use of larger screens for side-by-side comparisons, plan editing, and detailed charts, with keyboard and pointer support.
* **Extended sharing** — Complement existing direct links with optional server-hosted short links for large plans and recipe collections. Show a web preview and an install option when the recipient opens a link without the app.

## Ideas / Potential

These ideas are open for discussion. They have no scheduled release.

### Training and equipment

* **Gym equipment recognition** — Identify a machine from a photo, compare the suggested exercise with a catalog illustration, and confirm the match before logging sets.
* **Swap training days** — Exchange two days, including rest days, for this week only or for all future weeks.
* **Vacation mode** — Pause training reminders and weekly targets for a date range and resume automatically afterward.
* **Workout time optimizer** — Fit a session into a selected time limit by suggesting which exercises or sets to prioritize.
* **Travel mode** — Adapt an existing routine for a hotel gym, resistance bands, or bodyweight training.
* **Strength benchmarks** — Explore optional per-exercise percentiles using a documented reference population. Show who is included in each comparison and distinguish recorded lifts from estimated one-rep maxima. Only compare equivalent exercises and equipment.
* **Advanced statistics and personal records** — Track records across rep ranges, compare training periods, and build custom reports.

### Nutrition and personal health

* **Copy from yesterday** — Choose individual meals or the whole day and preview calories and macros before adding them.
* **Estimate readiness** — Show how many food logs and weigh-ins are still needed for an estimate. Explore a shorter explanation of how the result was calculated.
* **Fitness recipe library** — Browse curated offline recipes by protein, calories, dietary preferences, and preparation time. Save editable copies with ingredients linked to the local food catalog.
* **Meal planning and shopping lists** — Plan meals for the week, combine ingredient quantities into a shopping list, and compare planned meals with diary entries.
* **Supplement inventory** — Estimate remaining supplies from logged doses and offer optional reminders to restock.
* **Menstrual cycle tracking** — Optionally record cycle dates and symptoms alongside training, wellbeing, and recovery trends.
* **Body composition overview** — Compare progress photos, measurements, weight, and body fat trends over the same period.

### Personalization

* **Widget guide** — Preview available widgets and explain how to add them on the current device.
* **Optional first steps** — Explore a short checklist that shows progress through the first few actions.
* **Train Libre Wrapped** — Create a personal year in review with highlights and individually shareable cards.
* **Seasonal events** — Add subtle, optional visual changes for occasions such as Easter, Halloween, and Christmas.

### Integrations, privacy, and AI

* **Strava and open fitness integrations** — Exchange selected activities with Strava and open fitness platforms, and explore GPX, FIT, and TCX file support.
* **Private sync and backup** — Explore encrypted backup history, automatic backups to WebDAV or Nextcloud, and cross-platform restore between Android and iOS. Two-way sync across devices could follow.
* **On-device AI** — Revisit local models for private meal analysis and training assistance once they can produce reliable results within typical phone memory, battery, and performance limits.
* **Optional managed AI** — Offer a subscription for people who prefer to use the assistant without managing an API key. Keep the option to bring your own key and leave core features free.
* **Plugin and integration API** — Let developers build integrations with explicit user control over which data each extension can read or write.
