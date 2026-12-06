import Foundation
import CoreLocation
import Combine

final class WeatherManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var temperature: Int = 0
    @Published var condition: String = "—"
    @Published var weatherIcon: String = "cloud"

    private let locationManager = CLLocationManager()
    private var cancellables = Set<AnyCancellable>()

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        // Not: Info.plist izin anahtarları eklenene kadar demo veri kullanıyoruz
        // locationManager.requestWhenInUseAuthorization()
        // locationManager.requestLocation()
        self.temperature = 28
        self.condition = "Güneşli"
        self.weatherIcon = "sun.max.fill"
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let coordinate = locations.first?.coordinate else { return }
        fetchWeather(lat: coordinate.latitude, lon: coordinate.longitude)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Basit fallback
        self.temperature = 24
        self.condition = "Açık"
        self.weatherIcon = "sun.max"
    }

    // Placeholder demo fetcher (gerçek API entegresi için burayı değiştirin)
    private func fetchWeather(lat: Double, lon: Double) {
        // Demo verisi — gerçek API çağrısı yerine hızlı simülasyon
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.temperature = 28
            self.condition = "Güneşli"
            self.weatherIcon = "sun.max.fill"
        }
    }
}


