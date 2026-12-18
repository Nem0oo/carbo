import Foundation
import XCTest
@testable import CarboCore

final class BridgeCommandTests: XCTestCase {
    func testSchedule() {
        let body: [String: Any] = ["op": "schedule", "id": "s1", "at": 1_700_000_000_000.0, "title": "T", "text": "X"]
        XCTAssertEqual(BridgeCommand(body: body),
                       .schedule(id: "s1", at: Date(timeIntervalSince1970: 1_700_000_000), title: "T", text: "X"))
    }

    func testScheduleWithIntegerTimestamp() {
        let body: [String: Any] = ["op": "schedule", "id": "s1", "at": 1_700_000_000_500, "title": "T", "text": "X"]
        XCTAssertEqual(BridgeCommand(body: body),
                       .schedule(id: "s1", at: Date(timeIntervalSince1970: 1_700_000_000.5), title: "T", text: "X"))
    }

    func testCancelSaveSettings() {
        XCTAssertEqual(BridgeCommand(body: ["op": "cancel", "id": "s1"]), .cancel(id: "s1"))
        XCTAssertEqual(BridgeCommand(body: ["op": "save", "key": "carbo:equip", "value": "{}"]),
                       .save(key: "carbo:equip", value: "{}"))
        XCTAssertEqual(BridgeCommand(body: ["op": "settings"]), .openSettings)
    }

    func testRejectsMalformed() {
        XCTAssertNil(BridgeCommand(body: "schedule"))
        XCTAssertNil(BridgeCommand(body: ["op": "schedule", "id": "s1"]))
        XCTAssertNil(BridgeCommand(body: ["op": "cancel"]))
        XCTAssertNil(BridgeCommand(body: ["op": "inconnu"]))
        XCTAssertNil(BridgeCommand(body: ["op": "schedule", "id": "", "at": 1.0, "title": "", "text": ""]))
    }
}

final class AlarmDelayTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 1000)

    func testFutureAlarmWaitsUntilItsTime() {
        XCTAssertEqual(AlarmDelay.seconds(until: Date(timeIntervalSince1970: 1010), now: now), 10, accuracy: 1e-9)
    }

    func testPastAlarmFiresAlmostAtOnce() {
        // Un déclencheur iOS exige un délai strictement positif.
        XCTAssertEqual(AlarmDelay.seconds(until: Date(timeIntervalSince1970: 900), now: now), 1)
        XCTAssertEqual(AlarmDelay.seconds(until: now, now: now), 1)
    }
}

final class PageStoreTests: XCTestCase {
    func testSaveThenLoad() {
        let store = PageStore(backing: MemoryKeyValue())
        XCTAssertTrue(store.all().isEmpty)
        store.save(key: "carbo:form", value: "{\"a\":1}")
        store.save(key: "carbo:equip", value: "[]")
        XCTAssertEqual(store.all(), ["carbo:form": "{\"a\":1}", "carbo:equip": "[]"])
    }

    func testValuesSurviveANewStoreOnTheSameBacking() {
        let backing = MemoryKeyValue()
        PageStore(backing: backing).save(key: "carbo:sessions", value: "[1]")
        XCTAssertEqual(PageStore(backing: backing).all(), ["carbo:sessions": "[1]"])
    }
}

final class BridgeScriptTests: XCTestCase {
    func testDefinesCarboNativeWithAllMethodsOfTheAndroidBridge() {
        let js = BridgeScript.make(stored: [:], notificationsAllowed: true)
        XCTAssertTrue(js.contains("window.CarboNative"))
        for m in ["load", "save", "schedule", "cancel", "notificationsAllowed", "exactAllowed", "openNotificationSettings"] {
            XCTAssertTrue(js.contains("\(m): function"), "méthode \(m) absente")
        }
        XCTAssertTrue(js.contains("messageHandlers.\(BridgeScript.handlerName)"))
    }

    func testEmbedsStoredValuesAsAJSONLiteral() throws {
        let stored = ["carbo:form": "{\"name\":\"L'Ambrée </script> \u{2028}\"}"]
        let js = BridgeScript.make(stored: stored, notificationsAllowed: false)
        let literal = try XCTUnwrap(BridgeScript.storeLiteral(stored))
        XCTAssertTrue(js.contains("var store = \(literal);"))
        XCTAssertFalse(literal.contains("</script>"))
        let decoded = try JSONSerialization.jsonObject(with: Data(literal.utf8)) as? [String: String]
        XCTAssertEqual(decoded, stored)
        XCTAssertTrue(js.contains("var perm = false;"))
    }

    func testPermissionUpdateDispatchesTheCarboNativeEvent() {
        XCTAssertEqual(BridgeScript.permissionUpdate(allowed: true),
                       "window.CarboNative && window.CarboNative._setPerm(true);")
        XCTAssertTrue(BridgeScript.make(stored: [:], notificationsAllowed: true)
            .contains("window.dispatchEvent(new Event(\"carbo-native\"))"))
    }
}

final class MemoryKeyValue: KeyValueBacking {
    var dict: [String: Any] = [:]
    func dictionary(forKey key: String) -> [String: Any]? { dict[key] as? [String: Any] }
    func set(_ value: Any?, forKey key: String) { dict[key] = value }
}
