
import Foundation
import Combine

protocol NetworkConnectionSubject {
    func request<T:Codable>(endpoint: Endpoint) -> AnyPublisher<T, NetworkSubjectError>
}

class NetworkingSubject: NetworkConnectionSubject {
    
    private let urlSessionService: URLSessionServiceProtocol
    
    init(urlSessionService: URLSessionServiceProtocol = URLSession.shared) {
        self.urlSessionService = urlSessionService
    }
    
    func request<T: Codable>(endpoint: any Endpoint) -> AnyPublisher<T, NetworkSubjectError> {
        let subject = PassthroughSubject<T, NetworkSubjectError>()
        guard let url = URL(string: endpoint.path) else {
            subject.send(completion: .failure(NetworkSubjectError.invalidURL))
            return subject.eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let body = endpoint.body {
            request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        }
        
        return urlSessionService.request(with: request)
            .receive(on: DispatchQueue.main)
            .decode(type: T.self, decoder: JSONDecoder())
            .mapError { error -> NetworkSubjectError in
                // Si ya es un NetworkError (lanzado en el tryMap), lo devolvemos tal cual
                if let networkError = error as? NetworkSubjectError {
                    return networkError
                }
                // Si es un error de decodificación, lo mapeamos
                if error is DecodingError {
                    return .notFound
                }
                // Cualquier otro error (ej. pérdida de conexión)
                return .genericError(error.localizedDescription)
            }
            .eraseToAnyPublisher()
    }
}
