import Foundation

/// 数量のフォーマットユーティリティ
struct QuantityFormatter {

    /// 数量を適切な形式で文字列に変換
    /// 整数の場合は小数点なし、小数の場合は小数点1桁まで表示
    /// 例: 2.0 → "2", 2.5 → "2.5"
    /// - Parameter quantity: 数量
    /// - Returns: フォーマットされた文字列
    static func format(_ quantity: Double) -> String {
        if quantity.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(quantity))
        } else {
            return String(format: "%.1f", quantity)
        }
    }

    /// 数量と単位を組み合わせた文字列を生成
    /// 例: (2.5, "kg") → "2.5kg"
    /// - Parameters:
    ///   - quantity: 数量
    ///   - unit: 単位
    /// - Returns: フォーマットされた文字列
    static func formatWithUnit(_ quantity: Double, unit: String) -> String {
        return format(quantity) + unit
    }
}
