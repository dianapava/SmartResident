import Foundation
import Combine

protocol AuthInteractorInputProtocol: AnyObject {
    // La variable que conecta de vuelta al Presenter
    var presenter: AuthInteractorOutputProtocol? { get set }
    
    // Las funciones que el Presenter le puede ordenar ejecutar al Interactor
    func executeLogin(credentials: UserCredentials)
}

class AuthInteractor: AuthInteractorInputProtocol {
    
    private let loginRepositoryProtocol: LoginRepositoryProtocol
    weak var presenter: AuthInteractorOutputProtocol?
    
    private var cancellables = Set<AnyCancellable>()
    
    init(loginRepositoryProtocol: LoginRepositoryProtocol) {
        self.loginRepositoryProtocol = loginRepositoryProtocol
    }
    
    func executeLogin(credentials: UserCredentials) {
        loginRepositoryProtocol.login(email: credentials.email, password: credentials.password)
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { [weak self] completion in
                if case .failure(let error) = completion {
                    print("❌ Error en login: \(error.description)")
                    self?.presenter?.didLoginWithFailure(error: error)
                }
            }, receiveValue: { [weak self] response in
                print("🎉 Login exitoso. Token: \(response.token)")
                self?.presenter?.didLoginWithSuccess(token: response.token)
            })
            .store(in: &cancellables)
    }
}
