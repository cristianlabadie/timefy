import Foundation

struct HourForecast: Codable, Hashable, Identifiable {
    var id: Date { date }
    let date: Date
    let temperature: Double
    let code: Int
    let isDay: Bool
}

struct WeatherSnapshot: Codable, Hashable {
    let fetchedAt: Date
    let city: String
    let temperature: Double
    let apparentTemperature: Double
    let humidity: Int
    let windSpeed: Double
    let code: Int
    let isDay: Bool
    let high: Double
    let low: Double
    let precipitationChance: Int
    let sunrise: Date?
    let sunset: Date?
    let hourly: [HourForecast]

    var condition: WeatherCondition { WeatherCondition(code: code) }

    /// Próximas horas a partir de una fecha (para que el pronóstico avance con el reloj).
    func nextHours(from date: Date, count: Int) -> [HourForecast] {
        Array(hourly.filter { $0.date > date.addingTimeInterval(-1800) }.prefix(count))
    }

    static let placeholder = WeatherSnapshot(
        fetchedAt: .now, city: "Santiago", temperature: 24, apparentTemperature: 25,
        humidity: 38, windSpeed: 12, code: 1, isDay: true, high: 29, low: 12,
        precipitationChance: 5, sunrise: nil, sunset: nil,
        hourly: (1...6).map { i in
            HourForecast(date: Calendar.current.date(byAdding: .hour, value: i, to: .now)!,
                         temperature: 24 + Double(i % 3), code: [0, 1, 2, 3, 61, 0][i - 1], isDay: true)
        })
}
