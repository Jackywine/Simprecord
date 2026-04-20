import AVFoundation
import AppKit
import CoreGraphics
import CoreImage
import OSLog
import ScreenCaptureKit
import SwiftUI

@main
struct SimprecordApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .windowResizability(.contentSize)

        Settings {
            SettingsView()
                .frame(width: 560, height: 640)
        }

        Window("About Simprecord", id: "about") {
            AboutView()
                .frame(width: 360, height: 220)
        }
        .windowResizability(.contentSize)

        .commands {
            AppCommands()
        }
    }
}

struct RootView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                ContentView()
                    .frame(width: 680, height: 520)
            } else {
                OnboardingView {
                    hasCompletedOnboarding = true
                }
                .frame(width: 620, height: 540)
            }
        }
    }
}

struct AppCommands: Commands {
    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        CommandGroup(replacing: .appInfo) {
            Button("About Simprecord") {
                openWindow(id: "about")
            }
        }
    }
}

struct OnboardingView: View {
    let onComplete: () -> Void

    @State private var page = 0
    @State private var showConfetti = false

    private let pages = [
        OnboardingPage(
            icon: "🎬",
            title: "Capture what matters",
            message: "Record your product work at 1-5 fps, keeping the story clear without heavy 60fps files."
        ),
        OnboardingPage(
            icon: "●",
            title: "Stay in control",
            message: "Keep a black floating HUD nearby for pause, resume, stop, duration, and file size."
        ),
        OnboardingPage(
            icon: "▣",
            title: "Shape the final video",
            message: "Add camera picture-in-picture, choose Retina quality, speed up playback, and select the opening frame."
        )
    ]

    var body: some View {
        ZStack {
            VStack(spacing: 24) {
                VStack(spacing: 10) {
                    AppIconTile(size: 82)

                    Text("Welcome to Simprecord")
                        .font(.system(size: 30, weight: .semibold))

                    Text("A calmer way to record product work.")
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 28)

                TabView(selection: $page) {
                    ForEach(pages.indices, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.automatic)
                .frame(height: 210)

                HStack {
                    Button("Back") {
                        withAnimation(.easeInOut) {
                            page = max(0, page - 1)
                        }
                    }
                    .disabled(page == 0 || showConfetti)

                    Spacer()

                    Text("\(page + 1) of \(pages.count)")
                        .font(.callout.monospacedDigit())
                        .foregroundStyle(.secondary)

                    Spacer()

                    Button(page == pages.count - 1 ? "Get Started" : "Continue") {
                        if page == pages.count - 1 {
                            finish()
                        } else {
                            withAnimation(.easeInOut) {
                                page += 1
                            }
                        }
                    }
                    .keyboardShortcut(.defaultAction)
                    .disabled(showConfetti)
                }
                .padding(.horizontal, 34)
                .padding(.bottom, 24)
            }

            if showConfetti {
                EmojiConfettiView()
                    .transition(.opacity)
            }
        }
    }

    private func finish() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
            showConfetti = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            onComplete()
        }
    }
}

struct OnboardingPage {
    let icon: String
    let title: String
    let message: String
}

struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 14) {
            Text(page.icon)
                .font(.system(size: 36, weight: .semibold))
                .frame(width: 72, height: 72)
                .foregroundStyle(.white)
                .background(
                    LinearGradient(
                        colors: [Color.accentColor, Color.accentColor.opacity(0.72)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: Color.accentColor.opacity(0.22), radius: 14, x: 0, y: 8)

            Text(page.title)
                .font(.title2.weight(.semibold))

            Text(page.message)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 390)
        }
        .padding(.horizontal, 40)
    }
}

struct AppIconTile: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.22)
                .fill(.regularMaterial)
            RoundedRectangle(cornerRadius: size * 0.22)
                .fill(
                    LinearGradient(
                        colors: [Color.accentColor.opacity(0.95), Color.accentColor.opacity(0.55)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .padding(size * 0.09)
            Image(systemName: "record.circle")
                .font(.system(size: size * 0.46, weight: .medium))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .shadow(color: Color.black.opacity(0.12), radius: 18, x: 0, y: 10)
    }
}

struct EmojiConfettiView: View {
    private let pieces: [ConfettiPiece] = (0..<34).map { index in
        let emojis = ["🎉", "✨", "🚀", "🎬", "⚡️"]
        return ConfettiPiece(
            id: index,
            emoji: emojis[index % emojis.count],
            x: CGFloat.random(in: -220...220),
            y: CGFloat.random(in: -210...180),
            rotation: Double.random(in: -180...180),
            delay: Double.random(in: 0...0.18)
        )
    }

    var body: some View {
        ZStack {
            ForEach(pieces) { piece in
                ConfettiPieceView(piece: piece)
            }
        }
        .allowsHitTesting(false)
    }
}

struct ConfettiPiece: Identifiable {
    let id: Int
    let emoji: String
    let x: CGFloat
    let y: CGFloat
    let rotation: Double
    let delay: Double
}

struct ConfettiPieceView: View {
    let piece: ConfettiPiece
    @State private var burst = false

    var body: some View {
        Text(piece.emoji)
            .font(.system(size: 26))
            .scaleEffect(burst ? 1 : 0.15)
            .rotationEffect(.degrees(burst ? piece.rotation : 0))
            .offset(x: burst ? piece.x : 0, y: burst ? piece.y : 0)
            .opacity(burst ? 0 : 1)
            .animation(.easeOut(duration: 1.35).delay(piece.delay), value: burst)
            .onAppear {
                burst = true
            }
    }
}

struct ContentView: View {
    private static let defaultSaveDirectory = FileManager.default.urls(for: .moviesDirectory, in: .userDomainMask).first ?? FileManager.default.homeDirectoryForCurrentUser

    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var recorder = LowFpsRecorder()
    @AppStorage("fps") private var fps = 2
    @AppStorage("saveDirectoryPath") private var saveDirectoryPath = Self.defaultSaveDirectory.path
    @AppStorage("displayID") private var displayID = 0
    @AppStorage("videoQuality") private var videoQuality = VideoQuality.retina.rawValue
    @AppStorage("recordSystemAudio") private var recordSystemAudio = false
    @AppStorage("pinFloatingByDefault") private var pinFloatingByDefault = false
    @AppStorage("playbackSpeed") private var playbackSpeed = 1.0
    @AppStorage("introFrameMode") private var introFrameMode = IntroFrameMode.none.rawValue
    @AppStorage("introFramePreviewPosition") private var introFramePreviewPosition = 0.0
    @AppStorage("cameraOverlayEnabled") private var cameraOverlayEnabled = false
    @AppStorage("cameraOverlayPosition") private var cameraOverlayPosition = CameraOverlayPosition.bottomRight.rawValue
    @AppStorage("cameraOverlayMirrored") private var cameraOverlayMirrored = true
    @AppStorage("cameraOverlaySize") private var cameraOverlaySize = 0.24
    @AppStorage("cameraOverlayCornerRadius") private var cameraOverlayCornerRadius = 24.0
    @State private var hasScreenPermission = CGPreflightScreenCaptureAccess()
    @State private var displays: [DisplayOption] = []
    @State private var floatingPanel = FloatingControlPanel()

    private var saveDirectory: URL {
        URL(fileURLWithPath: saveDirectoryPath, isDirectory: true)
    }

    private var selectedDisplayLabel: String {
        displays.first(where: { $0.id == displayID })?.label ?? "Display"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HeroHeaderView(
                isRecording: recorder.isRecording,
                isPaused: recorder.isPaused,
                hasError: recorder.lastError != nil,
                hasPermission: hasScreenPermission
            )

            if !hasScreenPermission {
                PermissionPanel {
                    openScreenRecordingSettingsAndQuit()
                }
            }

            RecordingControlCard(
                fps: $fps,
                displayID: $displayID,
                displays: displays,
                saveDirectoryPath: saveDirectoryPath,
                isRecording: recorder.isRecording,
                isPaused: recorder.isPaused,
                hasPermission: hasScreenPermission,
                elapsedText: recorder.elapsedText,
                fileSizeText: recorder.fileSizeText,
                framesWritten: recorder.framesWritten,
                selectedDisplayLabel: selectedDisplayLabel,
                onChooseFolder: {
                    if let directory = chooseSaveDirectory() {
                        saveDirectoryPath = directory.path
                    }
                },
                onToggleRecording: {
                    Task {
                        if recorder.isRecording {
                            await recorder.stop()
                        } else {
                            await recorder.start(
                                fps: Self.clampedFrameRate(fps),
                                saveDirectory: saveDirectory,
                                displayID: displayID,
                                quality: VideoQuality(rawValue: videoQuality) ?? .retina,
                                playbackSpeed: playbackSpeed,
                                recordSystemAudio: recordSystemAudio,
                                introFrameMode: IntroFrameMode(rawValue: introFrameMode) ?? .none,
                                introFramePreviewPosition: introFramePreviewPosition,
                                cameraOverlayEnabled: cameraOverlayEnabled,
                                cameraOverlayPosition: CameraOverlayPosition(rawValue: cameraOverlayPosition) ?? .bottomRight,
                                cameraOverlayMirrored: cameraOverlayMirrored,
                                cameraOverlaySize: cameraOverlaySize,
                                cameraOverlayCornerRadius: cameraOverlayCornerRadius
                            )
                        }
                    }
                }
            )

            if let url = recorder.lastSavedURL, !recorder.isRecording {
                RecordingSummaryView(url: url, framesWritten: recorder.framesWritten) {
                    NSWorkspace.shared.activateFileViewerSelecting([url])
                }
            }

            Text(recorder.status)
                .font(.callout)
                .foregroundStyle(recorder.lastError == nil ? Color.secondary : Color.red)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(34)
        .background(Color(nsColor: .windowBackgroundColor))
        .onAppear {
            hasScreenPermission = CGPreflightScreenCaptureAccess()
            refreshDisplays()
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                hasScreenPermission = CGPreflightScreenCaptureAccess()
                refreshDisplays()
            }
        }
        .onChange(of: recorder.isRecording) { isRecording in
            if isRecording {
                floatingPanel.show(recorder: recorder, pinned: pinFloatingByDefault)
            } else {
                floatingPanel.close()
            }
        }
        .onDisappear {
            floatingPanel.close()
        }
    }

    private func chooseSaveDirectory() -> URL? {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.allowsMultipleSelection = false
        panel.directoryURL = saveDirectory
        return panel.runModal() == .OK ? panel.url : nil
    }

    private func openScreenRecordingSettingsAndQuit() {
        if !CGPreflightScreenCaptureAccess() {
            _ = CGRequestScreenCaptureAccess()
        }
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")!
        NSWorkspace.shared.open(url)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            NSApp.terminate(nil)
        }
    }

    private func refreshDisplays() {
        Task {
            guard let content = try? await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true) else {
                return
            }

            let options = content.displays.enumerated().map { index, display in
                DisplayOption(
                    id: Int(display.displayID),
                    label: "Display \(index + 1) · \(display.width)x\(display.height)"
                )
            }

            await MainActor.run {
                displays = options
                if displayID == 0 || !options.contains(where: { $0.id == displayID }) {
                    displayID = options.first?.id ?? 0
                }
            }
        }
    }

    private static func clampedFrameRate(_ fps: Int) -> Int {
        min(max(fps, 1), 30)
    }
}

