import Foundation
import CoreLocation

enum APIError: LocalizedError {
    case notConfigured
    case badURL
    case http(Int)
    case empty

    var errorDescription: String? {
        switch self {
        case .notConfigured: return "尚未配置后端地址（AppConfig.apiBaseURL）"
        case .badURL: return "接口地址无效"
        case .http(let code): return "接口返回 HTTP \(code)"
        case .empty: return "接口未返回数据"
        }
    }
}

/// 统一请求封装：JSON + Bearer token + 超时
enum APIClient {
    static func request(path: String, query: [String: String] = [:], body: [String: Any]? = nil) async throws -> Data {
        guard var url = AppConfig.endpoint(path) else { throw APIError.notConfigured }
        if var components = URLComponents(url: url, resolvingAgainstBaseURL: false), !query.isEmpty {
            components.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
            if let composed = components.url { url = composed }
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 15
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if !AppConfig.apiToken.isEmpty {
            request.setValue("Bearer \(AppConfig.apiToken)", forHTTPHeaderField: "Authorization")
        }
        if let body = body {
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        }
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.empty }
        guard (200..<300).contains(http.statusCode) else { throw APIError.http(http.statusCode) }
        return data
    }
}

// MARK: - 站点接口
struct StationAPIService {
    /// GET /stations?lat=&lng=&radius=  → {"stations":[...]}
    func fetchStations(near coordinate: CLLocationCoordinate2D, radiusKm: Double = 50) async throws -> [Station] {
        let data = try await APIClient.request(path: APIEndpoint.stations, query: [
            "lat": String(coordinate.latitude),
            "lng": String(coordinate.longitude),
            "radius": String(radiusKm)
        ])
        let decoded = try JSONDecoder().decode(StationListResponse.self, from: data)
        return decoded.stations.map { $0.toStation(periods: MockData.defaultPeriods) }
    }
}

// MARK: - 车辆接口（微信登录后按 openid 同步小程序绑定车辆）
struct VehicleAPIService {
    /// GET /user/vehicles → {"vehicles":[{id,plate,model,isDefault,isVerified}]}
    func fetchVehicles() async throws -> [Vehicle] {
        let data = try await APIClient.request(path: APIEndpoint.vehicles)
        return try JSONDecoder().decode(VehicleListResponse.self, from: data).vehicles
    }
}

// MARK: - 充电接口
struct ChargeStatus: Codable {
    let kwh: Double
    let soc: Double
    let running: Bool
}

struct ChargingAPIService {
    /// POST /charge/start {"stationId","terminalCode"} → {"sessionId":"..."}
    func start(stationID: String, terminalCode: String?) async throws -> String {
        var body: [String: Any] = ["stationId": stationID]
        if let terminalCode = terminalCode { body["terminalCode"] = terminalCode }
        let data = try await APIClient.request(path: APIEndpoint.chargeStart, body: body)
        guard let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
              let session = json["sessionId"] as? String else { throw APIError.empty }
        return session
    }

    /// GET /charge/status?sessionId= → {"kwh","soc","running"}
    func status(sessionID: String) async throws -> ChargeStatus {
        let data = try await APIClient.request(path: APIEndpoint.chargeStatus, query: ["sessionId": sessionID])
        return try JSONDecoder().decode(ChargeStatus.self, from: data)
    }

    /// POST /charge/stop {"sessionId"}
    func stop(sessionID: String) async throws {
        _ = try await APIClient.request(path: APIEndpoint.chargeStop, body: ["sessionId": sessionID])
    }
}
