

protocol Endpoint {
    var path: String { get }
    var method: HTTPMethod { get }
    var params: [String: Any]? { get }
    var headers: [String: String]? { get }
    var body: [String: Any]? { get }
}
