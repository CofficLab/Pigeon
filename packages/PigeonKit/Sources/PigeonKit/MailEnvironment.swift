import Foundation
import MailKit

/// 独立应用的装配根：一次构造全部邮件服务。
///
/// 账户配置（plist + Keychain 密码）、UI 偏好与 SwiftData 缓存
/// 都落在同一个应用数据目录下。
public final class MailEnvironment: @unchecked Sendable {
    public let dataDirectory: URL
    public let accountStore: MailAccountStore
    public let localStore: MailPluginLocalStore
    public let cacheService: MailCacheService
    public let sessionManager: MailSessionManager
    public let composerService: MailComposerService

    public init(dataDirectory: URL = MailEnvironment.defaultDataDirectory()) {
        self.dataDirectory = dataDirectory
        self.accountStore = MailAccountStore(directory: dataDirectory)
        self.localStore = MailPluginLocalStore(directory: dataDirectory)
        self.cacheService = MailCacheService(databaseDirectory: dataDirectory)
        let sessionManager = MailSessionManager(accountStore: accountStore)
        self.sessionManager = sessionManager
        self.composerService = MailComposerService(
            sessionManager: sessionManager,
            accountStore: accountStore
        )
    }

    /// 默认数据目录：`~/Library/Application Support/Pigeon`。
    public static func defaultDataDirectory() -> URL {
        let base = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("Pigeon", isDirectory: true)
    }
}

public extension MailWorkspaceView {
    /// 用装配根构造 macOS 三栏工作区。
    init(environment: MailEnvironment) {
        self.init(
            sessionManager: environment.sessionManager,
            cache: environment.cacheService,
            accountStore: environment.accountStore,
            dataDirectory: environment.dataDirectory
        )
    }
}
