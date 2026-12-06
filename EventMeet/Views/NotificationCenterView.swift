import SwiftUI
import Combine

struct NotificationCenterView: View {
    @State private var notifications: [AppNotification] = []
    @State private var cancellables = Set<AnyCancellable>()

    var body: some View {
        List(notifications) { n in
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(icon(for: n.category))
                    Text(n.title).font(.emMedium(15)).foregroundStyle(Color.emText)
                    Spacer()
                    Text(n.date.emDisplay).font(.emBody(11)).foregroundStyle(.secondary)
                }
                Text(n.body).font(.emBody(13)).foregroundStyle(.secondary)
            }
            .listRowBackground(n.isRead ? Color.white : Color.emPrimary.opacity(0.05))
        }
        .toolbar { Button("Hepsini Okundu Yap") { NotificationService.shared.markAllRead() } }
        .onAppear {
            NotificationService.shared.notificationsPublisher
                .receive(on: DispatchQueue.main)
                .sink { self.notifications = $0 }
                .store(in: &cancellables)
        }
        .navigationTitle("Bildirimler")
    }

    private func icon(for c: AppNotificationCategory) -> String {
        switch c {
        case .eventReminder: return "⏰"
        case .newParticipant: return "🧑‍🤝‍🧑"
        case .eventStatus: return "📣"
        case .emergency: return "🚨"
        }
    }
}

#Preview { NotificationCenterView() }


