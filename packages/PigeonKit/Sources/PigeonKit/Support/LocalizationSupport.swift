import Foundation

/// 应用级本地化入口。
///
/// v0.1 尚未接入字符串表，直接返回 key（中文界面文案内联在各视图里）。
public let pluginLocalization = PigeonLocalization()

public struct PigeonLocalization: Sendable {
    public init() {}

    public func string(_ key: String) -> String { key }
}
