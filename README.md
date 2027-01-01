# AAFIYA (عَافِيَة) — Modest Islamic-Friendly Fitness & Wellness App

AAFIYA (عَافِيَة) is a complete, production-ready Flutter Android health, fitness, nutrition, sleep, and lifestyle application built with a soft periwinkle-blue (`#92A3FD` → `#9DCEFF`) and lavender (`#C58BF2` → `#EEA4CE`) visual system, **100% modest Islamic-friendly vector illustrations**, full **English & Arabic (RTL/LTR)** live localization, **Light & Dark Mode**, local **SQLite** persistence, and a backend-ready API architecture.

## Features Implemented
- **Brand Identity & Splash Screen**: Custom AAFIYA crescent-pulse logo, generated Android launcher icons (`mdpi`–`xxxhdpi`), gradient Welcome/Splash screen with quick EN/AR toggle.
- **Onboarding (4 Slides)**: Track Your Goal, Get Active & Energized, Eat Well & Balanced, Improve Sleep Quality — featuring curved wave gradient headers, circular progress Next FAB, and modest vector illustrations.
- **Authentication & Profile Setup**: Register, Login (salted SHA-256 local hashing), Complete Profile (gender, DOB, weight, height), Choose Goal carousel (`Improve Shape`, `Lean & Tone`, `Lose Weight`), Welcome Back screen, plus one-tap Demo Account (`amina@aafiya.app` / `123456`).
- **Home Dashboard**: Greeting header, notification badge, BMI gradient hero card, Today Target banner, Heart Rate curved line chart, interactive Water Intake tracker (`+250 ml`), Sleep summary card, Calories circular progress ring, Workout Progress chart, Latest Workouts list.
- **Activity Tracker**: Weekly steps bar chart (`fl_chart`), manual step logging & water intake controls, transparent sensor fallback notice (no fabricated readings).
- **Workout Suite**: Gradient hero Workout Tracker, Upcoming Workout reminder toggles, Fullbody / Lowerbody / AB & Core programs, Workout Detail with equipment chips & favorites, Exercise Library (search & category filters), Exercise Detail (target muscles, step-by-step instructions, custom reps), Interactive Workout Timer Player (play/pause, skip, logs calories & notifications to SQLite), Workout Schedule calendar & add/complete/delete flows.
- **Nutrition & Halal Meal Planner**: Daily nutrition line chart, Today Meals summary, category cards (Breakfast, Lunch, Dinner, Snacks), halal healthy recipes with full ingredients & preparation steps, daily macro progress bars (Calories, Protein, Carbs, Fat), custom food logging.
- **Sleep Tracker**: Curved sleep chart, Last Night Sleep crescent-moon gradient card, Ideal Hours insight card, alarm toggles, and sleep logging modal.
- **Progress Tracker & BMI Calculator**: Interactive BMI Calculator with body fat estimate, weight history chart, and body measurements tracker (waist, chest, arms, hips).
- **Profile, Achievements, Favorites & Settings**: Height/Weight/Age stat cards, unlocked/locked achievement badges, joinable challenges, favorites list, reminders, privacy notice, reset demo data, **Dark Mode**, and **live Arabic/English switching** without restart.

## Project Structure
```
lib/
  main.dart
  theme/             # aafiya_colors.dart, aafiya_theme.dart
  localization/      # app_localizations.dart (EN + AR, RTL/LTR)
  models/            # user_profile.dart, workout_model.dart, meal_model.dart, wellness_models.dart
  data/              # sample_data.dart (bilingual workouts, exercises, halal recipes)
  services/          # database_service.dart (SQLite), api_service.dart (cloud-ready)
  providers/         # app_provider.dart (Provider state management)
  widgets/           # common_widgets.dart, progress_ring.dart, bottom_nav_shell.dart
  screens/           # splash, onboarding, auth/, home/, workout/, nutrition/, sleep/, progress/, profile/
assets/
  illustrations/     # 18 modest Islamic-friendly vector SVG illustrations
  icons/             # aafiya_app_icon.png (512x512)
```

## Running the Project
```bash
flutter pub get
flutter run
```

## Building the Android APKs
```bash
flutter build apk --debug
flutter build apk --release
```
Generated APKs:
- Debug: `build/app/outputs/flutter-apk/app-debug.apk`
- Release: `build/app/outputs/flutter-apk/app-release.apk`

## Configuring a Production Backend
By default, AAFIYA runs in local offline mode using `sqflite` and `shared_preferences`. To connect a REST/GraphQL backend (Supabase, Firebase, Node.js, or Django), set `ApiService.instance.baseUrl` in `lib/services/api_service.dart` and wire the remote calls into `DatabaseService` / `AppProvider`.

## Demo Credentials
- **Email:** `amina@aafiya.app`
- **Password:** `123456`
