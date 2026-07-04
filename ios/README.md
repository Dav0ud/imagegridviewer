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

MVP complete on `claude/ios-burst-photo-viewer-s2r34t`, built as a sequence
of small, reviewed commits (see the commit log). Nothing in this MVP has
been run - no Swift toolchain was available while writing it - so treat
the manual testing checklist below as the actual acceptance test, not a
formality. Known gaps: no app icon artwork, no way to mark/export a
chosen "best" frame back to Photos, no cancellation of in-flight image
loads when scrolling/paging quickly.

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

None of this can be verified by unit tests or in this development
environment (no Xcode/Swift toolchain, and the Simulator's Photos library
can't fabricate real multi-frame bursts) - it needs a real iPhone with
actual burst photos on it (press and hold the Camera shutter button, or
the burst button on the volume-up gesture, to create one).

**First build**

- [ ] `cd ios && xcodegen generate && open BurstGridViewer.xcodeproj` succeeds
      and the app builds and runs on your device.
- [ ] `xcodebuild test ...` (see Tests above) passes. This exercises every
      unit test in the app except the two PhotoKit-backed types
      (`PhotoKitBurstLibrary`, `PhotoKitImageLoader`), which have no public
      API for constructing fake data and so can only be verified manually.

**Permissions**

- [ ] First launch prompts for photo library access with the usage
      description text from `project.yml`.
- [ ] Denying access shows the "Photo Access Needed" screen with an
      "Open Settings" button that opens the Settings app.
- [ ] Granting "Limited Access" to a subset of photos still works if that
      selection includes a burst.
- [ ] Revoking access in Settings and relaunching shows the
      permission-needed screen again instead of a stale list.

**Browsing bursts**

- [ ] Every burst in your library appears in the list, most recent first.
- [ ] Each row's thumbnail matches Photos app's own pick for that burst,
      and the frame count matches what Photos shows when you open the
      burst there.
- [ ] Pull-to-refresh picks up a burst captured after the list first loaded.
- [ ] If you have no bursts at all, the "No Bursts Found" empty state shows
      instead of a blank list.

**The synced grid - the core feature**

- [ ] Opening a burst shows the first N frames (N = the selected segment,
      default 4) in a grid, each showing the correct photo (compare frame
      order against Photos app's burst detail view).
- [ ] **Pinch-to-zoom in any one cell zooms all cells together, anchored
      under your fingers** (the point you pinch on stays under your
      fingers, not just "zoom happens somewhere"). This is the one gesture
      most worth double-checking carefully, since its correctness (in
      `ZoomableGridCell.swift`, `MagnifyGesture.Value.startAnchor`) couldn't
      be confirmed without a live gesture recognizer.
- [ ] Dragging in any one cell pans all cells together in the same
      direction.
- [ ] Zooming/panning near an image edge clamps sensibly (doesn't reveal
      blank space or let the image "escape" its cell).
- [ ] Switching the frames-per-page segmented control (4/6/9/10) resets to
      a fit-to-window view and re-lays-out the grid with that many columns.
- [ ] For bursts with more frames than one page, Previous/Next paginate
      correctly and also reset zoom/pan.
- [ ] With 9 or 10 frames per page, check whether the grid needs scrolling
      to see every cell on your device's screen size, and whether that's
      an acceptable trade-off or worth revisiting (e.g. smaller cells,
      landscape layout).
- [ ] Zoomed-in image quality is sharp enough to judge facial expressions,
      not blurry (checks `PhotoKitImageLoader`'s target-size/scale math).

**Performance**

- [ ] A burst with a large frame count (iPhones can produce 20-100+ frame
      bursts) loads and pages without noticeable stutter.
- [ ] Gesture updates (zoom/pan) feel responsive across all cells, not
      laggy, when several frames are visible at once.
