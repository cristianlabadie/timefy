import SwiftUI
import CoreLocation
import WidgetKit

@MainActor
final class AppModel: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var authorization: CLAuthorizationStatus = .notDetermined
    @Published var location: SharedStore.SavedLocation? = SharedStore.location
    @Published var weather: WeatherSnapshot? = SharedStore.cachedWeather
    @Published var useManual: Bool = SharedStore.usesManualLocation
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        authorization = manager.authorizationStatus
    }

    func requestLocation() {
        useManual = false
        SharedStore.usesManualLocation = false
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
        } else {
            manager.requestLocation()
        }
    }

    func searchCity(_ query: String) async {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        isLoading = true; defer { isLoading = false }
        do {
            guard let place = try await geocoder.geocodeAddressString(query).first,
                  let coord = place.location?.coordinate else {
                errorMessage = "No encontré esa ciudad."; return
            }
            useManual = true
            SharedStore.usesManualLocation = true
            await save(.init(latitude: coord.latitude, longitude: coord.longitude,
                             city: place.locality ?? place.name ?? query))
        } catch {
            errorMessage = "No pude buscar la ciudad: \(error.localizedDescription)"
        }
    }

    func refresh() async {
        guard let loc = location else { return }
        isLoading = true; defer { isLoading = false }
        do {
            weather = try await WeatherService.fetch(latitude: loc.latitude, longitude: loc.longitude, city: loc.city)
            SharedStore.cachedWeather = weather
            errorMessage = nil
        } catch {
            errorMessage = "No pude obtener el clima: \(error.localizedDescription)"
        }
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func save(_ loc: SharedStore.SavedLocation) async {
        location = loc
        SharedStore.location = loc
        await refresh()
    }

    // MARK: CLLocationManagerDelegate

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            authorization = manager.authorizationStatus
            if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways,
               !useManual {
                manager.requestLocation()
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let last = locations.last else { return }
        Task { @MainActor in
            let city = (try? await geocoder.reverseGeocodeLocation(last).first)?.locality ?? ""
            await save(.init(latitude: last.coordinate.latitude, longitude: last.coordinate.longitude, city: city))
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in errorMessage = "No pude obtener tu ubicación." }
    }
}
