import WidgetKit
import SwiftUI

@main
struct StandByClimaBundle: WidgetBundle {
    var body: some Widget { StandByClimaWidget() }
}

struct StandByClimaWidget: Widget {
    let kind = "StandByClimaWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ConfigurationIntent.self, provider: Provider()) { entry in
            WidgetRootView(entry: entry)
        }
        .configurationDisplayName("Hora y clima")
        .description("La hora con el clima actual. Ideal para el modo StandBy.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

struct WidgetRootView: View {
    let entry: ClockWeatherEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.showsWidgetContainerBackground) private var showsBackground

    var body: some View {
        let accent = entry.config.accent.color(for: entry.weather)
        Group {
            if family == .systemMedium {
                MediumView(entry: entry, accent: accent)
            } else {
                switch entry.config.design {
                case .clasico:    ClassicView(entry: entry, accent: accent)
                case .dividido:   SplitView(entry: entry, accent: accent)
                case .pronostico: ForecastView(entry: entry, accent: accent)
                case .minimal:    MinimalView(entry: entry, accent: accent)
                case .soloClima:  WeatherOnlyView(entry: entry, accent: accent)
                }
            }
        }
        // En StandBy el fondo se oculta (pantalla negra); en inicio se ve el degradado.
        .padding(showsBackground ? 14 : 6)
        .foregroundStyle(.white)
        .containerBackground(for: .widget) {
            LinearGradient(colors: [Color(white: 0.12), .black], startPoint: .top, endPoint: .bottom)
        }
        .widgetURL(URL(string: "standbyclima://open"))
    }
}

#Preview("Clásico", as: .systemSmall) {
    StandByClimaWidget()
} timeline: {
    ClockWeatherEntry(date: .now, weather: .placeholder, config: ConfigurationIntent())
}
