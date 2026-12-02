#if os(macOS)
import KernelCore
import LumiFactory
import MailKit
import PigeonKit
import PluginAbout
import PluginPluginManager
import PluginSettingGeneral
import PluginSettingView
import PluginThemePack
import ProviderContentView
import ProviderSettingView
import ProviderToolbar
import ProviderUninstall
import SwiftUI
import WorkbenchRootView

/// 宿主级装配单例：App.init 可能被 SwiftUI 多次求值，启动器只保留首个
/// 实例，保证注入 AppDelegate 与窗口壳持有的是同一个。
@MainActor
enum PigeonAssembly {
    static let environment = MailEnvironment()

    static let updates = UpdateController()

    static let bootstrapper = KernelBootstrapper(
        manifest: PigeonHostManifest.manifest(environment: environment) {
            PigeonAssembly.updates.checkForUpdates()
        }
    )
}

/// Pigeon 与共享装配引擎 LumiFactory 之间的全部差异。
///
/// 装配流水线（基线 Provider → 插件启动 → 工具栏 / 内容区接线）、窗口壳、
/// 设置窗口与 ⌘, 命令全部由 LumiFactory 解释执行；这里只声明品牌身份、
/// 插件清单与少量配置。
@MainActor
enum PigeonHostManifest {
    /// 共享目录主题白名单：与兄弟 App 一致，只加载品牌主题 `lumi`。
    nonisolated static let catalogThemeIDs = ["lumi"]

    nonisolated static let legalWebsite = "https://coffic.cn/pigeon"
    nonisolated static let legalPrivacyPolicy = "https://coffic.cn/privacy"
    nonisolated static let legalTermsOfService = "https://coffic.cn/terms"

    static func manifest(
        environment: MailEnvironment,
        checkForUpdates: (@MainActor @Sendable () -> Void)? = nil
    ) -> HostManifest {
        let identity = HostIdentity(
            appName: "Pigeon",
            loggerSubsystem: "com.coffic.pigeon.app",
            mainWindowID: "pigeon.main",
            settingsWindowID: "pigeon.settings",
            accessibilityPrefix: "pigeon",
            mainWindowMinimumSize: CGSize(width: 900, height: 560),
            mainWindowDefaultSize: CGSize(width: 1180, height: 720),
            settingsWindowDefaultSize: CGSize(width: 1000, height: 640)
        )
        return HostManifest(
            identity: identity,
            makePlugins: { makePlugins(environment: environment) },
            storage: HostStorageConfiguration(
                stateStorePluginID: PluginPluginManager.defaultPluginID
            ),
            theme: HostThemeConfiguration(catalogThemeIDs: catalogThemeIDs),
            // 默认根视图：顶部工具栏（含共享设置齿轮）+ 内容区。
            rootViewLayout: RootViewLayoutConfiguration(
                showsToolbar: true,
                emptyStateTitle: String(
                    localized: "No mail selected",
                    comment: "Fallback shown when the mail workspace is unavailable"
                )
            ),
            features: HostFeatures(
                checkForUpdates: checkForUpdates,
                quitsWhenLastWindowClosed: true
            )
        )
    }

    static func makePlugins(environment: MailEnvironment) -> [any SuperPlugin] {
        var plugins: [any SuperPlugin] = []

        // 设置外壳：左上角 App 图标 + 名称/版本，与兄弟 App 同一实现。
        plugins.append(PluginSettingView(id: "com.coffic.pigeon.plugin.setting-view"))

        // 设置-通用：应用信息 / 隐私 / 关于我们链接。
        plugins.append(SettingGeneralPlugin(configuration: generalConfiguration))

        // 外观：`lumi` 品牌主题与跟随系统的明暗切换。
        plugins.append(
            ThemePackPlugin(
                id: "com.coffic.pigeon.plugin.theme-pack",
                order: 79,
                policy: .alwaysOn,
                themeIDs: catalogThemeIDs
            )
        )

        // 插件管理：列出可配置插件（当前只有邮件工作区，且为必需）。
        plugins.append(PluginPluginManager(id: PluginPluginManager.defaultPluginID))

        plugins.append(
            AboutPlugin(
                id: "com.coffic.pigeon.plugin.about",
                configuration: AboutConfiguration(
                    officialWebsiteURLString: legalWebsite,
                    privacyPolicyURLString: legalPrivacyPolicy,
                    termsOfServiceURLString: legalTermsOfService
                )
            )
        )

        // 邮件工作区：主窗口唯一的内容来源，禁止关闭。
        plugins.append(PigeonMailPlugin(environment: environment))

        return plugins
    }

