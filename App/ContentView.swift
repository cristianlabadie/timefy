import SwiftUI
import CoreLocation

struct ContentView: View {
    @EnvironmentObject private var model: AppModel
    @State private var cityQuery = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if let w = model.weather {
                        HStack(spacing: 16) {
                            Image(systemName: w.condition.symbol(isDay: w.isDay))
                                .symbolRenderingMode(.multicolor)
                                .font(.system(size: 44))
                            VStack(alignment: .leading) {
                                Text(temp(w.temperature)).font(.system(size: 40, weight: .semibold, design: .rounded))
                                Text("\(w.condition.description) · \(w.city)").foregroundStyle(.secondary)
                                Text("Actualizado \(w.fetchedAt.formatted(date: .omitted, time: .shortened))")
                                    .font(.caption).foregroundStyle(.tertiary)
                            }
                        }
                        .padding(.vertical, 6)
                    } else {
                        Text("Aún no hay datos del clima. Activa la ubicación o elige una ciudad.")
                            .foregroundStyle(.secondary)
                    }
                    Button {
                        Task { await model.refresh() }
                    } label: {
                        Label(model.isLoading ? "Actualizando…" : "Actualizar ahora", systemImage: "arrow.clockwise")
                    }
                    .disabled(model.location == nil || model.isLoading)
                } header: { Text("Clima actual") }

                Section {
                    Button { model.requestLocation() } label: {
                        Label("Usar mi ubicación", systemImage: model.useManual ? "location" : "location.fill")
                    }
                    if model.authorization == .denied {
                        Text("La ubicación está desactivada. Actívala en Ajustes → Hora y Clima, o elige una ciudad.")
                            .font(.footnote).foregroundStyle(.orange)
                    }
                    HStack {
                        TextField("Buscar ciudad (ej. Valparaíso)", text: $cityQuery)
                            .textInputAutocapitalization(.words)
                            .submitLabel(.search)
                            .onSubmit { Task { await model.searchCity(cityQuery) } }
                        Button("Usar") { Task { await model.searchCity(cityQuery) } }
                            .disabled(cityQuery.isEmpty)
                    }
                    if let loc = model.location {
                        Text("Ubicación del widget: \(loc.city.isEmpty ? "actual" : loc.city)\(model.useManual ? " (manual)" : " (GPS)")")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                } header: { Text("Ubicación") }

                Section {
                    Text("1. Mantén presionada la pantalla de inicio → + → busca \"Hora y Clima\" y agrégalo (tamaño pequeño).")
                    Text("2. Conecta el iPhone a la carga, en horizontal y bloqueado para entrar en StandBy.")
                    Text("3. En StandBy desliza a la vista de widgets, mantén presionado un lado → + → \"Hora y Clima\".")
                    Text("4. Mantén presionado el widget → Editar widget para cambiar diseño, color y formato.")
                    Text("Consejo: usa el diseño \"Solo clima\" al lado del reloj de Apple, o \"Dividido\"/\"Pronóstico\" para tener hora y clima en una sola mitad.")
                        .foregroundStyle(.secondary)
                } header: { Text("Cómo usarlo en StandBy") }
                .font(.subheadline)

                if let error = model.errorMessage {
                    Section { Text(error).foregroundStyle(.red).font(.footnote) }
                }
            }
            .navigationTitle("Hora y Clima")
            .refreshable { await model.refresh() }
        }
    }
}
