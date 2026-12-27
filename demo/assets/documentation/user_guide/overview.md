# Train Libre User Guide

Welcome to the Train Libre User Guide. These pages explain how to use the app in practical, step-by-step workflows. This guide is currently written in English; translations can be added later.

Use this guide when you want to know how to complete a task in the app. For details about the logic behind a smart feature, see [Feature Documentation](../features/overview.md). For implementation and architecture, see [Developer Documentation](../developer/overview.md).

## Getting Started

- [Get started with Train Libre](getting_started.md): Set up your profile, units, preferences, and learn the main navigation.
- [Manage app support and privacy settings](settings_and_privacy.md): Choose an app icon, answer the roadmap survey, send diagnostic reports, manage usage statistics and reset local data.

## AI Assistant

- [Use the AI assistant](ai_chat.md): Set up chat, ask questions about your records, review data access and proposed changes, and attach photos.
- [Log food with the AI chat](ai_chat_food_logging.md): Review and save a meal draft from text or photos.
- [Create a workout routine with an AI assistant](ai_workout_routines.md): Create and review a routine with the built-in assistant or import one from an external assistant.

## Workouts

- [Track a workout](tracking_a_workout.md): Start and finish a workout, record exercises and sets, and manage rest.
- [Supersets and edit workout entries](supersets_and_editing.md): Connect exercises into supersets and correct a saved workout.
- [Create and use workout routines](workout_routines.md): Set rep ranges, organize routines in folders and edit exercises.
- [Find and create exercises](exercise_catalog.md): Search and filter the catalog or add a custom exercise.
- [Review workout history](workout_history.md): Open, edit, share, or reuse a completed workout.

## Training Plans

- [Create and follow a training plan](training_plans.md): Discover ready-made plans, schedule sessions and manage saved plans.
- [Set and manage a weight goal](weight_goals.md): Create a goal, review progress, and adjust or retire it.

## Nutrition and Supplements

- [Log food and review calories and macronutrients](logging_food.md): Use suggested portions and frequent combinations, then review your daily totals.
- [Log caffeine and other supplements](logging_supplements.md): Record doses, manage the supplement list, and understand caffeine from drinks.
- [Choose food catalog settings](food_catalogs.md): Select the database region and food display language.
- [Create and reuse recipes](saved_meals.md): Save a meal and add it to the Diary later.
- [Configure and use AI Meal Capture](ai_meal_capture.md): Set up a provider and review a captured meal.
- [Log water and drinks](water_and_drinks.md): Choose a drink, adjust the serving and review the nutrition preview.
- [Set daily targets](daily_targets.md): Edit calorie, macronutrient, water, and step targets.

## Body Measurements and Statistics

- [Record body weight and other measurements](measurements.md): Enter measurements and review their history and charts.
- [Read the Statistics hub](statistics.md): Navigate the hub, choose its period, and understand its cards.
- [Read training statistics](training_statistics.md): Track Strength and DOTS, training rhythm, personal bests and muscle groups.
- [Compare weight and nutrition in Any-Chart](body_nutrition_statistics.md): Review weight and nutrition trends, coverage, and chart periods.
- [Connect health data](health_data.md): Enable and sync steps, sleep, pulse, and body measurements.
- [Record wellbeing and symptoms](wellbeing_diary.md): Log symptoms and wellbeing, manage ongoing symptoms, and review entries.

## Live Activities and Notifications

- [Live Activities and workout updates](live_activities.md): Use the current workout activity or notification and check platform requirements.
- [Manage notifications and reminders](notifications.md): Set diary reminders, quiet hours and workout alerts.
- [Use Train Libre widgets and quick actions](widgets.md): Add Home Screen widgets and Android Quick Settings shortcuts.

## Import, Export, and Your Data

- [Import workout history and other data](importing_data.md): Import workout files, health data, shared items, or restore a backup.
- [Share Train Libre data with an AI assistant](sharing_and_ai.md): Share selected summaries or exports with an AI, and understand how to import supported shared items.
- [Prepare a compatible workout CSV](prepare_csv_files.md): Choose accepted headers, units, and date formats and troubleshoot imports.
- [Exporting and backing up data](exporting_and_backing_up.md): Create restorable backups or export selected history for analysis.

## Writing and Maintaining This Guide

Each task page should explain the goal, any prerequisites, the steps in the app, the expected result, and common questions or errors. Use current app labels and screenshots where they make a workflow easier to follow. Keep instructions task-focused; link to Feature Documentation for algorithm details instead of duplicating them.

When adding a page, register it in `tool/build_docs.py` under the **User Guide** category and link it from this overview. The Markdown source in `documentation/user_guide/` is canonical; generated HTML under `docs/docs/` is built output.
