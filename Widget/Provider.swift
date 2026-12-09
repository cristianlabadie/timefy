import WidgetKit
import CoreLocation

struct ClockWeatherEntry: TimelineEntry {
    let date: Date
    let weather: WeatherSnapshot?
    let config: ConfigurationIntent

    /// Inicio del minuto de esta entrada: base para los segundos en vivo.
    var minuteStart: Date { Calendar.current.dateInterval(of: .minute, for: date)?.start ?? date }
}

struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> ClockWeatherEntry {
        ClockWeatherEntry(date: .now, weather: .placeholder, config: ConfigurationIntent())
    }

    func snapshot(for configuration: ConfigurationIntent, in context: Context) async -> ClockWeatherEntry {
        if context.isPreview {
            return ClockWeatherEntry(date: .now, weather: SharedStore.cachedWeather ?? .placeholder, config: configuration)
        }
        return ClockWeatherEntry(date: .now, weather: await loadWeather(configuration), config: configuration)
    }

    /// Una entrada por minuto durante la próxima hora (así el reloj usa tipografía propia)
    /// y se vuelve a pedir el clima cada hora (~24 recargas/día, dentro del presupuesto de WidgetKit).
    func timeline(for configuration: ConfigurationIntent, in context: Context) async -> Timeline<ClockWeatherEntry> {
        let weather = await loadWeather(configuration)
        let cal = Calendar.current
        let startOfMinute = cal.dateInterval(of: .minute, for: .now)?.start ?? .now
        let entries = (0..<60).map { offset in
            ClockWeatherEntry(date: cal.date(byAdding: .minute, value: offset, to: startOfMinute)!,
                              weather: weather, config: configuration)
        }
        return Timeline(entries: entries, policy: .atEnd)
    }

    private func loadWeather(_ config: ConfigurationIntent) async -> WeatherSnapshot? {
        let cached = SharedStore.cachedWeather
        guard let loc = currentLocation() else { return cached }
        do {
            let fresh = try await WeatherService.fetch(latitude: loc.latitude, longitude: loc.longitude,
                                                       city: loc.city, fahrenheit: config.fahrenheit)
            SharedStore.cachedWeather = fresh
            return fresh
        } catch {
            return cached
        }
    }

    /// GPS si el widget tiene permiso y no se eligió ciudad manual; si no, la ubicación guardada por la app.
    private func currentLocation() -> SharedStore.SavedLocation? {
        let saved = SharedStore.location
        if !SharedStore.usesManualLocation {
            let manager = CLLocationManager()
            if manager.isAuthorizedForWidgetUpdates, let gps = manager.location {
                return .init(latitude: gps.coordinate.latitude, longitude: gps.coordinate.longitude,
                             city: saved?.city ?? "")
            }
        }
        return saved
    }
}
