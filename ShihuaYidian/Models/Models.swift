import Foundation
import CoreLocation

// MARK: - 数据模型（字段对齐「石化易电」小程序展示口径）
struct PricePeriod: Identifiable, Hashable {
    var id: String { title }
    let title: String
    let price: Double
    let current: Bool
}

struct Station: Identifiable, Hashable {
    let id: String
    let name: String
    let address: String
    let latitude: Double
    let longitude: Double
    let fallbackDistance: Double    // 未获取到定位时的展示值（km）
    let price: Double              // 元/度，含服务费
    let serviceFee: Double         // 元/度
    let fastIdle: Int
    let fastTotal: Int
    let slowIdle: Int
    let slowTotal: Int
    let tags: [String]
    let openHours: String
    let lastCharge: String?
    let phone: String
    let invoice: Bool
    let periods: [PricePeriod]

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    var clLocation: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
    var idleCount: Int { fastIdle + slowIdle }
    var totalCount: Int { fastTotal + slowTotal }
    var priceText: String { String(format: "%.4f", price) }
}

struct ChargeOrder: Identifiable, Hashable {
    let id: String
    let station: String
    let date: String
    let kwh: Double
    let amount: Double
    let duration: String
    let status: String
    let invoiced: Bool
}

struct Coupon: Identifiable, Hashable {
    let id: String
    let title: String
    let condition: String
    let value: String
    let expire: String
    let tint: String
}

struct LoginUser: Codable, Hashable {
    let openid: String
    let nickname: String
    let avatar: String
}

/// 车辆信息：微信登录后由后端按 openid / unionid 关联小程序账号同步
struct Vehicle: Codable, Identifiable, Hashable {
    let id: String
    let plate: String
    let model: String?
    let isDefault: Bool?
    let isVerified: Bool?
}

struct VehicleListResponse: Codable {
    let vehicles: [Vehicle]
}

enum StationFilter: String, CaseIterable, Identifiable {
    case nearby = "距离较近"
    case idle = "空闲较多"
    case recommend = "推荐站点"
    case favorite = "常用站点"
    var id: String { rawValue }
}

enum AppTab: Int, CaseIterable {
    case home = 0, orders = 1, profile = 2
}

enum AppSheet: String, Identifiable {
    case scanner
    case coupons
    var id: String { rawValue }
}

// MARK: - 站点接口 DTO（GET {apiBaseURL}/stations）
struct StationListResponse: Codable {
    let stations: [StationDTO]
}

struct StationDTO: Codable {
    let id: String
    let name: String
    let address: String
    let latitude: Double
    let longitude: Double
    let price: Double
    let serviceFee: Double?
    let fastIdle: Int?
    let fastTotal: Int?
    let slowIdle: Int?
    let slowTotal: Int?
    let tags: [String]?
    let openHours: String?
    let phone: String?
    let invoice: Bool?

    func toStation(periods: [PricePeriod]) -> Station {
        Station(id: id, name: name, address: address,
                latitude: latitude, longitude: longitude, fallbackDistance: 0,
                price: price, serviceFee: serviceFee ?? 0.3000,
                fastIdle: fastIdle ?? 0, fastTotal: fastTotal ?? 0,
                slowIdle: slowIdle ?? 0, slowTotal: slowTotal ?? 0,
                tags: tags ?? [], openHours: openHours ?? "全天开放",
                lastCharge: nil, phone: phone ?? MockData.hotline,
                invoice: invoice ?? true, periods: periods)
    }
}

// MARK: - 内置站点（未配置后端时的兜底数据，坐标为真实地理位置）
enum MockData {
    static let hotline = "95105888"

    static let defaultPeriods = [
        PricePeriod(title: "00:00 - 08:00", price: 0.6023, current: false),
        PricePeriod(title: "08:00 - 11:00", price: 0.8023, current: false),
        PricePeriod(title: "11:00 - 16:00", price: 0.9023, current: true),
        PricePeriod(title: "16:00 - 20:00", price: 1.1023, current: false),
        PricePeriod(title: "20:00 - 24:00", price: 0.8023, current: false)
    ]

