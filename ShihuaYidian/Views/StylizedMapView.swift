import SwiftUI
import MapKit

/// 真实地图：MapKit 显示用户定位与站点标注，点击标注查看站点并跳转详情。
struct StylizedMapView: View {
    @EnvironmentObject var store: AppStore
    @State private var camera: MapCameraPosition = .automatic
    @State private var selected: Station?

    private var nearby: [Station] {
        guard store.locationService.location != nil else { return [] }
        return store.stations.filter { store.distanceKm(for: $0) <= 50 }
            .sorted { store.distanceKm(for: $0) < store.distanceKm(for: $1) }
    }

    var body: some View {
        VStack(spacing: 10) {
            ZStack(alignment: .bottom) {
                Map(position: $camera) {
                    UserAnnotation()
                    ForEach(nearby) { station in
                        Annotation(station.name, coordinate: station.coordinate) {
                            StationPin(station: station, selected: selected?.id == station.id)
                                .onTapGesture { withAnimation { selected = station } }
                        }
                    }
                }
                .mapControls {
                    MapUserLocationButton()
                    MapCompass()
                }
                .frame(height: 310)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                if nearby.isEmpty {
                    VStack(spacing: 6) {
                        Image(systemName: "location.circle").font(.system(size: 26)).foregroundColor(Brand.sub)
                        Text(store.locationService.location == nil
                             ? "开启定位后显示附近充电站"
                             : "附近 50 km 内暂无站点，可配置真实站点接口")
                            .font(.system(size: 12)).foregroundColor(Brand.sub)
                    }
                    .padding(12)
                    .background(Color.white.opacity(0.92))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .padding(.bottom, 14)
                }
            }

            if let station = selected {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(station.name)
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundColor(Brand.ink).lineLimit(1)
                        Text("快 闲\(station.fastIdle)/\(station.fastTotal) · \(store.distanceText(for: station)) · \(station.priceText) 元/度")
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
        .onAppear(perform: centerOnUser)
        .onChange(of: store.locationService.authorization) { _, _ in centerOnUser() }
    }

    private func centerOnUser() {
        guard let coordinate = store.locationService.location?.coordinate else { return }
        withAnimation {
            camera = .region(MKCoordinateRegion(
                center: coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
            ))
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
