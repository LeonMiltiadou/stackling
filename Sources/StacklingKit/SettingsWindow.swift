import AppKit
import ServiceManagement
import SwiftUI

/// Stackling › Settings (⌘,). Everything you'd tweak once and forget, kept out of the menu bar menu.
@MainActor
final class SettingsWindowController: NSWindowController {
    private static var shared: SettingsWindowController?
    static let size = CGSize(width: 520, height: 460)

    static func show() {
        guard Outside.allows("settings-window") else { return }
        let controller = shared ?? SettingsWindowController()
        shared = controller
        NSApp.activate()
        controller.showWindow(nil)
        controller.window?.makeKeyAndOrderFront(nil)
    }

    private init() {
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: Self.size),
            styleMask: [.titled, .closable],
            backing: .buffered, defer: false
        )
        window.title = "Stackling Settings"
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: SettingsView(model: SettingsModel()))
        window.center()
        super.init(window: window)
    }

    required init?(coder: NSCoder) { fatalError() }
}

extension Notification.Name {
    /// Posted when a setting changes that the app has to act on (shortcuts, the stack's timing).
    static let stacklingSettingsChanged = Notification.Name("StacklingSettingsChanged")
}

/// Settings that need something to happen when they change, not just a stored value.
@MainActor
final class SettingsModel: ObservableObject {
    @Published var saveFolder = ScreenshotPrefs.screenshotFolder

    var shrinkAfter: Double {
        get { AppSettings.shrinkDelay }
        set { AppSettings.shrinkDelay = newValue; changed("shrinkDelay", newValue) }
    }

    var copyOnCapture: Bool {
        get { AppSettings.copyOnCapture }
        set { AppSettings.copyOnCapture = newValue; changed("copyOnCapture", newValue) }
    }

    var showKeystrokes: Bool {
        get { AppSettings.showKeystrokes }
        set {
            AppSettings.showKeystrokes = newValue
            // Ask for the permission now, not in the middle of someone's first recording.
            if newValue { _ = KeystrokeOverlay.hasPermission(prompt: true) }
            changed("showKeystrokes", newValue)
        }
    }

    // Jev

    @Published var jevConnected = Jev.isConfigured
    var jevProvider: String { JevKey.provider()?.name ?? "" }

    func saveJevKey(_ key: String) {
        guard !key.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        JevKey.save(key)
        jevConnected = Jev.isConfigured
        changed("jevKey", "saved")
    }

    func removeJevKey() {
        JevKey.remove()
        jevConnected = false
        changed("jevKey", "removed")
    }

    var jevAutoFile: Bool {
        get { AppSettings.jevAutoFile }
        set { AppSettings.jevAutoFile = newValue; changed("jevAutoFile", newValue) }
    }

    var jevCheckSecrets: Bool {
        get { AppSettings.jevCheckSecrets }
        set { AppSettings.jevCheckSecrets = newValue; changed("jevCheckSecrets", newValue) }
    }

    var jevDescribePictures: Bool {
        get { AppSettings.jevDescribePictures }
        set { AppSettings.jevDescribePictures = newValue; changed("jevDescribePictures", newValue) }
    }

    var canDescribePictures: Bool { jevConnected && PictureDescriber.isAvailable }

    var activityLog: Bool {
        get { UserDefaults.standard.bool(forKey: DefaultsKey.activityLog) }
        set { UserDefaults.standard.set(newValue, forKey: DefaultsKey.activityLog); changed("activityLog", newValue) }
    }

    var jevSpotJunk: Bool {
        get { AppSettings.jevSpotJunk }
        set { AppSettings.jevSpotJunk = newValue; changed("jevSpotJunk", newValue) }
    }

    var claudeModel: String {
        get { AppSettings.claudeModel }
        set { AppSettings.claudeModel = newValue; changed("claudeModel", newValue) }
    }

    /// Where Claude Code was found, for the Library tab. Looked up once per window.
    lazy var claudePath: String? = ClaudeCode.executable()?.path

    var takeOverArea: Bool {
        get { AppSettings.takeOverArea }
        set { AppSettings.takeOverArea = newValue; changed("takeOverArea", newValue) }
    }

