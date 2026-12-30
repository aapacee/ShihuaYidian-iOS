import SwiftUI

// MARK: - 首页服务宫格
struct ServiceTile: View {
    let title: String
    let icon: String
    let tint: String
    var highlight: Bool = false
    let action: () -> Void

    private var color: Color {
        switch tint {
        case "red": return Brand.red
        case "orange": return Brand.orange
        default: return Brand.blue
        }
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 7) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: icon)
                        .font(.system(size: 21, weight: .medium))
                        .foregroundColor(color)
                        .frame(width: 42, height: 42)
                        .background(color.opacity(0.09))
                        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                    if highlight {
                        Text("电")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 16, height: 16)
                            .background(Brand.red)
                            .clipShape(Circle())
                            .offset(x: 4, y: -4)
                    }
                }
                Text(title)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(Brand.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 快捷入口
struct QuickEntry: View {
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(Brand.blue)
                Text(title)
                    .font(.system(size: 11))
                    .foregroundColor(Brand.ink)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 站点卡片（对齐小程序：标签 / 快慢空闲 / 距离 / 电价 / 导航）
struct StationCard: View {
    @EnvironmentObject var store: AppStore
    let station: Station

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(station.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Brand.ink)
                        .lineLimit(1)
                    HStack(spacing: 5) {
                        ForEach(station.tags.prefix(3), id: \.self) { TagPill(text: $0) }
                        if station.tags.count > 3 {
                            TagPill(text: "+\(station.tags.count - 3)", tint: Brand.sub)
                        }
                    }
                }
                Spacer(minLength: 4)
                Button {
                    store.toggleFavorite(station.id)
                } label: {
                    Image(systemName: store.favorites.contains(station.id) ? "star.fill" : "star")
                        .font(.system(size: 16))
                        .foregroundColor(store.favorites.contains(station.id) ? Brand.orange : Color.gray.opacity(0.55))
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 8) {
                GunBadge(title: "快", idle: station.fastIdle, total: station.fastTotal)
                GunBadge(title: "慢", idle: station.slowIdle, total: station.slowTotal)
                Spacer()
                Text(station.distanceText)
                    .font(.system(size: 11.5))
                    .foregroundColor(Brand.sub)
            }

            Divider().background(Brand.line)

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text(station.priceText)
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(Brand.red)
                        Text("元/度(kWh)")
                            .font(.system(size: 10.5))
                            .foregroundColor(Brand.sub)
                    }
                    Text("含服务费: \(String(format: "%.4f", station.serviceFee)) 元/度(kWh)")
                        .font(.system(size: 10))
                        .foregroundColor(Brand.sub)
                }
                Spacer()
                Button {
                    store.showToast("正在为您规划前往「\(station.name)」的路线")
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.triangle.turn.up.right.diamond.fill")
                            .font(.system(size: 12))
                        Text("导航")
                            .font(.system(size: 12.5, weight: .medium))
                    }
                    .foregroundColor(Brand.blue)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Brand.lightBlue)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(13)
        .cardBackground()
    }
}

struct GunBadge: View {
    let title: String
    let idle: Int
    let total: Int

    var body: some View {
        HStack(spacing: 4) {
            Text(title)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 5)
                .padding(.vertical, 2)
                .background(idle > 0 ? Brand.green : Color.gray)
                .clipShape(RoundedRectangle(cornerRadius: 3))
            Text("闲\(idle)/\(total)")
                .font(.system(size: 11))
                .foregroundColor(Brand.ink)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 5)
        .background(Brand.bg)
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

// MARK: - 优惠券
struct CouponCard: View {
    let coupon: Coupon

    private var tint: Color {
        coupon.tint == "red" ? Brand.red : (coupon.tint == "orange" ? Brand.orange : Brand.blue)
    }

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 5) {
                Text(coupon.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Brand.ink)
                Text(coupon.condition)
                    .font(.system(size: 11))
                    .foregroundColor(Brand.sub)
                Text(coupon.expire)
                    .font(.system(size: 10))
                    .foregroundColor(Brand.sub.opacity(0.85))
            }
            Spacer()
            Text(coupon.value)
                .font(.system(size: 19, weight: .bold, design: .rounded))
                .foregroundColor(tint)
                .frame(width: 72)
            Text("去使用")
                .font(.system(size: 11.5, weight: .medium))
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(tint)
                .clipShape(Capsule())
        }
        .padding(12)
        .background(tint.opacity(0.05))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(tint.opacity(0.22), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - 订单卡片
struct OrderCard: View {
    @EnvironmentObject var store: AppStore
    let order: ChargeOrder

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(order.station)
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundColor(Brand.ink)
                    .lineLimit(1)
                Spacer()
                Text(order.status)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(order.status == "已完成" ? Brand.green : Brand.sub)
            }
            Text(order.date)
                .font(.system(size: 11))
                .foregroundColor(Brand.sub)
            HStack(spacing: 16) {
                OrderMetric(title: "充电量", value: String(format: "%.2f 度", order.kwh))
                OrderMetric(title: "时长", value: order.duration)
                OrderMetric(title: "实付", value: "¥\(String(format: "%.2f", order.amount))")
                Spacer()
            }
            HStack {
                Text("订单号 \(order.id)")
                    .font(.system(size: 10))
                    .foregroundColor(Brand.sub.opacity(0.8))
                Spacer()
                Button {
                    store.showToast(order.invoiced ? "发票已开具" : "发票申请已提交")
                } label: {
                    Text(order.invoiced ? "查看发票" : "我要开票")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(Brand.blue)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .overlay(Capsule().stroke(Brand.blue.opacity(0.5), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(13)
        .cardBackground()
    }
}

struct OrderMetric: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.system(size: 10)).foregroundColor(Brand.sub)
            Text(value).font(.system(size: 13, weight: .medium)).foregroundColor(Brand.ink)
        }
    }
}
