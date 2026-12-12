# AURAL

AURAL is a native iOS music app foundation (Swift 6, SwiftUI, iOS 17+) that brings **Spotify** and **SoundCloud** into one unified interface with a modular, provider-based architecture.

> Status: **API-ready foundation / not fully live-playback verified in this environment.**
> This workspace is Windows and does not have Xcode or `xcodebuild`, so the project was generated and wired here but not compiled or run on-device from this machine. The included GitHub Actions workflow builds the project on macOS and packages an unsigned IPA artifact.

## What’s included

- SwiftUI app with dark, premium UI (black/purple).
- Source selector (Spotify / SoundCloud) that controls the active catalog.
- Home screen: branding, source selector, recently played, recommended/discovery, persistent mini-player.
- Search screen: debounced search, active-provider-only results, loading/empty/error states.
- Now Playing screen: large artwork, progress, play/pause/next/previous, shuffle/repeat (where supported), source indicator.
- Settings screen: connect/disconnect actions, account/connection status, clear error handling.
- MVVM + protocol-driven providers (`MusicProvider`) and playback coordinator boundary.
- Keychain-based token storage abstraction (no tokens in UserDefaults, no hardcoded secrets).
- Unit tests for core model/registry/search behavior.
- GitHub Actions workflow (`.github/workflows/ios-build.yml`) that runs tests and packages an unsigned IPA.

## Architecture

```
AURAL/
  App/                     App entry + root tab shell
  Core/
    Models/                Track, MusicSource, auth/playback state models
    Protocols/             MusicProvider, PlaybackControlling
    Services/              Auth manager, provider registry, HTTP client, playback coordinator
    Utilities/             Theme, KeychainStore
  Features/
    Home/                  HomeView + HomeViewModel
    Search/                SearchView + SearchViewModel
    Player/                NowPlayingView + PlayerViewModel
    Settings/              SettingsView + SettingsViewModel
    Shared/                Reusable UI (track row, mini player, source picker, empty states)
  Providers/
    Spotify/               Spotify provider + API DTOs
    SoundCloud/            SoundCloud provider + API DTOs
AURALTests/                Unit tests
```

### Source isolation (important)

The active source is owned by `ProviderRegistry`. `SearchViewModel` and `HomeViewModel` resolve the provider from the selected source and filter results by `track.source`. Switching sources clears stale search results. Search does **not** merge Spotify and SoundCloud.

## Provider / API notes (official docs reviewed)

### Spotify
- Uses Spotify’s official iOS SDK / App Remote model for remote playback control.
- Requires a registered Spotify app (client ID + redirect URI) and user authorization.
- App Remote requires the Spotify app installed on the device.
- On-demand playback capabilities depend on account type (Premium required for on-demand control in the normal SDK flow).
- This project **does not** embed Spotify secrets and **does not** fake Spotify playback. Playback actions surface an explicit “requires official SDK + real device/account” message until the SDK-backed flow is completed.

### SoundCloud
- Uses official SoundCloud API concepts (OAuth/token, tracks/search/stream endpoints).
- Requires a registered SoundCloud app and client credentials/OAuth setup.
- Not all tracks are streamable (`access`/availability restrictions apply).
- Streaming URLs/transcodings must be resolved through official API responses; preview/direct URL playback is only used when a real URL is available.
- This project **does not** scrape private endpoints and **does not** hardcode secrets.

## Configuration (no secrets committed)

Provider credentials are read from build settings / Info.plist keys:

- `SPOTIFY_CLIENT_ID`
- `SPOTIFY_REDIRECT_URI` (default: `aural://spotify-callback`)
- `SOUNDCLOUD_CLIENT_ID`
- `SOUNDCLOUD_REDIRECT_URI` (default: `aural://soundcloud-callback`)

Recommended local setup (macOS/Xcode):
1. Open `AURAL.xcodeproj`.
2. In target build settings, set the four values above for your local environment (or use an xcconfig you keep out of git).
3. Register matching redirect URIs in the Spotify/SoundCloud developer dashboards.
4. For Spotify real playback: add the official Spotify iOS SDK package and complete the App Remote connect/authorize flow on a real iPhone with Spotify installed.

## Build (macOS)

```bash
open AURAL.xcodeproj
```

Select a Team in Signing & Capabilities, then run on an iPhone simulator/device (iOS 17+).

### CLI build (macOS)

```bash
xcodebuild -project AURAL.xcodeproj -scheme AURAL -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```

### Tests (macOS)

```bash
xcodebuild -project AURAL.xcodeproj -scheme AURAL -destination 'platform=iOS Simulator,name=iPhone 16' test
```

## Unsigned IPA (GitHub Actions / macOS)

The workflow `.github/workflows/ios-build.yml`:
- runs on `macos-15`
- selects Xcode 16.4
- runs unit tests on an iOS simulator
- builds `AURAL` for `generic/platform=iOS` with `CODE_SIGNING_ALLOWED=NO`
- packages `build/AURAL-unsigned.ipa` (Payload/AURAL.app zipped)
- uploads it as a workflow artifact

This matches the same general packaging approach used by the ButtonTest project (build `.app`, wrap in `Payload/`, zip to `.ipa`).

## Signed IPA (macOS, real device install)

```bash
DEVELOPMENT_TEAM=YOURTEAMID ./make-ipa.sh development
# or
DEVELOPMENT_TEAM=YOURTEAMID ./make-ipa.sh ad-hoc
```

Output: `build/export-<method>/AURAL.ipa`

You can also pass provider config env vars to the script (see `make-ipa.sh`).

## Installation notes

- Unsigned IPA: useful as a build artifact; it will **not** install on a real device without signing.
- Signed IPA: install via Xcode Devices window, Apple Configurator, or `xcrun devicectl` on macOS.
- Windows sideloading (if you already have a signed IPA): Apple Devices / iTunes-style device installers can install signed IPAs; Sideloadly/AltStore can re-sign with an Apple ID for compatible cases.

## Known limitations / honesty checklist

- **No Xcode build was executed in this session** (Windows environment). CI/workflow is provided for macOS.
- **Spotify playback is not claimed working**: requires Spotify iOS SDK integration, Spotify app installed, real authorized account, and device testing.
- **SoundCloud full streaming is not claimed working end-to-end**: requires real app credentials and stream/transcoding resolution against live API responses; restricted tracks are not playable.
- Auth connect actions intentionally report configuration/implementation requirements instead of faking success.
- No fake tracks, no fake search results, no fake connection state.

## Next implementation steps (for a Mac/iOS device)

1. Add Spotify iOS SDK via Swift Package Manager and implement real `SPTSession` / App Remote authorization + playback.
2. Implement SoundCloud OAuth PKCE (ASWebAuthenticationSession) and token refresh.
3. Resolve SoundCloud stream URLs via `/tracks/:id/streams` and select an appropriate HLS/authorized stream for AVPlayer.
4. Add persistent account profile fetch and token refresh handling.
5. Run on-device tests with real Spotify/SoundCloud accounts.
