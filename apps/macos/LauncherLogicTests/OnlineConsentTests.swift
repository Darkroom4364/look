import XCTest

@testable import LauncherLogic

final class OnlineConsentTests: XCTestCase {
    func testUpstreamAndMalformedSettingsDoNotAuthorizeSendingQueries() {
        for config in ["", "ai_enabled=true", "# online_answers_enabled=true", "online_answers_enabled=tru"] {
            XCTAssertFalse(ConfigFileLines.onlineAnswersEnabled(in: ConfigFileLines.keyValues(config)), config)
        }
    }

    func testRevokingConsentSurvivesConfigSaveAndReload() {
        var lines = ConfigFileLines.parse("ai_enabled=true\nonline_answers_enabled=true\n")
        XCTAssertTrue(
            ConfigFileLines.onlineAnswersEnabled(in: ConfigFileLines.keyValues(ConfigFileLines.render(lines))))
        ConfigFileLines.upsert(&lines, key: ConfigFileLines.onlineAnswersKey, value: "false")
        XCTAssertFalse(
            ConfigFileLines.onlineAnswersEnabled(in: ConfigFileLines.keyValues(ConfigFileLines.render(lines))))
    }
}
