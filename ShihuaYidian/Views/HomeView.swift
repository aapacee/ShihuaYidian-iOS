import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    header
                    content
                }
            }
            .background(Brand.bg.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Station.self) { station in
                StationDetailView(station: station).environmentObject(store)
            }
            .onAppear {
                store.requestLocation()
            }
            .task {
                await store.loadStations()
            }
        }
    }

    // MARK: 顶部品牌区 + 搜索
    private var header: some View {
        ZStack(alignment: .top) {
            LinearGradient(colors: [Brand.deepBlue, Brand.blue, Color(red: 0.16, green: 0.55, blue: 0.86)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .frame(height: 190)
                .overlay(
                    HStack {
                        Circle().stroke(Color.white.opacity(0.09), lineWidth: 30).frame(width: 190, height: 190).offset(x: -40, y: -60)
                        Circle().stroke(Color.white.opacity(0.07), lineWidth: 26).frame(width: 150, height: 150).offset(x: 90, y: 70)
                    }
                    .clipped()
                )

            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 8) {
                    SinopecMark(size: 24, colorful: false)
                    Text("易捷加油 · 石化易电")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Button { store.showToast("暂无新消息") } label: {
                        Image(systemName: "bell.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 12)

                HStack(spacing: 6) {
                    Image(systemName: "location.fill").font(.system(size: 13))
                    Text(store.city).font(.system(size: 14, weight: .medium))
                    Image(systemName: "chevron.down").font(.system(size: 9, weight: .bold))
                }
                .foregroundColor(.white)

                HStack(spacing: 9) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 15))
                        .foregroundColor(Brand.sub)
                    TextField("查找地点/电站", text: $store.searchText)
                        .font(.system(size: 13.5))
                        .foregroundColor(Brand.ink)
                    if !store.searchText.isEmpty {
                        Button { store.searchText = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(Brand.sub)
                        }
                        .buttonStyle(.plain)
                    }
                    Text("搜索")
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Brand.red)
                        .clipShape(Capsule())
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .padding(.horizontal, 16)
        }
        .foregroundColor(.white)
    }

    // MARK: 主体
    private var content: some View {
        VStack(spacing: 14) {
            VStack(spacing: 14) {
                locationBanner
                brandBanner
                quickEntries
                stationSection
            }
            .padding(.horizontal, 12)
            .offset(y: -26)
            .padding(.bottom, 16)
        }
    }

    // MARK: 真实定位状态
    private var locationBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: store.locationService.isAuthorized ? "location.fill" : "location.slash.fill")
                .font(.system(size: 13))
                .foregroundColor(Brand.blue)
            VStack(alignment: .leading, spacing: 2) {
                Text(store.locationService.statusText)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Brand.ink)
                Text(store.usingLiveStations ? "站点数据来自实时接口" : "站点数据：内置离线数据（可配置真实接口）")
                    .font(.system(size: 10))
                    .foregroundColor(Brand.sub)
            }
            Spacer()
            if !store.locationService.isAuthorized {
                Button {
                    if store.locationService.authorization == .notDetermined {
                        store.requestLocation()
                    } else {
                        store.locationService.openSettings()
                    }
                } label: {
                    Text("开启定位")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 11).padding(.vertical, 6)
                        .background(Brand.red)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(11)
        .cardBackground()
    }

    // MARK: 石化易电主视觉
    private var brandBanner: some View {
        ZStack(alignment: .leading) {
            LinearGradient(colors: [Brand.deepBlue, Brand.blue], startPoint: .leading, endPoint: .trailing)
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        SinopecMark(size: 20, colorful: false)
                        Text("中国石化 SINOPEC")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    Text("石化易电")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    Text("SINOPEC Recharge · 让充电像加油一样便利")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.75))
                    HStack(spacing: 8) {
                        Button { store.activeSheet = .scanner } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "qrcode.viewfinder").font(.system(size: 12))
                                Text("扫码充电").font(.system(size: 12, weight: .semibold))
                            }
                            .foregroundColor(Brand.blue)
                            .padding(.horizontal, 12).padding(.vertical, 7)
                            .background(Color.white)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        Button {
                            if let s = store.stations.first { Task { await store.startCharging(s) } }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "bolt.fill").font(.system(size: 12))
                                Text("一键充电").font(.system(size: 12, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 12).padding(.vertical, 7)
                            .overlay(Capsule().stroke(Color.white.opacity(0.7), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 4)
                }
                Spacer()
                ZStack {
                    Circle().fill(Color.white.opacity(0.10)).frame(width: 100, height: 100)
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.white.opacity(0.92))
                }
            }
            .padding(16)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var quickEntries: some View {
        HStack(spacing: 0) {
            QuickEntry(title: "我的订单", icon: "doc.text.fill") { store.tab = .orders }
            QuickEntry(title: "卡券中心", icon: "ticket.fill") { store.activeSheet = .coupons }
            QuickEntry(title: "我的车辆", icon: "car.fill") { store.tab = .profile }
            QuickEntry(title: "我要开票", icon: "receipt.fill") { store.tab = .orders }
            QuickEntry(title: "账户余额", icon: "creditcard.fill") { store.tab = .profile }
        }
        .padding(.vertical, 14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: 站点列表 / 地图
    private var stationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionTitle(title: "附近充电站", subtitle: "共 \(store.filteredStations.count) 座")
                Button {
                    withAnimation { store.mapMode.toggle() }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: store.mapMode ? "list.bullet" : "map.fill")
                            .font(.system(size: 12))
                        Text(store.mapMode ? "列表模式" : "地图模式")
                            .font(.system(size: 11.5, weight: .medium))
                    }
                    .foregroundColor(Brand.blue)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(Brand.lightBlue)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(StationFilter.allCases) { item in
                        Button {
                            withAnimation { store.filter = item }
                        } label: {
                            Text(item.rawValue)
                                .font(.system(size: 12.5, weight: store.filter == item ? .semibold : .regular))
                                .foregroundColor(store.filter == item ? .white : Brand.sub)
                                .padding(.horizontal, 14).padding(.vertical, 8)
                                .background(store.filter == item ? Brand.red : Color.white)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if store.mapMode {
                StylizedMapView()
            } else if store.filteredStations.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").font(.system(size: 30)).foregroundColor(Brand.sub)
                    Text("没有找到匹配的站点").font(.system(size: 13)).foregroundColor(Brand.sub)
                }
                .frame(maxWidth: .infinity).padding(.vertical, 40)
                .cardBackground()
            } else {
                ForEach(store.filteredStations) { station in
                    NavigationLink(value: station) {
                        StationCard(station: station)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
