import SwiftUI
import WidgetKit

// MARK: - Clásico: fecha, hora grande y fila de clima

struct ClassicView: View {
    let entry: ClockWeatherEntry
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            DateLine(date: entry.date, accent: accent)
            BigTime(date: entry.minuteStart, use24h: entry.config.use24h, size: 54,
                    seconds: entry.config.seconds.showsDigits)
            if entry.config.seconds.showsBar {
                SecondsBar(minuteStart: entry.minuteStart, accent: accent).padding(.top, 2)
            }
            Spacer(minLength: 0)
            if let w = entry.weather {
                HStack(spacing: 6) {
                    WeatherIcon(code: w.code, isDay: w.isDay, size: 26)
                    Text(temp(w.temperature))
                        .font(.system(size: 26, weight: .semibold, design: .rounded))
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 0) {
                        Text("↑\(temp(w.high))")
                        Text("↓\(temp(w.low))").foregroundStyle(.secondary)
                    }
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                }
            } else { NoWeatherView() }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

// MARK: - Dividido: horas y minutos apilados | clima

struct SplitView: View {
    let entry: ClockWeatherEntry
    let accent: Color

    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                VStack(alignment: .leading, spacing: -14) {
                    Text(ClockFormat.hour(entry.date, use24h: entry.config.use24h))
                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        Text(ClockFormat.minute(entry.date)).foregroundStyle(accent).widgetAccentable()
                        if entry.config.seconds.showsDigits {
                            LiveSeconds(minuteStart: entry.minuteStart, size: 18)
                        }
                    }
                }
                .font(.system(size: 58, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                if entry.config.seconds.showsBar {
                    SecondsBar(minuteStart: entry.minuteStart, accent: accent).frame(width: 60)
                }
            }

            Capsule().fill(.white.opacity(0.25)).frame(width: 2).padding(.vertical, 10)

            VStack(spacing: 4) {
                DateLine(date: entry.date, accent: .secondary, size: 11)
                if let w = entry.weather {
                    WeatherIcon(code: w.code, isDay: w.isDay, size: 32)
                    Text(temp(w.temperature))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                    Text(w.condition.shortDescription)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                } else {
                    Image(systemName: "location.slash").font(.title2).foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Pronóstico: hora + próximas 4 horas

struct ForecastView: View {
    let entry: ClockWeatherEntry
    let accent: Color

    var body: some View {
        VStack(spacing: 6) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 0) {
                    DateLine(date: entry.date, accent: accent, size: 11)
                    BigTime(date: entry.minuteStart, use24h: entry.config.use24h, size: 36, accent: accent,
                            seconds: entry.config.seconds.showsDigits)
                }
                Spacer(minLength: 4)
                if let w = entry.weather {
                    VStack(spacing: 0) {
                        WeatherIcon(code: w.code, isDay: w.isDay, size: 20)
                        Text(temp(w.temperature)).font(.system(size: 16, weight: .semibold, design: .rounded))
                    }
                }
            }
            if entry.config.seconds.showsBar {
                SecondsBar(minuteStart: entry.minuteStart, accent: accent)
            }
            Spacer(minLength: 0)
            if let w = entry.weather {
                HStack(spacing: 0) {
                    ForEach(w.nextHours(from: entry.date, count: 4)) { h in
                        VStack(spacing: 4) {
                            Text(ClockFormat.hourLabel(h.date, use24h: entry.config.use24h))
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(.secondary)
                            WeatherIcon(code: h.code, isDay: h.isDay, size: 18)
                                .frame(height: 22)
                            Text(temp(h.temperature))
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical, 6)
                .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
            } else { NoWeatherView() }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Minimal: hora gigante y una línea de clima

struct MinimalView: View {
    let entry: ClockWeatherEntry
    let accent: Color

    var body: some View {
        VStack(spacing: 2) {
            DateLine(date: entry.date, accent: accent)
            Spacer(minLength: 0)
            BigTime(date: entry.minuteStart, use24h: entry.config.use24h, size: 66, weight: .light, accent: accent,
                    seconds: entry.config.seconds.showsDigits)
            if entry.config.seconds.showsBar {
                SecondsBar(minuteStart: entry.minuteStart, accent: accent).padding(.horizontal, 8)
            }
            Spacer(minLength: 0)
            if let w = entry.weather {
                HStack(spacing: 5) {
                    WeatherIcon(code: w.code, isDay: w.isDay, size: 14)
                    Text("\(temp(w.temperature))  ·  \(w.city.isEmpty ? w.condition.shortDescription : w.city)")
                        .lineLimit(1)
                }
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Solo clima: para poner al lado del reloj de Apple en StandBy

struct WeatherOnlyView: View {
    let entry: ClockWeatherEntry
    let accent: Color

    var body: some View {
        if let w = entry.weather {
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 0) {
                        DateLine(date: entry.date, accent: .secondary, size: 11)
                        Text(w.city.isEmpty ? ClockFormat.weekday(entry.date) : w.city)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                    WeatherIcon(code: w.code, isDay: w.isDay, size: 30)
                }
                Text(temp(w.temperature))
                    .font(.system(size: 56, weight: .thin, design: .rounded))
                    .foregroundStyle(accent)
                    .widgetAccentable()
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Spacer(minLength: 0)
                Text(w.condition.description)
                    .font(.system(size: 12, weight: .medium))
                    .lineLimit(1)
                HStack(spacing: 8) {
                    Text("↑\(temp(w.high)) ↓\(temp(w.low))")
                    Label { Text(verbatim: "\(w.precipitationChance)%") } icon: { Image(systemName: "drop.fill") }
                }
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        } else {
            NoWeatherView()
        }
    }
}

// MARK: - Mediano (pantalla de inicio): hora + pronóstico

struct MediumView: View {
    let entry: ClockWeatherEntry
    let accent: Color

    var body: some View {
        HStack(spacing: 12) {
            ClassicView(entry: entry, accent: accent)
            if let w = entry.weather {
                VStack(spacing: 6) {
                    ForEach(w.nextHours(from: entry.date, count: 4)) { h in
                        HStack {
                            Text(ClockFormat.hourLabel(h.date, use24h: entry.config.use24h))
                                .foregroundStyle(.secondary).frame(width: 38, alignment: .leading)
                            WeatherIcon(code: h.code, isDay: h.isDay, size: 15).frame(width: 24)
                            Spacer(minLength: 0)
                            Text(temp(h.temperature))
                        }
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                    }
                }
                .frame(maxWidth: 140)
            }
        }
    }
}
