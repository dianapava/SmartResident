import Foundation
import Combine
import Firebase
import FirebaseAuth

class FirebaseAuthManager: LoginRepositoryProtocol {
    
    func login(email: String, password: String) -> AnyPublisher<LoginResponse, NetworkSubjectError> {
        
        return Future<LoginResponse, NetworkSubjectError> { promise in
            Auth.auth().signIn(withEmail: email, password: password) { authResult, error in
                
                // 1. Si Firebase devuelve un error (ej: contraseña incorrecta)
                if error != nil {
                    promise(.failure(.notFound)) // O tu error correspondiente
                    return
                }
                
                // 2. Si por alguna razón no tenemos el usuario
                guard let user = authResult?.user else {
                    promise(.failure(.serverError))
                    return
                }
                
                // 💡 TRADUCCIÓN DEL ID:
                // Como Firebase da un String y nuestro modelo exige un Int,
                // usamos 'hashValue' para obtener un número único y 'abs' para que sea positivo.
                let idFicticio = abs(user.uid.hashValue)
                
                // 3. Creamos el UserResponse compatible
                let userResponse = UserResponse(
                    id: idFicticio,
                    email: user.email ?? email
                )
                
                // 4. Creamos el LoginResponse compatible
                let session = LoginResponse(
                    mensaje: "Inicio de sesión exitoso con Firebase",
                    token: "firebase_token_temporal", // Puedes usar un mock o el token de sesión
                    user: userResponse
                )
                
                // 5. Enviamos el éxito
                promise(.success(session))
            }
        }
        .eraseToAnyPublisher() // 👈 ¡ESTO ERA LO QUE FALTABA! Convierte el Future en AnyPublisher
    }
}
