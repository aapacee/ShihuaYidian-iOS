import SwiftUI

struct StationDetailView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let station: Station

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    hero
                    availability
                    priceCard
                    infoCard
                    Text("价格仅供参考，实际以充电桩显示为准 · 客服电话 \(MockData.hotline)")
                        .font(.system(size: 10))
                        .foregroundColor(Brand.sub)
                        .padding(.horizontal, 4)
                        .padding(.bottom, 90)
                }
                .padding(.horizontal, 12)
                .padding(.top, 12)
            }
            .background(Brand.bg.ignoresSafeArea())

            actionBar
        }
        .navigationTitle("站点详情")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { store.toggleFavorite(station.id) } label: {
                    Image(systemName: store.favorites.contains(station.id) ? "star.fill" : "star")
                        .foregroundColor(Brand.orange)
                }
            }
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(station.name)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Brand.ink)
                    HStack(spacing: 5) {
                        TagPill(text: station.openHours, tint: Brand.green, filled: true)
                        TagPill(text: "充电免费停车", tint: Brand.blue)
                    }
                }
                Spacer()
                Button {
                    store.navigate(to: station)
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: "arrow.triangle.turn.up.right.diamond.fill")
                            .font(.system(size: 18))
                        Text("导航").font(.system(size: 10))
                    }
                    .foregroundColor(Brand.blue)
                    .frame(width: 50, height: 50)
                    .background(Brand.lightBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
            FlowTags(tags: station.tags)
            Text(station.address)
                .font(.system(size: 12))
                .foregroundColor(Brand.sub)
                .lineLimit(2)
        }
        .padding(14)
        .cardBackground()
    }

    private var availability: some View {
        HStack(spacing: 12) {
            GunPanel(title: "直流快充", idle: station.fastIdle, total: station.fastTotal, icon: "bolt.fill")
            GunPanel(title: "交流慢充", idle: station.slowIdle, total: station.slowTotal, icon: "bolt.circle.fill")
        }
    }

    private var priceCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionTitle(title: "充电费")
                Spacer()
                Text("当前 11:00~16:00")
                    .font(.system(size: 11)).foregroundColor(Brand.sub)
            }
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(station.priceText)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundColor(Brand.red)
                Text("元/度(kWh)").font(.system(size: 12)).foregroundColor(Brand.sub)
                Spacer()
                Text("含服务费 \(String(format: "%.4f", station.serviceFee)) 元/度")
                    .font(.system(size: 10.5)).foregroundColor(Brand.sub)
            }
            Divider()
            Text("分时电价 · 查看更多 >")
                .font(.system(size: 11, weight: .medium)).foregroundColor(Brand.blue)
            VStack(spacing: 0) {
                ForEach(station.periods) { period in
                    HStack {
                        Text(period.title).font(.system(size: 12))
                            .foregroundColor(period.current ? Brand.red : Brand.sub)
                        if period.current {
                            TagPill(text: "当前", tint: Brand.red, filled: true)
                        }
                        Spacer()
                        Text(String(format: "%.4f 元/度", period.price))
                            .font(.system(size: 12, weight: period.current ? .semibold : .regular))
                            .foregroundColor(period.current ? Brand.red : Brand.ink)
                    }
                    .padding(.vertical, 7)
                }
            }
        }
        .padding(14)
        .cardBackground()
    }

    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            SectionTitle(title: "站点信息").padding(.bottom, 4)
            InfoRow(icon: "clock.fill", title: "开放时间", value: station.openHours, showArrow: false)
            Divider()
            InfoRow(icon: "location.fill", title: "距您当前位置",
                    value: store.distanceText(for: station), showArrow: false)
            Divider()
            InfoRow(icon: "map.fill", title: "经纬度",
                    value: String(format: "%.6f / %.6f", station.latitude, station.longitude), showArrow: false)
            Divider()
            InfoRow(icon: "doc.text.fill", title: "发票服务", value: station.invoice ? "可开票" : "暂不可开票")
            Divider()
            InfoRow(icon: "phone.fill", title: "客服电话", value: station.phone) {
                store.showToast("呼叫 \(station.phone)")
            }
            Divider()
            InfoRow(icon: "bolt.circle.fill", title: "上次充电时间",
                    value: station.lastCharge ?? "暂无记录", showArrow: false)
        }
        .padding(14)
        .cardBackground()
    }

    private var actionBar: some View {
        HStack(spacing: 10) {
            BarButton(icon: "wrench.and.screwdriver.fill", title: "故障上报") {
                store.showToast("故障上报已提交，感谢反馈")
            }
            BarButton(icon: "phone.fill", title: "致电客服") {
                store.showToast("呼叫客服 \(station.phone)")
            }
            Button {
                store.detailStation = station
                store.activeSheet = .scanner
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "qrcode.viewfinder").font(.system(size: 16))
                    Text("扫码充电").font(.system(size: 15.5, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, minHeight: 46)
                .background(Brand.red)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.97))
        .overlay(alignment: .top) { Divider() }
    }
}

private struct GunPanel: View {
    let title: String
    let idle: Int
    let total: Int
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon).font(.system(size: 13)).foregroundColor(Brand.blue)
                Text(title).font(.system(size: 12.5, weight: .medium)).foregroundColor(Brand.ink)
            }
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("\(idle)").font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(idle > 0 ? Brand.green : Brand.sub)
                Text("/ \(total) 空闲").font(.system(size: 11)).foregroundColor(Brand.sub)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Brand.bg)
                    Capsule().fill(idle > 0 ? Brand.green : Color.gray.opacity(0.4))
                        .frame(width: total > 0 ? geo.size.width * CGFloat(idle) / CGFloat(total) : 0)
                }
            }
            .frame(height: 5)
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardBackground()
    }
}

private struct BarButton: View {
    let icon: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: icon).font(.system(size: 16))
                Text(title).font(.system(size: 10))
            }
            .foregroundColor(Brand.blue)
            .frame(width: 58)
        }
        .buttonStyle(.plain)
    }
}

// 简易标签换行布局
private struct FlowTags: View {
    let tags: [String]

    var body: some View {
        let rows = stride(from: 0, to: tags.count, by: 4).map { Array(tags[$0..<min($0 + 4, tags.count)]) }
        return VStack(alignment: .leading, spacing: 5) {
            ForEach(rows.indices, id: \.self) { index in
                HStack(spacing: 5) {
                    ForEach(rows[index], id: \.self) { TagPill(text: $0) }
                }
            }
        }
    }
}
