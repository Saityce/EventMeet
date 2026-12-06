import SwiftUI
import MapKit

struct EventDetailView: View {
    @EnvironmentObject var store: EventStore
    let event: Event
    @State private var navBarVisible: Bool = false

    var body: some View {
        ScrollView {
            GeometryReader { geo in
                let y = geo.frame(in: .global).minY
                cover
                    .frame(height: max(220 + (y > 0 ? y : 0), 220))
                    .offset(y: (y > 0 ? -y : 0))
            }
            .frame(height: 220)

            VStack(alignment: .leading, spacing: 16) {
                headerSticky
                info
                description
                attendees
                actions
                similar
            }
            .padding(16)
        }
        .background(Color.emBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }

    private var cover: some View {
        ZStack(alignment: .bottomLeading) {
            if let url = URL(string: event.coverImageURL ?? "") {
                AsyncImage(url: url) { img in
                    img.resizable().scaledToFill()
                } placeholder: {
                    Rectangle().fill(LinearGradient.emCardGradient)
                }
            } else {
                Rectangle().fill(LinearGradient.emCardGradient)
            }
            LinearGradient(gradient: Gradient(colors: [.black.opacity(0.0), .black.opacity(0.5)]), startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 6) {
                Text(event.title).font(.emTitle(22)).foregroundStyle(.white)
                HStack { Image(systemName: "mappin"); Text(event.location) }.foregroundStyle(.white.opacity(0.9)).font(.emBody(13))
            }
            .padding()
        }
    }

    private var headerSticky: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: event.creatorImageURL ?? "")) { img in img.resizable().scaledToFill() } placeholder: { Circle().fill(Color.gray.opacity(0.2)) }
                .frame(width: 36, height: 36).clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text("Oluşturan: \(event.host)").font(.emMedium(14)).foregroundStyle(Color.emText)
                Text(event.date.emDisplay).font(.emBody(12)).foregroundStyle(.secondary)
            }
            Spacer()
            Button { store.toggleJoin(event: event) } label: {
                Text(event.isFull ? "Dolu" : "Katıl")
                    .font(.emMedium(14))
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(event.isFull ? Color.gray.opacity(0.2) : Color.emPrimary)
                    .foregroundStyle(event.isFull ? AnyShapeStyle(.secondary) : AnyShapeStyle(Color.white))
                    .clipShape(Capsule())
            }.disabled(event.isFull)
        }
    }

    private var info: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(event.date.emDisplay, systemImage: "calendar")
            Label(event.location, systemImage: "mappin")
        }
        .font(.emBody(15))
        .foregroundStyle(Color.emText)
    }

    private var description: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Açıklama").font(.emTitle(18))
            Text(event.description).font(.emBody(15)).foregroundStyle(.secondary)
        }
    }

    private var attendees: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Katılımcılar (\(event.attendees)/\(event.capacity))").font(.emTitle(18))
            HStack(spacing: -8) {
                ForEach(0..<min(event.attendees, 8), id: \.self) { idx in
                    let url = URL(string: "https://i.pravatar.cc/48?img=\(idx+1)")
                    AsyncImage(url: url) { img in img.resizable().scaledToFill() } placeholder: { Circle().fill(Color.gray.opacity(0.2)) }
                        .frame(width: 34, height: 34)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(.white, lineWidth: 2))
                }
                if event.attendees > 8 {
                    Text("+\(event.attendees - 8)").font(.emMedium(13))
                        .padding(.horizontal, 8).padding(.vertical, 6)
                        .background(.white, in: Capsule())
                        .overlay(Capsule().stroke(Color.black.opacity(0.06), lineWidth: 1))
                }
            }
        }
    }

    private var actions: some View {
        HStack(spacing: 12) {
            Button { openMaps() } label: { labelCapsule("Nasıl Gidilir", systemName: "map") }
            ShareLink(item: URL(string: "https://eventmeet.app/events/\(event.id)")!) { labelCapsule("Paylaş", systemName: "square.and.arrow.up") }
            Button { /* report */ } label: { labelCapsule("Bildir", systemName: "flag") }
        }
    }

    private func labelCapsule(_ text: String, systemName: String) -> some View {
        HStack { Image(systemName: systemName); Text(text) }
            .font(.emBody(13))
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(.white, in: Capsule())
            .overlay(Capsule().stroke(Color.black.opacity(0.06), lineWidth: 1))
    }

    private var similar: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Benzer Etkinlikler").font(.emTitle(18))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(store.events.filter { $0.category == event.category && $0.id != event.id }.prefix(5)) { e in
                        EventCardView(event: e) { } joinAction: { store.toggleJoin(event: e) }
                            .frame(width: 280)
                    }
                }
            }
        }
    }

    private func openMaps() {
        guard let lat = event.latitude, let lon = event.longitude else { return }
        let url = URL(string: "http://maps.apple.com/?daddr=\(lat),\(lon)")!
        UIApplication.shared.open(url)
    }
}

#Preview {
    EventDetailView(event: Event.samples[0]).environmentObject(EventStore())
}


