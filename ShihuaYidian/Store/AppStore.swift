import Foundation
import SwiftUI
import Combine
import CoreLocation
import MapKit

final class AppStore: ObservableObject {
    @Published var tab: AppTab = .home
    @Published var filter: StationFilter = .nearby
    @Published var mapMode: Bool = false
    @Published var searchText: String = ""

    @Published var favorites: Set<String> = ["S001", "S003"]
    @Published var balance: Double = 128.60
    @Published var orders: [ChargeOrder] = MockData.orders
    @Published var coupons: [Coupon] = MockData.coupons

    @Published var detailStation: Station? = nil
    @Published var activeSheet: AppSheet? = nil
    @Published var toast: String? = nil

    // 站点：真实接口可用时替换为真实数据
    @Published var stations: [Station] = MockData.stations
    @Published var usingLiveStations: Bool = false
    @Published var stationLoadingError: String? = nil

    // 微信登录后自动同步的车辆（小程序绑定过的车辆）
    @Published var vehicles: [Vehicle] = []
    @Published var vehiclesLoading: Bool = false
    @Published var vehiclesMessage: String? = nil

    // 充电状态
    @Published var chargingStation: Station? = nil
    @Published var chargingProgress: Double = 0.0
    @Published var chargingKwh: Double = 0.0
    @Published var chargingSeconds: Int = 0
    @Published var isCharging: Bool = false
    @Published var isSimulation: Bool = false
    @Published var chargeSessionID: String? = nil

    let locationService = LocationService()
    private let stationAPI = StationAPIService()
    private let chargingAPI = ChargingAPIService()
    private let vehicleAPI = VehicleAPIService()
    private var cancellables = Set<AnyCancellable>()
    private var lastStatusPoll = Date.distantPast

    init() {
        locationService.objectWillChange
            .sink { [weak self] in self?.objectWillChange.send() }
            .store(in: &cancellables)
        WeChatAuthService.shared.objectWillChange
            .sink { [weak self] in self?.objectWillChange.send() }
            .store(in: &cancellables)
        // 登录态变化（含启动时恢复登录态）→ 自动同步小程序绑定车辆
        WeChatAuthService.shared.$user
            .removeDuplicates()
            .sink { [weak self] user in
                guard let self = self else { return }
                if user == nil {
                    self.vehicles = []
                    self.vehiclesMessage = nil
                } else {
                    Task { await self.loadVehicles() }
                }
            }
            .store(in: &cancellables)
    }

    /// 微信登录后按 openid 拉取该用户在小程序绑定过的车辆
    @MainActor
    func loadVehicles() async {
        guard WeChatAuthService.shared.user != nil else {
            vehiclesMessage = "微信登录后自动同步您绑定的车辆"
            return
        }
        guard AppConfig.hasBackend else {
            vehicles = []
            vehiclesMessage = "已登录微信，需配置后端接口后才能同步小程序绑定车辆"
            return
        }
        vehiclesLoading = true
        defer { vehiclesLoading = false }
        do {
            vehicles = try await vehicleAPI.fetchVehicles()
            vehiclesMessage = vehicles.isEmpty ? "未查询到小程序绑定车辆" : nil
        } catch {
            vehicles = []
            vehiclesMessage = "车辆同步失败：\(error.localizedDescription)"
        }
    }

    // MARK: 真实定位
    func requestLocation() { locationService.requestPermission() }

    func distanceKm(for station: Station) -> Double {
        guard let location = locationService.location else { return station.fallbackDistance }
        return location.distance(from: station.clLocation) / 1000.0
    }

    func distanceText(for station: Station) -> String {
        if locationService.location == nil { return "需开启定位" }
        return String(format: "%.2f km", distanceKm(for: station))
    }

    var city: String { locationService.city ?? "定位中" }