struct HeroHeaderView: View {
    let isRecording: Bool
    let isPaused: Bool
    let hasError: Bool
    let hasPermission: Bool

    private var statusText: String {
        if !hasPermission {
            return "Permission needed"
        }
        if hasError {
            return "Needs attention"
        }
        if isPaused {
            return "Paused"
        }
        if isRecording {
            return "Recording"
        }
        return "Ready"
    }

    private var statusColor: Color {
        if !hasPermission || hasError {
            return .red
        }
        if isRecording {
            return .green
        }
        return .secondary
    }

    var body: some View {
        HStack(alignment: .center, spacing: 18) {
            AppIconTile(size: 58)

            VStack(alignment: .leading, spacing: 5) {
                Text("Simprecord")
                    .font(.system(size: 34, weight: .semibold))
                Text("Low-frame-rate screen recording for clear product walkthroughs.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            HStack(spacing: 7) {
                Circle()
                    .fill(statusColor)
                    .frame(width: 8, height: 8)
                Text(statusText)
                    .font(.callout.weight(.medium))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(.regularMaterial)
            .clipShape(Capsule())
        }
    }
}

struct PermissionPanel: View {
    let onOpenSettings: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 18) {
            Image(systemName: "lock.shield")
                .font(.system(size: 32, weight: .medium))
                .foregroundStyle(.red)
                .frame(width: 52, height: 52)
                .background(Color.red.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 5) {
                Text("Screen Recording access is required")
                    .font(.headline)
                Text("Enable Simprecord in System Settings, then reopen the app to start recording.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button("Open System Settings and Quit") {
                onOpenSettings()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(18)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct RecordingControlCard: View {
    @Binding var fps: Int
    @Binding var displayID: Int
    let displays: [DisplayOption]
    let saveDirectoryPath: String
    let isRecording: Bool
    let isPaused: Bool
    let hasPermission: Bool
    let elapsedText: String
    let fileSizeText: String
    let framesWritten: Int64
    let selectedDisplayLabel: String
    let onChooseFolder: () -> Void
    let onToggleRecording: () -> Void

    var body: some View {
        VStack(spacing: 22) {
            HStack(alignment: .center, spacing: 22) {
                Button {
                    onToggleRecording()
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: isRecording ? "stop.fill" : "record.circle")
                            .font(.system(size: 38, weight: .semibold))
                        Text(isRecording ? "Stop Recording" : "Start Recording")
                            .font(.headline)
                    }
                    .frame(width: 176, height: 118)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .keyboardShortcut(.defaultAction)
                .disabled(!hasPermission)

                VStack(alignment: .leading, spacing: 14) {
                    if isRecording {
                        HStack(spacing: 18) {
                            MetricView(title: isPaused ? "Paused" : "Elapsed", value: elapsedText)
                            MetricView(title: "Frames", value: "\(framesWritten)")
                            MetricView(title: "Size", value: fileSizeText)
                        }
                    } else {
                        FrameRateControl(fps: $fps, isDisabled: false)

                        Picker("Display", selection: $displayID) {
                            ForEach(displays) { display in
                                Text(display.label).tag(display.id)
                            }
                        }
                        .disabled(displays.isEmpty)
                    }

                    VStack(alignment: .leading, spacing: 5) {
                        Text("Output")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                        HStack {
                            Text(saveDirectoryPath)
                                .font(.callout)
                                .lineLimit(1)
                                .truncationMode(.middle)
                                .foregroundStyle(.secondary)

                            Spacer()

                            Button("Choose Folder") {
                                onChooseFolder()
                            }
                            .disabled(isRecording)
                        }
                    }

                    Text(isRecording ? selectedDisplayLabel : "Camera and export options live in Settings.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(24)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct FrameRateControl: View {
    @Binding var fps: Int
    let isDisabled: Bool

    private var selectedPreset: Binding<Int> {
        Binding(
            get: {
                [1, 2, 5].contains(fps) ? fps : 0
            },
            set: { value in
                fps = value == 0 ? Self.clamped(fps) : value
            }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker("Frames per second", selection: selectedPreset) {
                Text("1 fps").tag(1)
                Text("2 fps").tag(2)
                Text("5 fps").tag(5)
                Text("Custom").tag(0)
            }
            .pickerStyle(.segmented)

            if selectedPreset.wrappedValue == 0 {
                Stepper(value: customFrameRate, in: 1...30, step: 1) {
                    HStack {
                        Text("Custom rate")
                        Spacer()
                        Text("\(Self.clamped(fps)) fps")
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                }
            }
        }
        .disabled(isDisabled)
    }

    private var customFrameRate: Binding<Int> {
        Binding(
            get: {
                Self.clamped(fps)
            },
            set: { value in
                fps = Self.clamped(value)
            }
        )
    }

    private static func clamped(_ fps: Int) -> Int {
        min(max(fps, 1), 30)
    }
}

struct MetricView: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.monospacedDigit().weight(.semibold))
        }
        .frame(minWidth: 82, alignment: .leading)
    }
}

struct RecordingSummaryView: View {
    let url: URL
    let framesWritten: Int64
    let onReveal: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "film")
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(Color.accentColor)
                .frame(width: 42, height: 42)
                .background(Color.accentColor.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(url.lastPathComponent)
                    .font(.headline)
                    .lineLimit(1)
                Text("\(framesWritten) frames saved")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button("Reveal File") {
                onReveal()
            }
        }
        .padding(16)
        .background(Color.accentColor.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct DisplayOption: Identifiable {
    let id: Int
    let label: String
}

enum VideoQuality: String, CaseIterable, Identifiable {
    case compact
    case retina
    case maximum

    var id: String { rawValue }

    var label: String {
        switch self {
        case .compact:
            return "Compact"
        case .retina:
            return "Retina"
        case .maximum:
            return "Maximum"
        }
    }

    var bitsPerPixel: Int {
        switch self {
        case .compact:
            return 1
        case .retina:
            return 2
        case .maximum:
            return 4
        }
    }
}

enum IntroFrameMode: String, CaseIterable, Identifiable {
    case none
    case firstCapturedFrame

    var id: String { rawValue }

    var label: String {
        switch self {
        case .none:
            return "None"
        case .firstCapturedFrame:
            return "First captured frame"
        }
    }
}

enum CameraOverlayPosition: String, CaseIterable, Identifiable {
    case bottomRight
    case bottomLeft
    case topRight
    case topLeft

    var id: String { rawValue }

    var label: String {
        switch self {
        case .bottomRight:
            return "Bottom right"
        case .bottomLeft:
            return "Bottom left"
        case .topRight:
            return "Top right"
        case .topLeft:
            return "Top left"
        }
    }

    func rect(in screenExtent: CGRect, size: CGSize, padding: CGFloat) -> CGRect {
        let x: CGFloat
        let y: CGFloat

        switch self {
        case .bottomLeft, .topLeft:
            x = screenExtent.minX + padding
        case .bottomRight, .topRight:
            x = screenExtent.maxX - padding - size.width
        }

        switch self {
        case .bottomLeft, .bottomRight:
            y = screenExtent.minY + padding
        case .topLeft, .topRight:
            y = screenExtent.maxY - padding - size.height
        }

        return CGRect(x: x, y: y, width: size.width, height: size.height)
    }
}

struct SettingsView: View {
    private static let defaultSaveDirectory = FileManager.default.urls(for: .moviesDirectory, in: .userDomainMask).first ?? FileManager.default.homeDirectoryForCurrentUser

    @AppStorage("fps") private var fps = 2
    @AppStorage("saveDirectoryPath") private var saveDirectoryPath = Self.defaultSaveDirectory.path
    @AppStorage("displayID") private var displayID = 0
    @AppStorage("videoQuality") private var videoQuality = VideoQuality.retina.rawValue
    @AppStorage("recordSystemAudio") private var recordSystemAudio = false
    @AppStorage("pinFloatingByDefault") private var pinFloatingByDefault = false
    @AppStorage("playbackSpeed") private var playbackSpeed = 1.0
    @AppStorage("introFrameMode") private var introFrameMode = IntroFrameMode.none.rawValue
    @AppStorage("introFramePreviewPosition") private var introFramePreviewPosition = 0.0
    @AppStorage("cameraOverlayEnabled") private var cameraOverlayEnabled = false
    @AppStorage("cameraOverlayPosition") private var cameraOverlayPosition = CameraOverlayPosition.bottomRight.rawValue
    @AppStorage("cameraOverlayMirrored") private var cameraOverlayMirrored = true
    @AppStorage("cameraOverlaySize") private var cameraOverlaySize = 0.24
    @AppStorage("cameraOverlayCornerRadius") private var cameraOverlayCornerRadius = 24.0
    @State private var displays: [DisplayOption] = []

    private var saveDirectory: URL {
        URL(fileURLWithPath: saveDirectoryPath, isDirectory: true)
    }

    var body: some View {
        Form {
            Section("Recording") {
                FrameRateControl(fps: $fps, isDisabled: false)

                Picker("Display", selection: $displayID) {
                    ForEach(displays) { display in
                        Text(display.label).tag(display.id)
                    }
                }
                .disabled(displays.isEmpty)

                Picker("Video quality", selection: $videoQuality) {
                    ForEach(VideoQuality.allCases) { quality in
                        Text(quality.label).tag(quality.rawValue)
                    }
                }

                Toggle("Record system audio", isOn: $recordSystemAudio)

                SettingsSectionFooterText("Retina keeps screen text sharp. System audio is captured from the Mac and is available with 1.0x export speed.")
            }

            Section("Camera") {
                Toggle("Show camera in recording", isOn: $cameraOverlayEnabled)
                Toggle("Mirror camera", isOn: $cameraOverlayMirrored)
                    .disabled(!cameraOverlayEnabled)
                Picker("Position", selection: $cameraOverlayPosition) {
                    ForEach(CameraOverlayPosition.allCases) { position in
                        Text(position.label).tag(position.rawValue)
                    }
                }
                .disabled(!cameraOverlayEnabled)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Camera size")
                        Spacer()
                        Text("\(Int(round(cameraOverlaySize * 100)))%")
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                    Slider(value: $cameraOverlaySize, in: 0.12...0.36, step: 0.01)
                }
                .disabled(!cameraOverlayEnabled)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Corner radius")
                        Spacer()
                        Text("\(Int(round(cameraOverlayCornerRadius))) px")
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                    Slider(value: $cameraOverlayCornerRadius, in: 0...96, step: 1)
                }
                .disabled(!cameraOverlayEnabled)

                SettingsSectionFooterText("Add a customized picture-in-picture camera view to the exported video.")
            }

            Section("Export") {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Playback speed")
                        Spacer()
                        Text(String(format: "%.1fx", playbackSpeed))
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: $playbackSpeed, in: 1...30, step: 0.5)
                }

                Picker("First 1s frame", selection: $introFrameMode) {
                    ForEach(IntroFrameMode.allCases) { mode in
                        Text(mode.label).tag(mode.rawValue)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Preview frame")
                        Spacer()
                        Text("\(Int(round(introFramePreviewPosition * 100)))%")
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: $introFramePreviewPosition, in: 0...1, step: 0.01)
                    Text("Chooses which frame from the first captured second becomes the 1s opening hold.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                .disabled(IntroFrameMode(rawValue: introFrameMode) != .firstCapturedFrame)

                SettingsSectionFooterText("Speed and opening-frame choices are applied as the video is written.")
            }

            Section("Output") {
                HStack {
                    Text(saveDirectoryPath)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .foregroundStyle(.secondary)

                    Spacer()

                    Button("Choose Folder") {
                        if let directory = chooseSaveDirectory() {
                            saveDirectoryPath = directory.path
                        }
                    }
                }

                SettingsSectionFooterText("Choose an existing folder or create a new one from the system picker.")
            }

            Section("Floating Controls") {
                Toggle("Pin floating window by default", isOn: $pinFloatingByDefault)
                SettingsSectionFooterText("Pinned controls stay above other windows and Spaces while recording.")
            }
        }
        .formStyle(.grouped)
        .padding()
        .onAppear {
            refreshDisplays()
        }
    }

    private func chooseSaveDirectory() -> URL? {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.allowsMultipleSelection = false
        panel.directoryURL = saveDirectory
        return panel.runModal() == .OK ? panel.url : nil
    }

    private func refreshDisplays() {
        Task {
            guard let content = try? await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true) else {
                return
            }

            let options = content.displays.enumerated().map { index, display in
                DisplayOption(
                    id: Int(display.displayID),
                    label: "Display \(index + 1) · \(display.width)x\(display.height)"
                )
            }

            await MainActor.run {
                displays = options
                if displayID == 0 || !options.contains(where: { $0.id == displayID }) {
                    displayID = options.first?.id ?? 0
                }
            }
        }
    }
}

struct SettingsSectionFooterText: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(.callout)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct AboutView: View {
    var body: some View {
        VStack(spacing: 14) {
            Text("Simprecord")
                .font(.system(size: 30, weight: .semibold))
            Text("Low-frame-rate screen recording for product work.")
                .foregroundStyle(.secondary)
            Divider()
            Text("Author: Jackywine")
                .font(.headline)
            Text("Version 0.1.0")
                .foregroundStyle(.secondary)
        }
        .padding(28)
    }
}

struct FloatingRecorderView: View {
    @ObservedObject var recorder: LowFpsRecorder
    @ObservedObject var panelState: FloatingPanelState

    var body: some View {
        HStack(spacing: panelState.isPinned ? 10 : 16) {
            HStack(spacing: 10) {
                Circle()
                    .fill(recorder.isPaused ? Color.yellow : Color.red)
                    .frame(width: panelState.isPinned ? 8 : 10, height: panelState.isPinned ? 8 : 10)

                VStack(alignment: .leading, spacing: 3) {
                    if !panelState.isPinned {
                        Text(recorder.isPaused ? "Paused" : "Recording")
                            .font(.headline)
                    }
                    Text(panelState.isPinned ? recorder.elapsedText : "\(recorder.elapsedText) · \(recorder.fileSizeText)")
                        .font((panelState.isPinned ? Font.callout : Font.callout).monospacedDigit())
                        .foregroundStyle(panelState.isPinned ? .white : .white.opacity(0.68))
                }
            }

            Spacer(minLength: 8)

            Button(panelState.isPinned ? "Unpin" : "Pin") {
                panelState.togglePin()
            }
            .buttonStyle(.plain)
            .padding(.horizontal, panelState.isPinned ? 8 : 10)
            .padding(.vertical, panelState.isPinned ? 5 : 7)
            .background(Color.white.opacity(panelState.isPinned ? 0.22 : 0.12))
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Button(panelState.isPinned ? (recorder.isPaused ? "▶" : "Ⅱ") : (recorder.isPaused ? "Resume" : "Pause")) {
                if recorder.isPaused {
                    recorder.resume()
                } else {
                    recorder.pause()
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, panelState.isPinned ? 8 : 10)
            .padding(.vertical, panelState.isPinned ? 5 : 7)
            .background(Color.white.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Button(panelState.isPinned ? "■" : "Stop") {
                Task {
                    await recorder.stop()
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, panelState.isPinned ? 9 : 12)
            .padding(.vertical, panelState.isPinned ? 5 : 7)
            .background(Color.red)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .keyboardShortcut(.defaultAction)
        }
        .foregroundStyle(.white)
        .padding(panelState.isPinned ? 10 : 16)
        .frame(width: panelState.isPinned ? FloatingPanelState.pinnedSize.width : FloatingPanelState.normalSize.width)
        .background(Color.black)
        .animation(.easeInOut(duration: 0.18), value: panelState.isPinned)
        .onHover { isHovering in
            panelState.setHovering(isHovering)
        }
    }
}

final class FloatingPanelState: ObservableObject {
    static let normalSize = NSSize(width: 460, height: 92)
    static let pinnedSize = NSSize(width: 260, height: 54)

    @Published var isPinned = false
    @Published var isHovering = false
    var onPinChanged: ((Bool) -> Void)?
    var onHoverChanged: ((Bool) -> Void)?

    func togglePin() {
        isPinned.toggle()
        onPinChanged?(isPinned)
    }

    func setHovering(_ isHovering: Bool) {
        self.isHovering = isHovering
        onHoverChanged?(isHovering)
    }
}

final class FloatingControlPanel {
    private var panel: NSPanel?
    private let state = FloatingPanelState()

    func show(recorder: LowFpsRecorder, pinned: Bool) {
        if let panel {
            panel.orderFrontRegardless()
            return
        }

        state.isPinned = pinned
        state.isHovering = true
        state.onPinChanged = { [weak self] isPinned in
            self?.applyPinnedState(isPinned)
        }
        state.onHoverChanged = { [weak self] isHovering in
            self?.applyPanelOpacity(isHovering: isHovering)
        }

        let hostingView = NSHostingView(rootView: FloatingRecorderView(recorder: recorder, panelState: state))
        let panel = NSPanel(
            contentRect: NSRect(origin: .zero, size: pinned ? FloatingPanelState.pinnedSize : FloatingPanelState.normalSize),
            styleMask: [.titled, .utilityWindow, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        panel.title = "Simprecord Controls"
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.backgroundColor = .black
        panel.isOpaque = true
        panel.contentView = hostingView
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.isMovableByWindowBackground = true
        panel.level = .floating
        panel.collectionBehavior = [.fullScreenAuxiliary]
        panel.standardWindowButton(.miniaturizeButton)?.isHidden = true
        panel.standardWindowButton(.zoomButton)?.isHidden = true
        panel.center()
        self.panel = panel
        applyPinnedState(pinned, panel: panel)
        panel.orderFrontRegardless()
    }

    func close() {
        panel?.close()
        panel = nil
    }

    private func applyPinnedState(_ isPinned: Bool) {
        guard let panel else { return }
        applyPinnedState(isPinned, panel: panel)
    }

    private func applyPinnedState(_ isPinned: Bool, panel: NSPanel) {
        if isPinned {
            panel.level = .screenSaver
            panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        } else {
            panel.level = .floating
            panel.collectionBehavior = [.fullScreenAuxiliary]
        }
        resizePanel(panel, to: isPinned ? FloatingPanelState.pinnedSize : FloatingPanelState.normalSize)
        applyPanelOpacity(isHovering: state.isHovering)
        panel.orderFrontRegardless()
    }

    private func applyPanelOpacity(isHovering: Bool) {
        guard let panel else { return }
        let targetAlpha: CGFloat = state.isPinned && !isHovering ? 0.1 : 1
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.18
            panel.animator().alphaValue = targetAlpha
        }
    }

    private func resizePanel(_ panel: NSPanel, to size: NSSize) {
        var frame = panel.frame
        frame.origin.y += frame.height - size.height
        frame.size = size
        panel.setFrame(frame, display: true, animate: true)
    }
}

final class LowFpsRecorder: NSObject, ObservableObject {
    @Published var isRecording = false
    @Published var status = "Choose a frame rate, then start recording."
    @Published var lastError: String?
    @Published var framesWritten: Int64 = 0
    @Published var startedAt: Date?
    @Published var lastSavedURL: URL?
    @Published var elapsedSeconds = 0
    @Published var fileSizeText = "0 KB"
    @Published var isPaused = false

    private let sampleQueue = DispatchQueue(label: "simprecord.samples")
    private let cameraQueue = DispatchQueue(label: "simprecord.camera")
    private let cameraBufferLock = NSLock()
    private let ciContext = CIContext()
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "com.jackywine.simprecord", category: "Recorder")
    private var stream: SCStream?
    private var writer: AVAssetWriter?
    private var writerInput: AVAssetWriterInput?
    private var audioInput: AVAssetWriterInput?
    private var pixelBufferAdaptor: AVAssetWriterInputPixelBufferAdaptor?
    private var cameraSession: AVCaptureSession?
    private var cameraOutput: AVCaptureVideoDataOutput?
    private var latestCameraBuffer: CVPixelBuffer?
    private var frameDuration = CMTime(value: 1, timescale: 2)
    private var frameCount: Int64 = 0
    private var introFrameMode = IntroFrameMode.none
    private var didWriteIntroFrame = false
    private var introFramePreviewPosition = 0.0
    private var introBufferedFrames: [CVPixelBuffer] = []
    private var introBufferFrameCount = 0
    private var introHoldFrameCount = 0
    private var cameraOverlayEnabled = false
    private var cameraOverlayPosition = CameraOverlayPosition.bottomRight
    private var cameraOverlayMirrored = true
    private var cameraOverlaySize = 0.24
    private var cameraOverlayCornerRadius: CGFloat = 24
    private var outputURL: URL?
    private var recordSystemAudio = false
    private var audioStartTime: CMTime?
    private var isStopping = false
    private var isPausedForSamples = false
    private var activeStartedAt: Date?
    private var accumulatedElapsed: TimeInterval = 0
    private var statusTimer: Timer?
    private var sizeTick = 0

    var elapsedText: String {
        String(format: "%02d:%02d", elapsedSeconds / 60, elapsedSeconds % 60)
    }

    @MainActor
    func start(
        fps: Int,
        saveDirectory: URL,
        displayID: Int,
        quality: VideoQuality,
        playbackSpeed: Double,
        recordSystemAudio: Bool,
        introFrameMode: IntroFrameMode,
        introFramePreviewPosition: Double,
        cameraOverlayEnabled: Bool,
        cameraOverlayPosition: CameraOverlayPosition,
        cameraOverlayMirrored: Bool,
        cameraOverlaySize: Double,
        cameraOverlayCornerRadius: Double
    ) async {
        do {
            let captureFps = min(max(fps, 1), 30)
            let effectivePlaybackSpeed = recordSystemAudio ? 1.0 : playbackSpeed
            lastError = nil
            framesWritten = 0
            startedAt = nil
            lastSavedURL = nil
            elapsedSeconds = 0
            fileSizeText = "0 KB"
            isPaused = false
            didWriteIntroFrame = false
            introBufferedFrames = []
            accumulatedElapsed = 0
            activeStartedAt = nil
            self.cameraOverlayEnabled = cameraOverlayEnabled
            self.cameraOverlayPosition = cameraOverlayPosition
            self.cameraOverlayMirrored = cameraOverlayMirrored
            self.cameraOverlaySize = min(max(cameraOverlaySize, 0.12), 0.36)
            self.cameraOverlayCornerRadius = CGFloat(min(max(cameraOverlayCornerRadius, 0), 96))
            self.recordSystemAudio = recordSystemAudio
            self.audioStartTime = nil
            clearCameraBuffer()
            status = "Preparing screen capture..."

            guard CGPreflightScreenCaptureAccess() || CGRequestScreenCaptureAccess() else {
                throw RecorderError.screenCaptureDenied
            }

            if cameraOverlayEnabled {
                status = "Preparing camera overlay..."
                try await startCameraOverlay()
            }

            let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
            guard let display = content.displays.first(where: { Int($0.displayID) == displayID }) ?? content.displays.first else {
                throw RecorderError.noDisplay
            }

            try Self.prepareOutputDirectory(saveDirectory)
            let url = Self.makeOutputURL(in: saveDirectory)
            let writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
            let captureSize = Self.captureSize(for: display)
            let width = captureSize.width
            let height = captureSize.height
            let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
                AVVideoCodecKey: AVVideoCodecType.h264,
                AVVideoWidthKey: width,
                AVVideoHeightKey: height,
                AVVideoCompressionPropertiesKey: [
                    AVVideoAverageBitRateKey: Self.videoBitRate(width: width, height: height, quality: quality),
                    AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
                ]
            ])
            input.expectsMediaDataInRealTime = true
            guard writer.canAdd(input) else {
                throw RecorderError.cannotAddVideoInput
            }
            writer.add(input)

            let audioInput = AVAssetWriterInput(mediaType: .audio, outputSettings: [
                AVFormatIDKey: kAudioFormatMPEG4AAC,
                AVNumberOfChannelsKey: 2,
                AVSampleRateKey: 48_000,
                AVEncoderBitRateKey: 192_000
            ])
            audioInput.expectsMediaDataInRealTime = true
            if recordSystemAudio {
                guard writer.canAdd(audioInput) else {
                    throw RecorderError.cannotAddAudioInput
                }
                writer.add(audioInput)
            }

            let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
                kCVPixelBufferWidthKey as String: width,
                kCVPixelBufferHeightKey as String: height,
                kCVPixelBufferCGImageCompatibilityKey as String: true,
                kCVPixelBufferCGBitmapContextCompatibilityKey as String: true,
                kCVPixelBufferIOSurfacePropertiesKey as String: [:]
            ])

            let config = SCStreamConfiguration()
            config.width = width
            config.height = height
            config.minimumFrameInterval = CMTime(value: 1, timescale: CMTimeScale(captureFps))
            config.pixelFormat = kCVPixelFormatType_32BGRA
            config.queueDepth = 3
            config.showsCursor = true
            config.capturesAudio = recordSystemAudio

            let filter = SCContentFilter(display: display, excludingApplications: [], exceptingWindows: [])
            let stream = SCStream(filter: filter, configuration: config, delegate: self)
            try stream.addStreamOutput(self, type: .screen, sampleHandlerQueue: sampleQueue)
            if recordSystemAudio {
                try stream.addStreamOutput(self, type: .audio, sampleHandlerQueue: sampleQueue)
            }

            self.outputURL = url
            self.writer = writer
            self.writerInput = input
            self.audioInput = recordSystemAudio ? audioInput : nil
            self.pixelBufferAdaptor = adaptor
            self.stream = stream
            self.frameDuration = Self.outputFrameDuration(captureFps: captureFps, playbackSpeed: effectivePlaybackSpeed)
            self.frameCount = 0
            self.introFrameMode = introFrameMode
            self.didWriteIntroFrame = false
            self.introFramePreviewPosition = min(max(introFramePreviewPosition, 0), 1)
            self.introBufferedFrames = []
            self.introBufferFrameCount = max(1, captureFps)
            self.introHoldFrameCount = max(1, Int(ceil(1 / CMTimeGetSeconds(self.frameDuration))))
            self.isStopping = false
            self.isPausedForSamples = false

            guard writer.startWriting() else {
                throw writer.error ?? RecorderError.cannotStartWriting
            }
            writer.startSession(atSourceTime: .zero)
            try await stream.startCapture()
            isRecording = true
            startedAt = Date()
            activeStartedAt = startedAt
            startStatusTimer()
            let audioText = recordSystemAudio ? ", with system audio" : ""
            status = "Recording \(width)x\(height) at \(captureFps) fps, export \(String(format: "%.1fx", effectivePlaybackSpeed))\(audioText). Output will save to \(url.path)."
        } catch {
            fail(error)
        }
    }

    @MainActor
    func pause() {
        guard isRecording, !isPaused else { return }
        if let activeStartedAt {
            accumulatedElapsed += Date().timeIntervalSince(activeStartedAt)
        }
        self.activeStartedAt = nil
        isPaused = true
        status = "Paused. Click Resume to continue writing frames."
        sampleQueue.async {
            self.isPausedForSamples = true
        }
        refreshElapsed()
        refreshFileSize()
    }

    @MainActor
    func resume() {
        guard isRecording, isPaused else { return }
        activeStartedAt = Date()
        isPaused = false
        status = "Recording resumed."
        sampleQueue.async {
            self.isPausedForSamples = false
        }
    }

    @MainActor
    func stop() async {
        guard let stream else { return }
        if !isPaused, let activeStartedAt {
            accumulatedElapsed += Date().timeIntervalSince(activeStartedAt)
        }
        activeStartedAt = nil
        status = "Finishing file..."
        isRecording = false
        stopStatusTimer()

        do {
            try await stream.stopCapture()
        } catch {
            fail(error)
        }

        try? stream.removeStreamOutput(self, type: .screen)
        if recordSystemAudio {
            try? stream.removeStreamOutput(self, type: .audio)
        }

        let result = await withCheckedContinuation { continuation in
            sampleQueue.async {
                self.isStopping = true

                guard let writer = self.writer else {
                    continuation.resume(returning: RecorderResult.stopped)
                    return
                }

                switch writer.status {
                case .writing:
                    self.writerInput?.markAsFinished()
                    self.audioInput?.markAsFinished()
                    writer.finishWriting {
                        continuation.resume(returning: writer.status == .completed ? .saved : .failed(writer.error))
                    }
                case .unknown:
                    writer.cancelWriting()
                    continuation.resume(returning: .noFrames)
                case .failed, .cancelled:
                    continuation.resume(returning: .failed(writer.error))
                case .completed:
                    continuation.resume(returning: .saved)
                @unknown default:
                    writer.cancelWriting()
                    continuation.resume(returning: .failed(writer.error))
                }
            }
        }

        let url = outputURL
        self.stream = nil
        self.writer = nil
        self.writerInput = nil
        self.audioInput = nil
        self.pixelBufferAdaptor = nil
        self.frameCount = 0
        self.didWriteIntroFrame = false
        self.introBufferedFrames = []
        self.introBufferFrameCount = 0
        self.introHoldFrameCount = 0
        self.outputURL = nil
        self.recordSystemAudio = false
        self.audioStartTime = nil
        self.isStopping = false
        self.startedAt = nil
        self.isPaused = false
        self.isPausedForSamples = false
        self.activeStartedAt = nil
        self.accumulatedElapsed = 0
        self.cameraOverlayEnabled = false
        self.cameraOverlayPosition = .bottomRight
        self.cameraOverlayMirrored = true
        self.cameraOverlaySize = 0.24
        self.cameraOverlayCornerRadius = 24
        stopCameraOverlay()

        switch result {
        case .saved:
            if let url, let size = Self.fileSize(at: url), size > 0 {
                lastSavedURL = url
                status = "Saved \(framesWritten) frames (\(Self.formatBytes(size))): \(url.path)"
            } else if let url {
                lastError = "The recording finished, but no playable file was written at \(url.path)."
                status = lastError ?? "The recording could not be finalized."
            } else {
                status = "Stopped."
            }
        case .noFrames:
            status = "Stopped before any screen frames were captured."
        case .failed(let error):
            lastError = error?.localizedDescription ?? "The recording could not be finalized."
            status = lastError ?? "The recording could not be finalized."
        default:
            status = "Stopped."
        }
    }

    private func fail(_ error: Error) {
        lastError = error.localizedDescription
        status = error.localizedDescription
        isRecording = false
        startedAt = nil
        isPaused = false
        stopStatusTimer()
        recordSystemAudio = false
        audioStartTime = nil
        cameraOverlayEnabled = false
        cameraOverlayPosition = .bottomRight
        cameraOverlayMirrored = true
        cameraOverlaySize = 0.24
        cameraOverlayCornerRadius = 24
        stopCameraOverlay()
    }

    private static func makeOutputURL(in directory: URL) -> URL {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd-HH-mm-ss"
        let name = "Simprecord-\(formatter.string(from: Date())).mp4"
        return directory.appendingPathComponent(name)
    }

    private static func prepareOutputDirectory(_ directory: URL) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: directory.path, isDirectory: &isDirectory),
              isDirectory.boolValue,
              FileManager.default.isWritableFile(atPath: directory.path) else {
            throw RecorderError.outputDirectoryUnavailable(directory.path)
        }
    }

    private static func captureSize(for display: SCDisplay) -> (width: Int, height: Int) {
        let displayID = CGDirectDisplayID(display.displayID)
        let pixelWidth = CGDisplayPixelsWide(displayID)
        let pixelHeight = CGDisplayPixelsHigh(displayID)
        if pixelWidth > 0, pixelHeight > 0 {
            return (pixelWidth, pixelHeight)
        }
        return (display.width, display.height)
    }

    private static func videoBitRate(width: Int, height: Int, quality: VideoQuality) -> Int {
        let pixels = width * height
        return max(8_000_000, min(60_000_000, pixels * quality.bitsPerPixel))
    }

    private static func outputFrameDuration(captureFps: Int, playbackSpeed: Double) -> CMTime {
        let speed = min(max(playbackSpeed, 1), 30)
        return CMTime(seconds: 1 / (Double(captureFps) * speed), preferredTimescale: 60_000)
    }

    private static func fileSize(at url: URL) -> UInt64? {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: url.path) else {
            return nil
        }
        return attributes[.size] as? UInt64
    }

