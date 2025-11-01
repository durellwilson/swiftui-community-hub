import SwiftUI
import SwiftData

@main
struct CommunityApp: App {
    var body: some Scene {
        WindowGroup {
            CommunityHub()
        }
        .modelContainer(for: [Post.self, Comment.self, User.self])
    }
}

struct CommunityHub: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Post.createdAt, order: .reverse) private var posts: [Post]
    @State private var viewModel = CommunityViewModel()
    @State private var showAddPost = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Stats Card
                    StatsCard(
                        posts: posts.count,
                        contributors: Set(posts.map(\.author)).count,
                        todayPosts: posts.filter { Calendar.current.isDateInToday($0.createdAt) }.count
                    )
                    
                    // AI Generated Content
                    if let aiContent = viewModel.aiGeneratedContent {
                        AIContentCard(content: aiContent)
                    }
                    
                    // Community Posts
                    ForEach(posts) { post in
                        PostCard(post: post)
                    }
                }
                .padding()
            }
            .navigationTitle("🏭 Swift Community")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Post", systemImage: "plus.circle.fill") {
                        showAddPost = true
                    }
                }
                ToolbarItem(placement: .secondaryAction) {
                    Button("Generate", systemImage: "sparkles") {
                        Task { await viewModel.generateContent() }
                    }
                }
            }
            .sheet(isPresented: $showAddPost) {
                AddPostView()
            }
            .task {
                await viewModel.startAutoGeneration()
            }
        }
    }
}

struct StatsCard: View {
    let posts: Int
    let contributors: Int
    let todayPosts: Int
    
    var body: some View {
        HStack(spacing: 20) {
            StatItem(value: "\(posts)", label: "Posts", color: .blue)
            StatItem(value: "\(contributors)", label: "Contributors", color: .purple)
            StatItem(value: "\(todayPosts)", label: "Today", color: .green)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
    }
}

struct StatItem: View {
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack {
            Text(value)
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(color)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

struct AIContentCard: View {
    let content: AIContent
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundStyle(.yellow)
                Text("AI Generated")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("Just now")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            
            Text(content.title)
                .font(.title2.bold())
            
            Text(content.body)
                .font(.body)
                .foregroundStyle(.secondary)
            
            if !content.codeSnippet.isEmpty {
                CodeBlock(content.codeSnippet)
            }
            
            HStack {
                ForEach(content.tags, id: \.self) { tag in
                    Text(tag)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.blue.opacity(0.1))
                        .cornerRadius(4)
                }
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [.yellow.opacity(0.1), .orange.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
    }
}

struct CodeBlock: View {
    let code: String
    
    init(_ code: String) {
        self.code = code
    }
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            Text(code)
                .font(.system(.body, design: .monospaced))
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(8)
        }
    }
}

struct PostCard: View {
    let post: Post
    @State private var showComments = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Circle()
                    .fill(post.categoryColor)
                    .frame(width: 40, height: 40)
                    .overlay {
                        Text(String(post.author.prefix(1)))
                            .font(.headline)
                            .foregroundStyle(.white)
                    }
                
                VStack(alignment: .leading) {
                    Text(post.author)
                        .font(.headline)
                    Text(post.createdAt, style: .relative)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                Text(post.category)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(post.categoryColor.opacity(0.1))
                    .cornerRadius(4)
            }
            
            Text(post.title)
                .font(.title3.bold())
            
            Text(post.content)
                .font(.body)
                .foregroundStyle(.secondary)
            
            if !post.codeSnippet.isEmpty {
                CodeBlock(post.codeSnippet)
            }
            
            HStack {
                Button {
                    showComments.toggle()
                } label: {
                    Label("\(post.comments.count)", systemImage: "bubble.left")
                }
                
                Spacer()
                
                Button {
                    // Share
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .padding()
        .background(.white)
        .cornerRadius(16)
        .shadow(radius: 2)
    }
}

struct AddPostView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var content = ""
    @State private var codeSnippet = ""
    @State private var category = "Tutorial"
    @State private var author = "Anonymous"
    
    let categories = ["Tutorial", "Question", "Showcase", "Discussion", "Resource"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Post Details") {
                    TextField("Title", text: $title)
                    TextField("Author", text: $author)
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { cat in
                            Text(cat).tag(cat)
                        }
                    }
                }
                
                Section("Content") {
                    TextField("Write your post...", text: $content, axis: .vertical)
                        .lineLimit(5...10)
                }
                
                Section("Code (Optional)") {
                    TextField("Paste code snippet...", text: $codeSnippet, axis: .vertical)
                        .lineLimit(3...8)
                        .font(.system(.body, design: .monospaced))
                }
            }
            .navigationTitle("New Post")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Post") {
                        save()
                    }
                    .disabled(title.isEmpty || content.isEmpty)
                }
            }
        }
    }
    
    private func save() {
        let post = Post(
            title: title,
            content: content,
            author: author,
            category: category,
            codeSnippet: codeSnippet
        )
        context.insert(post)
        dismiss()
    }
}
