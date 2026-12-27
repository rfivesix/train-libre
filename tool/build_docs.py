#!/usr/bin/env python3
"""
Train Libre Documentation Builder
---------------------------------
Compiles documentation from markdown in `documentation/` into styled static HTML
under `docs/docs/`, maintaining 100% fidelity with the Train Libre design system,
rendering math via KaTeX, and providing responsive sidebar navigation and TOC.
All CSS, font, image, and internal document links are computed as relative paths,
ensuring perfect rendering across local file preview, VS Code Live Server,
development servers, and GitHub Pages production.
"""

import html
import os
import re
import sys
from xml.sax.saxutils import escape as xml_escape
from pathlib import Path
from build_comparison import read_data as read_comparison_data, render_matrix as render_comparison_matrix

# Base paths
REPO_ROOT = Path(__file__).resolve().parent.parent
DOCS_DIR = REPO_ROOT / "docs"
SRC_DOC_DIR = REPO_ROOT / "documentation"
OUTPUT_DOCS_DIR = DOCS_DIR / "docs"

# Navigation structure
DOCS_STRUCTURE = [
    {
        "category": "Overview",
        "items": [
            {
                "id": "overview-root",
                "title": "Documentation Suite Overview",
                "slug": "",
                "src_file": SRC_DOC_DIR / "README.md",
                "out_dir": OUTPUT_DOCS_DIR,
                "url": "/docs/",
                "desc": "Overview of Train Libre architecture, heuristics, and developer guides."
            }
        ]
    },
    {
        "category": "Features & Heuristics",
        "items": [
            {
                "id": "features-overview",
                "title": "Feature Capabilities & Privacy",
                "slug": "overview",
                "src_file": SRC_DOC_DIR / "features" / "overview.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "overview",
                "url": "/docs/features/overview/",
                "desc": "Feature behavior, optional data flows, and app telemetry boundaries."
            },
            {
                "id": "features-app-comparison",
                "title": "Fitness App Feature Comparison",
                "slug": "app-comparison",
                "src_file": SRC_DOC_DIR / "features" / "app_comparison.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "app-comparison",
                "url": "/docs/features/app-comparison/",
                "desc": "A sourced comparison of Train Libre and 19 fitness and nutrition apps across iOS and Android."
            },
            {
                "id": "features-sleep",
                "title": "Sleep Health Score",
                "slug": "sleep-scoring-engine",
                "src_file": SRC_DOC_DIR / "features" / "sleep_scoring_engine.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "sleep-scoring-engine",
                "url": "/docs/features/sleep-scoring-engine/",
                "desc": "Five-domain sleep heuristic, imported inputs, score caps, and limitations."
            },
            {
                "id": "features-recovery",
                "title": "Muscle Recovery & Readiness",
                "slug": "muscle-recovery-model",
                "src_file": SRC_DOC_DIR / "features" / "muscle_recovery_model.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "muscle-recovery-model",
                "url": "/docs/features/muscle-recovery-model/",
                "desc": "A log-based muscle recovery estimate with time-decaying residual load and input limits."
            },
            {
                "id": "features-tdee",
                "title": "Bayesian TDEE Estimate & Adaptive Calorie Target",
                "slug": "bayesian-tdee-estimator",
                "src_file": SRC_DOC_DIR / "features" / "bayesian_tdee_estimator.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "bayesian-tdee-estimator",
                "url": "/docs/features/bayesian-tdee-estimator/",
                "desc": "Logged intake and weight-trend estimation with a separately gated target controller."
            },
            {
                "id": "features-macro",
                "title": "Macronutrient Distribution",
                "slug": "macro-distribution",
                "src_file": SRC_DOC_DIR / "features" / "macro_distribution.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "macro-distribution",
                "url": "/docs/features/macro-distribution/",
                "desc": "Calorie target decomposition into protein, carbohydrate, and fat targets."
            },
            {
                "id": "features-macro-analytics",
                "title": "Macronutrient Analytics",
                "slug": "macro-analytics",
                "src_file": SRC_DOC_DIR / "features" / "macro_analytics.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "macro-analytics",
                "url": "/docs/features/macro-analytics/",
                "desc": "Nutrition intake trends, time ranges, date navigation, and daily chart selection."
            },
            {
                "id": "features-plans",
                "title": "Manual Workout Plans",
                "slug": "manual-workout-plans",
                "src_file": SRC_DOC_DIR / "features" / "manual_workout_plans.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "manual-workout-plans",
                "url": "/docs/features/manual-workout-plans/",
                "desc": "Weekly and repeating plans, rest days, session outcomes, reminders, and restore behavior."
            },
            {
                "id": "features-adaptive-goals",
                "title": "Adaptive Nutrition Goals",
                "slug": "adaptive-nutrition-goals",
                "src_file": SRC_DOC_DIR / "features" / "adaptive_nutrition_goals.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "adaptive-nutrition-goals",
                "url": "/docs/features/adaptive-nutrition-goals/",
                "desc": "Goal setup, trajectory, weekly review gates, and user-controlled target changes."
            },
            {
                "id": "features-progression",
                "title": "Workout Progression Engine",
                "slug": "workout-progression-engine",
                "src_file": SRC_DOC_DIR / "features" / "workout_progression_engine.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "workout-progression-engine",
                "url": "/docs/features/workout-progression-engine/",
                "desc": "First-set and later-set recommendations for eligible load-and-repetition workouts."
            },
            {
                "id": "features-e1rm",
                "title": "Estimated 1-Rep Max (e1RM)",
                "slug": "intelligent-workouts",
                "src_file": SRC_DOC_DIR / "features" / "intelligent_workouts.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "intelligent-workouts",
                "url": "/docs/features/intelligent-workouts/",
                "desc": "Brzycki estimated 1RM with effective-load rules for loaded and bodyweight exercises."
            },
            {
                "id": "features-capture",
                "title": "Meal Capture Pipeline",
                "slug": "meal-capture-pipeline",
                "src_file": SRC_DOC_DIR / "features" / "meal_capture_pipeline.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "meal-capture-pipeline",
                "url": "/docs/features/meal-capture-pipeline/",
                "desc": "Photo, text, voice, and barcode capture, provider routing, and diary persistence."
            },
            {
                "id": "features-byok",
                "title": "BYOK AI Meal Capture & Validation",
                "slug": "byok-ai-validation",
                "src_file": SRC_DOC_DIR / "features" / "byok_ai_validation.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "byok-ai-validation",
                "url": "/docs/features/byok-ai-validation/",
                "desc": "Selected-provider requests, catalog matching, heuristic validation, and up to three repair requests."
            },
            {
                "id": "features-ai-assistant-data-access",
                "title": "AI Assistant Data Access & Change Proposals",
                "slug": "ai-assistant-data-access",
                "src_file": SRC_DOC_DIR / "features" / "ai_assistant_data_access.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "ai-assistant-data-access",
                "url": "/docs/features/ai-assistant-data-access/",
                "desc": "Approval boundaries for local data reads and reviewed assistant-created records."
            },
            {
                "id": "features-ai-assistant-meals",
                "title": "AI Assistant Meal Logging",
                "slug": "ai-assistant-meal-logging",
                "src_file": SRC_DOC_DIR / "features" / "ai_assistant_meal_logging.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "ai-assistant-meal-logging",
                "url": "/docs/features/ai-assistant-meal-logging/",
                "desc": "Reviewed macro-only meal proposals, validation, photo persistence, and estimate boundaries."
            },
            {
                "id": "features-depth",
                "title": "Depth Scale Hint",
                "slug": "depth-scale-hint",
                "src_file": SRC_DOC_DIR / "features" / "depth_scale_hint.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "depth-scale-hint",
                "url": "/docs/features/depth-scale-hint/",
                "desc": "Depth-derived scale facts and an optional camera-distance visualization for AI input."
            },
            {
                "id": "features-health",
                "title": "Health Sync & Export",
                "slug": "health-sync-export",
                "src_file": SRC_DOC_DIR / "features" / "health_sync_export.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "health-sync-export",
                "url": "/docs/features/health-sync-export/",
                "desc": "Foreground health imports and exports, platform mappings, and retry limits."
            },
            {
                "id": "features-live-act",
                "title": "Workout Live Activity & Android Notification",
                "slug": "live-activity-workout",
                "src_file": SRC_DOC_DIR / "features" / "live_activity_workout.md",
                "out_dir": OUTPUT_DOCS_DIR / "features" / "live-activity-workout",
                "url": "/docs/features/live-activity-workout/",
                "desc": "iOS ActivityKit and Android workout notifications with platform-specific actions."
            }
        ]
    },
    {
        "category": "User Guide",
        "items": [
            {
                "id": "user-guide-overview",
                "title": "User Guide Overview",
                "slug": "overview",
                "src_file": SRC_DOC_DIR / "user_guide" / "overview.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "overview",
                "url": "/docs/user-guide/overview/",
                "desc": "Practical, step-by-step guides for tracking workouts, nutrition, body weight, plans, and data."
            },
            {
                "id": "user-guide-getting-started",
                "title": "Get started with Train Libre",
                "slug": "getting-started",
                "src_file": SRC_DOC_DIR / "user_guide" / "getting_started.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "getting-started",
                "url": "/docs/user-guide/getting-started/",
                "desc": "Set up your profile, choose units and preferences, and find your way around Train Libre."
            },
            {
                "id": "user-guide-settings-privacy",
                "title": "Manage app support and privacy settings",
                "slug": "settings-and-privacy",
                "src_file": SRC_DOC_DIR / "user_guide" / "settings_and_privacy.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "settings-and-privacy",
                "url": "/docs/user-guide/settings-and-privacy/",
                "desc": "Use app support tools, manage optional usage statistics, and reset local data."
            },
            {
                "id": "user-guide-workouts",
                "title": "Track a workout",
                "slug": "tracking-a-workout",
                "src_file": SRC_DOC_DIR / "user_guide" / "tracking_a_workout.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "tracking-a-workout",
                "url": "/docs/user-guide/tracking-a-workout/",
                "desc": "Start a workout, record exercises and sets, manage rest, and save the session."
            },
            {
                "id": "user-guide-supersets-editing",
                "title": "Supersets and edit workout entries",
                "slug": "supersets-and-editing",
                "src_file": SRC_DOC_DIR / "user_guide" / "supersets_and_editing.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "supersets-and-editing",
                "url": "/docs/user-guide/supersets-and-editing/",
                "desc": "Group exercises into supersets and edit saved workout details and sets."
            },
            {
                "id": "user-guide-workout-routines",
                "title": "Create and use workout routines",
                "slug": "workout-routines",
                "src_file": SRC_DOC_DIR / "user_guide" / "workout_routines.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "workout-routines",
                "url": "/docs/user-guide/workout-routines/",
                "desc": "Create reusable workout routines, organize exercises, and update saved templates."
            },
            {
                "id": "user-guide-ai-chat",
                "title": "Use the AI assistant",
                "slug": "ai-chat",
                "src_file": SRC_DOC_DIR / "user_guide" / "ai_chat.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "ai-chat",
                "url": "/docs/user-guide/ai-chat/",
                "desc": "Set up AI chat, ask about app data, review permissions, images, and proposed changes."
            },
            {
                "id": "user-guide-ai-workout-routines",
                "title": "Create a workout routine with an AI assistant",
                "slug": "ai-workout-routines",
                "src_file": SRC_DOC_DIR / "user_guide" / "ai_workout_routines.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "ai-workout-routines",
                "url": "/docs/user-guide/ai-workout-routines/",
                "desc": "Find matching catalog exercises and prepare importable routine JSON with an AI assistant."
            },
            {
                "id": "user-guide-exercise-catalog",
                "title": "Find and create exercises",
                "slug": "exercise-catalog",
                "src_file": SRC_DOC_DIR / "user_guide" / "exercise_catalog.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "exercise-catalog",
                "url": "/docs/user-guide/exercise-catalog/",
                "desc": "Search and filter the exercise catalog, and create or edit custom exercises."
            },
            {
                "id": "user-guide-workout-history",
                "title": "Review workout history",
                "slug": "workout-history",
                "src_file": SRC_DOC_DIR / "user_guide" / "workout_history.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "workout-history",
                "url": "/docs/user-guide/workout-history/",
                "desc": "Open completed workouts, review details, share a session, or save it as a routine."
            },
            {
                "id": "user-guide-training-plans",
                "title": "Create and follow a training plan",
                "slug": "training-plans",
                "src_file": SRC_DOC_DIR / "user_guide" / "training_plans.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "training-plans",
                "url": "/docs/user-guide/training-plans/",
                "desc": "Build a weekly or repeating plan, follow sessions, set reminders, and review outcomes."
            },
            {
                "id": "user-guide-food",
                "title": "Log food and review calories and macronutrients",
                "slug": "logging-food",
                "src_file": SRC_DOC_DIR / "user_guide" / "logging_food.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "logging-food",
                "url": "/docs/user-guide/logging-food/",
                "desc": "Log food in the Diary and understand calorie and macronutrient totals."
            },
            {
                "id": "user-guide-wellbeing",
                "title": "Record wellbeing and symptoms",
                "slug": "wellbeing-diary",
                "src_file": SRC_DOC_DIR / "user_guide" / "wellbeing_diary.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "wellbeing-diary",
                "url": "/docs/user-guide/wellbeing-diary/",
                "desc": "Log wellbeing and symptoms, manage ongoing symptoms, and review history."
            },
            {
                "id": "user-guide-food-catalogs",
                "title": "Choose food catalog settings",
                "slug": "food-catalogs",
                "src_file": SRC_DOC_DIR / "user_guide" / "food_catalogs.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "food-catalogs",
                "url": "/docs/user-guide/food-catalogs/",
                "desc": "Choose the food database region and catalog display language."
            },
            {
                "id": "user-guide-saved-meals",
                "title": "Create and reuse recipes",
                "slug": "saved-meals",
                "src_file": SRC_DOC_DIR / "user_guide" / "saved_meals.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "saved-meals",
                "url": "/docs/user-guide/saved-meals/",
                "desc": "Save foods as recipes, scale portions, and add saved meals to the Diary."
            },
            {
                "id": "user-guide-ai-meal-capture",
                "title": "Configure and use AI Meal Capture",
                "slug": "ai-meal-capture",
                "src_file": SRC_DOC_DIR / "user_guide" / "ai_meal_capture.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "ai-meal-capture",
                "url": "/docs/user-guide/ai-meal-capture/",
                "desc": "Configure a provider and review photo, voice, text, or barcode meal captures."
            },
            {
                "id": "user-guide-ai-chat-food-logging",
                "title": "Log food with the AI chat",
                "slug": "ai-chat-food-logging",
                "src_file": SRC_DOC_DIR / "user_guide" / "ai_chat_food_logging.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "ai-chat-food-logging",
                "url": "/docs/user-guide/ai-chat-food-logging/",
                "desc": "Create, review, and save a macro-only meal from chat text or attached photos."
            },
            {
                "id": "user-guide-water-drinks",
                "title": "Log water and other drinks",
                "slug": "water-and-drinks",
                "src_file": SRC_DOC_DIR / "user_guide" / "water_and_drinks.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "water-and-drinks",
                "url": "/docs/user-guide/water-and-drinks/",
                "desc": "Log fluid amounts and review water, sugar, and caffeine totals."
            },
            {
                "id": "user-guide-daily-targets",
                "title": "Set daily targets",
                "slug": "daily-targets",
                "src_file": SRC_DOC_DIR / "user_guide" / "daily_targets.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "daily-targets",
                "url": "/docs/user-guide/daily-targets/",
                "desc": "Edit daily calorie, macronutrient, water, and step targets."
            },
            {
                "id": "user-guide-weight-goals",
                "title": "Set and manage a weight goal",
                "slug": "weight-goals",
                "src_file": SRC_DOC_DIR / "user_guide" / "weight_goals.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "weight-goals",
                "url": "/docs/user-guide/weight-goals/",
                "desc": "Set a weight goal, follow reviews, and adjust or retire the goal."
            },
            {
                "id": "user-guide-supplements",
                "title": "Log caffeine and other supplements",
                "slug": "logging-supplements",
                "src_file": SRC_DOC_DIR / "user_guide" / "logging_supplements.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "logging-supplements",
                "url": "/docs/user-guide/logging-supplements/",
                "desc": "Record caffeine and supplement doses, manage supplements, and avoid duplicate caffeine entries."
            },
            {
                "id": "user-guide-measurements",
                "title": "Record body weight and other measurements",
                "slug": "measurements",
                "src_file": SRC_DOC_DIR / "user_guide" / "measurements.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "measurements",
                "url": "/docs/user-guide/measurements/",
                "desc": "Log body measurements and review saved values and trends over time."
            },
            {
                "id": "user-guide-statistics",
                "title": "Read the Statistics hub",
                "slug": "statistics",
                "src_file": SRC_DOC_DIR / "user_guide" / "statistics.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "statistics",
                "url": "/docs/user-guide/statistics/",
                "desc": "Customize pinned statistics cards, compare periods, and understand the hub's available metrics."
            },
            {
                "id": "user-guide-training-statistics",
                "title": "Read training statistics",
                "slug": "training-statistics",
                "src_file": SRC_DOC_DIR / "user_guide" / "training_statistics.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "training-statistics",
                "url": "/docs/user-guide/training-statistics/",
                "desc": "Track Strength and DOTS, training rhythm, personal bests and muscle groups."
            },
            {
                "id": "user-guide-body-nutrition-statistics",
                "title": "Compare weight and nutrition in Any-Chart",
                "slug": "body-nutrition-statistics",
                "src_file": SRC_DOC_DIR / "user_guide" / "body_nutrition_statistics.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "body-nutrition-statistics",
                "url": "/docs/user-guide/body-nutrition-statistics/",
                "desc": "Choose metrics, adjust the day offset and read comparisons in Any-Chart."
            },
            {
                "id": "user-guide-health-data",
                "title": "Connect health data",
                "slug": "health-data",
                "src_file": SRC_DOC_DIR / "user_guide" / "health_data.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "health-data",
                "url": "/docs/user-guide/health-data/",
                "desc": "Enable and sync steps, sleep, pulse, and body measurements from platform health services."
            },
            {
                "id": "user-guide-widgets",
                "title": "Use Train Libre widgets and quick actions",
                "slug": "widgets",
                "src_file": SRC_DOC_DIR / "user_guide" / "widgets.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "widgets",
                "url": "/docs/user-guide/widgets/",
                "desc": "Add Home Screen widgets and Android Quick Settings shortcuts."
            },
            {
                "id": "user-guide-live-activities",
                "title": "Live Activities and workout updates",
                "slug": "live-activities",
                "src_file": SRC_DOC_DIR / "user_guide" / "live_activities.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "live-activities",
                "url": "/docs/user-guide/live-activities/",
                "desc": "Use workout Live Activities on iPhone and ongoing workout updates on Android."
            },
            {
                "id": "user-guide-notifications",
                "title": "Manage notifications and reminders",
                "slug": "notifications",
                "src_file": SRC_DOC_DIR / "user_guide" / "notifications.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "notifications",
                "url": "/docs/user-guide/notifications/",
                "desc": "Choose local reminders and manage notification access and behavior."
            },
            {
                "id": "user-guide-importing",
                "title": "Import workout history and other data",
                "slug": "importing-data",
                "src_file": SRC_DOC_DIR / "user_guide" / "importing_data.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "importing-data",
                "url": "/docs/user-guide/importing-data/",
                "desc": "Import workout history, restore backups, share saved items, and read health data."
            },
            {
                "id": "user-guide-csv",
                "title": "Prepare a compatible workout CSV",
                "slug": "prepare-csv-files",
                "src_file": SRC_DOC_DIR / "user_guide" / "prepare_csv_files.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "prepare-csv-files",
                "url": "/docs/user-guide/prepare-csv-files/",
                "desc": "Prepare workout CSV columns, units, date formats, and values for import."
            },
            {
                "id": "user-guide-exporting",
                "title": "Exporting and backing up data",
                "slug": "exporting-and-backing-up",
                "src_file": SRC_DOC_DIR / "user_guide" / "exporting_and_backing_up.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "exporting-and-backing-up",
                "url": "/docs/user-guide/exporting-and-backing-up/",
                "desc": "Create full backups, export selected records, and use automatic or health-store backups."
            },
            {
                "id": "user-guide-sharing-ai",
                "title": "Share Train Libre data with an AI assistant",
                "slug": "sharing-and-ai",
                "src_file": SRC_DOC_DIR / "user_guide" / "sharing_and_ai.md",
                "out_dir": OUTPUT_DOCS_DIR / "user-guide" / "sharing-and-ai",
                "url": "/docs/user-guide/sharing-and-ai/",
                "desc": "Share selected workouts, statistics, or exports with another app or an AI assistant, and import supported items."
            }
        ]
    },
    {
        "category": "Developer & Architecture",
        "items": [
            {
                "id": "dev-overview",
                "title": "Developer Documentation",
                "slug": "overview",
                "src_file": SRC_DOC_DIR / "developer" / "overview.md",
                "out_dir": OUTPUT_DOCS_DIR / "developer" / "overview",
                "url": "/docs/developer/overview/",
                "desc": "Repository map, contributor checks, and links to implementation guides."
            },
            {
                "id": "dev-arch",
                "title": "System Architecture & Database Lifecycle",
                "slug": "architecture",
                "src_file": SRC_DOC_DIR / "developer" / "architecture.md",
                "out_dir": OUTPUT_DOCS_DIR / "developer" / "architecture",
                "url": "/docs/developer/architecture/",
                "desc": "Startup wiring, database ownership, migrations, repair, and backup boundaries."
            },
            {
                "id": "dev-flow",
                "title": "Data Flow & State Lifecycle",
                "slug": "data-flow-and-state",
                "src_file": SRC_DOC_DIR / "developer" / "data_flow_and_state.md",
                "out_dir": OUTPUT_DOCS_DIR / "developer" / "data-flow-and-state",
                "url": "/docs/developer/data-flow-and-state/",
                "desc": "Repository reads and commands, subscription ownership, and async UI state."
            },
            {
                "id": "dev-l10n",
                "title": "Localization Architecture",
                "slug": "localization-architecture",
                "src_file": SRC_DOC_DIR / "developer" / "localization_architecture.md",
                "out_dir": OUTPUT_DOCS_DIR / "developer" / "localization-architecture",
                "url": "/docs/developer/localization-architecture/",
                "desc": "Flutter ARB strings and separate food/exercise catalog localization systems."
            },
            {
                "id": "dev-widgets",
                "title": "Home Screen Widgets",
                "slug": "ios-home-screen-widgets",
                "src_file": SRC_DOC_DIR / "developer" / "ios_home_screen_widgets.md",
                "out_dir": OUTPUT_DOCS_DIR / "developer" / "ios-home-screen-widgets",
                "url": "/docs/developer/ios-home-screen-widgets/",
                "desc": "Shared Dart snapshot format, native bridges, storage, refresh, and deep links."
            },
            {
                "id": "dev-food-search",
                "title": "Food Search: Data Flow & Ranking",
                "slug": "food-search",
                "src_file": SRC_DOC_DIR / "developer" / "food_search.md",
                "out_dir": OUTPUT_DOCS_DIR / "developer" / "food-search",
                "url": "/docs/developer/food-search/",
                "desc": "Catalog indexing, query normalization, matching, aliases, and result ranking."
            }
        ]
    }
]

