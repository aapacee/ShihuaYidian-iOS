import Foundation
import SwiftUI

final class AppStore: ObservableObject {
    @Published var tab: AppTab = .home
    @Published var filter: StationFilter = .nearby
    @Published var mapMode: Bool = false
    @Published var searchText: String = ""
    @Published var city: String = "马鞍山市"

    @Published var favorites: Set<String> = ["S001", "S003"]
    @Published var balance: Double = 128.60
    @Published var orders: [ChargeOrder] = MockData.orders
    @Published var coupons: [Coupon] = MockData.coupons

    @Published var detailStation: Station? = nil
    @Published var activeSheet: AppSheet? = nil
    @Published var chargingStation: Station? = nil
    @Published var toast: String? = nil

    // 充电进度模拟
    @Published var chargingProgress: Double = 0.0
    @Published var chargingKwh: Double = 0.0
    @Published var chargingSeconds: Int = 0
    @Published var isCharging: Bool = false

    let stations = MockData.stations

    var filteredStations: [Station] {
        var list = stations
        if !searchText.isEmpty {
            list = list.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.address.localizedCaseInsensitiveContains(searchText)
            }
        }
        switch filter {
        case .nearby:    return list.sorted { $0.distance < $1.distance }
        case .idle:      return list.sorted { $0.idleCount > $1.idleCount }
        case .recommend: return list.sorted { $0.price < $1.price }
        case .favorite:  return list.filter { favorites.contains($0.id) }
                                   .sorted { $0.distance < $1.distance }
        }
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
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { [weak self] in
            self?.toast = nil
        }
    }

    func startCharging(_ station: Station) {
        chargingStation = station
        chargingProgress = 0.18
        chargingKwh = 0
        chargingSeconds = 0
        isCharging = true
        activeSheet = nil
    }

    func tickCharging() {
        guard isCharging else { return }
        chargingSeconds += 1
        chargingKwh += 0.014
        chargingProgress = min(0.98, chargingProgress + 0.0016)
    }

    func stopCharging() {
        guard let station = chargingStation, isCharging else { return }
        let kwh = max(chargingKwh, 1.2)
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
        showToast("充电结束 · 系统自动退款")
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
