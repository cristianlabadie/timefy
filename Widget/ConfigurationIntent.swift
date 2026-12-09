import AppIntents
import WidgetKit

struct ConfigurationIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Hora y clima"
    static var description = IntentDescription("Elige el diseño y los colores del widget.")

    @Parameter(title: "Diseño", default: .clasico)
    var design: DesignStyle

    @Parameter(title: "Color", default: .automatico)
    var accent: AccentTheme

    @Parameter(title: "Segundos", default: .digitos)
    var seconds: SecondsStyle

    @Parameter(title: "Formato 24 horas", default: true)
    var use24h: Bool

    @Parameter(title: "Grados Fahrenheit", default: false)
    var fahrenheit: Bool

    static var parameterSummary: some ParameterSummary {
        Summary {
            \.$design
            \.$accent
            \.$seconds
            \.$use24h
            \.$fahrenheit
        }
    }
}
