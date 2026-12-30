import SwiftUI

struct ActivityView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    banner
                    SectionTitle(title: "领券中心", subtitle: "限时福利")
                    ForEach(store.coupons) { coupon in
                        Button { store.showToast("「\(coupon.title)」已领取") } label: {
                            CouponCard(coupon: coupon)
                        }
                        .buttonStyle(.plain)
                    }
                    SectionTitle(title: "精彩活动").padding(.top, 6)
                    ForEach(activities) { item in
                        ActivityCard(title: item.title, detail: item.detail, icon: item.icon, color: item.color)
                    }
                    Text("活动最终解释权归中国石化各销售企业所有 · 演示数据")
                        .font(.system(size: 10))
                        .foregroundColor(Brand.sub)
                        .padding(.vertical, 10)
                }
                .padding(.horizontal, 12)
                .padding(.top, 12)
            }
            .background(Brand.bg.ignoresSafeArea())
            .navigationTitle("卡券中心")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").foregroundColor(Brand.ink)
                    }
                }
            }
        }
    }

    private var banner: some View {
        ZStack(alignment: .leading) {
            LinearGradient(colors: [Brand.red, Color(red: 0.98, green: 0.42, blue: 0.24)],
                           startPoint: .leading, endPoint: .trailing)
            HStack {
                VStack(alignment: .leading, spacing: 7) {
                    Text("充电享好礼").font(.system(size: 21, weight: .bold)).foregroundColor(.white)
                    Text("首次充电满 30 元即赠好礼").font(.system(size: 11.5)).foregroundColor(.white.opacity(0.85))
                    Text("活动时间：即日起 - 2027.02.28")
                        .font(.system(size: 10)).foregroundColor(.white.opacity(0.75))
                }
                Spacer()
                Image(systemName: "gift.fill")
                    .font(.system(size: 54)).foregroundColor(.white.opacity(0.85))
            }
            .padding(16)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private struct ActivityItem: Identifiable {
        var id: String { title }
        let title: String
        let detail: String
        let icon: String
        let color: Color
    }

    private let activities: [ActivityItem] = [
        ActivityItem(title: "蛇年纳福 充电享好礼", detail: "首次在石化易电充电，实付满 30 元赠鸥露纸一包", icon: "gift.fill", color: Brand.red),
        ActivityItem(title: "混动车主专享", detail: "单次加注汽油满 200 元赠充电服务费 7 折券", icon: "car.fill", color: Brand.blue),
        ActivityItem(title: "高速出口周边站点推荐", detail: "城市公共充电站服务费更优惠，充电不排队", icon: "map.fill", color: Brand.green),
        ActivityItem(title: "充电小 Tips", detail: "电量 20% - 80% 区间充电速度最理想，充至 80% 即可出发", icon: "bolt.fill", color: Brand.orange)
    ]
}

private struct ActivityCard: View {
    let title: String
    let detail: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(color)
                .frame(width: 48, height: 48)
                .background(color.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.system(size: 14, weight: .semibold)).foregroundColor(Brand.ink)
                Text(detail).font(.system(size: 11)).foregroundColor(Brand.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 11)).foregroundColor(Brand.sub)
        }
        .padding(12)
        .cardBackground()
    }
}