    static let generalConfiguration = SettingGeneralConfiguration(
        pluginID: "com.coffic.pigeon.plugin.setting-general",
        loggerSubsystem: "com.coffic.pigeon.plugin.setting-general",
        applicationName: "Pigeon",
        description: "Registers the General settings entry with app info and manuals.",
        openSettingsNotificationName: "lumi.openSettings",
        uninstallBranding: uninstallBranding,
        showsUpdateChannelSection: false,
        showsCLIInstallSection: false,
        alwaysShowManualsSection: false,
        showsDiagnosticsSection: false,
        showsUninstallSection: false,
        privacyDescription: String(
            localized: "Your mail data stays on this device. Account credentials are stored in the Keychain.",
            comment: "Privacy statement in General settings"
        ),
        websiteURLString: legalWebsite,
        privacyPolicyURLString: legalPrivacyPolicy,
        termsOfServiceURLString: legalTermsOfService,
        registersOpenSettingsCommand: false
    )

    static let uninstallBranding = UninstallBranding(
        applicationName: "Pigeon",
        willUninstallNotificationName: "com.coffic.pigeon.uninstall.will-uninstall",
        confirmationPhrase: "删除 Pigeon 数据",
        applicationDataDisplayName: "Pigeon 数据",
        applicationDisplayName: "Pigeon 应用",
        whitelistDescriptionName: "Pigeon",
        bundleIdentifierPrefix: "com.coffic.pigeon",
        legacyBundleIdentifier: "com.coffic.pigeon",
        appGroupIdentifiers: [],
        debugAppGroupIdentifiers: [],
        legacyApplicationSupportDirectories: ["Pigeon"],
        keychainServices: [],
        debugKeychainServices: []
    )
}

/// 邮件工作区插件：把三栏工作区接到内核的内容区、工具栏与设置入口。
///
/// 与 BookletMaker 的模式一致——插件持有唯一的 `MailWorkspaceController`，
/// 内容区与工具栏共享同一份 ViewModel，宿主 Provider 负责渲染。
@MainActor
final class PigeonMailPlugin: SuperPlugin {
    let id = "com.coffic.pigeon.plugin.mail"
    let order = 50
    let metadata: PluginMetadata

    private let environment: MailEnvironment

    init(environment: MailEnvironment) {
        self.environment = environment
        self.metadata = PluginMetadata(
            id: id,
            name: "Pigeon Mail",
            description: "IMAP/SMTP mail workspace.",
            category: .feature,
            policy: .required
        )
    }

    func onBoot(kernel: KernelCoreContainer) throws {
        let workspace = MailWorkspaceController(environment: environment)

        kernel.resolveProvider((any ContentViewProviding).self)?
            .setContentView(workspace.makeContentView())

        if let toolbar = kernel.resolveProvider((any ToolbarProviding).self) {
            toolbar.addToolbarItems([
                ToolbarItem(
                    id: "com.coffic.pigeon.toolbar.title",
                    title: "Pigeon",
                    placement: .center,
                    order: 100
                ) {
                    workspace.makeCenterTitleView()
                },
                ToolbarItem(
                    id: "com.coffic.pigeon.toolbar.actions",
                    title: "Mail Actions",
                    placement: .trailing,
                    order: 200
                ) {
                    workspace.makeActionButtonsView()
                },
            ])
        }

        if let settings = kernel.resolveProvider((any SettingViewProviding).self) {
            settings.addEntries([
                SettingEntryItem(
                    id: "com.coffic.pigeon.settings.mail",
                    title: pluginLocalization.string("Mail"),
                    systemImage: "envelope",
                    order: 10
                ) {
                    MailSettingsView(
                        sessionManager: self.environment.sessionManager,
                        accountStore: self.environment.accountStore,
                        cacheService: self.environment.cacheService
                    )
                },
            ])
        }
    }
}
#endif
