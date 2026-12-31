import SwiftUI
import Combine
import AVFoundation
import UIKit

struct ScanChargeView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var cameraStatus: AVAuthorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
    @State private var isActive = true
    @State private var scanning = false
    @State private var torchOn = false
    @State private var scannedCode: String?
    @State private var manualCode = ""
    @State private var showManualInput = false

    private var station: Station {
        store.detailStation ?? store.stations.first ?? MockData.stations[0]
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Color(red: 0.07, green: 0.10, blue: 0.15).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 18) {
                        Text("扫一扫充电桩二维码")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.top, 20)

                        scannerFrame
                            .frame(width: 250, height: 250)

                        Text(scannedCode == nil ? "将充电桩上的二维码放入框内，即可自动识别" : "识别成功，可开始充电")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.65))

                        if let code = scannedCode {
                            resultCard(code: code)
                        }

                        HStack(spacing: 46) {
                            ScanTool(icon: torchOn ? "bolt.fill" : "bolt", title: "手电筒") {
                                torchOn.toggle()
                            }
                            ScanTool(icon: "arrow.clockwise", title: "重新扫描") {
                                scannedCode = nil
                                isActive = true
                            }
                            ScanTool(icon: "keyboard.fill", title: "终端编号") {
                                showManualInput = true
                            }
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
                                Task { await store.startCharging(station) }
                            }
                            Text("当前站点：\(station.priceText) 元/度(kWh) · 快 闲\(station.fastIdle)/\(station.fastTotal)")
                                .font(.system(size: 10.5))
                                .foregroundColor(.white.opacity(0.55))
                            if !AppConfig.hasBackend {
                                Text("未配置充电服务接口 · 一键充电为演示模式")
                                    .font(.system(size: 10))
                                    .foregroundColor(Brand.orange.opacity(0.9))
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                    .padding(.bottom, 24)
                }
            }
            .onAppear(perform: requestCameraIfNeeded)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").foregroundColor(.white)
                    }
                }
            }
            .alert("输入充电桩终端编号", isPresented: $showManualInput) {
                TextField("终端编号", text: $manualCode)
                Button("取消", role: .cancel) { }
                Button("确定") {
                    let code = manualCode.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !code.isEmpty { handle(code: code) }
                }
            } message: {
                Text("摄像头不可用或二维码损坏时，可手动录入终端编号")
            }
        }
    }

    // MARK: 摄像头画面 / 权限状态
    private var scannerFrame: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.06))

            if cameraStatus == .authorized {
                QRScannerRepresentable(isActive: $isActive, torchOn: $torchOn) { code in
                    handle(code: code)
                }
                .clipShape(RoundedRectangle(cornerRadius: 16))
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 38))
                        .foregroundColor(.white.opacity(0.35))
                    Text(cameraStatus == .notDetermined ? "正在申请相机权限…" : "需要相机权限才能扫码")
                        .font(.system(size: 11.5))
                        .foregroundColor(.white.opacity(0.7))
                    if cameraStatus != .notDetermined {
                        Button {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            Text("去开启权限")
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundColor(.white)
                                .padding(.horizontal, 14).padding(.vertical, 7)
                                .background(Brand.red)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            CornerFrame()
                .stroke(Color.white.opacity(0.9), lineWidth: 3)

            if scannedCode == nil, cameraStatus == .authorized {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Brand.red.opacity(0.85))
                    .frame(width: 216, height: 2)
                    .offset(y: scanning ? 96 : -96)
                    .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: scanning)
                    .onAppear { scanning = true }
            }
        }
    }

    private func resultCard(code: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("已识别二维码")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white)
            Text(code)
                .font(.system(size: 10.5))
                .foregroundColor(.white.opacity(0.65))
                .lineLimit(2)
            Button {
                Task { await store.startCharging(station, terminalCode: code) }
            } label: {
                Text("开始充电")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, minHeight: 40)
                    .background(Brand.red)
                    .clipShape(RoundedRectangle(cornerRadius: 9))
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 24)
    }

    private func requestCameraIfNeeded() {
        cameraStatus = AVCaptureDevice.authorizationStatus(for: .video)
        if cameraStatus == .notDetermined {
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    cameraStatus = granted ? .authorized : .denied
                }
            }
        }
    }

    private func handle(code: String) {
        isActive = false
        scannedCode = code
        // 若二维码里带 stationId / station_id 参数，自动切换到对应站点
        guard let components = URLComponents(string: code) else { return }
        for item in components.queryItems ?? [] {
            guard ["stationid", "station_id", "id"].contains(item.name.lowercased()) else { continue }
            if let matched = store.stations.first(where: { $0.id == item.value }) {
                store.detailStation = matched
            }
            break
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
                    if store.isSimulation {
                        TagPill(text: "演示模式", tint: Brand.orange, filled: true)
                    }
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

                Text(store.isSimulation
                     ? "演示模式：数据为本地模拟，配置充电接口后即为真实电量"
                     : "实时读取充电桩状态 · 充满自动停或手动终止 · 系统自动退款")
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
