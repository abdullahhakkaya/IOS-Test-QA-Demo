import Foundation

protocol PostPersistenceProtocol {
    func savePosts(_ posts: [Post])
    func loadPosts() -> [Post]
    func deletePost(_ post: Post)
}

class UserDefaultsPostPersistence: PostPersistenceProtocol {
    private let key = "saved_local_posts"
    
    func savePosts(_ posts: [Post]) {
        if let encoded = try? JSONEncoder().encode(posts) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }
    
    func loadPosts() -> [Post] {
        if let data = UserDefaults.standard.data(forKey: key),
           let posts = try? JSONDecoder().decode([Post].self, from: data) {
            return posts
        }
        return []
    }
    
    func deletePost(_ post: Post) {
        var currentPosts = loadPosts()
        currentPosts.removeAll { $0.id == post.id }
        savePosts(currentPosts)
    }
}
