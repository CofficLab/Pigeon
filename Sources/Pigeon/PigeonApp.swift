import SwiftUI
import PigeonKit

#if os(macOS)
@main
struct PigeonMacApp: App {
    private let environment = MailEnvironment()

    var body: some Scene {
        WindowGroup("Pigeon") {
            MailWorkspaceView(environment: environment)
                .frame(minWidth: 900, minHeight: 560)
        }
        .windowStyle(.hiddenTitleBar)
        .windowToolbarStyle(.unified(showsTitle: false))
        .defaultSize(width: 1180, height: 720)

        Settings {
            ScrollView {
                MailSettingsView(
                    sessionManager: environment.sessionManager,
                    accountStore: environment.accountStore,
                    cacheService: environment.cacheService
                )
                .padding(20)
                // 隐藏标题栏后红绿灯悬浮于左上角，内容整体下移避让。
                .padding(.top, 16)
            }
            .frame(width: 560, height: 640)
        }
        .windowStyle(.hiddenTitleBar)
    }
}
#else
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
