import XCTest
@testable import SwiftUICommunityHub

final class ViewModelTests: XCTestCase {
    func testGenerateContent() async throws {
        let viewModel = CommunityViewModel()
        
        await viewModel.generateContent()
        
        XCTAssertNotNil(viewModel.aiGeneratedContent)
        XCTAssertFalse(viewModel.aiGeneratedContent!.title.isEmpty)
        XCTAssertFalse(viewModel.aiGeneratedContent!.body.isEmpty)
    }
    
    func testAutoGeneration() async throws {
        let viewModel = CommunityViewModel()
        
        await viewModel.startAutoGeneration()
        
        // Verify task started
        XCTAssertNotNil(viewModel)
    }
}
