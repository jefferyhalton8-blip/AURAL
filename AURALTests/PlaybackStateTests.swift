import XCTest
@testable import AURAL

final class PlaybackStateTests: XCTestCase {
    func testProgressIsZeroWhenDurationIsZero() {
        let state = PlaybackState(position: 30, duration: 0)
        XCTAssertEqual(state.progress, 0)
    }

    func testProgressClampsToRange() {
        XCTAssertEqual(PlaybackState(position: 5, duration: 10).progress, 0.5)
        XCTAssertEqual(PlaybackState(position: 20, duration: 10).progress, 1)
        XCTAssertEqual(PlaybackState(position: -1, duration: 10).progress, 0)
    }

    func testRepeatModeCycles() {
        var mode = RepeatMode.off
        mode.cycle()
        XCTAssertEqual(mode, .all)
        mode.cycle()
        XCTAssertEqual(mode, .one)
        mode.cycle()
        XCTAssertEqual(mode, .off)
    }
}
