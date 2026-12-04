import Foundation
import Testing
@testable import StacklingKit

@Suite struct SettingsTests {
    @Test func registeredDefaultsMatchTheFirstLaunchExperience() throws {
        let name = "StacklingTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { TestPreferences.delete(name) }

        defaults.set(2.0, forKey: DefaultsKey.shrinkDelay)
        AppSettings.registerDefaults(in: defaults)
        #expect(defaults.double(forKey: DefaultsKey.shrinkDelay) == 2, "a saved shrink delay is left alone")
        defaults.removeObject(forKey: DefaultsKey.shrinkDelay)
        #expect(defaults.double(forKey: DefaultsKey.shrinkDelay) == 10)
        #expect(AppSettings.shrinkChoices == [1, 2, 5, 10, 0])
        #expect(defaults.integer(forKey: DefaultsKey.tidyAfterDays) == 14, "untouched shots go after two weeks")
        #expect(defaults.integer(forKey: DefaultsKey.cleanupUsedDays) == 3, "used shots go three days after their last use")
        #expect(defaults.string(forKey: DefaultsKey.tidyAction) == Library.TidyAction.trash.rawValue)
        #expect(defaults.bool(forKey: DefaultsKey.takeOverArea))
        #expect(!defaults.bool(forKey: DefaultsKey.copyOnCapture))
        #expect(!defaults.bool(forKey: DefaultsKey.keepNativeThumbnail))
    }

    @Test func captureShortcutsReadLikeTheMenu() {
        #expect(HotKeys.Key.allCases.map(\.label) == ["⇧⌘4", "⇧⌘8", "⇧⌘9", "⇧⌘7"])
    }

    @MainActor @Test func cardKeysThatDoTheSameThingShareARow() {
        let rows = CardKeys.reference
        #expect(rows.map(\.keys) == ["⌘C", "Space  or  E", "T", "P", "G", "K", "Esc", "⌘⌫"])
        #expect(rows[1].summary == "Edit, or preview a recording")
    }

    @MainActor @Test func cardKeyIdsAreUniqueAndClearOfTheCaptureKeys() {
        let ids = CardKeys.bindings.map(\.id)
        #expect(Set(ids).count == ids.count)
        #expect(Set(ids).isDisjoint(with: HotKeys.Key.allCases.map(\.id)))
    }
}
