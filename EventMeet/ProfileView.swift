import SwiftUI
import PhotosUI
import CoreImage
import CoreImage.CIFilterBuiltins

struct ProfileView: View {
    @State private var profileImage: UIImage? = nil
    @State private var photoItem: PhotosPickerItem? = nil
    @State private var counterCreated: Int = 0
    @State private var counterJoined: Int = 0
    @State private var counterRating: Double = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    avatar
                    stats
                    achievements
                    friends
                    qrShare
                    history
                }
                .padding(16)
            }
            .background(Color.emBackground.ignoresSafeArea())
            .navigationTitle("Profil")
            .toolbar { NavigationLink(destination: SettingsView()) { Image(systemName: "gearshape") } }
            .onAppear { animateCounters() }
        }
    }

    private var avatar: some View {
        VStack(spacing: 8) {
            ZStack(alignment: .bottomTrailing) {
                Group {
                    if let img = profileImage { Image(uiImage: img).resizable().scaledToFill() }
                    else { Text("🧑‍💻").font(.largeTitle).frame(maxWidth: .infinity, maxHeight: .infinity) }
                }
                .frame(width: 96, height: 96)
                .background(Color.emPrimary.opacity(0.15))
                .clipShape(Circle())
                PhotosPicker(selection: $photoItem, matching: .images) {
                    Image(systemName: "camera.fill")
                        .padding(8)
                        .background(Color.emPrimary, in: Circle())
                        .foregroundStyle(.white)
                }
                .offset(x: 6, y: 6)
            }
            .onChange(of: photoItem) { _, newItem in
                Task { if let data = try? await newItem?.loadTransferable(type: Data.self), let img = UIImage(data: data) { profileImage = img } }
            }
            Text("Mehmet Y.").font(.emTitle(20)).foregroundStyle(Color.emText)
            Text("İzmir, Türkiye").font(.emBody(14)).foregroundStyle(.secondary)
        }
    }

    private var stats: some View {
        HStack(spacing: 12) {
            stat("🎉", "\(counterCreated)", "Oluşturdu")
            stat("👥", "\(counterJoined)", "Katıldı")
            stat("⭐", String(format: "%.1f", counterRating), "Puan")
        }
        .frame(maxWidth: .infinity)
    }

    private func stat(_ icon: String, _ value: String, _ label: String) -> some View {
        VStack(spacing: 6) {
            Text(icon).font(.title2)
            Text(value).font(.emTitle(18)).foregroundStyle(Color.emText)
            Text(label).font(.emBody(12)).foregroundStyle(.secondary)
        }
        .padding()
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
        .overlay(RoundedRectangle(cornerRadius: AppTheme.cornerRadius).stroke(Color.black.opacity(0.06), lineWidth: 1))
    }

    private var achievements: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Rozetler").font(.emTitle(18))
            ForEach(sampleAchievements, id: \.title) { a in
                VStack(alignment: .leading, spacing: 6) {
                    HStack { Text(a.emoji); Text(a.title).font(.emMedium(14)).foregroundStyle(Color.emText); Spacer(); Text("%\(Int(a.progress*100))").font(.emBody(12)).foregroundStyle(.secondary) }
                    ProgressView(value: a.progress)
                        .tint(.emPrimary)
                }
                .padding(10)
                .background(.white, in: RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.black.opacity(0.06), lineWidth: 1))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var history: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Geçmiş Aktiviteler").font(.emTitle(18))
            VStack(spacing: 10) {
                historyRow("🎸 Müzik gecesi", stars: 4)
                historyRow("🏃‍♂️ Koşu etkinliği", stars: 5)
                historyRow("⚽ Futbol maçı", stars: 3)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func historyRow(_ title: String, stars: Int) -> some View {
        HStack {
            Text(title).font(.emMedium(15)).foregroundStyle(Color.emText)
            Spacer()
            HStack(spacing: 2) {
                ForEach(0..<stars, id: \.self) { _ in Image(systemName: "star.fill").foregroundStyle(.yellow) }
            }
        }
        .padding()
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
        .overlay(RoundedRectangle(cornerRadius: AppTheme.cornerRadius).stroke(Color.black.opacity(0.06), lineWidth: 1))
    }

    private var friends: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Arkadaşlar").font(.emTitle(18))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(1...12, id: \.self) { i in
                        AsyncImage(url: URL(string: "https://i.pravatar.cc/48?img=\(i)")) { img in img.resizable().scaledToFill() } placeholder: { Circle().fill(Color.gray.opacity(0.2)) }
                            .frame(width: 42, height: 42)
                            .clipShape(Circle())
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var qrShare: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("QR ile Paylaş").font(.emTitle(18))
            if let img = generateQRCode(from: "eventmeet://user/ben") {
                Image(uiImage: img).resizable().interpolation(.none).scaledToFit().frame(height: 140)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            ShareLink(item: URL(string: "https://eventmeet.app/u/ben")!) { Label("Profili Paylaş", systemImage: "square.and.arrow.up") }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var sampleAchievements: [(emoji: String, title: String, progress: Double)] {
        [("🎯", "İlk 10 Etkinlik", 0.7), ("🔥", "Seri Katılımcı", 0.45), ("⭐", "Topluluk Lideri", 0.2)]
    }

    private func animateCounters() {
        withAnimation(.easeOut(duration: 0.8)) { counterCreated = 15; counterJoined = 47; counterRating = 4.8 }
    }

    private func generateQRCode(from string: String) -> UIImage? {
        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        if let output = filter.outputImage?.transformed(by: CGAffineTransform(scaleX: 8, y: 8)), let cgimg = context.createCGImage(output, from: output.extent) {
            return UIImage(cgImage: cgimg)
        }
        return nil
    }
}

#Preview {
    ProfileView()
}


