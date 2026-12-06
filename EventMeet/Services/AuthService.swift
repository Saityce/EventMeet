import Foundation
import Combine

// Placeholder AuthService — Firebase entegrasyonu için arayüz
protocol AuthServicing {
    var currentUserId: String? { get }
    func signIn(email: String, password: String) -> AnyPublisher<Void, Error>
    func signUp(name: String, email: String, password: String) -> AnyPublisher<Void, Error>
    func signOut() -> AnyPublisher<Void, Never>
}

final class AuthService: AuthServicing {
    private(set) var currentUserId: String? = nil

    func signIn(email: String, password: String) -> AnyPublisher<Void, Error> {
        // Firebase Auth ile değiştirilecek mock
        Just(()).setFailureType(to: Error.self)
            .delay(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .handleEvents(receiveOutput: { [weak self] in self?.currentUserId = "demo-user" })
            .eraseToAnyPublisher()
    }

    func signUp(name: String, email: String, password: String) -> AnyPublisher<Void, Error> {
        Just(()).setFailureType(to: Error.self)
            .delay(for: .milliseconds(400), scheduler: DispatchQueue.main)
            .handleEvents(receiveOutput: { [weak self] in self?.currentUserId = "demo-user" })
            .eraseToAnyPublisher()
    }

    func signOut() -> AnyPublisher<Void, Never> {
        Just(()).delay(for: .milliseconds(200), scheduler: DispatchQueue.main)
            .handleEvents(receiveOutput: { [weak self] in self?.currentUserId = nil })
            .eraseToAnyPublisher()
    }
}