    var openAtLogin: Bool {
        get { SMAppService.mainApp.status == .enabled }
        set {
            do {
                if newValue { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            } catch {
                Log.app.error("login-item.failed enabled=\(newValue) error=\(error.localizedDescription, privacy: .public)")
            }
            changed("openAtLogin", newValue)
        }
    }

    var nativeThumbnail: Bool {
        get { ScreenshotPrefs.nativeThumbnailEnabled }
        set {
            ScreenshotPrefs.setNativeThumbnail(newValue)
            AppSettings.keepNativeThumbnail = newValue
            changed("nativeThumbnail", newValue)
        }
    }

    var cleanupUsedDays: Int {
        get { AppSettings.cleanupUsedDays }
        set { AppSettings.cleanupUsedDays = newValue; changed("cleanupUsedDays", newValue) }
    }

    var cleanupUntouchedDays: Int {
        get { AppSettings.cleanupUntouchedDays }
        set { AppSettings.cleanupUntouchedDays = newValue; changed("cleanupUntouchedDays", newValue) }
    }

    var tidyAction: Library.TidyAction {
        get { AppSettings.tidyAction }
        set { AppSettings.tidyAction = newValue; changed("tidyAction", newValue.rawValue) }
    }

    var savesToLibrary: Bool { saveFolder.standardizedFileURL == Library.root.standardizedFileURL }

    func useLibrary() { setFolder(Library.root) }

    func chooseFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.prompt = "Use Folder"
        panel.directoryURL = saveFolder
        if panel.runModal() == .OK, let url = panel.url { setFolder(url) }
    }

    private func setFolder(_ url: URL) {
        ScreenshotPrefs.setScreenshotFolder(url)
        saveFolder = ScreenshotPrefs.screenshotFolder
        changed("saveFolder", saveFolder.path)
    }

    /// Tells the app to act on a changed setting, and logs what changed.
    private func changed(_ name: String, _ value: Any) {
        Log.app.info("setting.changed name=\(name, privacy: .public) value=\(String(describing: value), privacy: .public)")
        // The key's name only: values can be paths or keys.
        ActivityLog.record(.settingChanged, ["name": name])
        objectWillChange.send()
        NotificationCenter.default.post(name: .stacklingSettingsChanged, object: nil)
    }
}

private struct SettingsView: View {
    @ObservedObject var model: SettingsModel
    /// Reopens on the tab you last looked at.
    @AppStorage(DefaultsKey.settingsTab) private var tab = "general"

    var body: some View {
        TabView(selection: $tab) {
            general.tabItem { Label("General", systemImage: "gearshape") }.tag("general")
            library.tabItem { Label("Library", systemImage: "folder") }.tag("library")
            shortcuts.tabItem { Label("Shortcuts", systemImage: "keyboard") }.tag("shortcuts")
        }
        .frame(width: SettingsWindowController.size.width, height: SettingsWindowController.size.height)
    }

    private static func shrinkLabel(_ seconds: Double) -> String {
        switch seconds {
        case 1: return "After 1 second"
        case 0: return "Never"
        default: return "After \(Int(seconds)) seconds"
        }
    }

    // MARK: General

