# Burst Grid Viewer (iOS)

An iPhone app for the same problem the desktop `igridvu` tool solves, applied
to iOS burst photos: when you hold the shutter button and get a burst of
10+ near-identical frames, it's tedious to find the one frame where everyone
in a group photo looks good. This app shows several frames of a burst at
once, side by side, with **synchronized pinch-zoom and pan** across all of
them, so you can zoom into a face once and compare that same crop across
every frame simultaneously.

Burst photos are not separate files you can drag in — they live as a single
grouped asset in the iOS Photos library (`PHAsset.burstIdentifier`). This app
reads that library directly via PhotoKit; it does not accept arbitrary image
files.

## Status

Under active development on `claude/ios-burst-photo-viewer-s2r34t`. Being
built as a sequence of small, reviewed commits — see the repository's task
list / commit log for current progress. Not yet feature-complete.

## Requirements

- Xcode 15+ (iOS 17 SDK)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) to generate the
  `.xcodeproj` from `project.yml` (the `.xcodeproj` itself is not committed —
  `project.yml` is the source of truth):
  ```bash
  brew install xcodegen
  ```
- A physical iPhone with actual burst photos in its Photos library to
  meaningfully test burst behavior. The iOS Simulator's Photos library can
  have individual photos added, but it cannot fabricate genuine multi-frame
  burst assets (those are only created by the camera's burst-capture
  hardware path), so full manual testing of burst grouping requires a device.

## Build & run

```bash
cd ios
xcodegen generate
open BurstGridViewer.xcodeproj
```

Then select the `BurstGridViewer` scheme and run on a simulator or device.
Regenerate the project (`xcodegen generate`) any time `project.yml` or the
set of source files changes.

## Tests

Run via Xcode (`Cmd+U`) or from the command line:

```bash
cd ios
xcodegen generate
xcodebuild test \
  -project BurstGridViewer.xcodeproj \
  -scheme BurstGridViewer \
  -destination 'platform=iOS Simulator,name=iPhone 15'
```

Core logic (synchronized zoom/pan math, burst grouping, view models) is
covered by unit tests using fake/in-memory Photos doubles, so most of the
test suite runs on the simulator without needing real photo library access.

## Project layout

- `project.yml` — XcodeGen project spec (source of truth for the Xcode
  project; regenerate after editing).
- `BurstGridViewer/App/` — app entry point and root view.
- `BurstGridViewer/Models/` — plain domain types (`Burst`, `BurstFrame`, ...).
- `BurstGridViewer/Services/` — Photos library access, behind protocols so
  it can be faked in tests.
- `BurstGridViewer/Sync/` — the synchronized zoom/pan engine, independent of
  PhotoKit and UIKit so it's simple to unit test in isolation.
- `BurstGridViewer/ViewModels/` — screen state and logic.
- `BurstGridViewer/Views/` — SwiftUI views.
- `BurstGridViewerTests/` — unit tests, including fakes for Photos protocols.

## Manual testing checklist

This section will be filled in as each feature lands; see the final commit
on this branch for the full checklist to run through on your device before
merging.