    private static func formatBytes(_ bytes: UInt64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(bytes))
    }

    private static func requestCameraAccess() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .video)
        case .denied, .restricted:
            return false
        @unknown default:
            return false
        }
    }

    private func startCameraOverlay() async throws {
        guard await Self.requestCameraAccess() else {
            throw RecorderError.cameraDenied
        }

        try await withCheckedThrowingContinuation { continuation in
            cameraQueue.async {
                do {
                    let session = AVCaptureSession()
                    session.beginConfiguration()
                    session.sessionPreset = .hd1280x720

                    guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front)
                        ?? AVCaptureDevice.default(for: .video) else {
                        throw RecorderError.noCamera
                    }

                    let cameraInput = try AVCaptureDeviceInput(device: device)
                    guard session.canAddInput(cameraInput) else {
                        throw RecorderError.cannotStartCamera
                    }
                    session.addInput(cameraInput)

                    let output = AVCaptureVideoDataOutput()
                    output.videoSettings = [
                        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
                    ]
                    output.alwaysDiscardsLateVideoFrames = true
                    output.setSampleBufferDelegate(self, queue: self.cameraQueue)
                    guard session.canAddOutput(output) else {
                        throw RecorderError.cannotStartCamera
                    }
                    session.addOutput(output)

                    if let connection = output.connection(with: .video),
                       connection.isVideoMirroringSupported {
                        connection.isVideoMirrored = false
                    }

                    session.commitConfiguration()
                    session.startRunning()
                    self.cameraSession = session
                    self.cameraOutput = output
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    private func stopCameraOverlay() {
        clearCameraBuffer()
        let session = cameraSession
        let output = cameraOutput
        cameraSession = nil
        cameraOutput = nil
        cameraQueue.async {
            output?.setSampleBufferDelegate(nil, queue: nil)
            session?.stopRunning()
        }
    }

    private func clearCameraBuffer() {
        cameraBufferLock.lock()
        latestCameraBuffer = nil
        cameraBufferLock.unlock()
    }

    private func currentCameraBuffer() -> CVPixelBuffer? {
        cameraBufferLock.lock()
        let buffer = latestCameraBuffer
        cameraBufferLock.unlock()
        return buffer
    }

    private func frameForWriting(screenBuffer: CVPixelBuffer) -> CVPixelBuffer? {
        let screenImage = CIImage(cvPixelBuffer: screenBuffer)
        let screenExtent = screenImage.extent
        guard let outputBuffer = makePixelBuffer(
            width: max(1, Int(screenExtent.width.rounded())),
            height: max(1, Int(screenExtent.height.rounded()))
        ) else {
            return nil
        }
        var composed = screenImage

        if cameraOverlayEnabled,
           let cameraBuffer = currentCameraBuffer() {
            var cameraImage = CIImage(cvPixelBuffer: cameraBuffer)
            let cameraExtent = cameraImage.extent
            guard cameraExtent.width > 0, cameraExtent.height > 0 else {
                ciContext.render(screenImage, to: outputBuffer, bounds: screenExtent, colorSpace: CGColorSpaceCreateDeviceRGB())
                return outputBuffer
            }

            if cameraOverlayMirrored {
                cameraImage = cameraImage
                    .transformed(by: CGAffineTransform(scaleX: -1, y: 1))
                    .transformed(by: CGAffineTransform(translationX: cameraExtent.width, y: 0))
            }

            let padding = max(24, screenExtent.width * 0.018)
            let overlayScale = CGFloat(min(max(cameraOverlaySize, 0.12), 0.36))
            var overlayWidth = min(screenExtent.width * overlayScale, 760)
            var overlayHeight = overlayWidth * cameraExtent.height / cameraExtent.width
            let maxOverlayHeight = screenExtent.height * 0.42
            if overlayHeight > maxOverlayHeight {
                overlayHeight = maxOverlayHeight
                overlayWidth = overlayHeight * cameraExtent.width / cameraExtent.height
            }

            let overlayRect = cameraOverlayPosition.rect(
                in: screenExtent,
                size: CGSize(width: overlayWidth, height: overlayHeight),
                padding: padding
            )
            let scale = max(overlayRect.width / cameraExtent.width, overlayRect.height / cameraExtent.height)
            let scaledCamera = cameraImage.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
            let scaledExtent = scaledCamera.extent
            let positionedCamera = scaledCamera
                .transformed(by: CGAffineTransform(
                    translationX: overlayRect.midX - scaledExtent.midX,
                    y: overlayRect.midY - scaledExtent.midY
                ))
                .cropped(to: overlayRect)

            let roundedCamera = roundedOverlayImage(positionedCamera, rect: overlayRect, radius: cameraOverlayCornerRadius)
            composed = roundedCamera.composited(over: screenImage)
        }

        ciContext.render(composed, to: outputBuffer, bounds: screenExtent, colorSpace: CGColorSpaceCreateDeviceRGB())
        return outputBuffer
    }

    private func roundedOverlayImage(_ image: CIImage, rect: CGRect, radius: CGFloat) -> CIImage {
        let clampedRadius = min(max(radius, 0), min(rect.width, rect.height) / 2)
        guard clampedRadius > 0,
              let maskFilter = CIFilter(name: "CIRoundedRectangleGenerator") else {
            return image
        }

        maskFilter.setValue(CIVector(cgRect: rect), forKey: "inputExtent")
        maskFilter.setValue(clampedRadius, forKey: "inputRadius")
        maskFilter.setValue(CIColor(red: 1, green: 1, blue: 1, alpha: 1), forKey: "inputColor")

        guard let mask = maskFilter.outputImage?.cropped(to: rect),
              let blendFilter = CIFilter(name: "CIBlendWithAlphaMask") else {
            return image
        }

        blendFilter.setValue(image, forKey: kCIInputImageKey)
        blendFilter.setValue(CIImage(color: CIColor(red: 0, green: 0, blue: 0, alpha: 0)).cropped(to: rect), forKey: kCIInputBackgroundImageKey)
        blendFilter.setValue(mask, forKey: kCIInputMaskImageKey)
        return blendFilter.outputImage?.cropped(to: rect) ?? image
    }

    private func copiedFrameForBuffering(_ frameBuffer: CVPixelBuffer) -> CVPixelBuffer? {
        let width = CVPixelBufferGetWidth(frameBuffer)
        let height = CVPixelBufferGetHeight(frameBuffer)
        guard let outputBuffer = makePixelBuffer(width: width, height: height) else {
            return nil
        }

        let image = CIImage(cvPixelBuffer: frameBuffer)
        ciContext.render(image, to: outputBuffer, bounds: image.extent, colorSpace: CGColorSpaceCreateDeviceRGB())
        return outputBuffer
    }

    private func makePixelBuffer(width: Int, height: Int) -> CVPixelBuffer? {
        var outputBuffer: CVPixelBuffer?
        let attributes: [CFString: Any] = [
            kCVPixelBufferPixelFormatTypeKey: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey: width,
            kCVPixelBufferHeightKey: height,
            kCVPixelBufferCGImageCompatibilityKey: true,
            kCVPixelBufferCGBitmapContextCompatibilityKey: true,
            kCVPixelBufferIOSurfacePropertiesKey: [:]
        ]
        let status = CVPixelBufferCreate(
            kCFAllocatorDefault,
            width,
            height,
            kCVPixelFormatType_32BGRA,
            attributes as CFDictionary,
            &outputBuffer
        )
        guard status == kCVReturnSuccess else {
            return nil
        }
        return outputBuffer
    }

    private func startStatusTimer() {
        stopStatusTimer()
        sizeTick = 0
        refreshElapsed()
        refreshFileSize()
        statusTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.refreshElapsed()
            self.sizeTick += 1
            if self.sizeTick >= 3 {
                self.sizeTick = 0
                self.refreshFileSize()
            }
        }
    }

    private func stopStatusTimer() {
        statusTimer?.invalidate()
        statusTimer = nil
    }

    private func refreshElapsed() {
        let activeElapsed = activeStartedAt.map { Date().timeIntervalSince($0) } ?? 0
        elapsedSeconds = max(0, Int(accumulatedElapsed + activeElapsed))
    }

    private func refreshFileSize() {
        guard let outputURL, let size = Self.fileSize(at: outputURL) else {
            fileSizeText = "0 KB"
            return
        }
        fileSizeText = Self.formatBytes(size)
    }
}

extension LowFpsRecorder: SCStreamOutput, SCStreamDelegate {
    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
        guard sampleBuffer.isValid,
              !isStopping,
              !isPausedForSamples,
              let writer,
              writer.status == .writing else {
            return
        }

        if type == .audio {
            appendAudioSampleBuffer(sampleBuffer, writer: writer)
            return
        }

        guard type == .screen,
              let input = writerInput,
              let adaptor = pixelBufferAdaptor,
              let imageBuffer = sampleBuffer.imageBuffer,
              input.isReadyForMoreMediaData,
              isCompleteFrame(sampleBuffer) else {
            return
        }

        autoreleasepool {
            guard let frameBuffer = frameForWriting(screenBuffer: imageBuffer) else {
                if writer.status == .writing {
                    cancelWritingAfterAppendFailure(
                        writer,
                        message: "Failed to create composed screen frame buffer."
                    )
                }
                return
            }

            if introFrameMode == .firstCapturedFrame, !didWriteIntroFrame {
                guard let bufferedFrame = copiedFrameForBuffering(frameBuffer) else {
                    cancelWritingAfterAppendFailure(
                        writer,
                        message: "Failed to copy intro buffer frame."
                    )
                    return
                }
                introBufferedFrames.append(bufferedFrame)

                guard introBufferedFrames.count >= introBufferFrameCount else {
                    return
                }

                let selectedIndex = min(
                    introBufferedFrames.count - 1,
                    max(0, Int(round(Double(introBufferedFrames.count - 1) * introFramePreviewPosition)))
                )
                let selectedFrame = introBufferedFrames[selectedIndex]

                for _ in 0..<introHoldFrameCount {
                    guard let heldFrame = copiedFrameForBuffering(selectedFrame),
                          appendFrame(heldFrame, adaptor: adaptor, input: input, writer: writer) else {
                        cancelWritingAfterAppendFailure(
                            writer,
                            message: "Failed to append held intro frame."
                        )
                        return
                    }
                }

                for bufferedFrame in introBufferedFrames {
                    guard appendFrame(bufferedFrame, adaptor: adaptor, input: input, writer: writer) else {
                        cancelWritingAfterAppendFailure(
                            writer,
                            message: "Failed to append buffered intro frame."
                        )
                        return
                    }
                }

                introBufferedFrames = []
                didWriteIntroFrame = true
                publishFramesWritten()
                return
            }

            if appendFrame(frameBuffer, adaptor: adaptor, input: input, writer: writer) {
                publishFramesWritten()
            } else if writer.status == .writing {
                cancelWritingAfterAppendFailure(
                    writer,
                    message: "Failed to append composed screen frame."
                )
            }
        }
    }

    private func appendFrame(
        _ frameBuffer: CVPixelBuffer,
        adaptor: AVAssetWriterInputPixelBufferAdaptor,
        input: AVAssetWriterInput,
        writer: AVAssetWriter
    ) -> Bool {
        guard writer.status == .writing,
              input.isReadyForMoreMediaData else {
            return false
        }
        let presentationTime = CMTimeMultiply(frameDuration, multiplier: Int32(frameCount))
        guard adaptor.append(frameBuffer, withPresentationTime: presentationTime) else {
            logger.error(
                "appendFrame failed. status=\(writer.status.rawValue, privacy: .public) ready=\(input.isReadyForMoreMediaData, privacy: .public) frameCount=\(self.frameCount, privacy: .public) time=\(presentationTime.seconds, privacy: .public) size=\(CVPixelBufferGetWidth(frameBuffer), privacy: .public)x\(CVPixelBufferGetHeight(frameBuffer), privacy: .public) pixelFormat=\(CVPixelBufferGetPixelFormatType(frameBuffer), privacy: .public) writerError=\(writer.error?.localizedDescription ?? "none", privacy: .public)"
            )
            return false
        }
        frameCount += 1
        return true
    }

    private func appendAudioSampleBuffer(_ sampleBuffer: CMSampleBuffer, writer: AVAssetWriter) {
        guard recordSystemAudio,
              let audioInput,
              audioInput.isReadyForMoreMediaData else {
            return
        }

        let presentationTime = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
        if audioStartTime == nil {
            audioStartTime = presentationTime
        }
        guard let audioStartTime else { return }

        let outputTime = CMTimeSubtract(presentationTime, audioStartTime)
        var timing = CMSampleTimingInfo(
            duration: CMSampleBufferGetDuration(sampleBuffer),
            presentationTimeStamp: outputTime,
            decodeTimeStamp: .invalid
        )
        var retimedBuffer: CMSampleBuffer?
        let status = CMSampleBufferCreateCopyWithNewTiming(
            allocator: kCFAllocatorDefault,
            sampleBuffer: sampleBuffer,
            sampleTimingEntryCount: 1,
            sampleTimingArray: &timing,
            sampleBufferOut: &retimedBuffer
        )

        guard status == noErr,
              let retimedBuffer,
              audioInput.append(retimedBuffer) else {
            if writer.status == .writing {
                cancelWritingAfterAppendFailure(
                    writer,
                    message: "Failed to append retimed audio sample buffer."
                )
            }
            return
        }
    }

    private func publishFramesWritten() {
        let frames = frameCount
        DispatchQueue.main.async {
            self.framesWritten = frames
        }
    }

    private func cancelWritingAfterAppendFailure(_ writer: AVAssetWriter, message: String) {
        logger.error(
            "\(message, privacy: .public) writerStatus=\(writer.status.rawValue, privacy: .public) writerError=\(writer.error?.localizedDescription ?? "none", privacy: .public) framesWritten=\(self.frameCount, privacy: .public)"
        )
        if writer.status == .writing {
            writer.cancelWriting()
            DispatchQueue.main.async {
                let fallbackError: Error = RecorderError.cannotAppendFrame(message)
                self.fail(writer.error ?? fallbackError)
            }
        }
    }

    func stream(_ stream: SCStream, didStopWithError error: Error) {
        DispatchQueue.main.async {
            self.fail(error)
        }
    }

    private func isCompleteFrame(_ sampleBuffer: CMSampleBuffer) -> Bool {
        guard let attachments = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, createIfNecessary: false) as? [[SCStreamFrameInfo: Any]],
              let status = attachments.first?[SCStreamFrameInfo.status] as? Int else {
            return true
        }
        return status == SCFrameStatus.complete.rawValue
    }
}

