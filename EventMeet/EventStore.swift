import Foundation

final class EventStore: ObservableObject {
    @Published var events: [Event]
    @Published var searchText: String = ""
    @Published var selectedCategory: EventCategory? = nil
    @Published var isLoading: Bool = false
    @Published var notificationCount: Int = 2

    init(events: [Event] = Event.samples) {
        self.events = events
    }

    var filteredEvents: [Event] {
        var result = events
        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !query.isEmpty {
            result = result.filter { $0.title.lowercased().contains(query) || $0.location.lowercased().contains(query) }
        }
        return result.sorted { $0.date < $1.date }
    }

    func add(_ event: Event) {
        events.append(event)
    }

    func toggleJoin(event: Event) {
        guard let index = events.firstIndex(of: event) else { return }
        var item = events[index]
        if item.isFull { return }
        item.attendees += 1
        events[index] = item
    }

    func refresh() {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            // Demo refresh: attendee sayıları rastgele artar
            self.events = self.events.map { e in
                var item = e
                if !item.isFull { item.attendees = min(item.attendees + Int.random(in: 0...1), item.capacity) }
                return item
            }
            self.isLoading = false
        }
    }

    func count(for category: EventCategory?) -> Int {
        if let category { return events.filter { $0.category == category }.count }
        return events.count
    }
}


