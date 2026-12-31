import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var store: AppStore
    @ObservedObject private var auth = WeChatAuthService.shared
    @State private var showRecharge = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    userCard
                    functionsCard
                    vehicleCard
                    serviceCard
                    Text("石化易电 · iOS 27.0 SDK v2.0.0")
                        .font(.system(size: 10))
                        .foregroundColor(Brand.sub)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .padding(.horizontal, 12)
                .padding(.top, 12)
            }
            .background(Brand.bg.ignoresSafeArea())
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showRecharge) {
                RechargeSheet().environmentObject(store)
            }
        }
    }

    private var userCard: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(colors: [Brand.deepBlue, Brand.blue], startPoint: .topLeading, endPoint: .bottomTrailing)
            VStack(spacing: 14) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle().fill(Color.white.opacity(0.20)).frame(width: 52, height: 52)
                        if let avatar = auth.user?.avatar, let url = URL(string: avatar), !avatar.isEmpty {
                            AsyncImage(url: url) { image in
                                image.resizable().scaledToFill()
                            } placeholder: {
                                Image(systemName: "person.fill").font(.system(size: 26)).foregroundColor(.white)
                            }
                            .frame(width: 52, height: 52)
                            .clipShape(Circle())
                        } else {
                            Image(systemName: "person.fill").font(.system(size: 26)).foregroundColor(.white)
                        }
                    }
                    VStack(alignment: .leading, spacing: 5) {
                        Text(auth.user?.nickname ?? "未登录")
                            .font(.system(size: 17, weight: .bold)).foregroundColor(.white)
                        Text(auth.user == nil
                             ? "使用微信一键登录"
                             : "微信已登录 · \(auth.user.map { String($0.openid.prefix(10)) } ?? "")")
                            .font(.system(size: 11)).foregroundColor(.white.opacity(0.8))
                    }
                    Spacer()
                    if auth.user != nil {
                        TagPill(text: "已登录", tint: Brand.green, filled: true)
                    }
                }

                if auth.user == nil {
                    Button { auth.login() } label: {
                        HStack(spacing: 7) {
                            Image(systemName: "message.fill").font(.system(size: 15))
                            Text("微信登录").font(.system(size: 14.5, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background(Color(red: 0.04, green: 0.73, blue: 0.36))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                    if let message = auth.message {
                        Text(message)
                            .font(.system(size: 10))
                            .foregroundColor(.white.opacity(0.75))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    HStack(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("账户余额(元)").font(.system(size: 11)).foregroundColor(.white.opacity(0.75))
                            Text(String(format: "%.2f", store.balance))
                                .font(.system(size: 27, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                        Spacer()
                        Button { showRecharge = true } label: {
                            Text("充值").font(.system(size: 13, weight: .semibold))
                                .foregroundColor(Brand.blue)
                                .padding(.horizontal, 18).padding(.vertical, 8)
                                .background(Color.white)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        Button { auth.logout() } label: {
                            Text("退出").font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(16)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var functionsCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            SectionTitle(title: "我的服务").padding(.bottom, 4)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 16) {
                QuickEntry(title: "我的订单", icon: "doc.text.fill") { store.tab = .orders }
                QuickEntry(title: "卡券中心", icon: "ticket.fill") { store.activeSheet = .coupons }
                QuickEntry(title: "我的车辆", icon: "car.fill") { Task { await store.loadVehicles() } }
                QuickEntry(title: "我要开票", icon: "receipt.fill") { store.tab = .orders }
                QuickEntry(title: "钱包加油", icon: "creditcard.fill") { store.showToast("钱包加油演示") }
                QuickEntry(title: "电子加油卡", icon: "wallet.pass.fill") { store.showToast("电子加油卡演示") }
                QuickEntry(title: "常用站点", icon: "star.fill") { store.filter = .favorite; store.tab = .home }
                QuickEntry(title: "扫码充电", icon: "qrcode.viewfinder") { store.activeSheet = .scanner }
            }
            .padding(.vertical, 6)
        }
        .padding(14)
        .cardBackground()
    }

    private var vehicleCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                SectionTitle(title: "我的车辆")
                if auth.user != nil {
                    Button {
                        Task { await store.loadVehicles() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 13))
                            .foregroundColor(Brand.blue)
                    }
                    .buttonStyle(.plain)
                }
            }

            if auth.user == nil {
                HStack(spacing: 10) {
                    Image(systemName: "car.fill").font(.system(size: 20)).foregroundColor(Brand.sub)
                    Text("微信登录后，自动同步您在小程序绑定过的车辆")
                        .font(.system(size: 11.5)).foregroundColor(Brand.sub)
                }
                .padding(.vertical, 6)
            } else if store.vehiclesLoading {
                HStack(spacing: 8) {
                    ProgressView()
                    Text("正在同步绑定车辆…").font(.system(size: 11.5)).foregroundColor(Brand.sub)
                }
                .padding(.vertical, 6)
            } else if store.vehicles.isEmpty {
                Text(store.vehiclesMessage ?? "未查询到绑定车辆")
                    .font(.system(size: 11.5)).foregroundColor(Brand.sub)
                    .padding(.vertical, 6)
            } else {
                ForEach(store.vehicles) { vehicle in
                    HStack(spacing: 12) {
                        Image(systemName: "car.fill")
                            .font(.system(size: 24)).foregroundColor(Brand.blue)
                            .frame(width: 46, height: 46)
                            .background(Brand.lightBlue)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(vehicle.plate)
                                .font(.system(size: 14.5, weight: .semibold)).foregroundColor(Brand.ink)
                            Text("\(vehicle.model ?? "纯电动")\(vehicle.isDefault == true ? " · 默认车辆" : "")")
                                .font(.system(size: 11)).foregroundColor(Brand.sub)
                        }
                        Spacer()
                        if vehicle.isVerified != false {
                            TagPill(text: "已认证", tint: Brand.green)
                        }
                    }
                    if vehicle.id != store.vehicles.last?.id { Divider() }
                }
            }
        }
        .padding(14)
        .cardBackground()
    }

    private var serviceCard: some View {
        VStack(alignment: .leading, spacing: 2) {
            InfoRow(icon: "headphones", title: "客服电话", value: MockData.hotline) {
                store.showToast("呼叫客服 \(MockData.hotline)")
            }
            Divider()
            InfoRow(icon: "doc.plaintext.fill", title: "充电指南", value: "插枪·扫码·充值·充电·退款") {
                store.showToast("充电指引：插枪 → 扫码 → 充值 → 开始充电 → 自动退款")
            }
            Divider()
            InfoRow(icon: "message.fill", title: "微信开放平台接入",
                    value: AppConfig.isWeChatConfigured ? "已配置 AppID" : "待配置 AppID", showArrow: false)
            Divider()
            InfoRow(icon: "server.rack", title: "充电服务接口",
                    value: AppConfig.hasBackend ? "已连接后端" : "未配置 · 演示模式", showArrow: false)
            Divider()
            InfoRow(icon: "gearshape.fill", title: "设置", value: nil)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .cardBackground()
    }
}

private struct RechargeSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    private let amounts: [Double] = [50, 100, 200, 500]

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                Text("账户充值")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Brand.ink)
                    .padding(.top, 20)
                Text("当前余额 ¥\(String(format: "%.2f", store.balance))")
                    .font(.system(size: 13)).foregroundColor(Brand.sub)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                    ForEach(amounts, id: \.self) { amount in
                        Button {
                            store.recharge(amount)
                            dismiss()
                        } label: {
                            Text("¥\(Int(amount))")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(Brand.red)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 22)
                                .background(Brand.lightRed)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
                Text("充值金额仅用于演示，不产生真实交易")
                    .font(.system(size: 11)).foregroundColor(Brand.sub)
                Spacer()
            }
            .background(Brand.bg.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: { Image(systemName: "xmark").foregroundColor(Brand.ink) }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
