import SwiftUI
import Charts

struct MyEventsView: View {
    @EnvironmentObject var store: EventStore
    @State private var scope: Int = 0 // 0: Oluşturduklarım, 1: Katıldıklarım
    @State private var viewMode: Int = 0 // 0: Liste, 1: Takvim
    @State private var selectedDate: Date = Date()

    private var currentUserName: String { "Ben" }

    private var ownedEvents: [Event] {
        store.events.filter { $0.host == currentUserName }
    }
    private var joinedEvents: [Event] {
        store.events.filter { $0.host != currentUserName }
    }
    private var dataSource: [Event] { scope == 0 ? ownedEvents : joinedEvents }

    private var upcoming: [Event] { dataSource.filter { $0.date >= .now }.sorted { $0.date < $1.date } }
    private var past: [Event] { dataSource.filter { $0.date < .now }.sorted { $0.date > $1.date } }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                header
                statsChart
                if viewMode == 0 { listView } else { calendarView }
            }
            .padding(.horizontal, 12)
            .navigationTitle("Etkinliklerim")
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Picker("Kapsam", selection: $scope) {
                Text("Oluşturduklarım").tag(0)
                Text("Katıldıklarım").tag(1)
            }.pickerStyle(.segmented)

            Picker("Görünüm", selection: $viewMode) {
                Text("Liste").tag(0)
                Text("Takvim").tag(1)
            }.pickerStyle(.segmented)
        }
    }

    private var listView: some View {
        Group {
            if dataSource.isEmpty {
                emptyState
            } else {
                List {
                    if !upcoming.isEmpty {
                        Section("Yaklaşan") {
                            ForEach(upcoming) { event in
                                EventRow(event: event)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) { /* delete */ } label: { Label("Sil", systemImage: "trash") }
                                    }
                                    .swipeActions(edge: .leading) {
                                        Button { /* edit */ } label: { Label("Düzenle", systemImage: "pencil") }
                                    }
                                    .contextMenu { quickActions(for: event) }
                            }
                        }
                    }
                    if !past.isEmpty {
                        Section("Geçmiş") {
                            ForEach(past) { event in
                                EventRow(event: event)
                                    .contextMenu { quickActions(for: event) }
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
    }

    private var calendarView: some View {
        VStack(spacing: 8) {
            DatePicker("Tarih", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .tint(.emPrimary)
            let dayEvents = dataSource.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
            if dayEvents.isEmpty {
                emptyState
            } else {
                List(dayEvents) { e in EventRow(event: e) }
                    .listStyle(.plain)
            }
        }
    }

    private func quickActions(for e: Event) -> some View {
        Group {
            Button { /* edit */ } label: { Label("Düzenle", systemImage: "pencil") }
            Button { /* share */ } label: { Label("Paylaş", systemImage: "square.and.arrow.up") }
            Button(role: .destructive) { /* cancel */ } label: { Label("İptal Et", systemImage: "xmark.circle") }
            Button { /* duplicate */ } label: { Label("Kopyala", systemImage: "doc.on.doc") }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Text("🚀").font(.largeTitle)
            Text("Henüz burada etkinlik yok")
                .font(.emMedium(16)).foregroundStyle(Color.emText)
            Text("Hadi bir etkinlik oluştur veya keşfetmeye başla!")
                .font(.emBody(13)).foregroundStyle(.secondary)
            HStack {
                Button("Keşfet") { /* navigate home */ }
                    .buttonStyle(.bordered)
                Button("Oluştur") { /* navigate create */ }
                    .buttonStyle(.borderedProminent)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var statsChart: some View {
        let ds = (scope == 0 ? ownedEvents : joinedEvents)
        let grouped = Dictionary(grouping: ds, by: { $0.category }).map { (key, value) in
            CategoryCount(category: key, count: value.count)
        }
        return Group {
            if grouped.isEmpty { EmptyView() } else {
                Chart(grouped) {
                    BarMark(
                        x: .value("Kategori", $0.category.rawValue),
                        y: .value("Adet", $0.count)
                    )
                    .foregroundStyle(Color.emPrimary.gradient)
                }
                .frame(height: 160)
                .padding(8)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
                .overlay(RoundedRectangle(cornerRadius: AppTheme.cornerRadius).stroke(Color.black.opacity(0.06), lineWidth: 1))
            }
        }
    }
}

private struct CategoryCount: Identifiable {
    var id: String { category.rawValue }
    let category: EventCategory
    let count: Int
}

private struct EventRow: View {
    var event: Event
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Text(event.category.emoji)
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(event.title).font(.emMedium(16)).foregroundStyle(Color.emText)
                    statusBadge
                }
                Text("\(event.date.emDisplay) • \(event.attendees)/\(event.capacity) kişi")
                    .font(.emBody(13)).foregroundStyle(.secondary)
            }
            Spacer()
            Menu {
                Button { /* edit */ } label: { Label("Düzenle", systemImage: "pencil") }
                Button { /* share */ } label: { Label("Paylaş", systemImage: "square.and.arrow.up") }
                Button(role: .destructive) { /* cancel */ } label: { Label("İptal Et", systemImage: "xmark.circle") }
                Button { /* duplicate */ } label: { Label("Kopyala", systemImage: "doc.on.doc") }
            } label: {
                Image(systemName: "ellipsis").foregroundStyle(.secondary)
            }
        }
    }

    private var statusBadge: some View {
        let (text, color): (String, Color) = {
            switch event.status {
            case .confirmed: return ("Onaylı", .green)
            case .pending: return ("Beklemede", .orange)
            case .cancelled: return ("İptal", .red)
            }
        }()
        return Text(text)
            .font(.emBody(11))
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

#Preview {
    MyEventsView().environmentObject(EventStore())
}


