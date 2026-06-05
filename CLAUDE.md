# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

**SoundWave** — a Flutter music streaming app (package name `hello_flutter`) that streams CC-licensed and indie music using Jamendo and Audius as its two data sources.

## Common Commands

```bash
# Run on a connected device / emulator
flutter run

# Build release APK
flutter build apk --release

# Analyze (lint)
flutter analyze

# Run tests
flutter test

# Run a single test file
flutter test test/path/to/test_file_test.dart

# Fetch / update dependencies
flutter pub get
```

## Architecture

The app follows a layered clean-architecture pattern:

```
lib/
  main.dart              # Entry point — locks portrait, sets system UI, wraps in ProviderScope
  app.dart               # MaterialApp, bottom nav (Home / Search / Library), MiniPlayer overlay
  core/                  # Shared constants, theme, network, error types
  domain/
    entities/            # Plain Dart objects: Track, Album, Artist, Playlist
    repositories/        # Abstract MusicRepository interface
  data/
    models/              # Concrete models (extend entities, add fromJson factories)
    datasources/
      remote/            # DeezerDatasource — actually Jamendo + Audius (see below)
      local/             # LocalDatasource — SharedPreferences for favorites & recently played
    repositories/        # MusicRepositoryImpl wires remote + local
  presentation/
    providers/           # Riverpod providers
    screens/             # HomeScreen, SearchScreen, LibraryScreen, PlayerScreen
    widgets/             # Reusable widgets (MiniPlayer, TrackTile, NeumorphicContainer, …)
```

### Data sources

`DeezerDatasource` (misnamed — legacy) uses two real sources with fallback priority:

1. **Jamendo** (`https://api.jamendo.com/v3.0`) — CC-licensed full songs at 320 kbps. Requires a free `client_id` in `lib/core/constants/api_constants.dart`. Current key: `3e777ade`.
2. **Audius** (decentralised nodes, no auth) — falls back when Jamendo returns empty. Node is resolved at runtime by probing `ApiConstants.audiusNodes` in order.

For album art only, **Apple RSS** (`rss.applemarketingtools.com`) is a third-level fallback for chart albums.

### State management

Riverpod (`flutter_riverpod`). Key providers:

| Provider | Location | Purpose |
|---|---|---|
| `musicRepositoryAsyncProvider` | `repository_providers.dart` | Async-initialises the repository (waits for `LocalDatasource.create()`) |
| `playerProvider` | `player_provider.dart` | `StateNotifier<PlayerState>` wrapping `just_audio`'s `AudioPlayer` |
| `themeProvider` | `player_provider.dart` | `StateProvider<bool>` — `true` = dark mode |
| `chartTracksProvider`, `searchResultsProvider`, etc. | `music_providers.dart` | `FutureProvider`s that call the repository |
| `favoritesProvider`, `recentlyPlayedProvider` | `music_providers.dart` | `StateNotifierProvider`s persisted via `LocalDatasource` |

`musicRepositoryAsyncProvider` is `FutureProvider` because `LocalDatasource` needs async initialisation (`SharedPreferences.getInstance()`). All music providers `await` it before making calls.

### Playback

`PlayerNotifier` holds a single `AudioPlayer` instance for the app's lifetime. `playTrack()` accepts a track plus the full queue and current index so skip-next/skip-previous work correctly. Stream URLs come directly from API responses (Jamendo's `audio` field, Audius's streaming endpoint); `resolveStreamUrl` in the repository currently returns `null` (both sources embed URLs directly).

### UI patterns

- Neumorphic design: `NeumorphicContainer` / `NeumorphicButton` use dual box-shadows (dark + light) derived from `AppColors` for the current theme.
- `MiniPlayer` appears above the bottom nav only when `playerProvider.currentTrack != null`.
- Screens are kept alive with `IndexedStack`; navigation state is not lost on tab switch.