    static let stations: [Station] = [
        Station(id: "S001",
                name: "中国石化雨山路加气站充电站",
                address: "安徽省马鞍山市花山区霍里街道雨山东路39号中国石化雨山路加气加氢站",
                latitude: 31.672491, longitude: 118.539836,
                fallbackDistance: 0.43, price: 0.9023, serviceFee: 0.3000,
                fastIdle: 2, fastTotal: 2, slowIdle: 0, slowTotal: 0,
                tags: ["免费停车", "免费WiFi", "对外开放", "空调休息室", "便利店", "洗车", "饮用水", "厕所", "充电免费停车"],
                openHours: "全天开放",
                lastCharge: "2025-02-02 13:23", phone: hotline, invoice: true,
                periods: defaultPeriods),
        Station(id: "S002",
                name: "中国石化人才市场充电站",
                address: "安徽省马鞍山市花山区湖南东路人才市场停车场",
                latitude: 31.6702, longitude: 118.5086,
                fallbackDistance: 1.19, price: 0.8023, serviceFee: 0.3000,
                fastIdle: 4, fastTotal: 8, slowIdle: 9, slowTotal: 10,
                tags: ["免费停车", "对外开放", "充电免费停车"],
                openHours: "全天开放",
                lastCharge: nil, phone: hotline, invoice: true,
                periods: defaultPeriods),
        Station(id: "S003",
                name: "中国石化江东小区充电站",
                address: "安徽省马鞍山市花山区江东大道中段江东小区东侧停车场",
                latitude: 31.6813, longitude: 118.5312,
                fallbackDistance: 1.86, price: 0.7623, serviceFee: 0.2800,
                fastIdle: 6, fastTotal: 12, slowIdle: 3, slowTotal: 6,
                tags: ["免费停车", "对外开放", "便利店", "厕所"],
                openHours: "06:00 - 24:00",
                lastCharge: "2025-01-18 09:41", phone: hotline, invoice: true,
                periods: defaultPeriods),
        Station(id: "S004",
                name: "中国石化宁芜高速出口加能站充电站",
                address: "安徽省马鞍山市雨山区宁芜高速马鞍山出口西侧",
                latitude: 31.6418, longitude: 118.4927,
                fallbackDistance: 2.74, price: 0.9523, serviceFee: 0.3200,
                fastIdle: 3, fastTotal: 6, slowIdle: 0, slowTotal: 0,
                tags: ["免费停车", "便利店", "洗车", "饮用水", "司机之家"],
                openHours: "全天开放",
                lastCharge: nil, phone: hotline, invoice: true,
                periods: defaultPeriods),
        Station(id: "S005",
                name: "龙禹新能源渝兴广场充电站",
                address: "重庆市渝北区星光四路与黄杨路交叉口东120米",
                latitude: 29.6103, longitude: 106.5019,
                fallbackDistance: 3.42, price: 0.8623, serviceFee: 0.3000,
                fastIdle: 8, fastTotal: 10, slowIdle: 4, slowTotal: 8,
                tags: ["免费停车", "对外开放", "空调休息室", "充电免费停车"],
                openHours: "全天开放",
                lastCharge: nil, phone: "4001300001", invoice: false,
                periods: defaultPeriods),
        Station(id: "S006",
                name: "中国石化体育路充电站",
                address: "安徽省马鞍山市花山区体育路与湖东路交叉口",
                latitude: 31.6885, longitude: 118.5164,
                fallbackDistance: 4.15, price: 0.8323, serviceFee: 0.3000,
                fastIdle: 1, fastTotal: 4, slowIdle: 2, slowTotal: 4,
                tags: ["免费停车", "免费WiFi", "对外开放"],
                openHours: "07:00 - 23:00",
                lastCharge: nil, phone: hotline, invoice: true,
                periods: defaultPeriods)
    ]

    static let orders: [ChargeOrder] = [
        ChargeOrder(id: "CD202512280012", station: "中国石化雨山路加气站充电站",
                    date: "2025-12-28 14:32", kwh: 38.62, amount: 34.85,
                    duration: "42分钟", status: "已完成", invoiced: false),
        ChargeOrder(id: "CD202512120098", station: "中国石化人才市场充电站",
                    date: "2025-12-12 09:18", kwh: 25.40, amount: 20.38,
                    duration: "31分钟", status: "已完成", invoiced: true),
        ChargeOrder(id: "CD202511300045", station: "中国石化江东小区充电站",
                    date: "2025-11-30 18:06", kwh: 46.18, amount: 35.21,
                    duration: "55分钟", status: "已退款", invoiced: false)
    ]

    static let coupons: [Coupon] = [
        Coupon(id: "C1", title: "充电服务费 7 折券", condition: "单次充电满 20 元可用",
               value: "7折", expire: "2027-01-31 到期", tint: "red"),
        Coupon(id: "C2", title: "满 30 减 5 元充电券", condition: "石化易电自营站点通用",
               value: "¥5", expire: "2027-02-28 到期", tint: "orange"),
        Coupon(id: "C3", title: "免费停车 2 小时券", condition: "指定加能站使用",
               value: "免费", expire: "2027-03-31 到期", tint: "blue")
    ]
}
