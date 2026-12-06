import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: EventStore
    @State private var showingDetail: Event? = nil
    @State private var showFilters: Bool = false
    @State private var isRefreshing: Bool = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    header
                    WeatherWidget()
                    searchBar
                    categoryChips
                    popularSection
                    listSection
                }
                .padding(.horizontal, 16)
            }
            .refreshable { await refreshAsync() }
            .background(Color.emBackground.ignoresSafeArea())
            .toolbar { NavigationLink(value: "notifications") { Image(systemName: "bell.badge").foregroundStyle(Color.emText) } }
            .navigationDestination(item: $showingDetail) { event in
                EventDetailView(event: event)
            }
            .navigationDestination(for: String.self) { key in
                if key == "notifications" { NotificationCenterView() } else { EmptyView() }
            }
        }
    }

    private var header: some View {
        HStack {
            Button {
                // Konum seçici aksiyonu (placeholder)
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "mappin.and.ellipse")
                    Text("İzmir, Türkiye")
                }
                .font(.emMedium(16))
                .foregroundStyle(Color.emText)
            }
            Spacer()
            NavigationLink(value: "notifications") {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.emText)
                    if store.notificationCount > 0 {
                        Circle().fill(Color.red)
                            .frame(width: 10, height: 10)
                            .offset(x: 6, y: -6)
                    }
                }
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Etkinlik ara...", text: $store.searchText)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
            Spacer(minLength: 0)
            Button { showFilters.toggle() } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.emPrimary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                .stroke(Color.black.opacity(0.06), lineWidth: 1)
        )
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(for: nil, title: "Tümü (\(store.count(for: nil)))", emoji: "⭐")
                ForEach(EventCategory.allCases) { category in
                    chip(for: category, title: "\(category.rawValue) (\(store.count(for: category)))", emoji: category.emoji)
                }
            }.padding(.vertical, 2)
        }
    }

    private func chip(for category: EventCategory?, title: String, emoji: String) -> some View {
        let isSelected = store.selectedCategory == category
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                store.selectedCategory = category
            }
        } label: {
            HStack(spacing: 6) {
                Text(emoji)
                Text(title)
                    .font(.emMedium(14))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.emPrimary.opacity(0.15) : .white)
            .foregroundStyle(isSelected ? Color.emPrimary : Color.emText)
            .clipShape(Capsule())
            .overlay(
                Capsule().stroke(isSelected ? Color.emPrimary.opacity(0.35) : Color.black.opacity(0.06), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: store.selectedCategory)
    }

    private var popularSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Popüler Bu Hafta")
                .font(.emTitle(18))
                .foregroundStyle(Color.emText)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(store.events.sorted { $0.attendees > $1.attendees }.prefix(5)) { event in
                        EventCardView(event: event) { showingDetail = event } joinAction: { store.toggleJoin(event: event) }
                            .frame(width: 300)
                    }
                }
            }
        }
    }

    private var listSection: some View {
        VStack(spacing: 12) {
            if store.isLoading { skeletonList } else {
                ForEach(store.filteredEvents) { event in
                    EventCardView(event: event) { showingDetail = event } joinAction: { store.toggleJoin(event: event) }
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
            }
        }
        .padding(.vertical, 6)
    }

    private var skeletonList: some View {
        ForEach(0..<4, id: \.self) { _ in
            RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                .fill(Color.gray.opacity(0.15))
                .frame(height: 92)
                .shimmer()
        }
    }

    private func refreshAsync() async {
        store.refresh()
        try? await Task.sleep(nanoseconds: 1_100_000_000)
    }
}

#Preview {
    HomeView().environmentObject(EventStore())
}


