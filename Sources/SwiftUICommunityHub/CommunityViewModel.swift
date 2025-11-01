import SwiftUI
import Observation

@Observable
final class CommunityViewModel {
    var aiGeneratedContent: AIContent?
    var isGenerating = false
    private var generationTask: Task<Void, Never>?
    
    func generateContent() async {
        isGenerating = true
        defer { isGenerating = false }
        
        // Simulate AI generation
        try? await Task.sleep(for: .seconds(2))
        
        let topics = [
            ("SwiftUI Animations", "Learn to create smooth animations", "withAnimation { scale = 2.0 }", ["SwiftUI", "Animation"]),
            ("Actor Concurrency", "Master Swift 6 actors", "actor DataService { }", ["Concurrency", "Swift6"]),
            ("SwiftData Queries", "Advanced query patterns", "@Query(filter: #Predicate { $0.isActive })", ["SwiftData", "Query"]),
        ]
        
        let topic = topics.randomElement()!
        
        aiGeneratedContent = AIContent(
            title: topic.0,
            body: topic.1,
            codeSnippet: topic.2,
            tags: topic.3
        )
    }
    
    func startAutoGeneration() async {
        generationTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(3600)) // Every hour
                await generateContent()
            }
        }
    }
    
    deinit {
        generationTask?.cancel()
    }
}
