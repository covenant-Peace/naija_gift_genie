# Naija Gift Genie (Flutter)

A native Flutter recreation of the **Naija Gift Genie** app — an offline, culture-aware
gift recommendation tool tuned for Nigeria (Southwest / Yorùbá focus). The original was a
single-file HTML/JS app running inside a WebView; this version reimplements the same logic
and UI natively in Flutter.

## Features

- **Animated splash screen** (auto-dismiss after ~1.8s, or tap *Skip*).
- **Preferences form**: occasion, relationship, age group, gender, budget, religion,
  culture, region, plus multi-select *Interests* and *Personality* chips.
- **Rule-based recommender** ported 1:1 from the original "Horn-clause style" scoring
  engine — occasion synonyms, culture/region boosts, budget/gender/age fit, interest
  overlap, personality tweaks, and religion safety filtering (e.g. halal). No randomness.
- **Results**: Best Match + Alternative + top-N cards, each with score, budget band,
  delivery type, a "Why this gift?" explanation, plus *Add to Shortlist* and *Share*.
- **Sort** (best match / budget / A–Z), **delivery filter** (digital / physical), and
  result **limit** (6 / 9 / 12 / 18).
- **Save Profile / Reset** and **Save/Copy Recommendation** (share sheet + clipboard).
- **100% offline.** Preferences and shortlist persist on-device via `shared_preferences`.

## Project structure

```
lib/
  main.dart                  App entry + MaterialApp/theme
  theme.dart                 Colors, theme, Pill widget, shadow
  models/gift.dart           Gift + ScoredGift models, budget helpers
  data/gifts.dart            The gift knowledge base (~36 items)
  data/options.dart          Dropdown/chip option lists + enums
  logic/recommender.dart     PrefContext + scoreGift + recommend pipeline
  logic/storage.dart         shared_preferences persistence
  widgets/gift_card.dart     Result card with tag band + "why" expander
  screens/splash_screen.dart Splash
  screens/home_screen.dart   Form + results + actions
```

## Run it (Web)

You need the Flutter SDK installed (https://docs.flutter.dev/get-started/install).

```bash
cd naija_gift_genie
flutter pub get
flutter run -d chrome        # run in a browser during development
```

To build a deployable web bundle (outputs to `build/web/`):

```bash
flutter build web --release
```

Serve `build/web/` from any static host. Because the app is fully offline, no backend is
needed. On web, preferences and shortlist persist via the browser's local storage, and
"Share" uses the Web Share API (with clipboard fallback where unsupported).

> Note: the `android/` folder contains the minimal config needed to build. If Flutter
> complains about a missing file for your toolchain version, run `flutter create .` inside
> the project to regenerate any platform scaffolding (it won't overwrite `lib/`).

## Notes on parity with the original

- `localStorage` → `shared_preferences` (keys `naija_gift_genie_profile_v2`,
  `naija_gift_genie_shortlist_v2`).
- The web "Save Recommendation" downloaded a `.txt`; on mobile this opens the native
  share sheet instead (equivalent intent), while "Copy to Clipboard" is preserved.
- Scoring weights, synonym maps and the "Prolog-based reasoning" footer are kept identical.
