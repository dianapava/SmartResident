import Foundation

class AuthServiceFactory {
    
    static func makeAuthManager() -> LoginRepositoryProtocol {
        
#if DEBUG
        return LoginRepository()
        #else
        return FirebaseAuthManager()
        #endif
    }
}
