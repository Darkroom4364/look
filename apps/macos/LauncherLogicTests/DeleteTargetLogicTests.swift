import XCTest

@testable import LauncherLogic

final class DeleteTargetLogicTests: XCTestCase {
    private func result(_ id: String, _ kind: LauncherResultKind, path: String) -> LauncherResult {
        LauncherResult(id: id, kind: kind, title: id, subtitle: nil, path: path, score: 0)
    }

    func testCmdDIsDisabledWhileAnotherLauncherSurfaceIsVisible() {
        XCTAssertFalse(
            DeleteTargetLogic.allowsKeyboardDelete(
                showsThemeSettings: true,
                showsHelpScreen: false
            )
        )
        XCTAssertFalse(
            DeleteTargetLogic.allowsKeyboardDelete(
                showsThemeSettings: false,
                showsHelpScreen: true
            )
        )
    }

    func testCmdDIsEnabledForTheNormalResultsSurface() {
        XCTAssertTrue(
            DeleteTargetLogic.allowsKeyboardDelete(
                showsThemeSettings: false,
                showsHelpScreen: false
            )
        )
    }

    func testCmdDRemovesClipboardHistoryRows() {
        let clip = result("clipboard:42", .clipboard, path: "clipboard://history")
        XCTAssertTrue(DeleteTargetLogic.removesClipboardHistory(clip))
    }

    func testCmdDDoesNotRemoveFilesOrMissingSelectionsFromClipboardHistory() {
        let file = result("file", .file, path: "/tmp/file.txt")
        XCTAssertFalse(DeleteTargetLogic.removesClipboardHistory(file))
        XCTAssertFalse(DeleteTargetLogic.removesClipboardHistory(nil))
    }

}
