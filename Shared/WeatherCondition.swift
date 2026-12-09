import SwiftUI

/// Traduce los códigos WMO de Open-Meteo a texto en español y SF Symbols.
struct WeatherCondition {
    let code: Int

    var description: String {
        switch code {
        case 0: "Despejado"
        case 1: "Mayormente despejado"
        case 2: "Parcialmente nublado"
        case 3: "Nublado"
        case 45, 48: "Neblina"
        case 51, 53, 55: "Llovizna"
        case 56, 57: "Llovizna helada"
        case 61, 63: "Lluvia"
        case 65: "Lluvia intensa"
        case 66, 67: "Lluvia helada"
        case 71, 73, 75, 77: "Nieve"
        case 80, 81, 82: "Chubascos"
        case 85, 86: "Chubascos de nieve"
        case 95: "Tormenta"
        case 96, 99: "Tormenta con granizo"
        default: "—"
        }
    }

    var shortDescription: String {
        switch code {
        case 1: "Despejado"
        case 2: "Algo nublado"
        case 65: "Lluvia fuerte"
        case 96, 99: "Tormenta"
        default: description
        }
    }

    func symbol(isDay: Bool) -> String {
        switch code {
        case 0: isDay ? "sun.max.fill" : "moon.stars.fill"
        case 1, 2: isDay ? "cloud.sun.fill" : "cloud.moon.fill"
        case 3: "cloud.fill"
        case 45, 48: "cloud.fog.fill"
        case 51, 53, 55, 56, 57: "cloud.drizzle.fill"
        case 61, 63, 66, 67: "cloud.rain.fill"
        case 65: "cloud.heavyrain.fill"
        case 71, 73, 75, 77, 85, 86: "cloud.snow.fill"
        case 80, 81, 82: isDay ? "cloud.sun.rain.fill" : "cloud.moon.rain.fill"
        case 95, 96, 99: "cloud.bolt.rain.fill"
        default: "questionmark.circle"
        }
    }

    /// Color de acento sugerido según el clima (para el tema "Automático").
    func tint(isDay: Bool) -> Color {
        switch code {
        case 0, 1: isDay ? .orange : .indigo
        case 2, 3, 45, 48: .gray
        case 51...67, 80...82: .cyan
        case 71...77, 85, 86: .mint
        case 95...99: .purple
        default: .blue
        }
    }
}

/// "24°"
func temp(_ value: Double) -> String { "\(Int(value.rounded()))°" }
