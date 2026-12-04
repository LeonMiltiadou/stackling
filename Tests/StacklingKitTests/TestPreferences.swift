import Foundation

/// Deletes a preferences suite a test created, including the plist `removePersistentDomain` can leave behind.
enum TestPreferences {
    static func file(named name: String) -> URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Preferences/\(name).plist")
    }

    /// Only throwaway suites. The app's own preferences file is never a match.
    static func isThrowaway(_ name: String) -> Bool {
        name.hasPrefix("io.github.stackling.tests.") || name.hasPrefix("StacklingTests-")
    }

    static func delete(_ name: String) {
        guard isThrowaway(name) else { return }
        UserDefaults(suiteName: name)?.removePersistentDomain(forName: name)
        let domain = name as CFString
        if let keys = CFPreferencesCopyKeyList(domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost) as? [String] {
            for key in keys { CFPreferencesSetAppValue(key as CFString, nil, domain) }
        }
        CFPreferencesAppSynchronize(domain)
        let url = file(named: name)
        if FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.removeItem(at: url)
        }
    }
}
