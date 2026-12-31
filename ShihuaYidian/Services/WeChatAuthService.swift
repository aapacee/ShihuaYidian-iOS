import Foundation
import UIKit

/// 微信原生登录：AppDelegate 注册 → SendAuthReq 拉起手机微信 → onResp 拿 code → 后端换取登录态。
/// AppSecret 绝不放客户端，code 必须由自有后端用 AppSecret 向微信换取 openid。
final class WeChatAuthService: ObservableObject {
    static let shared = WeChatAuthService()

    @Published private(set) var user: LoginUser?
    @Published private(set) var message: String?
    @Published private(set) var isBusy: Bool = false

    private let storageKey = "shihua.yidian.login.user"

    private init() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode(LoginUser.self, from: data) {
            user = saved
        }
    }

    func registerIfNeeded() {
        guard AppConfig.isWeChatConfigured else {
            message = "微信登录需在 AppConfig 填写开放平台 AppID 与 Universal Link"
            return
        }
        WXApi.registerApp(AppConfig.weChatAppID, universalLink: AppConfig.weChatUniversalLink)
    }

    var isWeChatInstalled: Bool { WXApi.isWXAppInstalled() }

    /// 点击「微信登录」直接拉起手机上的微信客户端
    func login() {
        guard AppConfig.isWeChatConfigured else {
            message = "尚未配置微信开放平台 AppID / Universal Link"
            return
        }
        guard WXApi.isWXAppInstalled() else {
            message = "未检测到微信客户端，请先安装微信"
            return
        }
        let request = SendAuthReq()
        request.scope = "snsapi_userinfo"
        request.state = "shihua_yidian_\(UUID().uuidString.prefix(8))"
        DispatchQueue.main.async {
            WXApi.sendReq(request) { success in
                DispatchQueue.main.async {
                    self.isBusy = success
                    self.message = success
                        ? "已拉起微信，请在微信中确认授权"
                        : "拉起微信失败，请检查 AppID / Universal Link 配置"
                }
            }
        }
    }

    /// 由 AppDelegate.onResp 转发
    func handle(response: BaseResp) {
        isBusy = false
        guard let auth = response as? SendAuthResp else { return }
        guard auth.errCode == 0, let code = auth.code, !code.isEmpty else {
            message = auth.errCode == -2 ? "已取消微信授权" : "微信授权失败（\(auth.errCode)）"
            return
        }
        Task { await self.exchange(code: code) }
    }

    private func exchange(code: String) async {
        guard AppConfig.hasBackend else {
            await MainActor.run {
                self.message = "已取得微信授权码，但尚未配置后端，无法换取用户信息（AppSecret 只能放服务端）"
            }
            return
        }
        do {
            let data = try await APIClient.request(path: APIEndpoint.wechatLogin, body: ["code": code])
            let user = try JSONDecoder().decode(LoginUser.self, from: data)
            let encoded = try JSONEncoder().encode(user)
            await MainActor.run {
                self.user = user
                self.message = "微信登录成功"
                UserDefaults.standard.set(encoded, forKey: self.storageKey)
            }
        } catch {
            await MainActor.run { self.message = "登录失败：\(error.localizedDescription)" }
        }
    }

    func logout() {
        user = nil
        message = nil
        UserDefaults.standard.removeObject(forKey: storageKey)
    }
}
