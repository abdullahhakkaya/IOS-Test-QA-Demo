import SwiftUI

struct PostsListView: View {
    @StateObject private var viewModel = PostsViewModel()
    @State private var showQAPanel = false
    @State private var showAddPostSheet = false
    
    var errorMessage: String? {
        if case .error(let message) = viewModel.state { return message }
        return nil
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemBackground).ignoresSafeArea()
                
                let posts = viewModel.mergedPosts
                
                if case .loading = viewModel.state, posts.isEmpty {
                    ProgressView("Yükleniyor...")
                } else if posts.isEmpty, errorMessage != nil {
                    VStack(spacing: 16) {
                        Image(systemName: "wifi.exclamationmark")
                            .font(.system(size: 50))
                            .foregroundColor(.red)
                        Text(errorMessage ?? "")
                            .multilineTextAlignment(.center)
                            .foregroundColor(.red)
                            .accessibilityIdentifier("lbl_error_message")
                        Button("Tekrar Dene") {
                            Task { await viewModel.fetchPosts() }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.blue)
                    }
                } else {
                    List {
                        ForEach(posts) { post in
                            VStack(alignment: .leading) {
                                HStack {
                                    Text(post.title)
                                        .font(.headline)
                                    if post.id < 0 {
                                        Text("Yerel")
                                            .font(.caption2)
                                            .padding(.horizontal, 4)
                                            .background(Color.green.opacity(0.2))
                                            .cornerRadius(4)
                                    }
                                }
                                Text(post.body)
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                    .lineLimit(2)
                            }
                            .padding(.vertical, 4)
                        }
                        .onDelete(perform: deletePost)
                    }
                }
                
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: {
                            showAddPostSheet = true
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "plus").bold()
                                Text("Post Ekle").bold()
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 14)
                            .background(Color.blue)
                            .clipShape(Capsule())
                            .shadow(color: .blue.opacity(0.5), radius: 6, x: 0, y: 4)
                        }
                        .accessibilityIdentifier("btn_add_post")
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("TestLab App")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showQAPanel = true }) {
                        Image(systemName: "ant.fill")
                    }
                    .contextMenu { Button("QA Panelini Aç") { showQAPanel = true } }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Yenile") {
                        Task { await viewModel.fetchPosts() }
                    }
                    .accessibilityIdentifier("btn_refresh")
                }
            }
            .sheet(isPresented: $showQAPanel) {
                QAPanelView(
                    isOfflineMode: $viewModel.isOfflineModeActive,
                    isSlowNetwork: $viewModel.isSlowNetworkModeActive,
                    isPresented: $showQAPanel
                )
            }
            .sheet(isPresented: $showAddPostSheet) {
                AddPostView { title, body in
                    viewModel.addLocalPost(title: title, body: body)
                }
            }
            .task {
                await viewModel.fetchPosts()
            }
        }
    }
    
    private func deletePost(at offsets: IndexSet) {
        let posts = viewModel.mergedPosts
        for index in offsets {
            let postToDelete = posts[index]
            viewModel.deletePost(postToDelete)
        }
    }
}
