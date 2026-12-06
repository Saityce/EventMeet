
import Foundation

enum EventTemplate: String, CaseIterable, Identifiable {
    case sport = "sport"
    case music = "music"
    case food = "food"
    case coffee = "coffee"
    case education = "education"
    case custom = "custom"
    
    var id: String { rawValue }
    
    var emoji: String {
        switch self {
        case .sport: return "🏃‍♂️"
        case .music: return "🎵"
        case .food: return "🍽️"
        case .coffee: return "☕"
        case .education: return "📚"
        case .custom: return "✨"
        }
    }
    
    var title: String {
        switch self {
        case .sport: return "Spor Aktivitesi"
        case .music: return "Müzik Etkinliği"
        case .food: return "Yemek & İçecek"
        case .coffee: return "Kahve Buluşması"
        case .education: return "Eğitim/Workshop"
        case .custom: return "Özel Etkinlik"
        }
    }
    
    var description: String {
        switch self {
        case .sport: return "Otomatik spor kategorisi, 2 saat süre"
        case .music: return "Otomatik müzik kategorisi, akşam saatleri"
        case .food: return "Otomatik yemek kategorisi, öğle/akşam"
        case .coffee: return "Otomatik sosyal kategori, 1 saat"
        case .education: return "Otomatik eğitim kategorisi, 3 saat"
        case .custom: return "Sıfırdan oluştur"
        }
    }
    
    var category: EventCategory {
        switch self {
        case .sport: return .sports
        case .music: return .music
        case .food: return .food
        case .coffee: return .social
        case .education: return .education
        case .custom: return .other
        }
    }
    
    var duration: TimeInterval {
        switch self {
        case .sport: return 7200 // 2 hours
        case .music: return 10800 // 3 hours
        case .food: return 7200 // 2 hours
        case .coffee: return 3600 // 1 hour
        case .education: return 10800 // 3 hours
        case .custom: return 7200 // 2 hours
        }
    }
}

enum CreateEventStep: Int, CaseIterable {
    case templateSelection = 0
    case basicInfo = 1
    case locationSettings = 2
    case details = 3
    case preview = 4
    
    var next: CreateEventStep? {
        CreateEventStep(rawValue: rawValue + 1)
    }
    
    var previous: CreateEventStep? {
        CreateEventStep(rawValue: rawValue - 1)
    }
    
    var title: String {
        switch self {
        case .templateSelection: return "Template Seç"
        case .basicInfo: return "Temel Bilgiler"
        case .locationSettings: return "Konum & Ayarlar"
        case .details: return "Detaylar"
        case .preview: return "Önizleme"
        }
    }
}

