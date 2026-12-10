import Foundation
import Testing
import UserNotifications
@testable import HiGrow

/// Plays iOS: starts at `current`, and answers the prompt with `answer`.
final class FakeAuthorizing: NotificationAuthorizing {
    var current: AlertPermission
    let answer: AlertPermission
    private(set) var promptCount = 0

    init(current: AlertPermission, answer: AlertPermission = .allowed) {
        self.current = current
        self.answer = answer
    }

    func currentPermission() async -> AlertPermission { current }

    func requestPermission() async {
        promptCount += 1
        current = answer
    }
}

@MainActor
struct NotificationPermissionTests {
    @Test func statusMapsToAppTerms() {
        #expect(AlertPermission(status: .notDetermined) == .undecided)
        #expect(AlertPermission(status: .denied) == .denied)
        #expect(AlertPermission(status: .authorized) == .allowed)
        #expect(AlertPermission(status: .provisional) == .allowed)
    }

    @Test func asksWhenNeverAsked() async {
        let system = FakeAuthorizing(current: .undecided, answer: .allowed)
        let permission = NotificationPermission(authorizing: system)
        await permission.requestIfNeeded()
        #expect(system.promptCount == 1)
        #expect(permission.state == .allowed)
    }

    @Test func asksOnlyOnceEvenIfCalledAgain() async {
        let system = FakeAuthorizing(current: .undecided, answer: .denied)
        let permission = NotificationPermission(authorizing: system)
        await permission.requestIfNeeded()
        await permission.requestIfNeeded()
        await permission.requestIfNeeded()
        #expect(system.promptCount == 1)
    }

    @Test func aNoLeavesStateDeniedAndDoesNotAskAgain() async {
        let system = FakeAuthorizing(current: .undecided, answer: .denied)
        let permission = NotificationPermission(authorizing: system)
        await permission.requestIfNeeded()
        #expect(permission.state == .denied)
        await permission.requestIfNeeded()
        #expect(system.promptCount == 1)
    }

    @Test func doesNotAskWhenAlreadyDecided() async {
        for decided in [AlertPermission.allowed, .denied] {
            let system = FakeAuthorizing(current: decided)
            let permission = NotificationPermission(authorizing: system)
            await permission.requestIfNeeded()
            #expect(system.promptCount == 0)
            #expect(permission.state == decided)
        }
    }

    @Test func refreshPicksUpAChangeMadeInSettings() async {
        let system = FakeAuthorizing(current: .denied)
        let permission = NotificationPermission(authorizing: system)
        await permission.refresh()
        #expect(permission.state == .denied)
        system.current = .allowed
        await permission.refresh()
        #expect(permission.state == .allowed)
    }

    @Test func hourLabelsUseTwoDigitsAndADot() {
        #expect(SettingsView.label(7) == "07.00")
        #expect(SettingsView.label(0) == "00.00")
        #expect(SettingsView.label(19) == "19.00")
    }

    @Test func defaultHourIsSevenAndIsClamped() {
        let defaults = UserDefaults(suiteName: "HiGrowTests.\(UUID().uuidString)")!
        #expect(AlertSettings.hour(defaults: defaults) == 7)
        AlertSettings.setHour(30, defaults: defaults)
        #expect(AlertSettings.hour(defaults: defaults) == 23)
        AlertSettings.setHour(6, defaults: defaults)
        #expect(AlertSettings.hour(defaults: defaults) == 6)
    }
}
