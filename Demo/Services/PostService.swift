import Foundation

protocol PostServiceProtocol {
    func getPosts() async throws -> [Post]
}

class PostService: PostServiceProtocol {
    func getPosts() async throws -> [Post] {
        guard let url = URL(string: "https://jsonplaceholder.typicode.com/posts") else {
            throw NetworkError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            throw NetworkError.serverError
        }
        
        return try JSONDecoder().decode([Post].self, from: data)
    }
}
