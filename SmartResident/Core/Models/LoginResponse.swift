
struct LoginResponse: Codable, Sendable {
    let mensaje: String
    let token: String
    let user: UserResponse
}

struct UserResponse: Codable, Sendable {
    let id: Int
    let email: String
}
