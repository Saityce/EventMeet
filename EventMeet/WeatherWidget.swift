import SwiftUI

struct WeatherWidget: View {
    @StateObject private var weatherManager = WeatherManager()

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: weatherManager.weatherIcon)
                .font(.title3)
                .foregroundStyle(Color.emPrimary)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(weatherManager.temperature)°C")
                    .font(.emTitle(18))
                    .foregroundStyle(Color.emText)
                Text(weatherManager.condition)
                    .font(.emBody(12))
                    .foregroundStyle(.secondary)
            }
            Spacer()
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
}

#Preview { WeatherWidget() }