    private var general: some View {
        Form {
            Section {
                Picker("Shrink the stack", selection: Binding(get: { model.shrinkAfter }, set: { model.shrinkAfter = $0 })) {
                    ForEach(AppSettings.shrinkChoices, id: \.self) { seconds in
                        Text(Self.shrinkLabel(seconds)).tag(seconds)
                    }
                }
                Toggle("Copy new shots to the clipboard", isOn: Binding(get: { model.copyOnCapture }, set: { model.copyOnCapture = $0 }))
            } footer: {
                Text("When idle, the stack shrinks into a little box in its corner. Click it to open the stack again.")
            }

            Section {
                Toggle("Show shortcuts I press in recordings", isOn: Binding(get: { model.showKeystrokes }, set: { model.showKeystrokes = $0 }))
            } header: {
                Text("Recording")
            } footer: {
                Text("Shortcuts and keys like ⇧⌘P, ⎋ and ↩ appear as key caps at the bottom of area and full-screen recordings. Plain typing is never shown. Needs the Accessibility permission.")
            }

            Section {
                Toggle("Keep an activity log on this Mac", isOn: Binding(get: { model.activityLog }, set: { model.activityLog = $0 }))
                Button("Show Activity Log in Finder") { NSWorkspace.shared.activateFileViewerSelecting([ActivityLog.fileURL]) }
                    .disabled(!FileManager.default.fileExists(atPath: ActivityLog.fileURL.path))
            } footer: {
                Text("Notes which features you use and how (a key, a button, a menu), and which app each shot was taken in, so Stackling can be tuned to how you really work. Never file names, window titles or anything in your shots, and it never leaves this Mac.")
            }

            Section {
                Toggle("Open at login", isOn: Binding(get: { model.openAtLogin }, set: { model.openAtLogin = $0 }))
                Toggle("Show the macOS floating thumbnail too", isOn: Binding(get: { model.nativeThumbnail }, set: { model.nativeThumbnail = $0 }))
            } footer: {
                Text("Leave the macOS thumbnail off: with it on, macOS waits for its own preview to vanish before saving, so shots reach the stack late.")
            }
        }
        .formStyle(.grouped)
    }

    // MARK: Library

    private var library: some View {
        Form {
            Section {
                LabeledContent("Save to") {
                    HStack(spacing: 6) {
                        Image(nsImage: NSWorkspace.shared.icon(forFile: model.saveFolder.path))
                            .resizable().frame(width: 16, height: 16)
                        Text(displayPath(model.saveFolder)).lineLimit(1).truncationMode(.middle)
                    }
                }
                HStack {
                    if !model.savesToLibrary {
                        Button("Use Stackling Library") { model.useLibrary() }
                    }
                    Button("Choose Folder…") { model.chooseFolder() }
                    Spacer()
                    Button("Show in Finder") { NSWorkspace.shared.open(model.saveFolder) }
                }
            } header: {
                Text("Where shots go")
            } footer: {
                Text("The Stackling Library is Pictures › Stackling. New shots land at the top level; folders you file them into are yours and never tidied.")
            }

            Section {
                Picker("Shots you copied or dragged out", selection: Binding(get: { model.cleanupUsedDays }, set: { model.cleanupUsedDays = $0 })) {
                    Text("Go 1 day later").tag(1)
                    Text("Go 3 days later").tag(3)
                    Text("Go 7 days later").tag(7)
                    Text("Stay").tag(0)
                }
                Picker("Shots you never used", selection: Binding(get: { model.cleanupUntouchedDays }, set: { model.cleanupUntouchedDays = $0 })) {
                    Text("Go after 7 days").tag(7)
                    Text("Go after 14 days").tag(14)
                    Text("Go after 30 days").tag(30)
                    Text("Stay").tag(0)
                }
                Picker("They go to", selection: Binding(get: { model.tidyAction }, set: { model.tidyAction = $0 })) {
                    Text("The Trash").tag(Library.TidyAction.trash)
                    Text("Monthly Archive folders").tag(Library.TidyAction.archive)
                }
                .disabled(model.cleanupUsedDays == 0 && model.cleanupUntouchedDays == 0)
                Button("Move Desktop Screenshots Into the Library…") { Library.offerToClearDesktop(store: .shared) }
            } header: {
                Text("Clearing out")
            } footer: {
                Text("Only loose shots at the top of the library are cleared. Anything you've filed, edited, pinned or kept (press K on a card) stays, as does anything still on the stack. See what's going next under Leaving Soon in the library. The Trash keeps things for 30 days.")
            }

            Section {
                LabeledContent("Claude Code") {
                    if let path = model.claudePath {
                        Label(displayPath(URL(fileURLWithPath: path)), systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.secondary)
                    } else {
                        Link("Not installed. Get it", destination: URL(string: "https://claude.com/claude-code")!)
                    }
                }
                Picker("Model", selection: Binding(get: { model.claudeModel }, set: { model.claudeModel = $0 })) {
                    Text("Haiku (fastest)").tag("haiku")
                    Text("Sonnet (best names)").tag("sonnet")
                    Text("Opus").tag("opus")
                }
                Button("Tidy with Claude…") { GroomWindowController.show() }
                    .disabled(model.claudePath == nil)
            } header: {
                Text("Claude")
            } footer: {
                Text("Claude looks at your loose screenshots and suggests a name and a folder for each. You review everything before anything moves. Card menus also have Name with Claude.")
            }

            JevSettings(model: model)
        }
        .formStyle(.grouped)
    }

