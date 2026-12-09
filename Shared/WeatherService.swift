import Foundation

/// Cliente de Open-Meteo (gratis, sin API key). https://open-meteo.com
enum WeatherService {
    struct Response: Decodable {
        struct Current: Decodable {
            let temperature_2m: Double
            let apparent_temperature: Double
            let relative_humidity_2m: Int
            let wind_speed_10m: Double
            let weather_code: Int
            let is_day: Int
        }
        struct Hourly: Decodable {
            let time: [TimeInterval]
            let temperature_2m: [Double]
            let weather_code: [Int]
            let is_day: [Int]
        }
        struct Daily: Decodable {
            let temperature_2m_max: [Double]
            let temperature_2m_min: [Double]
            let precipitation_probability_max: [Int?]
            let sunrise: [TimeInterval]
            let sunset: [TimeInterval]
        }
        let current: Current
        let hourly: Hourly
        let daily: Daily
    }

    static func fetch(latitude: Double, longitude: Double, city: String,
                      fahrenheit: Bool = false) async throws -> WeatherSnapshot {
        var c = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        c.queryItems = [
            .init(name: "latitude", value: String(latitude)),
            .init(name: "longitude", value: String(longitude)),
            .init(name: "current", value: "temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day"),
            .init(name: "hourly", value: "temperature_2m,weather_code,is_day"),
            .init(name: "daily", value: "temperature_2m_max,temperature_2m_min,precipitation_probability_max,sunrise,sunset"),
            .init(name: "timezone", value: "auto"),
            .init(name: "timeformat", value: "unixtime"),
            .init(name: "forecast_days", value: "2"),
            .init(name: "temperature_unit", value: fahrenheit ? "fahrenheit" : "celsius"),
        ]
        var request = URLRequest(url: c.url!)
        request.timeoutInterval = 15
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        let r = try JSONDecoder().decode(Response.self, from: data)

        let hours = r.hourly.time.indices.map { i in
            HourForecast(date: Date(timeIntervalSince1970: r.hourly.time[i]),
                         temperature: r.hourly.temperature_2m[i],
                         code: r.hourly.weather_code[i],
                         isDay: r.hourly.is_day[i] == 1)
        }.filter { $0.date > Date().addingTimeInterval(-3600) }

        return WeatherSnapshot(
            fetchedAt: .now, city: city,
            temperature: r.current.temperature_2m,
            apparentTemperature: r.current.apparent_temperature,
            humidity: r.current.relative_humidity_2m,
            windSpeed: r.current.wind_speed_10m,
            code: r.current.weather_code,
            isDay: r.current.is_day == 1,
            high: r.daily.temperature_2m_max.first ?? r.current.temperature_2m,
            low: r.daily.temperature_2m_min.first ?? r.current.temperature_2m,
            precipitationChance: r.daily.precipitation_probability_max.first.flatMap { $0 } ?? 0,
            sunrise: r.daily.sunrise.first.map { Date(timeIntervalSince1970: $0) },
            sunset: r.daily.sunset.first.map { Date(timeIntervalSince1970: $0) },
            hourly: hours)
    }
}
