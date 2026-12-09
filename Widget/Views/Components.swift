import SwiftUI
import WidgetKit

enum ClockFormat {
    private static let locale = Locale(identifier: "es_CL")

    static func hour(_ date: Date, use24h: Bool) -> String {
        let h = Calendar.current.component(.hour, from: date)
        if use24h { return String(format: "%02d", h) }
        let h12 = h % 12 == 0 ? 12 : h % 12
        return "\(h12)"
    }

    static func minute(_ date: Date) -> String {
        String(format: "%02d", Calendar.current.component(.minute, from: date))
    }

    static func time(_ date: Date, use24h: Bool) -> String {
        "\(hour(date, use24h: use24h)):\(minute(date))"
    }

    static func ampm(_ date: Date, use24h: Bool) -> String? {
        use24h ? nil : (Calendar.current.component(.hour, from: date) < 12 ? "AM" : "PM")
    }

    /// "mar 9 dic"
    static func shortDate(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(locale))
            .replacingOccurrences(of: ".", with: "")
    }

    static func weekday(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.wide).locale(locale)).capitalized
    }

    static func hourLabel(_ date: Date, use24h: Bool) -> String {
        use24h ? "\(hour(date, use24h: true))h" : "\(hour(date, use24h: false))\(ampm(date, use24h: false)!.lowercased())"
    }
}

/// Ícono del clima a todo color (en StandBy nocturno iOS lo tiñe de rojo automáticamente).
struct WeatherIcon: View {
    let code: Int
    let isDay: Bool
    var size: CGFloat = 28

    var body: some View {
        Image(systemName: WeatherCondition(code: code).symbol(isDay: isDay))
            .symbolRenderingMode(.multicolor)
            .font(.system(size: size))
            .widgetAccentable()
    }
}

/// Hora con dígitos grandes que se ajustan al espacio disponible.
struct BigTime: View {
    let date: Date
    let use24h: Bool
    var size: CGFloat = 60
    var weight: Font.Weight = .bold
    var accent: Color? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 2) {
            Text(ClockFormat.hour(date, use24h: use24h))
            Text(":").foregroundStyle(accent ?? .white).opacity(accent == nil ? 0.6 : 1)
            Text(ClockFormat.minute(date))
            if let suffix = ClockFormat.ampm(date, use24h: use24h) {
                Text(suffix).font(.system(size: size * 0.25, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .font(.system(size: size, weight: weight, design: .rounded))
        .monospacedDigit()
        .lineLimit(1)
        .minimumScaleFactor(0.4)
    }
}

/// Mensaje cuando aún no hay clima (permiso de ubicación pendiente o sin red).
struct NoWeatherView: View {
    var body: some View {
        Label("Abre la app para activar el clima", systemImage: "location.slash")
            .font(.caption2)
            .foregroundStyle(.secondary)
            .lineLimit(2)
    }
}
