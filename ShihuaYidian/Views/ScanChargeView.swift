import SwiftUI
import Combine

struct ScanChargeView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var scanning = false

    private var station: Station { store.detailStation ?? store.stations[0] }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Color(red: 0.07, green: 0.10, blue: 0.15).ignoresSafeArea()

                VStack(spacing: 22) {
                    Text("扫一扫充电桩二维码")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.top, 26)

                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.white.opacity(0.06))
                            .frame(width: 250, height: 250)
                        CornerFrame()
                            .stroke(Color.white.opacity(0.9), lineWidth: 3)
                            .frame(width: 250, height: 250)
                        Image(systemName: "qrcode")
                            .font(.system(size: 130))
                            .foregroundColor(.white.opacity(0.16))
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Brand.red.opacity(0.85))
                            .frame(width: 216, height: 2)
                            .offset(y: scanning ? 96 : -96)
                            .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: scanning)
                    }
                    .onAppear { scanning = true }

                    Text("将充电桩上的二维码放入框内，即可自动识别")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.65))

                    HStack(spacing: 46) {
                        ScanTool(icon: "bolt.fill", title: "手电筒") { store.showToast("手电筒已打开") }
                        ScanTool(icon: "photo.fill", title: "相册") { store.showToast("已选择相册二维码") }
                        ScanTool(icon: "keyboard.fill", title: "终端编号") { store.showToast("请输入充电桩终端编号") }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("充电指引")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                        Text("插枪 → 扫充电桩二维码 → 在线充值 → 开始充电 → 充满自动停 / 手动终止 → 系统自动退款")
                            .font(.system(size: 11.5))
                            .foregroundColor(.white.opacity(0.6))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(Color.white.opacity(0.07))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 24)

                    VStack(spacing: 10) {
                        PrimaryButton(title: "一键充电 · 立即开始") {
                            store.startCharging(station)
                        }
                        Text("当前站点：\(station.priceText) 元/度(kWh) · 快 闲\(station.fastIdle)/\(station.fastTotal)")
                            .font(.system(size: 10.5))
                            .foregroundColor(.white.opacity(0.55))
                    }
                    .padding(.horizontal, 24)

                    Spacer()
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").foregroundColor(.white)
                    }
                }
            }
        }
    }
}

private struct ScanTool: View {
    let icon: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 18))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.12))
                    .clipShape(Circle())
                Text(title).font(.system(size: 11)).foregroundColor(.white.opacity(0.8))
            }
        }
        .buttonStyle(.plain)
    }
}

private struct CornerFrame: Shape {
    func path(in rect: CGRect) -> Path {
        let l: CGFloat = 26
        var p = Path()
        p.move(to: CGPoint(x: 0, y: l)); p.addLine(to: CGPoint(x: 0, y: 0)); p.addLine(to: CGPoint(x: l, y: 0))
        p.move(to: CGPoint(x: rect.width - l, y: 0)); p.addLine(to: CGPoint(x: rect.width, y: 0)); p.addLine(to: CGPoint(x: rect.width, y: l))
        p.move(to: CGPoint(x: rect.width, y: rect.height - l)); p.addLine(to: CGPoint(x: rect.width, y: rect.height)); p.addLine(to: CGPoint(x: rect.width - l, y: rect.height))
        p.move(to: CGPoint(x: l, y: rect.height)); p.addLine(to: CGPoint(x: 0, y: rect.height)); p.addLine(to: CGPoint(x: 0, y: rect.height - l))
        return p
    }
}

// MARK: - 充电中
struct ChargingView: View {
    @EnvironmentObject var store: AppStore
    let station: Station
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            LinearGradient(colors: [Brand.deepBlue, Brand.blue, Color(red: 0.13, green: 0.52, blue: 0.84)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                HStack {
                    SinopecMark(size: 22, colorful: false)
                    Text("石化易电 · 充电中")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)

                ZStack {
                    Circle().stroke(Color.white.opacity(0.16), lineWidth: 16).frame(width: 210, height: 210)
                    Circle()
                        .trim(from: 0, to: CGFloat(store.chargingProgress))
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                        .frame(width: 210, height: 210)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 1), value: store.chargingProgress)
                    VStack(spacing: 4) {
                        Image(systemName: "bolt.fill").font(.system(size: 26)).foregroundColor(.white)
                        Text("\(Int(store.chargingProgress * 100))%")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("当前电量").font(.system(size: 12)).foregroundColor(.white.opacity(0.7))
                    }
                }
                .padding(.top, 12)

                Text(station.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                Text("直流快充 · 120kW 单枪")
                    .font(.system(size: 11.5))
                    .foregroundColor(.white.opacity(0.7))

                HStack(spacing: 0) {
                    ChargeMetric(title: "已充电量", value: String(format: "%.2f 度", store.chargingKwh))
                    ChargeMetric(title: "充电时长", value: timeText(store.chargingSeconds))
                    ChargeMetric(title: "预估费用", value: "¥\(String(format: "%.2f", store.chargingKwh * station.price))")
                }
                .padding(.vertical, 16)
                .background(Color.white.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .padding(.horizontal, 20)

                Text("充满自动停或手动终止停电 · 系统自动退款")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.65))

                Spacer()

                Button {
                    store.stopCharging()
                } label: {
                    Text("结束充电")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Brand.blue)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
                .padding(.bottom, 26)
            }
        }
        .onReceive(timer) { _ in store.tickCharging() }
    }

    private func timeText(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

private struct ChargeMetric: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 6) {
            Text(value).font(.system(size: 16, weight: .bold, design: .rounded)).foregroundColor(.white)
            Text(title).font(.system(size: 11)).foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
    }
}
