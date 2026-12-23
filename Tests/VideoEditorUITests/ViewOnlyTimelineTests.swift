import AppKit
import SwiftUI
import VideoEditorCore
import XCTest
@testable import VideoEditorUI

/// A view-only timeline shows the same tracks and clips, without the controls that change them.
final class ViewOnlyTimelineTests: XCTestCase {
    @MainActor
    private func render(isEditable: Bool) async throws -> NSBitmapImageRep {
        let key = "timeline.trackHeaderWidth", saved = UserDefaults.standard.object(forKey: key)
        UserDefaults.standard.set(200, forKey: key)
        defer { UserDefaults.standard.set(saved, forKey: key) }
        let timeline = Timeline(width: 1920, height: 1080, fps: 30, tracks: [
            Track(kind: .video, name: "V1", clips: [
                Clip(source: ClipSource(id: "a", kind: .video, displayName: "Clip"), start: 1, duration: 4),
            ]),
        ])
        let host = NSHostingView(rootView: SequenceTimelineView(
            timeline: .constant(timeline), playhead: .constant(0), selectedClipIDs: .constant([]),
            pixelsPerSecond: .constant(40), isEditable: isEditable
        ).frame(width: 1100, height: 260))
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1100, height: 260), styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = host
        window.orderFront(nil)
        defer { window.orderOut(nil); window.contentView = nil }
        try await Task.sleep(for: .milliseconds(300))
        host.layoutSubtreeIfNeeded()
        let bitmap = try XCTUnwrap(host.bitmapImageRepForCachingDisplay(in: host.bounds))
        host.cacheDisplay(in: host.bounds, to: bitmap)
        return bitmap
    }

    /// How many colours appear in an area, in points. A blank area has one.
    private func colors(_ bitmap: NSBitmapImageRep, _ area: CGRect) -> Int {
        let scale = CGFloat(bitmap.pixelsWide) / 1100
        var found: Set<String> = []
        for x in Int(area.minX * scale)..<Int(area.maxX * scale) {
            for y in Int(area.minY * scale)..<Int(area.maxY * scale) {
                if let color = bitmap.colorAt(x: x, y: y) { found.insert("\(color)") }
            }
        }
        return found.count
    }

    @MainActor
    func testEditingControlsAreRemoved() async throws {
        let editable = try await render(isEditable: true)
        let viewOnly = try await render(isEditable: false)
        // The eye and speaker buttons at the end of the track header.
        let controls = CGRect(x: 130, y: 55, width: 64, height: 36)
        XCTAssertGreaterThan(colors(editable, controls), 5)
        XCTAssertEqual(colors(viewOnly, controls), 1)
        // The middle of the toolbar, where the editing tools sit.
        let tools = CGRect(x: 260, y: 4, width: 200, height: 18)
        XCTAssertGreaterThan(colors(editable, tools), 5)
        XCTAssertEqual(colors(viewOnly, tools), 1)
        // The clip is drawn either way.
        let clip = CGRect(x: 245, y: 50, width: 60, height: 40)
        XCTAssertGreaterThan(colors(viewOnly, clip), 5)
    }
}
