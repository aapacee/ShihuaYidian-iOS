import SwiftUI

// 手绘风格站点地图：无需地图 Key / 定位权限即可完整演示「地图模式」
struct StylizedMapView: View {
    @EnvironmentObject var store: AppStore
    @State private var selected: Station?

    var body: some View {
        VStack(spacing: 10) {
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                ZStack {
                    Color(red: 0.94, green: 0.96, blue: 0.94)

                    // 水系
                    Ellipse()
                        .fill(Color(red: 0.80, green: 0.90, blue: 0.97))
                        .frame(width: w * 0.55, height: h * 0.32)
                        .rotationEffect(.degrees(-24))
                        .position(x: w * 0.78, y: h * 0.86)

                    // 绿地
                    Circle().fill(Color(red: 0.86, green: 0.93, blue: 0.85))
                        .frame(width: 92, height: 92).position(x: w * 0.18, y: h * 0.22)
                    Circle().fill(Color(red: 0.86, green: 0.93, blue: 0.85))
                        .frame(width: 70, height: 70).position(x: w * 0.86, y: h * 0.30)

                    // 路网
                    RoadsShape(width: w, height: h)
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 13, lineCap: .round))
                    RoadsShape(width: w, height: h)
                        .stroke(Color(red: 0.88, green: 0.90, blue: 0.92), lineWidth: 1)

                    // 当前位置
                    ZStack {
                        Circle().fill(Brand.blue.opacity(0.14)).frame(width: 46, height: 46)
                        Circle().fill(Brand.blue).frame(width: 13, height: 13)
                            .overlay(Circle().stroke(Color.white, lineWidth: 2.5))
                    }
                    .position(x: w * 0.48, y: h * 0.52)

                    ForEach(store.stations) { station in
                        Button {
                            withAnimation { selected = station }
                        } label: {
                            StationPin(station: station, selected: selected?.id == station.id)
                        }
                        .buttonStyle(.plain)
                        .position(x: station.mapX * w, y: station.mapY * h)
                    }

                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            VStack(spacing: 6) {
                                Image(systemName: "location.fill").font(.system(size: 15))
                                Divider().frame(width: 16)
                                Image(systemName: "plus").font(.system(size: 15))
                                Divider().frame(width: 16)
                                Image(systemName: "minus").font(.system(size: 15))
                            }
                            .foregroundColor(Brand.blue)
                            .padding(.vertical, 8).padding(.horizontal, 7)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .shadow(radius: 3, y: 1)
                            .padding(10)
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .frame(height: 310)

            if let station = selected {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(station.name)
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundColor(Brand.ink).lineLimit(1)
                        Text("快 闲\(station.fastIdle)/\(station.fastTotal) · \(station.distanceText) · \(station.priceText) 元/度")
                            .font(.system(size: 11)).foregroundColor(Brand.sub)
                    }
                    Spacer()
                    NavigationLink(value: station) {
                        Text("详情")
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 14).padding(.vertical, 7)
                            .background(Brand.red)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(12)
                .cardBackground()
            }
        }
    }
}

private struct StationPin: View {
    let station: Station
    let selected: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 3) {
                Image(systemName: "bolt.fill").font(.system(size: 10))
                Text("¥\(String(format: "%.2f", station.price))")
                    .font(.system(size: 11, weight: .bold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 8).padding(.vertical, 5)
            .background(selected ? Brand.red : Brand.blue)
            .clipShape(Capsule())
            .shadow(color: .black.opacity(0.18), radius: 4, y: 2)
            Image(systemName: "arrowtriangle.down.fill")
                .font(.system(size: 9))
                .foregroundColor(selected ? Brand.red : Brand.blue)
                .offset(y: -2)
        }
        .scaleEffect(selected ? 1.10 : 1.0)
        .animation(.spring(response: 0.25), value: selected)
    }
}

private struct RoadsShape: Shape {
    let width: CGFloat
    let height: CGFloat

    func path(in rect: CGRect) -> Path {
        let w = width, h = height
        var p = Path()
        p.move(to: CGPoint(x: 0, y: h * 0.30))
        p.addLine(to: CGPoint(x: w, y: h * 0.30))
        p.move(to: CGPoint(x: 0, y: h * 0.68))
        p.addLine(to: CGPoint(x: w, y: h * 0.68))
        p.move(to: CGPoint(x: w * 0.28, y: 0))
        p.addLine(to: CGPoint(x: w * 0.28, y: h))
        p.move(to: CGPoint(x: w * 0.68, y: 0))
        p.addLine(to: CGPoint(x: w * 0.68, y: h))
        p.move(to: CGPoint(x: 0, y: h * 0.90))
        p.addQuadCurve(to: CGPoint(x: w, y: h * 0.10),
                       control: CGPoint(x: w * 0.50, y: h * 0.52))
        return p
    }
}
