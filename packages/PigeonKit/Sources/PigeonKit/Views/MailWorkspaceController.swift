#if os(macOS)
import LumiUI
import SwiftUI

/// macOS 工作区的内核装配入口：内容区与工具栏共享同一份 ViewModel。
///
/// 宿主插件只负责把这里产出的视图接到 `ContentViewProviding` /
/// `ToolbarProviding`；工具栏按钮跟随选中与同步状态，不再由工作区自绘。
@MainActor
public final class MailWorkspaceController {
    private let viewModel: MailWorkspaceViewModel

    public init(environment: MailEnvironment) {
        self.viewModel = MailWorkspaceViewModel(
            sessionManager: environment.sessionManager,
            cache: environment.cacheService,
            accountStore: environment.accountStore,
            dataDirectory: environment.dataDirectory
        )
    }

    public func makeContentView() -> AnyView {
        AnyView(MailWorkspaceView(viewModel: viewModel))
    }

    public func makeCenterTitleView() -> AnyView {
        AnyView(MailToolbarCenterTitle(viewModel: viewModel))
    }

    public func makeActionButtonsView() -> AnyView {
        AnyView(MailToolbarActionButtons(viewModel: viewModel))
    }
}

/// 工具栏居中标题：当前文件夹名，未选中时回退到应用名。
private struct MailToolbarCenterTitle: View {
    @ObservedObject var viewModel: MailWorkspaceViewModel

    var body: some View {
        AppToolbarTitleLabel(icon: "envelope", title: title)
            .accessibilityIdentifier("pigeon.toolbar.title")
    }

    private var title: String {
        viewModel.folders.first(where: { $0.path == viewModel.selectedFolder })?.name
            ?? "Pigeon"
    }
}

/// 工具栏右侧动作组：写邮件 / 回复 / 转发 / 刷新。
private struct MailToolbarActionButtons: View {
    @ObservedObject var viewModel: MailWorkspaceViewModel

    var body: some View {
        HStack(spacing: 8) {
            AppIconButton(
                systemImage: "square.and.pencil",
                label: "写邮件",
                size: .regular
            ) {
                viewModel.openComposer(mode: .new)
            }
            .help("写邮件")
            .accessibilityIdentifier("pigeon.toolbar.compose")

            AppIconButton(systemImage: "arrowshape.turn.up.left") {
                if let detail = viewModel.selectedDetail {
                    viewModel.openComposer(mode: .reply, detail: detail)
                }
            }
            .disabled(viewModel.selectedDetail == nil)
            .help("回复")
            .accessibilityIdentifier("pigeon.toolbar.reply")

            AppIconButton(systemImage: "arrowshape.turn.up.right") {
                if let detail = viewModel.selectedDetail {
                    viewModel.openComposer(mode: .forward, detail: detail)
                }
            }
            .disabled(viewModel.selectedDetail == nil)
            .help("转发")
            .accessibilityIdentifier("pigeon.toolbar.forward")

            AppIconButton(
                systemImage: "arrow.clockwise",
                isActive: viewModel.isSyncing
            ) {
                Task { await viewModel.refresh() }
            }
            .help("刷新")
            .accessibilityIdentifier("pigeon.toolbar.refresh")
        }
    }
}
#endif
