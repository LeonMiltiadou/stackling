import AppKit
import Foundation
import Testing
@testable import StacklingKit

@Suite struct SettingsTests {
    @Test func registeredDefaultsMatchTheFirstLaunchExperience() throws {
        let suite = try TestPreferences.make()
        defer { suite.remove() }
        let defaults = suite.defaults

        defaults.set(2.0, forKey: DefaultsKey.shrinkDelay)
        AppSettings.registerDefaults(in: defaults)
        #expect(defaults.double(forKey: DefaultsKey.shrinkDelay) == 2, "a saved shrink delay is left alone")
        defaults.removeObject(forKey: DefaultsKey.shrinkDelay)
        #expect(defaults.double(forKey: DefaultsKey.shrinkDelay) == 10)
        #expect(AppSettings.shrinkChoices == [1, 2, 5, 10, 0])
        #expect(defaults.integer(forKey: DefaultsKey.tidyAfterDays) == 14, "untouched shots go after two weeks")
        #expect(defaults.integer(forKey: DefaultsKey.cleanupUsedDays) == 3, "used shots go three days after their last use")
        #expect(defaults.bool(forKey: DefaultsKey.takeOverArea))
        #expect(!defaults.bool(forKey: DefaultsKey.copyOnCapture))
        #expect(!defaults.bool(forKey: DefaultsKey.keepNativeThumbnail))
    }

    @Test func captureShortcutsReadLikeTheMenu() {
        #expect(HotKeys.Key.allCases.map(\.label) == ["⇧⌘4", "⇧⌘8", "⇧⌘9"])
        #expect(!HotKeys.Key.allCases.map(\.label).contains("⇧⌘7"))
    }

    /// Approved cut: menus keep area, window, full screen, Library, Settings, and clear, and lose record, Tidy, add, paste, and pins.
    @MainActor @Test func theMenuKeepsCaptureAndDropsTheRemovedItems() {
        let menu = NSMenu()
        StatusMenu(store: ShotStore()).menuNeedsUpdate(menu)
        let titles = menu.items.map(\.title)
        #expect(titles.contains { $0.hasPrefix("Capture Area") })
        #expect(titles.contains { $0.hasPrefix("Capture Window") })
        #expect(titles.contains { $0.hasPrefix("Capture Full Screen") })
        #expect(titles.contains("Open Library"))
        #expect(titles.contains("Settings…"))
        #expect(titles.contains("Stack is empty"))
        let removed = titles.filter { title in
            ["Record", "Tidy", "Add to Stack", "Paste to Stack", "Pin"].contains { title.contains($0) }
        }
        #expect(removed.isEmpty)
        #expect(!titles.contains { $0.contains("⇧⌘7") })
    }
}
