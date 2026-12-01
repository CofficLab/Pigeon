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
        .defaultSize(width: 1180, height: 720)

        Settings {
            ScrollView {
                MailSettingsView(
                    sessionManager: environment.sessionManager,
                    accountStore: environment.accountStore,
                    cacheService: environment.cacheService
                )
                .padding(20)
            }
            .frame(width: 560, height: 640)
        }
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
