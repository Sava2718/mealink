import Foundation

/// 文字列から単位を抽出するユーティリティ
struct UnitExtractor {

    /// 数量ラベルから単位を抽出
    /// 例: "2.5kg" → "kg", "3個" → "個"
    /// - Parameter label: 数量を含む文字列
    /// - Returns: 抽出された単位（見つからない場合は空文字列）
    static func extract(from label: String) -> String {
        // 優先順位順にチェック（長い単位を先に）
        if label.contains("パック") { return "パック" }
        if label.contains("kg") { return "kg" }
        if label.contains("ml") { return "ml" }
        if label.contains("本") { return "本" }
        if label.contains("個") { return "個" }
        if label.contains("玉") { return "玉" }
        if label.contains("枚") { return "枚" }
        if label.contains("g") { return "g" }
        if label.contains("L") { return "L" }
        return ""
    }

    /// サポートされているすべての単位
    static let supportedUnits = [
        "パック", "kg", "ml", "本", "個", "玉", "枚", "g", "L"
    ]
}
