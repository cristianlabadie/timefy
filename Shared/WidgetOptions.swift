import AppIntents
import SwiftUI

/// Diseños disponibles. Se eligen manteniendo presionado el widget → "Editar widget".
enum DesignStyle: String, AppEnum, CaseIterable {
    case clasico, dividido, pronostico, minimal, soloClima

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Diseño"
    static var caseDisplayRepresentations: [DesignStyle: DisplayRepresentation] = [
        .clasico:    DisplayRepresentation(title: "Clásico", subtitle: "Hora grande, fecha y clima"),
        .dividido:   DisplayRepresentation(title: "Dividido", subtitle: "Hora a la izquierda, clima a la derecha"),
        .pronostico: DisplayRepresentation(title: "Pronóstico", subtitle: "Hora y próximas horas"),
        .minimal:    DisplayRepresentation(title: "Minimal", subtitle: "Hora gigante con clima discreto"),
        .soloClima:  DisplayRepresentation(title: "Solo clima", subtitle: "Para acompañar el reloj de Apple"),
    ]
}

enum AccentTheme: String, AppEnum, CaseIterable {
    case automatico, blanco, naranja, cian, verde, rosa

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Color"
    static var caseDisplayRepresentations: [AccentTheme: DisplayRepresentation] = [
        .automatico: "Automático (según el clima)", .blanco: "Blanco", .naranja: "Naranja",
        .cian: "Cian", .verde: "Verde", .rosa: "Rosa",
    ]

    func color(for weather: WeatherSnapshot?) -> Color {
        switch self {
        case .automatico: weather.map { $0.condition.tint(isDay: $0.isDay) } ?? .orange
        case .blanco: .white
        case .naranja: .orange
        case .cian: .cyan
        case .verde: .green
        case .rosa: .pink
        }
    }
}
