// swift-tools-version: 6.2
import PackageDescription

let mainActor: SwiftSetting = .defaultIsolation(MainActor.self)
let memberImports: SwiftSetting = .enableUpcomingFeature("MemberImportVisibility")

let package = Package(
    name: "RxVideoEditor",
    platforms: [.macOS(.v26), .iOS(.v26)],
    products: [
        .library(name: "VideoEditorCore", targets: ["VideoEditorCore"]),
        .library(name: "VideoEditorUI", targets: ["VideoEditorUI"]),
        .library(name: "VideoEffectsCore", targets: ["VideoEffectsCore"]),
        .library(name: "VideoEffectsUI", targets: ["VideoEffectsUI"]),
    ],
    targets: [
        // Effect and transition catalog. Knows nothing about timelines.
        .target(name: "VideoEffectsCore", resources: [.process("Resources")]),
        .target(name: "VideoEffectsUI", dependencies: ["VideoEffectsCore"], swiftSettings: [mainActor]),
        // Timeline model, editing operations, AVFoundation composition,
        // playback controller and export. No SwiftUI, no app coupling.
        .target(
            name: "VideoEditorCore",
            dependencies: ["VideoEffectsCore"],
            resources: [.copy("Resources/blank.mov")],
            swiftSettings: [memberImports]
        ),
        // SwiftUI timeline, viewer and inspectors on top of the core. macOS only.
        .target(
            name: "VideoEditorUI",
            dependencies: ["VideoEditorCore", "VideoEffectsUI"],
            swiftSettings: [mainActor, memberImports]
        ),
        .testTarget(name: "VideoEditorUITests", dependencies: ["VideoEditorUI", "VideoEditorCore"]),
        .testTarget(name: "VideoEditorCoreTests", dependencies: ["VideoEditorCore"]),
        .testTarget(name: "VideoEffectsTests", dependencies: ["VideoEffectsCore"]),
    ]
)
