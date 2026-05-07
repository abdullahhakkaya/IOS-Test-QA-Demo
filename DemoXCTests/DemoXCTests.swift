import XCTest
@testable import Demo

class MockPersistence: PostPersistenceProtocol {
    func savePosts(_ posts: [Post]) {}
    func loadPosts() -> [Post] { return [] }
    func deletePost(_ post: Post) {}
}

@MainActor
class DemoXCTests: XCTestCase {
    
    class MockPostServiceSuccess: PostServiceProtocol {
        func getPosts() async throws -> [Post] {
            return [Post(id: 1, title: "Mock Başlık", body: "Mock İçerik")]
        }
    }

    class MockPostServiceFail: PostServiceProtocol {
        func getPosts() async throws -> [Post] {
            throw NetworkError.serverError
        }
    }

    func testFetchPosts_Success() async {
        // HATA DÜZELTME 4: Init'e persistence eklendi
        let mockService = MockPostServiceSuccess()
        let mockPersistence = MockPersistence()
        let viewModel = PostsViewModel(service: mockService, persistence: mockPersistence)
        
        // HATA DÜZELTME 4: fetchPosts'a parametre verilmiyor
        await viewModel.fetchPosts()
        
        if case .success(let posts) = viewModel.state {
            XCTAssertEqual(posts.count, 1)
            XCTAssertEqual(posts.first?.title, "Mock Başlık")
        } else {
            XCTFail("State success olmalıydı ama olmadı.")
        }
    }
    
    func testFetchPosts_Failure() async {
        let mockService = MockPostServiceFail()
        let mockPersistence = MockPersistence()
        let viewModel = PostsViewModel(service: mockService, persistence: mockPersistence)
        
        await viewModel.fetchPosts()
        
        if case .error(let message) = viewModel.state {
            XCTAssertTrue(message.contains("Sunucu hatası"))
        } else {
            XCTFail("State error olmalıydı.")
        }
    }
    
    func testFetchPosts_WhenOfflineModeActive_ShouldReturnNoConnectionError() async {
        let mockService = MockPostServiceSuccess()
        let mockPersistence = MockPersistence()
        let viewModel = PostsViewModel(service: mockService, persistence: mockPersistence)
        viewModel.isOfflineModeActive = true
        
        await viewModel.fetchPosts()
        
        if case .error(let message) = viewModel.state {
            XCTAssertTrue(message.contains("İnternet bağlantınız yok"))
        } else {
            XCTFail("Offline modda API'ye gitmeden hata fırlatmalı")
        }
    }
    
    func testPerformanceExample() throws {
        let json = """
        [{"id": 1, "title": "Test", "body": "Body"}, {"id": 2, "title": "Test2", "body": "Body2"}]
        """.data(using: .utf8)!
        
        measure {
            _ = try? JSONDecoder().decode([Post].self, from: json)
        }
    }
    
    func testHeavyJSONParsingPerformance() throws {
        var jsonComponents = [String]()
        for i in 1...10000 {
            jsonComponents.append("{\"id\": \(i), \"title\": \"Başlık \(i)\", \"body\": \"İçerik \(i)\"}")
        }
        let heavyJSON = "[\(jsonComponents.joined(separator: ","))]".data(using: .utf8)!
        
        measure {
            _ = try? JSONDecoder().decode([Post].self, from: heavyJSON)
        }
    }
}
