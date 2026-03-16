# Instagram Feed Clone — Flutter

A pixel-faithful Instagram home feed clone built with Flutter, featuring stories tray, infinite scroll, carousel posts, double-tap to like, pinch-to-zoom, shimmer loading, and save/like interactions.

---

## State Management — Riverpod (`flutter_riverpod`)

This project uses **Riverpod** (`StateNotifierProvider`) for state management.

- `FeedNotifier` manages the full feed lifecycle: initial load, pagination (`loadMore`), pull-to-refresh, `toggleLike`, and `toggleSave`. All UI rebuilds are scoped — only widgets that call `ref.watch(feedProvider)` rebuild on state changes.
- `StoriesNotifier` wraps stories fetch in `AsyncValue`, giving built-in loading/error/data states with zero boilerplate.
- Riverpod was chosen over `setState` / `InheritedWidget` because it keeps business logic out of widgets, makes state testable in isolation, and handles async data (loading shimmer → content → paginated append) cleanly without a `BuildContext`.

---

## Project Structure

```
lib/
├── main.dart                  # App entry, ProviderScope
├── models/
│   └── post_model.dart        # PostModel, StoryModel, UserModel
├── providers/
│   └── feed_provider.dart     # FeedNotifier, StoriesNotifier, providers
├── services/
│   └── post_repository.dart   # Mock data / fetch logic
├── screens/
│   └── home_screen.dart       # Feed screen (ConsumerWidget)
└── widgets/
    ├── post_card.dart          # Full post card with carousel, like, save
    ├── stories_tray.dart       # Horizontal stories row
    ├── instagram_app_bar.dart  # Top app bar
    ├── shimmer_feed.dart       # Skeleton loader
    ├── pinch_zoom_overlay.dart # Pinch-to-zoom gesture wrapper
    └── custom_snackbar.dart    # Snackbar helper
```

---

## How to Run

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) **≥ 3.10**
- Dart **≥ 3.10**
- A connected device / emulator, or a browser for web

### Steps

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/insta.git
cd insta

# 2. Install dependencies
flutter pub get

# 3. Run on your target platform
flutter run                        # default connected device
flutter run -d chrome              # web
flutter run -d android             # Android emulator / device
flutter run -d ios                 # iOS simulator / device (macOS only)
```

### Build a Release APK (Android)

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Build for Web

```bash
flutter build web --release
# Output: build/web/
```

---

## Dependencies

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `cached_network_image` | Efficient image loading & caching |
| `shimmer` | Skeleton loading animation |
| `google_fonts` | Typography |
| `cupertino_icons` | iOS-style icons |
