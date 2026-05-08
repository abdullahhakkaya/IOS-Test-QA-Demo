import SwiftUI

// MARK: - SKELETON YARDIMCI GÖRÜNÜMLERİ
struct SkeletonView: View {
    @State private var phase: CGFloat = 0

    var body: some View {
        Rectangle()
            .fill(Color(UIColor.systemGray5))
            .cornerRadius(4)
            .overlay(
                GeometryReader { geometry in
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.clear,
                                    Color(UIColor.systemGray4).opacity(0.6),
                                    Color.clear
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * 0.6)
                        .offset(x: phase)
                }
                .clipped()
            )
            .onAppear {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    phase = UIScreen.main.bounds.width * 2
                }
            }
    }
}

struct SkeletonCell: View {
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                // BAŞLIK
                SkeletonView()
                    .frame(height: 22)
                    .frame(width: 220)
                
                // İÇERİK 1. SATIR
                SkeletonView()
                    .frame(height: 20)
                    .frame(maxWidth: .infinity)
                
                // İÇERİK 2. SATIR
                SkeletonView()
                    .frame(height: 20)
                    .frame(width: 250)
            }
            Spacer()
        }
        // KART STİLİ: Post hücreleriyle birebir aynı yapı
        .padding(16)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.03), radius: 2, x: 0, y: 1)
        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
        .listRowSeparator(.hidden)
    }
}

// MARK: - ANA LİSTE VİEW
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
                Color(UIColor.systemGroupedBackground).ignoresSafeArea()
                
                let posts = viewModel.mergedPosts
                
                if case .loading = viewModel.state, posts.isEmpty {
                    // SKELETON LOADING EKRANI
                    List {
                        ForEach(0..<7, id: \.self) { _ in
                            SkeletonCell()
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                    .disabled(true)
                    
                } else if posts.isEmpty, errorMessage != nil {
                    // HATA DURUMU
                    VStack(spacing: 20) {
                        Image(systemName: "wifi.exclamationmark")
                            .font(.system(size: 60))
                            .foregroundColor(.red.opacity(0.8))
                        
                        Text(errorMessage ?? "")
                            .multilineTextAlignment(.center)
                            .foregroundColor(.red)
                            .padding(.horizontal)
                            .accessibilityIdentifier("lbl_error_message")
                        
                        Button("Tekrar Dene") {
                            Task { await viewModel.fetchPosts() }
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    }
                    .padding()
                    .background(Color(UIColor.secondarySystemGroupedBackground))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                    
                } else if posts.isEmpty {
                    // BOŞ DURUM
                    VStack(spacing: 16) {
                        Image(systemName: "tray")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)
                        Text("Henüz hiç post yok.")
                            .font(.title3.bold())
                            .foregroundColor(.secondary)
                    }
                    
                } else {
                    // LISTE DURUMU
                    List {
                        ForEach(posts) { post in
                            HStack(alignment: .top, spacing: 12) {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(post.title)
                                            .font(.headline)
                                            .foregroundColor(.primary)
                                        if post.id < 0 {
                                            Text("Yerel")
                                                .font(.caption2).bold()
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(Color.green.opacity(0.2))
                                                .foregroundColor(.green)
                                                .cornerRadius(4)
                                        }
                                    }
                                    Text(post.body)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .lineLimit(2)
                                }
                                Spacer()
                            }
                            .padding(16)
                            .background(Color(UIColor.secondarySystemGroupedBackground))
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.03), radius: 2, x: 0, y: 1)
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            .listRowSeparator(.hidden)
                        }
                        .onDelete(perform: deletePost)
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                }
                
                // FLOATING BUTON
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: {
                            showAddPostSheet = true
                        }) {
                            HStack(spacing: 10) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                                Text("Post Ekle")
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.white)
                            .padding(.trailing, 6)
                            .padding(.leading, 4)
                            .padding(.vertical, 16)
                            .background(Color.blue)
                            .clipShape(Capsule())
                            .shadow(color: Color.blue.opacity(0.4), radius: 8, x: 0, y: 6)
                        }
                        .accessibilityIdentifier("btn_add_post")
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("IOS Test & QA Demo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showQAPanel = true }) {
                        Image(systemName: "ant.fill")
                            .foregroundColor(.secondary)
                    }
                    .contextMenu { Button("QA Panelini Aç") { showQAPanel = true } }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        Task { await viewModel.fetchPosts() }
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.triangle.2.circlepath")
                            Text("Yenile")
                        }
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
