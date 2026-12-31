import Foundation

/// 食材の単位。値はすべて食材マスタ（ingredients）のものを使う。
/// - unit: レシピと在庫の単位（卵=個）
/// - subUnit: 買う時の単位（卵=パック）。空なら unit のまま買う（キャベツ=玉）
/// - subUnitAmount: 買う単位1つが unit いくつ分か（卵1パック=10個）
struct IngredientUnits: Equatable {
    var unit: String?
    var subUnit: String?
    var subUnitAmount: Double?

    /// 買い物リストに入れる単位
    var purchaseUnit: String {
        if let subUnit, !subUnit.isEmpty, let subUnitAmount, subUnitAmount > 1 { return subUnit }
        return unit ?? ""
    }

    /// 買った量を、在庫に入れる量と単位に直す（卵1パック → 10個）。
    /// 在庫をレシピと同じ単位でそろえないと、「1パック」と「3個」を足した合計が合わなくなる
    func stockAmount(quantity: Double, unit boughtUnit: String) -> (quantity: Double, unit: String) {
        guard let unit, !unit.isEmpty, let subUnitAmount, subUnitAmount > 1, boughtUnit == subUnit else {
            return (quantity, boughtUnit)
        }
        return ((quantity * subUnitAmount * 100).rounded() / 100, unit)
    }
}

/// `ingredients.storage_type`（英語）を、在庫の保存場所の表示値に直す
enum StorageLocation {
    static func label(storageType: String?) -> String {
        switch storageType {
        case "freezer": return "冷凍"
        case "pantry": return "常温"
        default: return "冷蔵"
        }
    }
}
