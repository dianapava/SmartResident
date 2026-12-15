
import Combine
import Foundation

protocol URLSessionServiceProtocol {
    func request(with request: URLRequest) -> AnyPublisher<Data, Error>
}

extension URLSession : URLSessionServiceProtocol {
    func request(with request: URLRequest) -> AnyPublisher<Data, any Error> {
        return dataTaskPublisher(for: request)
            .tryMap { output in
                guard let response = output.response as? HTTPURLResponse,
                      (200...299).contains(response.statusCode) else {
                    throw URLError(.badServerResponse)
                }
                return output.data
            }
            .eraseToAnyPublisher()
    }
}