# Map markdown relative filenames to target item descriptors
TARGET_MAP = {}
for cat in DOCS_STRUCTURE:
    for itm in cat["items"]:
        # Map relative source path
        rel_src = str(itm["src_file"].relative_to(SRC_DOC_DIR))
        TARGET_MAP[rel_src] = itm
        TARGET_MAP[f"../{rel_src}"] = itm
        TARGET_MAP[itm["src_file"].name] = itm


def slugify(text: str) -> str:
    """Generate a clean URL/anchor slug from a heading text."""
    text = re.sub(r'\[([^\]]+)\]\([^\)]+\)', r'\1', text)
    text = re.sub(r'[*_`$~]', '', text)
    text = re.sub(r'\\[\(\)\[\]]', '', text)
    text = text.lower().strip()
    text = re.sub(r'[^a-z0-9\s-]', '', text)
    text = re.sub(r'[\s_]+', '-', text)
    text = re.sub(r'-+', '-', text)
    return text.strip('-') or 'section'


class MarkdownParser:
    """Robust Markdown to HTML parser with KaTeX, table, and TOC support."""

    def __init__(self, current_out_dir: Path):
        self.current_out_dir = current_out_dir
        self.toc = []
        self.title = ""
        self.first_h1_found = False
        self.raw_text = {}

    def parse(self, text: str) -> str:
        placeholders = {}
        self.raw_text = {}
        counter = 0

        # 1. Protect fenced code blocks ``` ... ```
        def code_repl(match):
            nonlocal counter
            lang = (match.group(1) or "").strip().lower()
            code_content = match.group(2)
            escaped_code = html.escape(code_content.strip("\n"))

            if lang == "mermaid":
                key = f"@@TL_MERMAID_{counter}@@"
                counter += 1
                html_block = (
                    f'<div class="mermaid-container">'
                    f'<pre class="mermaid" data-mermaid="{escaped_code}">{escaped_code}</pre>'
                    f'</div>'
                )
                placeholders[key] = html_block
                return f"\n\n{key}\n\n"

            key = f"@@TL_CODE_{counter}@@"
            counter += 1
            code_class = f' class="language-{lang}"' if lang else ""
            html_block = (
                f'<div class="code-block-wrapper">'
                f'<div class="code-block-header"><span class="code-lang">{html.escape(lang or "text")}</span>'
                f'<button class="copy-btn">Copy</button>'
                f'</div>'
                f'<pre><code{code_class}>{escaped_code}</code></pre></div>'
            )
            placeholders[key] = html_block
            return f"\n\n{key}\n\n"

        text = re.sub(r'```([a-zA-Z0-9_-]*)\n(.*?)```', code_repl, text, flags=re.DOTALL)

        # 2. Protect display math blocks $$ ... $$
        def math_block_repl(match):
            nonlocal counter
            key = f"@@TL_MATHB_{counter}@@"
            counter += 1
            math_content = match.group(1).strip()
            html_block = f'<div class="math-block">$${math_content}$$</div>'
            placeholders[key] = html_block
            return f"\n\n{key}\n\n"

        text = re.sub(r'\$\$(.*?)\$\$', math_block_repl, text, flags=re.DOTALL)

        # 3. Protect inline math $ ... $
        def math_inline_repl(match):
            nonlocal counter
            key = f"@@TL_MATHI_{counter}@@"
            counter += 1
            math_content = match.group(1).strip()
            placeholders[key] = f'<span class="math-inline">${math_content}$</span>'
            self.raw_text[key] = math_content
            return key

        text = re.sub(r'(?<!\$)\$(?!\$)(.*?)(?<!\$)\$(?!\$)', math_inline_repl, text)

        # 4. Protect inline code ` ... `
        def code_inline_repl(match):
            nonlocal counter
            key = f"@@TL_CODEI_{counter}@@"
            counter += 1
            code_raw = match.group(1)
            code_str = html.escape(code_raw)
            placeholders[key] = f'<code>{code_str}</code>'
            self.raw_text[key] = code_raw
            return key

        text = re.sub(r'`([^`]+)`', code_inline_repl, text)

        # Split into blocks by blank lines
        raw_blocks = text.split("\n\n")
        parsed_blocks = []

        i = 0
        while i < len(raw_blocks):
            block = raw_blocks[i].strip()
            if not block:
                i += 1
                continue

            if block in placeholders:
                parsed_blocks.append(placeholders[block])
                i += 1
                continue

            # Heading detection - single line only!
            if block.startswith("#"):
                lines = block.split("\n")
                first_line = lines[0].strip()
                h_match = re.match(r'^(#{1,6})\s+(.*)$', first_line)
                if h_match:
                    level = len(h_match.group(1))
                    h_text = h_match.group(2).strip()
                    h_html = self._parse_heading(level, h_text)
                    parsed_blocks.append(h_html)
                    rest = "\n".join(lines[1:]).strip()
                    if rest:
                        raw_blocks.insert(i + 1, rest)
                    i += 1
                    continue

            lines = [l.strip() for l in block.split("\n") if l.strip()]
            if len(lines) >= 2 and "|" in lines[0] and re.match(r'^[\|\s:-]+$', lines[1]):
                table_html = self._parse_table(lines)
                parsed_blocks.append(table_html)
                i += 1
                continue

            if block.startswith(">"):
                quote_html = self._parse_blockquote(block)
                parsed_blocks.append(quote_html)
                i += 1
                continue

            if re.match(r'^(?:---|\*\*\*|___)$', block):
                parsed_blocks.append('<hr class="divider">')
                i += 1
                continue

            if re.match(r'^(\*|-|\d+\.)\s+', lines[0]):
                list_html = self._parse_list(block)
                parsed_blocks.append(list_html)
                i += 1
                continue

            p_html = self._parse_paragraph(block)
            parsed_blocks.append(p_html)
            i += 1

        result = "\n".join(parsed_blocks)

        for k, v in placeholders.items():
            result = result.replace(k, v)

        return result

    def _parse_heading(self, level: int, text: str) -> str:
        clean_text = re.sub(r'\s+', ' ', text).strip()
        
        # Clean text for TOC & slug by resolving raw tokens
        plain_title = clean_text
        for k, v in self.raw_text.items():
            plain_title = plain_title.replace(k, v)
        clean_title = re.sub(r'[*_`$~]', '', plain_title)

        if level == 1 and not self.first_h1_found:
            self.first_h1_found = True
            self.title = clean_title
            return f'<h1 class="doc-title">{self._parse_inline(clean_text)}</h1>'

        slug = slugify(clean_title)

        extra_anchor = ""
        is_evidence = any(w in clean_title.lower() for w in ["evidence", "scientific references", "references & sources"])
        if is_evidence:
            extra_anchor = '<a id="evidence" class="anchor-target"></a>'

        if level in (2, 3):
            self.toc.append((level, slug, clean_title))

        rendered_text = self._parse_inline(clean_text)
        # Anchor is placed AFTER text so it never prefixes heading if CSS is missing
        return f'<h{level} id="{slug}" class="doc-h{level}">{extra_anchor}{rendered_text}<a href="#{slug}" class="header-anchor" aria-label="Link to section">#</a></h{level}>'

    def _parse_blockquote(self, block: str) -> str:
        cleaned_lines = []
        for line in block.split("\n"):
            line = line.strip()
            if line.startswith(">"):
                line = line[1:].strip()
            cleaned_lines.append(line)

        content = " ".join(cleaned_lines)

        alert_match = re.match(r'^\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]\s*(.*)$', content, flags=re.IGNORECASE)
        if alert_match:
            alert_type = alert_match.group(1).lower()
            inner_text = alert_match.group(2)
            title = alert_match.group(1).capitalize()
            return (
                f'<div class="callout callout-{alert_type}">'
                f'<div class="callout-title"><span class="callout-badge">{title}</span></div>'
                f'<div class="callout-body">{self._parse_inline(inner_text)}</div>'
                f'</div>'
            )

        if "disclaimer" in content.lower():
            return (
                f'<div class="callout callout-warning">'
                f'<div class="callout-title"><span class="callout-badge">Disclaimer</span></div>'
                f'<div class="callout-body">{self._parse_inline(content)}</div>'
                f'</div>'
            )

        return f'<blockquote><p>{self._parse_inline(content)}</p></blockquote>'

    def _parse_table(self, lines: list) -> str:
        header_line = lines[0].strip("|").split("|")
        headers = [h.strip() for h in header_line]
        
        align_line = lines[1].strip("|").split("|")
        alignments = []
        for a in align_line:
            a = a.strip()
            if a.startswith(":") and a.endswith(":"):
                alignments.append(' style="text-align:center"')
            elif a.endswith(":"):
                alignments.append(' style="text-align:right"')
            elif a.startswith(":"):
                alignments.append(' style="text-align:left"')
            else:
                alignments.append('')

        rows = []
        for l in lines[2:]:
            cols = [c.strip() for c in l.strip("|").split("|")]
            rows.append(cols)

        out = ['<div class="table-responsive"><table class="doc-table"><thead><tr>']
        for idx, h in enumerate(headers):
            style = alignments[idx] if idx < len(alignments) else ''
            out.append(f'<th{style}>{self._parse_inline(h)}</th>')
        out.append('</tr></thead><tbody>')

        for row in rows:
            out.append('<tr>')
            for idx, c in enumerate(row):
                style = alignments[idx] if idx < len(alignments) else ''
                out.append(f'<td{style}>{self._parse_inline(c)}</td>')
            out.append('</tr>')

        out.append('</tbody></table></div>')
        return "".join(out)

    def _parse_list(self, block: str) -> str:
        lines = block.split("\n")
        is_ordered = bool(re.match(r'^\d+\.', lines[0].strip()))
        tag = "ol" if is_ordered else "ul"

        items = []
        current_item = None
        for line in lines:
            line_str = line.strip()
            if not line_str:
                continue

            if re.match(r'^(\*|-|\d+\.)\s+', line_str):
                if current_item is not None:
                    items.append(f'<li>{self._parse_inline(current_item)}</li>')
                current_item = re.sub(r'^(\*|-|\d+\.)\s+', '', line_str)
            elif current_item is not None:
                # Markdown permits an indented continuation line in a list
                # item. Keep it with the preceding item instead of emitting a
                # misleading separate bullet in the public documentation.
                current_item = f'{current_item} {line_str}'

        if current_item is not None:
            items.append(f'<li>{self._parse_inline(current_item)}</li>')

        return f'<{tag} class="doc-list">\n' + "\n".join(items) + f'\n</{tag}>'

    def _parse_paragraph(self, block: str) -> str:
        text = " ".join(line.strip() for line in block.split("\n") if line.strip())
        return f'<p>{self._parse_inline(text)}</p>'

    def _parse_inline(self, text: str) -> str:
        # Step 1: Strikethrough
        text = re.sub(r'~~(.*?)~~', r'<del>\1</del>', text)

        # Step 2: Bold
        text = re.sub(r'\*\*(.*?)\*\*', r'<strong>\1</strong>', text)
        text = re.sub(r'(?<!\w)__(.*?)(?<!\s)__(?!\w)', r'<strong>\1</strong>', text)

        # Step 3: Italic
        text = re.sub(r'(?<!\*)\*(?!\*)(.*?)(?<!\*)\*(?!\*)', r'<em>\1</em>', text)
        text = re.sub(r'(?<!\w)_(?!\s)(.*?)(?<!\s)_(?!\w)', r'<em>\1</em>', text)

        # Step 4: Links
        def link_repl(match):
            link_text = match.group(1)
            target = match.group(2).strip()

            clean_target = target.split("#")[0]
            anchor = ("#" + target.split("#")[1]) if "#" in target else ""

            # Check if link points to repository files (lib, script, TELEMETRY)
            clean_norm = clean_target.lstrip("./").lstrip("../")
            if clean_norm.startswith("lib/") or clean_norm.startswith("script/") or clean_norm.endswith(".js") or clean_norm.endswith(".dart") or clean_norm.endswith(".py") or "telemetry" in clean_norm.lower():
                gh_url = f"https://github.com/rfivesix/train-libre/blob/main/{clean_norm}"
                return f'<a href="{gh_url}" target="_blank" rel="noopener noreferrer">{link_text} <span class="ext-icon">↗</span></a>'

            if clean_target in TARGET_MAP:
                target_out = TARGET_MAP[clean_target]["out_dir"] / "index.html"
                rel_url = os.path.relpath(target_out, self.current_out_dir)
                return f'<a href="{rel_url}{anchor}">{link_text}</a>'
            elif clean_target.endswith(".md"):
                # Fallback relative resolution
                base_name = clean_target.replace("../", "").replace(".md", "").replace("_", "-")
                return f'<a href="{base_name}/{anchor}">{link_text}</a>'
            elif target.startswith("http://") or target.startswith("https://"):
                return f'<a href="{target}" target="_blank" rel="noopener noreferrer">{link_text} <span class="ext-icon">↗</span></a>'
            else:
                return f'<a href="{target}">{link_text}</a>'

        # Markdown link destinations may contain a balanced parenthesis, as is
        # common in DOI URLs such as `S0140-6736(11)60812-X`. A plain
        # `[^)]` matcher would truncate those links at the first parenthesis.
        text = re.sub(
            r'\[([^\]]+)\]\(((?:[^()]|\([^()]*\))*)\)',
            link_repl,
            text,
        )

        return text


