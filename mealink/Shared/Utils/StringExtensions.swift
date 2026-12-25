import Foundation

/// String の拡張ユーティリティ
extension String {

    // MARK: - Kana Conversion

    /// ひらがな → カタカナに変換（検索用）
    func toKatakana() -> String {
        let mutable = NSMutableString(string: self) as CFMutableString
        CFStringTransform(mutable, nil, kCFStringTransformHiraganaKatakana, false)
        return mutable as String
    }

    /// カタカナ → ひらがなに変換
    func toHiragana() -> String {
        let mutable = NSMutableString(string: self) as CFMutableString
        CFStringTransform(mutable, nil, kCFStringTransformHiraganaKatakana, true)
        return mutable as String
    }

    /// 検索用に大小・全半角・空白をならす
    func searchNormalized() -> String {
        folding(options: [.caseInsensitive, .widthInsensitive, .diacriticInsensitive], locale: Locale(identifier: "ja_JP"))
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "　", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 「ハンバーグ」と「はんばーぐ」などの長音表記揺れを吸収する
    func removingLongVowels() -> String {
        replacingOccurrences(of: "ー", with: "")
            .replacingOccurrences(of: "ｰ", with: "")
    }

    /// 食材名の表記揺れを吸収した一致判定用キー
    /// 大小・全半角・空白・かな種別・長音・濁点/半濁点をならす
    func ingredientMatchKey() -> String {
        let voiced = Array("がぎぐげござじずぜぞだぢづでどばびぶべぼぱぴぷぺぽゔ")
        let unvoiced = Array("かきくけこさしすせそたちつてとはひふへほはひふへほう")
        let devoiced = String(searchNormalized().toHiragana().removingLongVowels().map { ch in
            if let i = voiced.firstIndex(of: ch) { return unvoiced[i] }
            return ch
        })
        return devoiced
    }

    // MARK: - Cuisine Normalization

    /// 文字列の正規化(空白トリム)
    /// 空の場合は "未分類" を返す
    func normalizedCuisine() -> String {
        let trimmed = self.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "未分類" : trimmed
    }

    /// Optional String の正規化
    /// nil または空の場合は "未分類" を返す
    static func normalizedCuisine(_ value: String?) -> String {
        guard let value = value else { return "未分類" }
        return value.normalizedCuisine()
    }

    /// DB の category 値（英語）を UI チップラベル（日本語）に変換する
    static func categoryLabel(_ value: String?) -> String {
        switch value?.lowercased() {
        case "main":   return "主菜"
        case "side":   return "副菜"
        case "soup":   return "汁物"
        case "rice":   return "ごはん"
        case "noodle": return "麺類"
        default:       return "その他"
        }
    }

    // MARK: - Ingredient Emoji Mapping

    /// Returns an appropriate emoji for ingredient name
    var ingredientEmoji: String {
        let lowercased = self.lowercased()

        // 肉類 (Meat)
        if lowercased.contains("鶏") || lowercased.contains("チキン") {
            return "🍗"
        }
        if lowercased.contains("豚") || lowercased.contains("ポーク") {
            return "🥩"
        }
        if lowercased.contains("牛") || lowercased.contains("ビーフ") {
            return "🥩"
        }
        if lowercased.contains("ひき肉") || lowercased.contains("挽肉") {
            return "🍖"
        }
        if lowercased.contains("ベーコン") {
            return "🥓"
        }
        if lowercased.contains("ソーセージ") || lowercased.contains("ウインナー") {
            return "🌭"
        }

        // 魚介類 (Seafood)
        if lowercased.contains("魚") || lowercased.contains("さば") || lowercased.contains("鮭") ||
           lowercased.contains("サーモン") || lowercased.contains("たら") {
            return "🐟"
        }
        if lowercased.contains("エビ") || lowercased.contains("海老") || lowercased.contains("えび") {
            return "🦐"
        }
        if lowercased.contains("イカ") || lowercased.contains("いか") {
            return "🦑"
        }
        if lowercased.contains("貝") {
            return "🦪"
        }

        // 野菜 (Vegetables)
        if lowercased.contains("玉ねぎ") || lowercased.contains("玉ネギ") || lowercased.contains("たまねぎ") {
            return "🧅"
        }
        if lowercased.contains("にんじん") || lowercased.contains("人参") || lowercased.contains("ニンジン") {
            return "🥕"
        }
        if lowercased.contains("じゃがいも") || lowercased.contains("ジャガイモ") {
            return "🥔"
        }
        if lowercased.contains("トマト") || lowercased.contains("とまと") {
            return "🍅"
        }
        if lowercased.contains("きゅうり") || lowercased.contains("キュウリ") {
            return "🥒"
        }
        if lowercased.contains("なす") || lowercased.contains("ナス") || lowercased.contains("茄子") {
            return "🍆"
        }
        if lowercased.contains("ピーマン") || lowercased.contains("パプリカ") {
            return "🫑"
        }
        if lowercased.contains("キャベツ") || lowercased.contains("きゃべつ") {
            return "🥬"
        }
        if lowercased.contains("レタス") || lowercased.contains("れたす") {
            return "🥬"
        }
        if lowercased.contains("ブロッコリー") {
            return "🥦"
        }
        if lowercased.contains("ねぎ") || lowercased.contains("ネギ") || lowercased.contains("葱") {
            return "🧄"
        }
        if lowercased.contains("にんにく") || lowercased.contains("ニンニク") {
            return "🧄"
        }
        if lowercased.contains("しょうが") || lowercased.contains("生姜") || lowercased.contains("ショウガ") {
            return "🫚"
        }
        if lowercased.contains("大根") || lowercased.contains("だいこん") {
            return "🥕"
        }
        if lowercased.contains("ほうれん草") || lowercased.contains("ホウレン草") {
            return "🥬"
        }
        if lowercased.contains("もやし") || lowercased.contains("モヤシ") {
            return "🌱"
        }
        if lowercased.contains("きのこ") || lowercased.contains("しいたけ") || lowercased.contains("まいたけ") ||
           lowercased.contains("えのき") || lowercased.contains("しめじ") {
            return "🍄"
        }

        // 果物 (Fruits)
        if lowercased.contains("りんご") || lowercased.contains("リンゴ") {
            return "🍎"
        }
        if lowercased.contains("バナナ") || lowercased.contains("ばなな") {
            return "🍌"
        }
        if lowercased.contains("レモン") || lowercased.contains("れもん") {
            return "🍋"
        }

        // 卵・乳製品 (Eggs & Dairy)
        if lowercased.contains("卵") || lowercased.contains("たまご") {
            return "🥚"
        }
        if lowercased.contains("牛乳") || lowercased.contains("ミルク") {
            return "🥛"
        }
        if lowercased.contains("チーズ") || lowercased.contains("ちーず") {
            return "🧀"
        }
        if lowercased.contains("バター") || lowercased.contains("ばたー") {
            return "🧈"
        }
        if lowercased.contains("ヨーグルト") {
            return "🥛"
        }

        // 穀物・麺類 (Grains & Noodles)
        if lowercased.contains("米") || lowercased.contains("ご飯") || lowercased.contains("ごはん") {
            return "🍚"
        }
        if lowercased.contains("パン") || lowercased.contains("ぱん") {
            return "🍞"
        }
        if lowercased.contains("パスタ") || lowercased.contains("スパゲティ") {
            return "🍝"
        }
        if lowercased.contains("うどん") || lowercased.contains("そば") || lowercased.contains("ラーメン") {
            return "🍜"
        }

        // 調味料 (Seasonings)
        if lowercased.contains("醤油") || lowercased.contains("しょうゆ") {
            return "🧂"
        }
        if lowercased.contains("塩") || lowercased.contains("しお") {
            return "🧂"
        }
        if lowercased.contains("砂糖") || lowercased.contains("さとう") {
            return "🧂"
        }
        if lowercased.contains("油") || lowercased.contains("オイル") {
            return "🫗"
        }
        if lowercased.contains("酢") || lowercased.contains("す") {
            return "🧂"
        }
        if lowercased.contains("味噌") || lowercased.contains("みそ") {
            return "🥫"
        }
        if lowercased.contains("みりん") {
            return "🫗"
        }
        if lowercased.contains("酒") || lowercased.contains("ワイン") {
            return "🍶"
        }
        if lowercased.contains("こしょう") || lowercased.contains("胡椒") || lowercased.contains("コショウ") {
            return "🧂"
        }

        // その他 (Others)
        if lowercased.contains("豆腐") || lowercased.contains("とうふ") {
            return "🥡"
        }
        if lowercased.contains("納豆") || lowercased.contains("なっとう") {
            return "🥡"
        }

        // Default
        return "🥫"
    }
}
