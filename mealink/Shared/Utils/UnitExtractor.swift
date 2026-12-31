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
        if label.contains("大さじ") { return "大さじ" }
        if label.contains("小さじ") { return "小さじ" }
        if label.contains("かけ") { return "かけ" }
        if label.contains("切れ") { return "切れ" }
        if label.contains("kg") { return "kg" }
        if label.contains("ml") { return "ml" }
        if label.contains("本") { return "本" }
        if label.contains("個") { return "個" }
        if label.contains("玉") { return "玉" }
        if label.contains("枚") { return "枚" }
        if label.contains("g") { return "g" }
        if label.contains("丁") { return "丁" }
        if label.contains("束") { return "束" }
        if label.contains("缶") { return "缶" }
        if label.contains("尾") { return "尾" }
        if label.contains("株") { return "株" }
        if label.contains("袋") { return "袋" }
        if label.contains("合") { return "合" }
        if label.contains("斤") { return "斤" }
        if label.contains("節") { return "節" }
        if label.contains("房") { return "房" }
        if label.contains("腹") { return "腹" }
        if label.contains("L") { return "L" }
        return ""
    }

    /// サポートされているすべての単位
    static let supportedUnits = [
        "パック", "kg", "ml", "本", "個", "玉", "枚", "g", "L",
        "丁", "束", "缶", "かけ", "切れ", "尾", "株", "袋", "合", "斤", "節", "房", "腹",
        "大さじ", "小さじ"
    ]
}

/// 単位の選択肢。画面ごとに書かず、ここを使う。
/// 食材マスタの単位と同じ表記にすること（「切れ」を「切」と書くと換算できず、調理しても在庫から引かれない）
enum UnitOptions {
    static let inventory = [
        "個", "本", "袋", "パック", "束", "玉", "枚", "切れ", "丁", "缶",
        "g", "kg", "ml", "合", "株", "かけ", "尾", "腹", "節"
    ]
}
