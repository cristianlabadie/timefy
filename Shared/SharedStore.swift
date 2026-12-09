import Foundation
import CoreLocation

/// Datos compartidos entre la app y el widget mediante el App Group.
enum SharedStore {
    static let appGroup = "group.com.crispy.StandByClima"
    static let defaults = UserDefaults(suiteName: appGroup) ?? .standard

    private enum Key {
        static let lat = "loc.lat", lon = "loc.lon", city = "loc.city"
        static let manual = "loc.manual", cache = "weather.cache"
    }

    struct SavedLocation: Codable, Equatable {
        var latitude: Double
        var longitude: Double
        var city: String
    }

    /// Si es true, el widget usa la ciudad elegida a mano y no el GPS.
    static var usesManualLocation: Bool {
        get { defaults.bool(forKey: Key.manual) }
        set { defaults.set(newValue, forKey: Key.manual) }
    }

    static var location: SavedLocation? {
        get {
            guard defaults.object(forKey: Key.lat) != nil else { return nil }
            return SavedLocation(latitude: defaults.double(forKey: Key.lat),
                                 longitude: defaults.double(forKey: Key.lon),
                                 city: defaults.string(forKey: Key.city) ?? "")
        }
        set {
            guard let v = newValue else {
                [Key.lat, Key.lon, Key.city].forEach { defaults.removeObject(forKey: $0) }
                return
            }
            defaults.set(v.latitude, forKey: Key.lat)
            defaults.set(v.longitude, forKey: Key.lon)
            defaults.set(v.city, forKey: Key.city)
        }
    }

    /// Último clima descargado: se usa si falla la red.
    static var cachedWeather: WeatherSnapshot? {
        get {
            guard let data = defaults.data(forKey: Key.cache) else { return nil }
            return try? JSONDecoder().decode(WeatherSnapshot.self, from: data)
        }
        set { defaults.set(try? JSONEncoder().encode(newValue), forKey: Key.cache) }
    }
}
