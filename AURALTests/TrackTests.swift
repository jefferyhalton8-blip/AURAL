import XCTest
@testable import AURAL

final class TrackTests: XCTestCase {
    func testDurationLabelFormatsMinutesAndSeconds() {
        let track = Track(
            id: "t1",
            source: .spotify,
            title: "Test",
            artistName: "Artist",
            duration: 125
        )

        XCTAssertEqual(track.durationLabel, "2:05")
    }

    func testDurationLabelHandlesMissingDuration() {
        let track = Track(id: "t1", source: .soundCloud, title: "Test", artistName: "Artist")
        XCTAssertEqual(track.durationLabel, "--:--")
    }
}
