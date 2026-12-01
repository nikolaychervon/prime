import XCTest
@testable import PRIME

final class AIProviderTests: XCTestCase {
    func testDisconnectedNeverReturnsFakeAnswer() async {
        let provider = DisconnectedAIProvider()
        do {
            _ = try await provider.complete(request: AITextRequest(prompt: "Привет"))
            XCTFail("Should throw")
        } catch let error as AIProviderError {
            XCTAssertEqual(error, .notConnected)
        } catch {
            XCTFail("Unexpected \(error)")
        }
    }

    func testShareGateDeniedBeforeNotConnected() async {
        let provider = DisconnectedMentorAIProvider(mode: .financeAdvisor)
        do {
            _ = try await provider.complete(
                request: AITextRequest(
                    prompt: "бюджет",
                    mentorMode: .financeAdvisor,
                    allowedShareGates: []
                )
            )
            XCTFail("Should throw")
        } catch let error as AIProviderError {
            XCTAssertEqual(error, .shareGateDenied(.finance))
        } catch {
            XCTFail("Unexpected \(error)")
        }
    }

    func testAllMentorModesHaveDisconnectedProviders() {
        let map = AIProviderRegistry.disconnectedProvidersByMode()
        XCTAssertEqual(map.count, AIMentorMode.allCases.count)
        for mode in AIMentorMode.allCases {
            XCTAssertEqual(map[mode]?.isConnected, false)
        }
    }
}
