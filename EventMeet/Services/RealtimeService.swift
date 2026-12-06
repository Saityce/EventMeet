import Foundation
import Combine

// Firestore entegrasyon yeri: publisher'lar mocklandı
final class RealtimeService: ObservableObject {
    static let shared = RealtimeService()

    private let participantsSubject = PassthroughSubject<(eventId: UUID, attendees: Int), Never>()
    private let statusSubject = PassthroughSubject<(eventId: UUID, status: String), Never>()
    private let typingSubject = PassthroughSubject<(eventId: UUID, user: String, isTyping: Bool), Never>()

    var participantsPublisher: AnyPublisher<(eventId: UUID, attendees: Int), Never> { participantsSubject.eraseToAnyPublisher() }
    var statusPublisher: AnyPublisher<(eventId: UUID, status: String), Never> { statusSubject.eraseToAnyPublisher() }
    var typingPublisher: AnyPublisher<(eventId: UUID, user: String, isTyping: Bool), Never> { typingSubject.eraseToAnyPublisher() }

    // Demo tick — gerçek uygulamada Firestore snapshot listener'ları eklenecek
    func simulateTick(for eventId: UUID) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.participantsSubject.send((eventId: eventId, attendees: Int.random(in: 1...20)))
        }
    }
}