    var filteredStations: [Station] {
        var list = stations
        if !searchText.isEmpty {
            list = list.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.address.localizedCaseInsensitiveContains(searchText)
            }
        }
        switch filter {
        case .nearby:    return list.sorted { distanceKm(for: $0) < distanceKm(for: $1) }
        case .idle:      return list.sorted { $0.idleCount > $1.idleCount }
        case .recommend: return list.sorted { $0.price < $1.price }
        case .favorite:  return list.filter { favorites.contains($0.id) }
                                   .sorted { distanceKm(for: $0) < distanceKm(for: $1) }
        }
    }

    // MARK: 真实站点接口
    @MainActor
    func loadStations() async {
        guard let location = locationService.location else { return }
        do {
            let list = try await stationAPI.fetchStations(near: location.coordinate)
            if !list.isEmpty {
                stations = list
                usingLiveStations = true
                stationLoadingError = nil
            }
        } catch {
            stationLoadingError = "站点接口加载失败：\(error.localizedDescription)"
        }
    }

    // MARK: 导航（系统地图）
    func navigate(to station: Station) {
        let placemark = MKPlacemark(coordinate: station.coordinate)
        let item = MKMapItem(placemark: placemark)
        item.name = station.name
        item.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
    }

    func toggleFavorite(_ id: String) {
        if favorites.contains(id) {
            favorites.remove(id)
            showToast("已取消收藏")
        } else {
            favorites.insert(id)
            showToast("已加入常用站点")
        }
    }

    func showToast(_ text: String) {
        toast = text
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            self?.toast = nil
        }
    }

    // MARK: 充电（配置了后端走真实接口，否则明确标注演示模式）
    @MainActor
    func startCharging(_ station: Station, terminalCode: String? = nil) async {
        guard AppConfig.hasBackend else {
            beginSimulation(station)
            return
        }
        do {
            let session = try await chargingAPI.start(stationID: station.id, terminalCode: terminalCode)
            chargingStation = station
            chargeSessionID = session
            chargingProgress = 0.18
            chargingKwh = 0
            chargingSeconds = 0
            isSimulation = false
            isCharging = true
            activeSheet = nil
            showToast("充电已启动")
        } catch {
            showToast("启动失败：\(error.localizedDescription)")
        }
    }

    private func beginSimulation(_ station: Station) {
        chargingStation = station
        chargingProgress = 0.18
        chargingKwh = 0
        chargingSeconds = 0
        isSimulation = true
        isCharging = true
        activeSheet = nil
        showToast("未配置充电接口 · 演示模式")
    }

    func tickCharging() {
        guard isCharging else { return }
        chargingSeconds += 1
        if isSimulation {
            chargingKwh += 0.014
            chargingProgress = min(0.98, chargingProgress + 0.0016)
        } else if Date().timeIntervalSince(lastStatusPoll) > 3 {
            lastStatusPoll = Date()
            Task { await self.refreshChargeStatus() }
        }
    }

    @MainActor
    private func refreshChargeStatus() async {
        guard let id = chargeSessionID else { return }
        do {
            let status = try await chargingAPI.status(sessionID: id)
            chargingKwh = status.kwh
            chargingProgress = min(1.0, status.soc)
            if !status.running { stopCharging() }
        } catch {
            stationLoadingError = "充电状态刷新失败：\(error.localizedDescription)"
        }
    }

    func stopCharging() {
        guard let station = chargingStation, isCharging else { return }
        let kwh = max(chargingKwh, isSimulation ? 1.2 : 0)
        let amount = kwh * station.price
        let order = ChargeOrder(
            id: "CD\(Int(Date().timeIntervalSince1970))",
            station: station.name,
            date: Self.dateString(),
            kwh: kwh,
            amount: amount,
            duration: "\(max(1, chargingSeconds / 60))分钟",
            status: "已完成",
            invoiced: false
        )
        orders.insert(order, at: 0)
        balance = max(0, balance - amount)
        isCharging = false
        chargingStation = nil
        if !isSimulation, let id = chargeSessionID {
            Task { try? await self.chargingAPI.stop(sessionID: id) }
        }
        chargeSessionID = nil
        showToast(isSimulation ? "演示模式 · 充电结束" : "充电结束 · 系统自动退款")
    }

    func recharge(_ amount: Double) {
        balance += amount
        showToast("充值成功 ¥\(String(format: "%.2f", amount))")
    }

    private static func dateString() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm"
        f.locale = Locale(identifier: "zh_CN")
        return f.string(from: Date())
    }
}
