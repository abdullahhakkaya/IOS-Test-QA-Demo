import XCTest
@testable import Demo

class MockPersistence: PostPersistenceProtocol {
    private var storedPosts: [Post] = []
    
    func savePosts(_ posts: [Post]) {
        storedPosts = posts
    }
    
    func loadPosts() -> [Post] {
        return storedPosts
    }
    
    func deletePost(_ post: Post) {
        storedPosts.removeAll { $0.id == post.id }
    }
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

    // API FETCH TESTLERİ
    
    func testFetchPosts_Success() async {
        let mockService = MockPostServiceSuccess()
        let mockPersistence = MockPersistence()
        let viewModel = PostsViewModel(service: mockService, persistence: mockPersistence)
        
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
    
    // MARK: - YEREL POST EKLEME TESTLERİ
    
    func testAddLocalPost_ShouldSaveAndAppearAtTop() async {
        let mockService = MockPostServiceSuccess()
        let mockPersistence = MockPersistence()
        let viewModel = PostsViewModel(service: mockService, persistence: mockPersistence)
        
        // Önce API'den veri gelmesini simüle et
        await viewModel.fetchPosts()
        XCTAssertEqual(viewModel.mergedPosts.count, 1, "API'den 1 post gelmeli")
        
        // Kullanıcı yerel bir post eklesin
        viewModel.addLocalPost(title: "Yeni Yerel Post", body: "Yerel içerik")
        
        // MockPersistence'ın savePosts fonksiyonunun çağrılıp çağrılmadığını kontrol et
        let savedPosts = mockPersistence.loadPosts()
        XCTAssertEqual(savedPosts.count, 1, "Persistence'a 1 post kaydedilmeli")
        
        // ViewModel'in birleştirilmiş (merged) listesinde toplam 2 post olmalı
        let allPosts = viewModel.mergedPosts
        XCTAssertEqual(allPosts.count, 2, "API + Yerel = Toplam 2 post olmalı")
        
        // En üstteki (ilk sırada) yerel post olmalı
        XCTAssertEqual(allPosts.first?.title, "Yeni Yerel Post", "Yerel post her zaman en üstte olmalı")
        
        // Yerel postların ID'si negatif olmalı (API verilerinden ayırt etmek için)
        XCTAssertLessThan(allPosts.first!.id, 0, "Yerel postların ID'si negatif olmalı")
    }
    
    // YEREL POST SİLME TESTLERİ
    
    func testDeleteLocalPost_ShouldRemoveFromList() async {
        let mockPersistence = MockPersistence()
        let viewModel = PostsViewModel(service: MockPostServiceSuccess(), persistence: mockPersistence)
        
        // Önce bir post ekleyelim
        viewModel.addLocalPost(title: "Silinecek Post", body: "İçerik")
        XCTAssertEqual(viewModel.mergedPosts.count, 1, "Silmeden önce 1 post olmalı")
        
        // Eklenen postu al ve silelim
        let postToDelete = viewModel.mergedPosts.first!
        viewModel.deletePost(postToDelete)
        
        // Listelenin boş olması gerekir
        XCTAssertEqual(viewModel.mergedPosts.count, 0, "Silindikten sonra liste boş olmalı")
        
        // Persistence'dan da gerçekten silinmiş olması gerekir
        XCTAssertEqual(mockPersistence.loadPosts().count, 0, "Mock hafızadan da silinmeli")
    }
    
    // PERFORMANS TESTLERİ
    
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