def build_page_html(
    title: str,
    description: str,
    content_html: str,
    toc: list,
    current_item: dict,
    prev_item: dict = None,
    next_item: dict = None
) -> str:
    """Wrap content in full responsive Train Libre documentation HTML template with RELATIVE asset paths."""

    current_out_dir = current_item["out_dir"]

    # Calculate exact relative paths to key directories
    rel_to_docs = os.path.relpath(DOCS_DIR, current_out_dir)
    rel_to_suite = os.path.relpath(OUTPUT_DOCS_DIR, current_out_dir)

    style_href = f"{rel_to_docs}/style.css?v=20261103-comparison"
    docs_css_href = f"{rel_to_suite}/docs.css"
    docs_js_href = f"{rel_to_suite}/docs.js"
    theme_js_href = f"{rel_to_docs}/theme.js"
    katex_css_href = f"{rel_to_docs}/katex.min.css"
    favicon_href = f"{rel_to_docs}/favicon.png?v=2"
    apple_icon_href = f"{rel_to_docs}/assets/apple-touch-icon.png"

    home_href = f"{rel_to_docs}/index.html"
    docs_root_href = f"{rel_to_suite}/index.html"

    # Generate sidebar HTML with exact relative links
    sidebar_sections = []
    for cat in DOCS_STRUCTURE:
        cat_name = cat["category"]
        links = []
        for itm in cat["items"]:
            is_active = (itm["id"] == current_item["id"])
            active_cls = ' class="sidebar-link active" aria-current="page"' if is_active else ' class="sidebar-link"'
            rel_link = os.path.relpath(itm["out_dir"] / "index.html", current_out_dir)
            links.append(f'<li><a href="{rel_link}"{active_cls}>{html.escape(itm["title"])}</a></li>')
        
        sidebar_sections.append(
            f'<div class="sidebar-group">'
            f'<div class="sidebar-group-title">{html.escape(cat_name)}</div>'
            f'<ul class="sidebar-nav-list">\n' + "\n".join(links) + f'\n</ul></div>'
        )

    sidebar_html = "\n".join(sidebar_sections)

    # Generate TOC HTML
    toc_links = []
    for level, slug, h_title in toc:
        indent_cls = f"toc-item-l{level}"
        toc_links.append(f'<li class="toc-item {indent_cls}"><a href="#{slug}">{html.escape(h_title)}</a></li>')

    toc_html = ""
    if toc_links:
        toc_html = (
            f'<aside class="docs-toc" aria-label="Table of contents">'
            f'<div class="toc-sticky-box">'
            f'<div class="toc-heading">On this page</div>'
            f'<ul class="toc-list">\n' + "\n".join(toc_links) + f'\n</ul>'
            f'</div></aside>'
        )

    # Breadcrumb
    breadcrumb_parts = [
        f'<a href="{home_href}">Home</a>',
        f'<a href="{docs_root_href}">Docs</a>'
    ]
    if "/features/" in current_item["url"]:
        breadcrumb_parts.append('<span>Features &amp; Heuristics</span>')
    elif "/developer/" in current_item["url"]:
        breadcrumb_parts.append('<span>Developer</span>')
    breadcrumb_html = ' <span class="bc-sep">/</span> '.join(breadcrumb_parts)

    # Prev / Next pagination
    pager_html = []
    if prev_item or next_item:
        pager_html.append('<nav class="docs-pager" aria-label="Documentation navigation">')
        if prev_item:
            prev_rel = os.path.relpath(prev_item["out_dir"] / "index.html", current_out_dir)
            pager_html.append(
                f'<a href="{prev_rel}" class="pager-card pager-prev">'
                f'<span class="pager-label">← Previous</span>'
                f'<span class="pager-title">{html.escape(prev_item["title"])}</span>'
                f'</a>'
            )
        else:
            pager_html.append('<div></div>')

        if next_item:
            next_rel = os.path.relpath(next_item["out_dir"] / "index.html", current_out_dir)
            pager_html.append(
                f'<a href="{next_rel}" class="pager-card pager-next">'
                f'<span class="pager-label">Next →</span>'
                f'<span class="pager-title">{html.escape(next_item["title"])}</span>'
                f'</a>'
            )
        pager_html.append('</nav>')

    pager_markup = "\n".join(pager_html)

    return f"""<!doctype html>
<html lang="en" data-theme="dark">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
  <meta http-equiv="Content-Security-Policy" content="default-src 'self'; script-src 'self' https://cdn.jsdelivr.net; style-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net; font-src 'self' data: https://cdn.jsdelivr.net; img-src 'self' data: https:; connect-src 'self'; base-uri 'self'; form-action 'self'; object-src 'none'; upgrade-insecure-requests;">
  <meta http-equiv="X-Content-Type-Options" content="nosniff">
  <meta name="referrer" content="strict-origin-when-cross-origin">
  <meta name="description" content="{html.escape(description)}">
  <title>{html.escape(title)} | Train Libre Documentation</title>
  <link rel="canonical" href="https://trainlibre.com{current_item['url']}">

  <link rel="icon" type="image/png" sizes="32x32" href="{favicon_href}">
  <link rel="apple-touch-icon" sizes="180x180" href="{apple_icon_href}">

  <!-- Open Graph -->
  <meta property="og:site_name" content="Train Libre Documentation">
  <meta property="og:title" content="{html.escape(title)} | Train Libre">
  <meta property="og:description" content="{html.escape(description)}">
  <meta property="og:url" content="https://trainlibre.com{current_item['url']}">
  <meta property="og:type" content="article">
  <meta property="og:image" content="https://trainlibre.com/assets/og-image.png">

  <!-- KaTeX CSS (CDN primary with local fallback) -->
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.8/dist/katex.min.css">
  <link rel="stylesheet" href="{katex_css_href}">

  <!-- Train Libre Design System & Dedicated Docs Styles -->
  <link rel="stylesheet" href="{style_href}">
  <link rel="stylesheet" href="{docs_css_href}">

  <!-- Theme Script (Synchronous in head to prevent theme flash) -->
  <script src="{theme_js_href}"></script>

  <!-- KaTeX Auto-render Script -->
  <script src="https://cdn.jsdelivr.net/npm/katex@0.16.8/dist/katex.min.js" defer></script>
  <script src="https://cdn.jsdelivr.net/npm/katex@0.16.8/dist/contrib/auto-render.min.js" defer></script>

  <!-- Mermaid.js for Architecture Diagrams -->
  <script src="https://cdn.jsdelivr.net/npm/mermaid@10/dist/mermaid.min.js" defer></script>

  <!-- Dedicated Docs Client Interactions -->
  <script src="{docs_js_href}" defer></script>
</head>
<body class="docs-body">
  <div class="page">
    <!-- Header -->
    <header class="docs-header">
      <nav class="docs-nav" aria-label="Documentation navigation">
        <a class="brand" href="{home_href}" aria-label="Train Libre Home">
          <span class="brand-mark" aria-hidden="true">
            <svg viewBox="0 0 270.933 270.933" role="img">
              <path fill="#ddff00"
                d="M47.621 39.688c-4.385 0-7.939 3.554-7.939 7.939v116.172c0 37.238 30.188 67.472 67.426 67.459l13.482-.006c.15.003.3.005.451.005h89.722c11.367 0 20.518-9.154 20.518-20.525s-9.151-20.525-20.518-20.525h-42.739a7.937 7.937 0 0 1-7.937-7.937v-25.174a7.937 7.937 0 0 1 7.937-7.937l41.159-.001c12.244 0 22.101-9.154 22.1-20.525-.001-11.371-9.859-20.525-22.103-20.525l-41.156.001a7.937 7.937 0 0 1-7.937-7.937V47.627c0-4.385-3.555-7.939-7.939-7.939z" />
            </svg>
          </span>
          <span class="brand-name">Train Libre</span>
          <span class="docs-badge">Docs</span>
        </a>

        <div class="nav-links">
          <a href="{home_href}" class="nav-link">Website</a>
          <a class="nav-priority" href="https://github.com/rfivesix/train-libre" target="_blank" rel="noreferrer">GitHub</a>
        </div>

        <div class="nav-controls">
          <button id="theme-toggle" class="control-btn" aria-label="Toggle Theme">
            <svg class="sun-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <circle cx="12" cy="12" r="5"></circle>
              <line x1="12" y1="1" x2="12" y2="3"></line>
              <line x1="12" y1="21" x2="12" y2="23"></line>
              <line x1="4.22" y1="4.22" x2="5.64" y2="5.64"></line>
              <line x1="18.36" y1="18.36" x2="19.78" y2="19.78"></line>
              <line x1="1" y1="12" x2="3" y2="12"></line>
              <line x1="21" y1="12" x2="23" y2="12"></line>
              <line x1="4.22" y1="19.78" x2="5.64" y2="18.36"></line>
              <line x1="18.36" y1="5.64" x2="19.78" y2="4.22"></line>
            </svg>
            <svg class="moon-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"></path>
            </svg>
          </button>
          
          <button id="sidebar-toggle" class="control-btn mobile-menu-btn" aria-label="Open sidebar menu" aria-expanded="false">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <line x1="3" y1="12" x2="21" y2="12"></line>
              <line x1="3" y1="6" x2="21" y2="6"></line>
              <line x1="3" y1="18" x2="21" y2="18"></line>
            </svg>
          </button>
        </div>
      </nav>
    </header>

    <!-- Docs Main Layout -->
    <div class="docs-container">
      <!-- Left Sidebar -->
      <aside id="docs-sidebar" class="docs-sidebar" aria-label="Documentation sidebar">
        <div class="sidebar-header-search">
          <input type="text" id="sidebar-filter" placeholder="Filter topics..." aria-label="Filter topics in documentation">
        </div>
        <div class="sidebar-scroll-area">
          {sidebar_html}
        </div>
      </aside>

      <!-- Center Article Content -->
      <main class="docs-main" id="main-content">
        <div class="docs-breadcrumb" aria-label="Breadcrumb">
          {breadcrumb_html}
        </div>

        <article class="docs-article">
          {content_html}
        </article>

        {pager_markup}
      </main>

      <!-- Right Table of Contents -->
      {toc_html}
    </div>

    <!-- Footer (100% harmonized with main website footer) -->
    <footer class="site-footer">
      <div>
        <a class="brand" href="{home_href}" aria-label="Train Libre home">
          <span class="brand-mark" aria-hidden="true">
            <svg viewBox="0 0 270.933 270.933" role="img">
              <path fill="#ddff00"
                d="M47.621 39.688c-4.385 0-7.939 3.554-7.939 7.939v116.172c0 37.238 30.188 67.472 67.426 67.459l13.482-.006c.15.003.3.005.451.005h89.722c11.367 0 20.518-9.154 20.518-20.525s-9.151-20.525-20.518-20.525h-42.739a7.937 7.937 0 0 1-7.937-7.937v-25.174a7.937 7.937 0 0 1 7.937-7.937l41.159-.001c12.244 0 22.101-9.154 22.1-20.525-.001-11.371-9.859-20.525-22.103-20.525l-41.156.001a7.937 7.937 0 0 1-7.937-7.937V47.627c0-4.385-3.555-7.939-7.939-7.939z" />
            </svg>
          </span>
          <span>Train Libre</span>
        </a>
        <p class="fine-print">Fitness, nutrition, recovery, and pulse features are non-clinical heuristics for healthy individuals tracking performance, not medical advice. They do not apply to medical conditions (such as eating or sleep disorders).</p>
      </div>
      <div class="footer-links">
        <a href="{docs_root_href}">Documentation</a>
        <a href="{rel_to_docs}/privacy.html">Privacy Policy</a>
        <a href="{rel_to_docs}/terms.html">Terms of Service</a>
        <a href="{rel_to_docs}/impressum.html">Imprint</a>
        <a href="{rel_to_docs}/support.html">Support</a>
        <a href="https://github.com/rfivesix/train-libre" data-link="github" target="_blank" rel="noreferrer">GitHub</a>
      </div>
    </footer>
  </div>
</body>
</html>
"""


