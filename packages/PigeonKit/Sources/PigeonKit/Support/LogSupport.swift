import Foundation

/// 日志前缀占位：沿用 Lumi 插件时期的 `SuperLog` 调用形态，
/// 独立应用版本不再依赖日志框架，前缀保持为空即可。
protocol SuperLog {}

extension SuperLog {
    nonisolated static var t: String { "" }
}
