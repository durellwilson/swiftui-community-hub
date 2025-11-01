import Foundation
import SwiftData
import SwiftUI

@Model
final class Post {
    var id: UUID
    var title: String
    var content: String
    var author: String
    var category: String
    var codeSnippet: String
    var createdAt: Date
    var comments: [Comment]
    
    var categoryColor: Color {
        switch category {
        case "Tutorial": return .blue
        case "Question": return .orange
        case "Showcase": return .purple
        case "Discussion": return .green
        case "Resource": return .pink
        default: return .gray
        }
    }
    
    init(title: String, content: String, author: String, category: String, codeSnippet: String = "") {
        self.id = UUID()
        self.title = title
        self.content = content
        self.author = author
        self.category = category
        self.codeSnippet = codeSnippet
        self.createdAt = Date()
        self.comments = []
    }
}

@Model
final class Comment {
    var id: UUID
    var content: String
    var author: String
    var createdAt: Date
    var post: Post?
    
    init(content: String, author: String) {
        self.id = UUID()
        self.content = content
        self.author = author
        self.createdAt = Date()
    }
}

@Model
final class User {
    var id: UUID
    var name: String
    var skills: [String]
    var contributions: Int
    
    init(name: String, skills: [String] = []) {
        self.id = UUID()
        self.name = name
        self.skills = skills
        self.contributions = 0
    }
}

struct AIContent: Codable {
    let title: String
    let body: String
    let codeSnippet: String
    let tags: [String]
}
