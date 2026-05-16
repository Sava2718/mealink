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

    /// 数量ラベルから数値部分を取り出す
    /// 例: "3.0個" → 3.0, "0.5玉" → 0.5, "半玉" → 0.5
    static func parseQuantity(from label: String) -> Double? {
        if label.contains("半") {
            return 0.5
        }

        let normalized = label
            .replacingOccurrences(of: "．", with: ".")
            .replacingOccurrences(of: "，", with: ",")

        let pattern = #"[0-9]+(?:[.,][0-9]+)?"#
        guard let range = normalized.range(of: pattern, options: .regularExpression) else {
            return nil
        }

        let numberString = normalized[range].replacingOccurrences(of: ",", with: ".")
        return Double(numberString)
    }
}
