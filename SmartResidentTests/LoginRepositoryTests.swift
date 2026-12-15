//
//  LoginRepositoryTests.swift
//  SmartResident
//
//  Created by Diana Alejandra Pava A on 2/07/26.
//

import XCTest
@MainActor
class LoginRepositoryTests: XCTestCase {
    //System under tests
    private var sut: LoginRepository! // La clase que contiene tu método request(endpoint:)
    private var urlSessionMock: URLSessionServiceMock!
    private var cancellables = Set<AnyCancellable>()
    
    override func setUp() {
        super.setUp()
        urlSessionMock = URLSessionServiceMock()
        let service = NetworkingSubject(urlSessionService: urlSessionMock)
        sut = LoginRepository(networkConnectionSubject: service)//YourNetworkManager(urlSessionService: urlSessionMock)
        cancellables = []
    }
    
    override func tearDown() {
        sut = nil
        urlSessionMock = nil
        cancellables.removeAll()
        super.tearDown()
    }
    
    func test_request_whenSuccess_shouldDecodeDataCorrectly() throws {
        //GIVEN
        let user = UserResponse(id: 1234, email: "diana@gmail.com")
        let expectedUser = LoginResponse(mensaje: "this is an example tests", token: "1234", user: user)
        let jsonData = try JSONEncoder().encode(expectedUser)
        urlSessionMock.mockResult = .success(jsonData)
        
        let expectation = XCTestExpectation(description: "Debe decodificar el usuario")
        var receivedUser: LoginResponse?
        
        //WHEN
        sut.login(email: "", password: "")
            .sink(receiveCompletion: { completion in
                if case .failure(let error) = completion {
                    print("❌ El flujo falló antes de la red con el error: \(error)")
                }
            },
                  receiveValue: { (user: LoginResponse) in
                receivedUser = user
                expectation.fulfill()
            })
            .store(in: &cancellables)
        
        //THEN
        wait(for: [expectation], timeout: 1.0)
        XCTAssertTrue(urlSessionMock.requestCalled)
        XCTAssertEqual(receivedUser?.user.email, "diana@gmail.com")
        XCTAssertEqual(urlSessionMock.lastPassedRequest?.httpMethod, "GET")
    }
    
    func test_request_whenFailure_shouldDecodeDataCorrectly() {
        //GIVEN
        let error = NetworkSubjectError.serverError
        urlSessionMock.mockResult = .failure(error)
        
        let expectation = XCTestExpectation(description: "Debe decodificar el usuario")
        var receivedUser: LoginResponse?
        var errorExpected: NetworkSubjectError?
        
        //WHEN
        sut.login(email: "", password: "")
            .sink(receiveCompletion: { completion in
                switch completion {
                case .finished:
                    expectation.fulfill()
                case .failure(let error):
                    errorExpected = error
                    expectation.fulfill()
                }
            },
                  receiveValue: { (user: LoginResponse) in
                receivedUser = user
                expectation.fulfill()
            })
            .store(in: &cancellables)
        
        //THEN
        wait(for: [expectation], timeout: 1.0)
        XCTAssertNil(receivedUser)
        XCTAssertEqual(errorExpected?.localizedDescription, NetworkSubjectError.serverError.localizedDescription)
    }
    
    
    func test_requestLogin_whenFailure_shouldDecodeDataCorrectly() {
        //GIVEN
        let networkConnectionSubjectMock = NetworkConnectionSubjectMock()
        let sut = LoginRepository(networkConnectionSubject: networkConnectionSubjectMock)
    
        let error = NetworkSubjectError.serverError

        networkConnectionSubjectMock.result = .failure(error)
        
        let expectation = XCTestExpectation(description: "Debe decodificar el usuario")
        var receivedUser: LoginResponse?
        var errorExpected: NetworkSubjectError?
        
        //WHEN
        sut.login(email: "", password: "")
            .sink(receiveCompletion: { completion in
                switch completion {
                case .finished:
                    expectation.fulfill()
                case .failure(let error):
                    errorExpected = error
                    expectation.fulfill()
                }
            },
                  receiveValue: { (user: LoginResponse) in
                receivedUser = user
                expectation.fulfill()
            })
            .store(in: &cancellables)
        
        //THEN
        wait(for: [expectation], timeout: 1.0)
        XCTAssertNil(receivedUser)
        //XCTAssertEqual(errorExpected?.localizedDescription, NetworkSubjectError.serverError.localizedDescription)
    }
    
}

import Foundation
import Combine
@testable import SmartResident
final class URLSessionServiceMock: URLSessionServiceProtocol {
    
    // Propiedades para verificar (Spy)
    var requestCalled = false
    var lastPassedRequest: URLRequest?
    
    // Propiedad para simular la respuesta (Stub)
    var mockResult: Result<Data, Error>?
    
    func request(with request: URLRequest) -> AnyPublisher<Data, Error> {
        requestCalled = true
        lastPassedRequest = request
        
        // Si no configuraste un resultado en el test, falla por defecto
        guard let result = mockResult else {
            return Fail(error: URLError(.unknown))
                .eraseToAnyPublisher()
        }
        
        switch result {
        case .success(let data):
            return Just(data)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        case .failure(let error):
            return Fail(error: error)
                .eraseToAnyPublisher()
        }
    }
}

final class NetworkConnectionSubjectMock: NetworkConnectionSubject {
    
    init() {}
    
    var result: Result<Codable, NetworkSubjectError>?
    func request<T>(endpoint: any SmartResident.Endpoint) -> AnyPublisher<T, SmartResident.NetworkSubjectError> where T : Decodable, T : Encodable {
        if let result {
            switch result {
            case .success(let success):
                return Just(success as! T)
                    .setFailureType(to: NetworkSubjectError.self)
                    .eraseToAnyPublisher()
            case .failure(let failure):
                return Fail(error: failure)
                    .eraseToAnyPublisher()
            }
        }
        
        return Fail(error: NetworkSubjectError.serverError)
            .eraseToAnyPublisher()
    }
}
