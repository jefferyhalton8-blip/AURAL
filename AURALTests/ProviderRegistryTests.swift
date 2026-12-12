import XCTest
@testable import AURAL

@MainActor
final class ProviderRegistryTests: XCTestCase {
    func testDefaultSourceIsSpotify() {
        let defaults = UserDefaults(suiteName: #function)!
        defaults.removePersistentDomain(forName: #function)
        let registry = ProviderRegistry(defaultSource: .spotify)
        XCTAssertEqual(registry.activeSource, .spotify)
        XCTAssertEqual(registry.activeProvider.source, .spotify)
    }

    func testSwitchingSourceUpdatesActiveProvider() {
        let registry = ProviderRegistry(defaultSource: .spotify)
        registry.setActiveSource(.soundCloud)
        XCTAssertEqual(registry.activeSource, .soundCloud)
        XCTAssertEqual(registry.activeProvider.source, .soundCloud)
    }
}
