import Foundation
import CoreLocation
import Combine
import UIKit

/// 真实定位：申请「使用期间」权限、持续更新位置、反查城市名。
final class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published private(set) var location: CLLocation?
    @Published private(set) var authorization: CLAuthorizationStatus = .notDetermined
    @Published private(set) var city: String?
    @Published private(set) var errorMessage: String?

    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()
    private var lastGeocode: Date?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        manager.distanceFilter = 50
        authorization = manager.authorizationStatus
    }

    func requestPermission() {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            errorMessage = "定位权限未开启，请在系统设置中允许「使用期间」定位"
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
        @unknown default:
            manager.requestWhenInUseAuthorization()
        }
    }

    func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    var isAuthorized: Bool {
        authorization == .authorizedWhenInUse || authorization == .authorizedAlways
    }

    var statusText: String {
        switch authorization {
        case .authorizedAlways, .authorizedWhenInUse:
            return location == nil ? "正在获取您的位置…" : "已按真实位置排序"
        case .notDetermined: return "尚未授权定位"
        case .denied, .restricted: return "定位权限未开启"
        default: return "定位不可用"
        }
    }

    // MARK: CLLocationManagerDelegate
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.authorization = manager.authorizationStatus
            if self.isAuthorized {
                manager.startUpdatingLocation()
                self.errorMessage = nil
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latest = locations.last else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.location = latest
            self.errorMessage = nil
            self.geocodeIfNeeded(latest)
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        DispatchQueue.main.async { [weak self] in
            self?.errorMessage = "定位失败：\(error.localizedDescription)"
        }
    }

    private func geocodeIfNeeded(_ location: CLLocation) {
        if let last = lastGeocode, Date().timeIntervalSince(last) < 300 { return }
        lastGeocode = Date()
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, _ in
            DispatchQueue.main.async {
                if let city = placemarks?.first?.locality {
                    self?.city = city
                }
            }
        }
    }
}