def build_redirect_stub(rel_target: str, canonical_url: str, title: str) -> str:
    """Creates a lightweight redirect HTML page with relative target."""
    return f"""<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
  <meta http-equiv="Content-Security-Policy" content="default-src 'self'; style-src 'self' 'unsafe-inline'; base-uri 'self'; form-action 'self'; object-src 'none'; upgrade-insecure-requests;">
  <meta http-equiv="X-Content-Type-Options" content="nosniff">
  <meta name="referrer" content="strict-origin-when-cross-origin">
  <meta name="description" content="Redirecting to {html.escape(title)} documentation.">
  <meta name="robots" content="noindex, follow">
  <title>Redirecting to {html.escape(title)} — Train Libre Documentation</title>
  <meta http-equiv="refresh" content="0; url={rel_target}">
  <link rel="canonical" href="{canonical_url}">
</head>
<body style="background:#070807;color:#f4f6f4;font-family:-apple-system,BlinkMacSystemFont,sans-serif;padding:60px 20px;text-align:center;">
  <p style="font-size:1.1rem;">Redirecting to <a href="{rel_target}" style="color:#ddff00;text-decoration:underline;">{html.escape(title)} Documentation</a>...</p>
</body>
</html>
"""


def write_sitemap(all_items: list[dict]) -> None:
    """Publish only canonical, indexable pages; redirects are intentionally excluded."""
    canonical_paths = [
        "/",
        "/about.html",
        "/privacy.html",
        *[f"/privacy-{language}.html" for language in ("de", "fr", "it", "ja")],
        "/terms.html",
        *[f"/terms-{language}.html" for language in ("de", "fr", "it", "ja")],
        "/support.html",
        "/impressum.html",
    ] + [item["url"] for item in all_items]
    entries = "\n".join(
        f"  <url><loc>https://trainlibre.com{xml_escape(path)}</loc></url>"
        for path in canonical_paths
    )
    sitemap = f'''<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
{entries}
</urlset>
'''
    (DOCS_DIR / "sitemap.xml").write_text(sitemap, encoding="utf-8")
    print(f"🗺️  Generated sitemap with {len(canonical_paths)} canonical pages")


