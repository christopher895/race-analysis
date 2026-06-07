import XCTest
@testable import RaceAnalysis

final class UserProfileTests: XCTestCase {

    private func makeProfile(status: UserProfile.SubscriptionStatus, analysesThisMonth: Int) -> UserProfile {
        UserProfile(
            id: UUID(),
            displayName: "Test",
            email: "test@test.com",
            preferredPoolLength: .meters25,
            subscriptionStatus: status,
            analysesThisMonth: analysesThisMonth,
            monthResetDate: nil
        )
    }

    func test_freeUser_hasAnalysesRemaining_underLimit() {
        let profile = makeProfile(status: .free, analysesThisMonth: 2)
        XCTAssertTrue(profile.hasAnalysesRemaining)
        XCTAssertEqual(profile.remainingFreeAnalyses, 1)
    }

    func test_freeUser_noAnalysesRemaining_atLimit() {
        let profile = makeProfile(status: .free, analysesThisMonth: 3)
        XCTAssertFalse(profile.hasAnalysesRemaining)
        XCTAssertEqual(profile.remainingFreeAnalyses, 0)
    }

    func test_proUser_alwaysHasAnalysesRemaining() {
        let profile = makeProfile(status: .pro, analysesThisMonth: 1000)
        XCTAssertTrue(profile.hasAnalysesRemaining)
    }

    func test_freeLimit_isThree() {
        XCTAssertEqual(UserProfile.SubscriptionStatus.free.maxAnalysesPerMonth, 3)
    }
}
