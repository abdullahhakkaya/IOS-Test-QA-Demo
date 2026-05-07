import Foundation

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case noConnection
    case serverError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Geçersiz URL"
        case .noConnection: return "İnternet bağlantınız yok"
        case .serverError: return "Sunucu hatası"
        }
    }
}
