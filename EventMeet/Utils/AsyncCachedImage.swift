import SwiftUI

final class ImageCache {
    static let shared = ImageCache()
    private let cache = NSCache<NSURL, UIImage>()
    private init() { cache.countLimit = 300 }
    func image(for url: NSURL) -> UIImage? { cache.object(forKey: url) }
    func insert(_ image: UIImage, for url: NSURL) { cache.setObject(image, forKey: url) }
}

struct AsyncCachedImage<Placeholder: View>: View {
    let url: URL?
    var contentMode: ContentMode = .fill
    @ViewBuilder var placeholder: () -> Placeholder

    @State private var image: UIImage? = nil

    var body: some View {
        Group {
            if let image { Image(uiImage: image).resizable().aspectRatio(contentMode: contentMode) }
            else { placeholder().onAppear(perform: load) }
        }
    }

    private func load() {
        guard let url else { return }
        let nsUrl = url as NSURL
        if let cached = ImageCache.shared.image(for: nsUrl) { self.image = cached; return }
        let task = URLSession.shared.dataTask(with: url) { data, _, _ in
            if let data, let img = UIImage(data: data) {
                ImageCache.shared.insert(img, for: nsUrl)
                DispatchQueue.main.async { self.image = img }
            }
        }
        task.resume()
    }
}


