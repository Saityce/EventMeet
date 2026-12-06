import SwiftUI

struct SettingsView: View {
    @State private var notificationsEnabled: Bool = true
    @State private var showDistanceInKm: Bool = true
    var body: some View {
        Form {
            Section("Genel") {
                Toggle("Bildirimler", isOn: $notificationsEnabled)
                Toggle("Mesafe (km)", isOn: $showDistanceInKm)
            }
            Section("Hesap") {
                Button("Çıkış Yap", role: .destructive) {}
            }
        }
        .navigationTitle("Ayarlar")
    }
}

#Preview { SettingsView() }

