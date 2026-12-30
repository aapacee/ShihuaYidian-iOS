import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        TabView(selection: $store.tab) {
            HomeView()
                .tabItem { Label("首页", systemImage: "house.fill") }
                .tag(AppTab.home)

            OrdersView()
                .tabItem { Label("订单", systemImage: "doc.text.fill") }
                .tag(AppTab.orders)

            ProfileView()
                .tabItem { Label("我的", systemImage: "person.fill") }
                .tag(AppTab.profile)
        }
        .tint(Brand.red)
        .sheet(item: $store.activeSheet) { sheet in
            switch sheet {
            case .scanner:
                ScanChargeView().environmentObject(store)
            case .coupons:
                ActivityView().environmentObject(store)
            }
        }
        .fullScreenCover(item: $store.chargingStation) { station in
            ChargingView(station: station).environmentObject(store)
        }
        .overlay(alignment: .center) {
            if let toast = store.toast {
                Text(toast)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.black.opacity(0.78))
                    .clipShape(Capsule())
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .animation(.easeInOut(duration: 0.22), value: store.toast)
    }
}
