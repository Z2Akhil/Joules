# Joules 🎵

A free, open-source music streaming app for Android built with Flutter. Stream millions of CC-licensed and independent tracks — no account required, no ads, no paywalls.

<p align="center">
  <img src="assets/icon/app_icon.png" alt="Joules App Icon" width="120"/>
</p>

---

## Download

> **Latest release: v1.0.0**

Head to the [**Releases**](../../releases/latest) page and download `Joules.apk`.  
Works on any Android device running Android 5.0 (API 21) or higher.

**How to install the APK:**
1. Download `Joules.apk` from the Releases page
2. On your phone go to **Settings → Security** (or **Install unknown apps**) and allow installs from your browser or file manager
3. Open the downloaded APK and tap **Install**

---

## Features

- **Free music, no login** — streams CC-licensed tracks from [Jamendo](https://www.jamendo.com) and independent artists on [Audius](https://audius.co)
- **Merged search** — queries both sources in parallel and deduplicates results
- **Background playback** — music keeps playing while you use other apps
- **Notification controls** — play, pause, skip from the notification shade or lock screen
- **Home feed** — chart tracks, top albums, new releases; pull-to-refresh for fresh picks every time
- **Now Playing** — vinyl spin animation, seek bar, queue management
- **Queue** — tap any track in the queue to jump directly to it
- **Library** — save favourites and resume recently played tracks
- **Album & Artist pages** — full track lists with Play All
- **Neumorphic UI** — distinctive orange-toned design with dark/light mode

---

## Screenshots

<p align="center">
  <img src="https://github.com/user-attachments/assets/29839e6f-d3fb-400b-9d42-4b2b825a8fc7" width="220" />
  <img src="https://github.com/user-attachments/assets/ee9a9e58-96c0-4711-ae84-294dfbf1d577" width="220" />
  <img src="https://github.com/user-attachments/assets/2bc968ba-5e35-4bcc-9274-c43e2f4b4b59" width="220" />
  <img src="https://github.com/user-attachments/assets/fc19cad6-ab7d-4fb2-b865-8472b8e8e97b" width="220" />
</p>


---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.x / Dart 3 |
| State management | Riverpod 2.x |
| Audio engine | just\_audio + audio\_service |
| HTTP client | Dio |
| Image caching | cached\_network\_image |
| Local storage | SharedPreferences |
| Animations | flutter\_animate |
| Music sources | Jamendo API · Audius API |

---

## Architecture

Clean architecture with three layers:

```
lib/
├── core/           # Theme, constants, network client, error types
├── domain/         # Entities (Track, Album, Artist) + repository interface
├── data/           # API datasources (Jamendo + Audius), models, repository impl
└── presentation/   # Riverpod providers, screens, widgets
```

The audio pipeline uses a single `JoulesAudioHandler` (extends `BaseAudioHandler`) providing media session integration, notification controls, and background playback on Android.

---

## Building from Source

**Requirements:** Flutter 3.x, Android SDK

```bash
# Clone and install dependencies
git clone https://github.com/YOUR_USERNAME/joules.git
cd joules
flutter pub get

# Run in debug mode
flutter run

# Build release APK
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

No API keys needed — the app uses Jamendo's public free tier and Audius's open decentralized network (no auth required).

---

## Privacy

- **No account, no sign-up** — the app never collects personal information
- **No tracking** — no analytics, no crash reporting, no telemetry
- **No ads** — ever
- All music is legally licensed under Creative Commons or made freely available by independent artists

---

## License

MIT — see [LICENSE](LICENSE)

---

<p align="center">Built with Flutter</p>
