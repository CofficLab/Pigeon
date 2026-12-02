import PigeonKit
import SwiftUI

#if os(macOS)
import LumiFactory

/// macOS 入口：主窗口 / 设置窗口 / ⌘, 命令全部由 LumiFactory 解释
/// `PigeonHostManifest` 执行，与 Wakey、BookletMaker 走同一条装配流水线。
@main
struct PigeonMacApp: App {
    // delegate adaptor 必须挂在 @main 根 App 上：SwiftUI 只为根 App 安装
    // NSApplicationDelegateAdaptor，放在嵌套结构里不会生效。
    @NSApplicationDelegateAdaptor private var appDelegate: HostAppDelegate

    init() {
        // 禁用窗口状态恢复必须在根 App.init 写入（恢复发生在 delegate 回调之前）。
        HostAppDelegate.prepareForLaunch()
        appDelegate.bootstrapper = PigeonAssembly.bootstrapper
    }

    var body: some Scene {
        HostMacScenes(bootstrapper: PigeonAssembly.bootstrapper).body
    }
}
#else
/// iOS 入口保持原有 WindowGroup：移动端壳尚未迁移到内核装配。
@main
struct PigeonIOSApp: App {
    private let environment = MailEnvironment()

    var body: some Scene {
        WindowGroup {
            MailMobileRootView(environment: environment)
        }
    }
}
#endif
