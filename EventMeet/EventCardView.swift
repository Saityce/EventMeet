import SwiftUI

struct EventCardView: View {
    var event: Event
    var tapAction: () -> Void
    var joinAction: () -> Void

    var body: some View {
        Button(action: tapAction) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(LinearGradient.emCardGradient)
                        .frame(width: 54, height: 54)
                    Text(event.category.emoji).font(.title2)
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .center, spacing: 8) {
                        Text(event.title)
                            .font(.emTitle(18))
                            .foregroundStyle(Color.emText)
                        Spacer(minLength: 4)
                        AsyncCachedImage(url: URL(string: event.creatorImageURL ?? ""), contentMode: .fill) {
                            Circle().fill(Color.gray.opacity(0.2))
                        }
                        .frame(width: 24, height: 24)
                        .clipShape(Circle())
                    }

                    HStack(spacing: 10) {
                        Label(event.date.emDisplay, systemImage: "calendar")
                        Label(event.location, systemImage: "mappin")
                        Spacer()
                        if let d = event.distanceKm { Text(String(format: "%.1f km", d)).font(.emBody(12)).foregroundStyle(.secondary) }
                    }
                    .font(.emBody(12))
                    .foregroundStyle(.secondary)

                    HStack {
                        Label("\(event.attendees)/\(event.capacity) kişi", systemImage: "person.2")
                            .font(.emMedium(13))
                            .foregroundStyle(.secondary)
                        Spacer()
                        joinButton
                    }
                }
            }
            .padding(14)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                    .stroke(Color.black.opacity(0.06), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var joinButton: some View {
        Button(action: {
            joinAction()
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }) {
            Text(event.isFull ? "Dolu" : "Katıl")
                .font(.emMedium(13))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(event.isFull ? Color.gray.opacity(0.2) : Color.emPrimary)
                .foregroundStyle(event.isFull ? AnyShapeStyle(.secondary) : AnyShapeStyle(Color.white))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(event.isFull)
    }
}

#Preview {
    EventCardView(event: Event.samples[0], tapAction: {}, joinAction: {})
        .padding()
        .background(Color.emBackground)
}


