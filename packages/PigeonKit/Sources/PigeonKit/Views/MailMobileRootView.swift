import SwiftUI
import LumiUI
import MailKit

/// iOS 工作区：文件夹 → 邮件列表 → 阅读，三级导航。
public struct MailMobileRootView: View {
    @LumiTheme private var theme: any LumiUITheme

    @StateObject private var viewModel: MailWorkspaceViewModel
    @State private var path: [MobileRoute] = []
    @State private var isSettingsPresented = false

    private let environment: MailEnvironment

    public init(environment: MailEnvironment) {
        self.environment = environment
        self._viewModel = StateObject(
            wrappedValue: MailWorkspaceViewModel(
                sessionManager: environment.sessionManager,
                cache: environment.cacheService,
                accountStore: environment.accountStore,
                dataDirectory: environment.dataDirectory
            )
        )
    }

    public var body: some View {
        NavigationStack(path: $path) {
            folderScreen
                .navigationTitle("Pigeon")
                .navigationDestination(for: MobileRoute.self) { route in
                    switch route {
                    case .folder(let path):
                        messageListScreen(folderPath: path)
                    case .message(let uid):
                        readerScreen(uid: uid)
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .automatic) {
                        Button {
                            viewModel.openComposer(mode: .new)
                        } label: {
                            Image(systemName: "square.and.pencil")
                        }
                        .accessibilityLabel("写邮件")
                        .accessibilityIdentifier("pigeon.navigation-bar.compose")
                    }
                    ToolbarItem(placement: .automatic) {
                        Button {
                            isSettingsPresented = true
                        } label: {
                            Image(systemName: "gearshape")
                        }
                        .accessibilityLabel("设置")
                        .accessibilityIdentifier("pigeon.navigation-bar.settings")
                    }
                }
        }
        .task {
            await viewModel.load()
        }
        .sheet(isPresented: $isSettingsPresented, onDismiss: {
            Task { await viewModel.load() }
        }) {
            settingsSheet
        }
        .sheet(isPresented: $viewModel.isComposerPresented, onDismiss: {
            viewModel.dismissComposer()
        }) {
            MailComposeView(
                viewModel: viewModel.makeComposeViewModel(),
                onClose: { viewModel.dismissComposer() }
            )
        }
    }

    // MARK: - 文件夹页

    @ViewBuilder
    private var folderScreen: some View {
        if viewModel.accounts.isEmpty {
            VStack(spacing: 14) {
                Image(systemName: "envelope.badge")
                    .font(.system(size: 44))
                    .foregroundColor(theme.textTertiary)
                Text(pluginLocalization.string("No Mail Accounts"))
                    .font(.appBody)
                    .foregroundColor(theme.textPrimary)
                Text(pluginLocalization.string("Add an IMAP/SMTP account to get started."))
                    .font(.appCaption)
                    .foregroundColor(theme.textSecondary)
                AppButton("添加账户", style: .primary, size: .small) {
                    isSettingsPresented = true
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    MailFolderSidebarView(
                        accounts: viewModel.accounts,
                        folders: viewModel.folders,
                        selectedAccountID: viewModel.selectedAccountID,
                        selectedFolderPath: nil,
                        unreadCountProvider: { await viewModel.unreadCount(folder: $0.path) },
                        onSelectAccount: { id in
                            path = []
                            Task { await viewModel.selectAccount(id: id) }
                        },
                        onSelectFolder: { folder in
                            Task {
                                await viewModel.selectFolder(folder)
                                path.append(.folder(folder.path))
                            }
                        }
                    )
                }
                .padding(.top, 4)
            }
        }
    }

    // MARK: - 列表页

    private func messageListScreen(folderPath: String) -> some View {
        let folder = viewModel.folders.first(where: { $0.path == folderPath })
        return MailListView(
            messages: viewModel.messages,
            selectedMessage: viewModel.selectedMessage,
            isSyncing: viewModel.isSyncing,
            searchQuery: .constant(""),
            onSelect: { message in
                Task {
                    await viewModel.selectMessage(message)
                    path.append(.message(message.uid))
                }
            },
            onRefresh: {
                Task { await viewModel.refresh() }
            },
            onLoadMore: {
                Task { await viewModel.loadMore() }
            }
        )
        .navigationTitle(folder?.name ?? folderPath)
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button {
                    viewModel.openComposer(mode: .new)
                } label: {
                    Image(systemName: "square.and.pencil")
                }
            }
        }
    }

    // MARK: - 阅读页

    @ViewBuilder
    private func readerScreen(uid: UInt64) -> some View {
        if let detail = viewModel.selectedDetail, detail.summary.uid == uid {
            MailReaderView(detail: detail)
        } else {
            VStack(spacing: 8) {
                ProgressView()
                    .controlSize(.small)
                Text(pluginLocalization.string("Loading message body…"))
                    .font(.appCaption)
                    .foregroundColor(theme.textSecondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    // MARK: - 设置

    private var settingsSheet: some View {
        NavigationStack {
            ScrollView {
                MailSettingsView(
                    sessionManager: environment.sessionManager,
                    accountStore: environment.accountStore,
                    cacheService: environment.cacheService
                )
                .padding(.horizontal, 16)
            }
            .navigationTitle("设置")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { isSettingsPresented = false }
                }
            }
        }
    }
}

/// 移动端导航路由。
enum MobileRoute: Hashable {
    case folder(String)
    case message(UInt64)
}
