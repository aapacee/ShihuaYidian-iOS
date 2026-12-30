import Foundation
import CoreGraphics

// MARK: - 数据模型（演示数据，字段对齐「石化易电」小程序展示口径）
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
    let distance: Double           // km
    let price: Double              // 元/度，含服务费
    let serviceFee: Double         // 元/度
    let fastIdle: Int
    let fastTotal: Int
    let slowIdle: Int
    let slowTotal: Int
    let tags: [String]
    let mapX: CGFloat              // 手绘地图归一化坐标
    let mapY: CGFloat
    let openHours: String
    let lastCharge: String?
    let phone: String
    let invoice: Bool
    let periods: [PricePeriod]

    var idleCount: Int { fastIdle + slowIdle }
    var totalCount: Int { fastTotal + slowTotal }

    var priceText: String { String(format: "%.4f", price) }
    var distanceText: String { String(format: "%.2f km", distance) }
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

enum StationFilter: String, CaseIterable, Identifiable {
    case nearby = "距离较近"
    case idle = "空闲较多"
    case recommend = "推荐站点"
    case favorite = "常用站点"
    var id: String { rawValue }
}

enum AppTab: Int, CaseIterable {
    case home = 0, activity = 1, orders = 2, profile = 3
}

struct ServiceItem: Identifiable, Hashable {
    var id: String { title }
    let title: String
    let icon: String
    let tint: String
}

// MARK: - 演示数据
enum MockData {
    static let hotline = "95105888"

    private static let defaultPeriods = [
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
                distance: 0.43, price: 0.9023, serviceFee: 0.3000,
                fastIdle: 2, fastTotal: 2, slowIdle: 0, slowTotal: 0,
                tags: ["免费停车", "免费WiFi", "对外开放", "空调休息室", "便利店", "洗车", "饮用水", "厕所", "充电免费停车"],
                mapX: 0.30, mapY: 0.36, openHours: "全天开放",
                lastCharge: "2025-02-02 13:23", phone: hotline, invoice: true,
                periods: defaultPeriods),
        Station(id: "S002",
                name: "中国石化人才市场充电站",
                address: "安徽省马鞍山市花山区湖南东路人才市场停车场",
                distance: 1.19, price: 0.8023, serviceFee: 0.3000,
                fastIdle: 4, fastTotal: 8, slowIdle: 9, slowTotal: 10,
                tags: ["免费停车", "对外开放", "充电免费停车"],
                mapX: 0.62, mapY: 0.24, openHours: "全天开放",
                lastCharge: nil, phone: hotline, invoice: true,
                periods: defaultPeriods),
        Station(id: "S003",
                name: "中国石化江东小区充电站",
                address: "安徽省马鞍山市花山区江东大道中段江东小区东侧停车场",
                distance: 1.86, price: 0.7623, serviceFee: 0.2800,
                fastIdle: 6, fastTotal: 12, slowIdle: 3, slowTotal: 6,
                tags: ["免费停车", "对外开放", "便利店", "厕所"],
                mapX: 0.76, mapY: 0.55, openHours: "06:00 - 24:00",
                lastCharge: "2025-01-18 09:41", phone: hotline, invoice: true,
                periods: defaultPeriods),
        Station(id: "S004",
                name: "中国石化宁芜高速出口加能站充电站",
                address: "安徽省马鞍山市雨山区宁芜高速马鞍山出口西侧",
                distance: 2.74, price: 0.9523, serviceFee: 0.3200,
                fastIdle: 3, fastTotal: 6, slowIdle: 0, slowTotal: 0,
                tags: ["免费停车", "便利店", "洗车", "饮用水", "司机之家"],
                mapX: 0.44, mapY: 0.72, openHours: "全天开放",
                lastCharge: nil, phone: hotline, invoice: true,
                periods: defaultPeriods),
        Station(id: "S005",
                name: "龙禹新能源渝兴广场充电站",
                address: "重庆市渝北区星光四路与黄杨路交叉口东120米",
                distance: 3.42, price: 0.8623, serviceFee: 0.3000,
                fastIdle: 8, fastTotal: 10, slowIdle: 4, slowTotal: 8,
                tags: ["免费停车", "对外开放", "空调休息室", "充电免费停车"],
                mapX: 0.20, mapY: 0.62, openHours: "全天开放",
                lastCharge: nil, phone: "4001300001", invoice: false,
                periods: defaultPeriods),
        Station(id: "S006",
                name: "中国石化体育路充电站",
                address: "安徽省马鞍山市花山区体育路与湖东路交叉口",
                distance: 4.15, price: 0.8323, serviceFee: 0.3000,
                fastIdle: 1, fastTotal: 4, slowIdle: 2, slowTotal: 4,
                tags: ["免费停车", "免费WiFi", "对外开放"],
                mapX: 0.57, mapY: 0.86, openHours: "07:00 - 23:00",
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

    static let services: [ServiceItem] = [
        ServiceItem(title: "汽/柴", icon: "fuelpump.fill", tint: "red"),
        ServiceItem(title: "LNG", icon: "flame.fill", tint: "orange"),
        ServiceItem(title: "CNG", icon: "wind", tint: "blue"),
        ServiceItem(title: "氢气", icon: "drop.fill", tint: "blue"),
        ServiceItem(title: "充电", icon: "bolt.fill", tint: "red"),
        ServiceItem(title: "换电", icon: "arrow.triangle.2.circlepath", tint: "blue"),
        ServiceItem(title: "司机之家", icon: "house.fill", tint: "orange"),
        ServiceItem(title: "易捷到车", icon: "car.fill", tint: "blue"),
        ServiceItem(title: "易捷便利店", icon: "bag.fill", tint: "orange"),
        ServiceItem(title: "洗车", icon: "drop.circle.fill", tint: "blue"),
        ServiceItem(title: "爱跑98", icon: "speedometer", tint: "red"),
        ServiceItem(title: "全部服务", icon: "square.grid.2x2.fill", tint: "blue")
    ]
}
