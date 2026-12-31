import Foundation

/// 接入真实服务只需改这里（或把值写进 CI 的 xcconfig / 构建环境变量）。
/// 未填写时 App 会明确提示「需要配置」，不会伪造成功。
enum AppConfig {
    // MARK: 微信开放平台「移动应用」
    /// 在 open.weixin.qq.com 创建移动应用并通过审核后获得，形如 wx1234567890abcdef
    static let weChatAppID = "wxYOUR_APPID_HERE"
    /// 必须与开放平台填写的一致，且域名根目录需托管 apple-app-site-association，形如 https://example.com/app/
    static let weChatUniversalLink = "https://your-domain.example.com/app/"

    // MARK: 自有后端（站点 / 充电 / 微信 code 换取登录态）
    /// 留空 = 使用内置站点数据 + 本地演示充电；填写后全部走真实 HTTP 接口
    static let apiBaseURL = ""
    /// 可选：接口鉴权 token
    static let apiToken = ""

    static var isWeChatConfigured: Bool {
        weChatAppID.hasPrefix("wx") && !weChatAppID.contains("YOUR_APPID") &&
        weChatUniversalLink.hasPrefix("https://") && !weChatUniversalLink.contains("example.com")
    }

    static var universalLinkConfigured: Bool {
        weChatUniversalLink.hasPrefix("https://") && !weChatUniversalLink.contains("example.com")
    }

    static var hasBackend: Bool {
        !apiBaseURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func endpoint(_ path: String) -> URL? {
        guard hasBackend else { return nil }
        return URL(string: apiBaseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/")) + "/" + path)
    }
}

/// 后端接口契约（README 有完整字段说明）
enum APIEndpoint {
    static let stations = "stations"
    static let wechatLogin = "auth/wechat"
    static let vehicles = "user/vehicles"
    static let chargeStart = "charge/start"
    static let chargeStatus = "charge/status"
    static let chargeStop = "charge/stop"
}
