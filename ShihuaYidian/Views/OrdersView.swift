import SwiftUI

struct OrdersView: View {
    @EnvironmentObject var store: AppStore
    @State private var segment = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Picker("订单类型", selection: $segment) {
                        Text("充电订单").tag(0)
                        Text("加油订单").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .padding(.bottom, 2)

                    if segment == 0 {
                        HStack(spacing: 10) {
                            SummaryTile(title: "累计充电", value: String(format: "%.1f 度", store.orders.reduce(0) { $0 + $1.kwh }))
                            SummaryTile(title: "累计消费", value: "¥\(String(format: "%.2f", store.orders.reduce(0) { $0 + $1.amount }))")
                            SummaryTile(title: "订单数", value: "\(store.orders.count)")
                        }
                        ForEach(store.orders) { order in
                            OrderCard(order: order)
                        }
                    } else {
                        VStack(spacing: 10) {
                            Image(systemName: "fuelpump.fill")
                                .font(.system(size: 34)).foregroundColor(Brand.sub.opacity(0.6))
                            Text("暂无加油订单")
                                .font(.system(size: 13)).foregroundColor(Brand.sub)
                            Text("加油请前往「易捷加油」一键加油")
                                .font(.system(size: 11)).foregroundColor(Brand.sub.opacity(0.8))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 50)
                        .cardBackground()
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 12)
            }
            .background(Brand.bg.ignoresSafeArea())
            .navigationTitle("订单")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { store.showToast("发票中心：可为已完成订单开票") } label: {
                        Text("我要开票").font(.system(size: 12.5)).foregroundColor(Brand.blue)
                    }
                }
            }
        }
    }
}

private struct SummaryTile: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 5) {
            Text(value).font(.system(size: 14, weight: .bold, design: .rounded)).foregroundColor(Brand.blue)
            Text(title).font(.system(size: 10.5)).foregroundColor(Brand.sub)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .cardBackground()
    }
}
