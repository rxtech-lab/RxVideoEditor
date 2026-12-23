# RxVideoEditor

The timeline editor from Film Studio as a Swift package: a timeline model with
frame-accurate editing operations, a layered live preview, AVFoundation playback
and export, and the SwiftUI views on top.

Requires Swift 6.2, macOS 26 or iOS 26. The only dependencies are Apple
frameworks.

## Products

| Product | Platforms | Contents |
| --- | --- | --- |
| `VideoEditorCore` | macOS, iOS | Timeline model and codec, editing operations, playback, live preview, export |
| `VideoEditorUI` | macOS | Timeline, viewer with transport controls, layered preview, inspectors |
| `VideoEffectsCore` | macOS, iOS | Effect and transition catalog, Core Image rendering |
| `VideoEffectsUI` | macOS | Effect browser and parameter controls |

See [docs/effects.md](docs/effects.md) for the effects catalog.

## Install

```swift
.package(url: "https://github.com/rxtech-lab/RxVideoEditor", from: "0.1.0")
```

## Show a timeline

```swift
SequenceTimelineView(
    timeline: $timeline,
    playhead: $playhead,
    selectedClipIDs: $selection,
    pixelsPerSecond: $zoom,
    resolver: resolver
) { item, trackID, time in
    // Place the dropped footage.
}
```

The host owns the `Timeline` value and supplies a `MediaResolver` that turns a
`ClipSource` into a file, a thumbnail or captions. Undo and saving stay with the
host.

### View only

Pass `isEditable: false` for a timeline the app generates itself. Seeking,
skimming, zooming, selecting and filtering keep working. The editing tools,
trims, drops, menus and track controls are removed.

## Show a live preview

`TimelinePreviewController` plays a timeline without rendering it first. A
`TimelinePreviewResolver` answers each source with media to play or with a
`LivePreviewDescriptor`, which the host draws itself.

```swift
let transport = TimelinePlayerController()
let preview = TimelinePreviewController(transport: transport)
preview.load(timeline, resolver: previewResolver)

SequenceViewerView(
    controller: transport,
    fps: timeline.fps,
    stage: AnyView(TimelineLayeredPreviewView(controller: preview) { playback in
        AnyView(MyLiveSurface(playback: playback))
    })
)
```

The live surface follows `playback.command` for its frame and play state, and
reports back with `playback.received(type:)`: `"ready"` once it can draw, or
`"error"` with a message.

## Drag and drop

Footage drags use the exported type `rxlab.film-workflow.footage`, and effects
use `com.rxlab.video-modifier`. Declare both in the app's Info.plist when the
timeline is editable.

## Tests

```sh
swift test --no-parallel
```

## License

[Mozilla Public License 2.0](LICENSE)