def main():
    print("🚀 Starting Train Libre Documentation Build...")

    all_items = []
    for cat in DOCS_STRUCTURE:
        for itm in cat["items"]:
            all_items.append(itm)

    for idx, item in enumerate(all_items):
        src_file = item["src_file"]
        out_dir = item["out_dir"]
        out_dir.mkdir(parents=True, exist_ok=True)
        out_file = out_dir / "index.html"

        if not src_file.exists():
            print(f"⚠️  Warning: Source file not found: {src_file}")
            continue

        raw_md = src_file.read_text(encoding="utf-8")
        parser = MarkdownParser(current_out_dir=out_dir)
        content_html = parser.parse(raw_md)
        if item["id"] == "features-app-comparison":
            token = "<p>[APP_COMPARISON_MATRIX]</p>"
            if content_html.count(token) != 1:
                raise ValueError("App comparison page must contain exactly one matrix placeholder")
            matrix = render_comparison_matrix(read_comparison_data(), include_sources=True, standalone=True)
            content_html = content_html.replace(token, matrix)

        prev_item = all_items[idx - 1] if idx > 0 else None
        next_item = all_items[idx + 1] if idx < len(all_items) - 1 else None

        page_html = build_page_html(
            title=parser.title or item["title"],
            description=item["desc"],
            content_html=content_html,
            toc=parser.toc,
            current_item=item,
            prev_item=prev_item,
            next_item=next_item
        )

        out_file.write_text(page_html, encoding="utf-8")
        print(f"✅ Generated: {item['url']} -> {out_file.relative_to(REPO_ROOT)}")

    redirects = [
        ("sleep-score", OUTPUT_DOCS_DIR / "features" / "sleep-scoring-engine", "/docs/features/sleep-scoring-engine/", "Sleep Health Score"),
        ("recovery", OUTPUT_DOCS_DIR / "features" / "muscle-recovery-model", "/docs/features/muscle-recovery-model/", "Muscle Recovery"),
        ("intelligent-workouts", OUTPUT_DOCS_DIR / "features" / "intelligent-workouts", "/docs/features/intelligent-workouts/", "Intelligent Workouts"),
        ("adaptive-nutrition", OUTPUT_DOCS_DIR / "features" / "bayesian-tdee-estimator", "/docs/features/bayesian-tdee-estimator/", "Adaptive Nutrition"),
        ("ai-nutrition", OUTPUT_DOCS_DIR / "features" / "meal-capture-pipeline", "/docs/features/meal-capture-pipeline/", "AI Nutrition"),
    ]

    for legacy_folder, target_dir, target_canonical, title in redirects:
        folder_path = DOCS_DIR / legacy_folder
        folder_path.mkdir(parents=True, exist_ok=True)
        stub_file = folder_path / "index.html"
        rel_target = os.path.relpath(target_dir, folder_path) + "/"
        canonical_url = f"https://trainlibre.com{target_canonical}"
        stub_html = build_redirect_stub(rel_target, canonical_url, title)
        stub_file.write_text(stub_html, encoding="utf-8")
        print(f"🔄 Created redirect: /{legacy_folder}/ -> {rel_target}")

    section_redirects = [
        ("features", OUTPUT_DOCS_DIR / "features" / "overview", "/docs/features/overview/", "Feature Documentation"),
        ("developer", OUTPUT_DOCS_DIR / "developer" / "overview", "/docs/developer/overview/", "Developer Documentation"),
    ]
    for section, target_dir, target_canonical, title in section_redirects:
        folder_path = OUTPUT_DOCS_DIR / section
        folder_path.mkdir(parents=True, exist_ok=True)
        stub_file = folder_path / "index.html"
        rel_target = os.path.relpath(target_dir, folder_path) + "/"
        stub_file.write_text(
            build_redirect_stub(rel_target, f"https://trainlibre.com{target_canonical}", title),
            encoding="utf-8",
        )
        print(f"🔄 Created redirect: /docs/{section}/ -> {rel_target}")

    write_sitemap(all_items)

    print("✨ Train Libre Documentation Build Completed Successfully!")


if __name__ == "__main__":
    main()
