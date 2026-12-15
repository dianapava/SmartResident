
enum NetworkSubjectError: Error {
    case invalidURL
    case serverError
    case notFound
    case genericError(String)
    
    var code : Int {
        switch self {
        case .invalidURL:
            return 400
        case .notFound:
            return 404
        case .serverError:
            return 500
        default:
            return 200
        }
    }
    
    var description: String {
        switch self {
        case .invalidURL:
            return "URL Inválida"
        case .notFound:
            return "Not found"
        case .serverError:
            return "Server error"
        case .genericError(let error):
            return error
        }
    }
}
