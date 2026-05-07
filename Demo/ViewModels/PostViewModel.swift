import Foundation
import Combine

enum NetworkState<T> {
    case idle
    case loading
    case success(T)
    case error(String)
}

@MainActor
class PostsViewModel: ObservableObject {
    @Published var state: NetworkState<[Post]> = .idle
    
    private let service: PostServiceProtocol
    private let persistence: PostPersistenceProtocol
    
    var isOfflineModeActive: Bool = false
    var isSlowNetworkModeActive: Bool = false 
    
    init(service: PostServiceProtocol = PostService(), persistence: PostPersistenceProtocol = UserDefaultsPostPersistence()) {
        self.service = service
        self.persistence = persistence
    }
    
    var mergedPosts: [Post] {
        let localPosts = persistence.loadPosts()
        var apiPosts: [Post] = []
        
        if case .success(let posts) = state {
            apiPosts = posts
        }
        
        return localPosts + apiPosts
    }
    
    func fetchPosts() async {
        if isOfflineModeActive {
            state = .error(NetworkError.noConnection.localizedDescription)
            return
        }
        
        state = .loading
        
        // YAVAŞ BAĞLANTI SIMÜLASYONU
        if isSlowNetworkModeActive {
            // 5 saniye = 5,000,000,000 nanosaniye
            try? await Task.sleep(nanoseconds: 5_000_000_000)
        }
        
        do {
            let posts = try await service.getPosts()
            state = .success(posts)
        } catch {
            state = .error(error.localizedDescription)
        }
    }
    
    func addLocalPost(title: String, body: String) {
        let localPosts = persistence.loadPosts()
        let newId = localPosts.map { $0.id }.min(by: { $0 < $1 }) ?? 0
        let newPost = Post(id: newId - 1, title: title, body: body)
        
        var updatedPosts = [newPost] + localPosts
        persistence.savePosts(updatedPosts)
        
        if case .success(let apiPosts) = state {
            state = .success(apiPosts)
        } else {
            state = .success([])
        }
    }
    
    func deletePost(_ post: Post) {
        if post.id < 0 {
            persistence.deletePost(post)
            if case .success(let apiPosts) = state {
                state = .success(apiPosts)
            } else {
                state = .success([])
            }
        }
    }
}