    // MARK: Shortcuts

    private var shortcuts: some View {
        Form {
            Section("Capture") {
                ForEach(HotKeys.Key.allCases, id: \.self) { key in
                    shortcut(key.label, key.summary)
                }
                Toggle("Use Stackling for \(HotKeys.Key.four.label)", isOn: Binding(get: { model.takeOverArea }, set: { model.takeOverArea = $0 }))
            }
            Section {
                ForEach(CardKeys.reference, id: \.keys) { row in
                    shortcut(row.keys, row.summary)
                }
            } header: {
                Text("While pointing at a card")
            } footer: {
                Text("These only work while your mouse is on a card and has moved in the last few seconds, so they never get in the way of your typing.")
            }
        }
        .formStyle(.grouped)
    }

    private func shortcut(_ keys: String, _ what: String) -> some View {
        LabeledContent(what) {
            Text(keys)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .padding(.horizontal, 7)
                .padding(.vertical, 2)
                .background(RoundedRectangle(cornerRadius: 5).fill(Color.primary.opacity(0.08)))
        }
    }

    private func displayPath(_ url: URL) -> String {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        return url.path.hasPrefix(home) ? "~" + url.path.dropFirst(home.count) : url.path
    }
}

/// Settings › Library › Jev: a key (kept in the Keychain) and a switch for each thing Jev helps with.
private struct JevSettings: View {
    @ObservedObject var model: SettingsModel
    @State private var key = ""

    var body: some View {
        Section {
            if model.jevConnected {
                LabeledContent("Connected") {
                    HStack(spacing: 8) {
                        Label(model.jevProvider.isEmpty ? "Key saved" : "via \(model.jevProvider)", systemImage: "checkmark.circle.fill").foregroundStyle(.secondary)
                        Button("Remove Key") { model.removeJevKey() }
                    }
                }
            } else {
                HStack {
                    SecureField("TypeSafe or OpenRouter key", text: $key)
                    Button("Save") { model.saveJevKey(key); key = "" }.disabled(key.isEmpty)
                }
            }
            Toggle("File new shots into the right folder", isOn: Binding(get: { model.jevAutoFile }, set: { model.jevAutoFile = $0 }))
                .disabled(!model.jevConnected)
            Toggle(isOn: Binding(get: { model.jevDescribePictures }, set: { model.jevDescribePictures = $0 })) {
                Text("Describe shots with no words")
                Text(model.canDescribePictures || !model.jevConnected
                     ? "Sends a small copy of the picture to a vision model, only when there are next to no words to go on."
                     : "Needs an OpenRouter key.")
            }
            .padding(.leading, 20)
            .disabled(!model.canDescribePictures || !model.jevAutoFile)
            Toggle("Double-check Hide Secrets", isOn: Binding(get: { model.jevCheckSecrets }, set: { model.jevCheckSecrets = $0 }))
                .disabled(!model.jevConnected)
            Toggle("Spot junk when tidying", isOn: Binding(get: { model.jevSpotJunk }, set: { model.jevSpotJunk = $0 }))
                .disabled(!model.jevConnected)
        } header: {
            Text("Jev")
        } footer: {
            Text("Jev makes quick yes-or-no and pick-one decisions, in well under a second for a fraction of a penny. It sees text, never the picture: the words in a shot, the app and window title it came from, and which of your filed shots it looks like (worked out on this Mac). Hide Secrets sends a masked description, never the secret itself. New shots are only filed when Jev is sure, and junk is only suggested: nothing is binned unless you tick it.")
        }
    }
}
