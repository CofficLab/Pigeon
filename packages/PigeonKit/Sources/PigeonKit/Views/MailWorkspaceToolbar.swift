#if os(macOS)
import AppKit
import LumiUI
import SwiftUI

/// 主窗口自定义工具栏，与 Lumi 系兄弟 App 的宿主工具栏保持一致：
/// 44pt 高、红绿灯预留 76pt、整条可拖拽窗口，右侧固定宿主设置按钮。
struct MailWorkspaceToolbar: View {
    @LumiTheme private var theme: any LumiUITheme
    @Environment(\.openSettings) private var openSettings

    let centerTitle: String
    let isSyncing: Bool
    let canReply: Bool
    let canForward: Bool
    let onRefresh: () -> Void
    let onReply: () -> Void
    let onForward: () -> Void
    let onCompose: () -> Void

    @StateObject private var windowState = MailToolbarWindowState()

    private let height: CGFloat = 44
    private let trafficLightReserveWidth: CGFloat = 76

    private var leadingInset: CGFloat {
        windowState.isFullScreen ? 0 : trafficLightReserveWidth
    }

    var body: some View {
        AppToolbarContainer(
            height: height,
            backgroundStyle: .toolbar,
            padding: EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
        ) {
            ZStack {
                MailToolbarDragRegion(windowState: windowState)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                AppToolbarTitleLabel(icon: "envelope", title: centerTitle)
                    .frame(maxWidth: 420)
                    .padding(.horizontal, leadingInset + 12)
                    .accessibilityIdentifier("pigeon.toolbar.title")

                HStack(spacing: 8) {
                    // hiddenTitleBar 下红绿灯悬浮于左上角，内容从其右侧开始排布。
                    Color.clear
                        .frame(width: leadingInset, height: height)
                        .accessibilityHidden(true)

                    AppIconButton(
                        systemImage: "square.and.pencil",
                        label: "写邮件",
                        size: .regular,
                        action: onCompose
                    )
                    .help("写邮件")
                    .accessibilityIdentifier("pigeon.toolbar.compose")

                    if canReply {
                        AppIconButton(systemImage: "arrowshape.turn.up.left", action: onReply)
                            .help("回复")
                            .accessibilityIdentifier("pigeon.toolbar.reply")
                    }

                    if canForward {
                        AppIconButton(systemImage: "arrowshape.turn.up.right", action: onForward)
                            .help("转发")
                            .accessibilityIdentifier("pigeon.toolbar.forward")
                    }

                    AppIconButton(
                        systemImage: "arrow.clockwise",
                        isActive: isSyncing,
                        action: onRefresh
                    )
                    .help("刷新")
                    .accessibilityIdentifier("pigeon.toolbar.refresh")

                    Spacer(minLength: 12)

                    AppIconButton(systemImage: "gearshape") {
                        openSettings()
                    }
                    .help("设置")
                    .accessibilityIdentifier("pigeon.toolbar.settings")
                }
                .padding(.trailing, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(height: height)
        }
        .foregroundStyle(theme.textPrimary)
    }
}

/// 整条工具栏的窗口拖拽区：隐藏标题栏后仍可从工具栏空白处拖动窗口。
private struct MailToolbarDragRegion: NSViewRepresentable {
    let windowState: MailToolbarWindowState

    func makeNSView(context: Context) -> MailToolbarDragView {
        MailToolbarDragView(windowState: windowState)
    }

    func updateNSView(_ nsView: MailToolbarDragView, context: Context) {
        nsView.windowState.attach(to: nsView.window)
    }
}

private final class MailToolbarDragView: NSView {
    let windowState: MailToolbarWindowState

    init(windowState: MailToolbarWindowState) {
        self.windowState = windowState
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        windowState.attach(to: window)
    }

    override var mouseDownCanMoveWindow: Bool {
        true
    }
}

/// 跟踪宿主窗口的全屏状态：全屏时红绿灯不存在，不再保留左侧 76pt。
@MainActor
final class MailToolbarWindowState: NSObject, ObservableObject {
    @Published private(set) var isFullScreen = false

    private weak var window: NSWindow?

    func attach(to window: NSWindow?) {
        guard self.window !== window else { return }

        NotificationCenter.default.removeObserver(self)
        self.window = window
        refresh()

        guard let window else { return }
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleFullScreenChange),
            name: NSWindow.didEnterFullScreenNotification,
            object: window
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleFullScreenChange),
            name: NSWindow.didExitFullScreenNotification,
            object: window
        )
    }

    @objc private func handleFullScreenChange() {
        refresh()
    }

    private func refresh() {
        let nextValue = window?.styleMask.contains(.fullScreen) == true
        guard isFullScreen != nextValue else { return }
        isFullScreen = nextValue
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
#endif
