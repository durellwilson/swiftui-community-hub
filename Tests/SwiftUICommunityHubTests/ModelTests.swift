import XCTest
import SwiftData
@testable import SwiftUICommunityHub

final class ModelTests: XCTestCase {
    var container: ModelContainer!
    var context: ModelContext!
    
    override func setUp() async throws {
        let schema = Schema([Post.self, Comment.self, User.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        container = try ModelContainer(for: schema, configurations: [config])
        context = ModelContext(container)
    }
    
    func testCreatePost() throws {
        let post = Post(
            title: "Test Post",
            content: "Test content",
            author: "Test Author",
            category: "Tutorial"
        )
        
        context.insert(post)
        try context.save()
        
        let descriptor = FetchDescriptor<Post>()
        let posts = try context.fetch(descriptor)
        
        XCTAssertEqual(posts.count, 1)
        XCTAssertEqual(posts.first?.title, "Test Post")
    }
    
    func testPostWithComments() throws {
        let post = Post(
            title: "Test",
            content: "Content",
            author: "Author",
            category: "Tutorial"
        )
        
        let comment = Comment(content: "Great post!", author: "Commenter")
        comment.post = post
        post.comments.append(comment)
        
        context.insert(post)
        try context.save()
        
        XCTAssertEqual(post.comments.count, 1)
    }
    
    func testUserContributions() throws {
        let user = User(name: "Test User", skills: ["SwiftUI", "CoreML"])
        user.contributions = 5
        
        context.insert(user)
        try context.save()
        
        XCTAssertEqual(user.contributions, 5)
        XCTAssertEqual(user.skills.count, 2)
    }
}