extension LowFpsRecorder: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let imageBuffer = sampleBuffer.imageBuffer else { return }
        cameraBufferLock.lock()
        latestCameraBuffer = imageBuffer
        cameraBufferLock.unlock()
    }
}

enum RecorderResult {
    case saved
    case stopped
    case noFrames
    case failed(Error?)
}

enum RecorderError: LocalizedError {
    case screenCaptureDenied
    case noDisplay
    case cannotAddVideoInput
    case cannotAddAudioInput
    case cannotStartWriting
    case cannotAppendFrame(String)
    case cameraDenied
    case noCamera
    case cannotStartCamera
    case outputDirectoryUnavailable(String)

    var errorDescription: String? {
        switch self {
        case .screenCaptureDenied:
            return "Screen Recording permission is required. Enable Simprecord in System Settings, then quit and reopen the app."
        case .noDisplay:
            return "No display is available to record."
        case .cannotAddVideoInput:
            return "The video writer could not be configured."
        case .cannotAddAudioInput:
            return "The audio writer could not be configured."
        case .cannotStartWriting:
            return "The recording file could not be created."
        case .cannotAppendFrame(let details):
            return "A screen frame could not be written to the recording file. \(details)"
        case .cameraDenied:
            return "Camera permission is required for the camera overlay. Enable Simprecord in System Settings, then quit and reopen the app."
        case .noCamera:
            return "No camera is available for the overlay."
        case .cannotStartCamera:
            return "The camera overlay could not be started."
        case .outputDirectoryUnavailable(let path):
            return "The save folder is not writable: \(path)"
        }
    }
}
