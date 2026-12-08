import Foundation
import CoreLocation
import Combine

final class SpeedManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var speedKmh: Int = 0
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined

    private let locationManager = CLLocationManager()
    private var smoothedSpeed: Double = 0.0

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        locationManager.distanceFilter = kCLDistanceFilterNone
        locationManager.activityType = .automotiveNavigation
        locationManager.pausesLocationUpdatesAutomatically = false
        authorizationStatus = locationManager.authorizationStatus
    }

    func start() {
        let status = locationManager.authorizationStatus
        authorizationStatus = status
        if status == .notDetermined {
            locationManager.requestWhenInUseAuthorization()
        } else if status == .authorizedWhenInUse || status == .authorizedAlways {
            locationManager.startUpdatingLocation()
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        DispatchQueue.main.async {
            self.authorizationStatus = manager.authorizationStatus
            if manager.authorizationStatus == .authorizedWhenInUse ||
                manager.authorizationStatus == .authorizedAlways {
                manager.startUpdatingLocation()
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latest = locations.last else { return }

        // Ignore stale or wildly inaccurate GPS fixes
        if latest.horizontalAccuracy < 0 || latest.horizontalAccuracy > 65 {
            return
        }

        let rawMetersPerSec = latest.speed
        let rawKmh: Double
        if rawMetersPerSec < 0 {
            rawKmh = 0
        } else {
            let kmh = rawMetersPerSec * 3.6
            // Suppress stationary GPS jitter (< 1.5 km/h)
            rawKmh = kmh < 1.5 ? 0 : kmh
        }

        // Light exponential smoothing for clean, responsive HUD readout
        if rawKmh == 0 {
            smoothedSpeed = 0
        } else if smoothedSpeed == 0 {
            smoothedSpeed = rawKmh
        } else {
            smoothedSpeed = smoothedSpeed * 0.35 + rawKmh * 0.65
        }

        let displaySpeed = Int(round(smoothedSpeed))
        DispatchQueue.main.async {
            if self.speedKmh != displaySpeed {
                self.speedKmh = displaySpeed
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Keep last valid state silently on transient GPS loss (e.g. tunnels)
    }
}
