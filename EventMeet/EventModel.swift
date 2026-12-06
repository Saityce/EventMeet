import Foundation
import CoreLocation

enum EventStatus: String, CaseIterable, Identifiable {
    case confirmed
    case pending
    case cancelled

    var id: String { rawValue }
}

enum EventCategory: String, CaseIterable, Identifiable {
    case music = "Müzik"
    case sports = "Spor"
    case food = "Yemek"
    case books = "Kitap"
    case social = "Sosyal"
    case education = "Eğitim"
    case other = "Diğer"

    var id: String { rawValue }
    var name: String { rawValue }
    var emoji: String {
        switch self {
        case .music: return "🎵"
        case .sports: return "🏃‍♂️"
        case .food: return "🍽️"
        case .books: return "📚"
        case .social: return "☕"
        case .education: return "📚"
        case .other: return "➕"
        }
    }
}

struct Event: Identifiable, Equatable, Hashable {
    let id: UUID
    var title: String
    var date: Date
    var location: String
    var capacity: Int
    var attendees: Int
    var category: EventCategory
    var host: String
    var description: String
    var creatorImageURL: String?
    var coverImageURL: String?
    var distanceKm: Double?
    var latitude: Double?
    var longitude: Double?
    var status: EventStatus

    init(
        id: UUID = UUID(),
        title: String,
        date: Date,
        location: String,
        capacity: Int,
        attendees: Int,
        category: EventCategory,
        host: String,
        description: String,
        creatorImageURL: String? = nil,
        coverImageURL: String? = nil,
        distanceKm: Double? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil,
        status: EventStatus = .confirmed
    ) {
        self.id = id
        self.title = title
        self.date = date
        self.location = location
        self.capacity = max(capacity, 1)
        self.attendees = min(max(attendees, 0), self.capacity)
        self.category = category
        self.host = host
        self.description = description
        self.creatorImageURL = creatorImageURL
        self.coverImageURL = coverImageURL
        self.distanceKm = distanceKm
        self.latitude = latitude
        self.longitude = longitude
        self.status = status
    }

    var isFull: Bool { attendees >= capacity }
}

extension Event {
    static let samples: [Event] = [
        Event(title: "Akustik Gece", date: .now.addingTimeInterval(60*60*2), location: "Bornova Sahil", capacity: 15, attendees: 8, category: .music, host: "Ahmet K.", description: "Gitar çalan ve müzik sevenler buluşuyor.", creatorImageURL: "https://i.pravatar.cc/48?img=1", coverImageURL: "https://picsum.photos/seed/music1/800/400", distanceKm: 3.2, latitude: 38.4639, longitude: 27.2220, status: .confirmed),
        Event(title: "Futbol Maçı", date: .now.addingTimeInterval(60*60*24), location: "Alsancak Stadı", capacity: 22, attendees: 18, category: .sports, host: "Can D.", description: "Herkes seviyesine uygun, eğlencelik maç.", creatorImageURL: "https://i.pravatar.cc/48?img=2", coverImageURL: "https://picsum.photos/seed/football1/800/400", distanceKm: 4.7, latitude: 38.4381, longitude: 27.1458, status: .pending),
        Event(title: "Akşam Yürüyüşü", date: .now.addingTimeInterval(60*60*26), location: "Kordon", capacity: 5, attendees: 2, category: .sports, host: "You", description: "Gün batımında yürüyüş.", creatorImageURL: "https://i.pravatar.cc/48?img=3", coverImageURL: "https://picsum.photos/seed/walk1/800/400", distanceKm: 1.1, latitude: 38.4326, longitude: 27.1419, status: .cancelled)
    ]
}

extension DateFormatter {
    static let emShort: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale(identifier: "tr_TR")
        df.dateStyle = .medium
        df.timeStyle = .short
        return df
    }()
}

extension Date {
    var emDisplay: String { DateFormatter.emShort.string(from: self) }
}


