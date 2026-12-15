
import Foundation
import Combine

struct LoginEndpoint: Endpoint {
    var path: String = "http://192.168.0.187:3000/api/login"
    var method: HTTPMethod = .post
    
    var params: [String : Any]? = [:]
    var headers: [String : String]? = [:]
    var body: [String : Any]? = [:]
    
    init(email: String, password: String) {
        self.body = ["email": email, "password": password]
    }
}

protocol LoginRepositoryProtocol {
    func login(email: String, password: String) -> AnyPublisher<LoginResponse, NetworkSubjectError>
}

class LoginRepository: LoginRepositoryProtocol {
    private let networkConnectionSubject: NetworkConnectionSubject
    init(networkConnectionSubject: NetworkConnectionSubject = NetworkingSubject()) {
        self.networkConnectionSubject = networkConnectionSubject
    }
    
    func login(email: String, password: String) -> AnyPublisher<LoginResponse, NetworkSubjectError> {
        let loginEndpoint = LoginEndpoint(email: email, password: password)
        return networkConnectionSubject.request(endpoint: loginEndpoint)
        
    }
}

enum LoginError: Error {
    case invalidUser
}



