import Foundation

/// JSON デコードのユーティリティ
/// Supabase のレスポンスデータをデコードする共通処理を提供
struct JSONDecoderUtil {

    /// Data を指定された型にデコード
    /// - Parameters:
    ///   - type: デコード先の型
    ///   - data: デコード元のData（nilの場合はエラー）
    /// - Returns: デコードされたオブジェクト
    /// - Throws: DecodingError
    static func decode<T: Decodable>(_ type: T.Type, from data: Data?) throws -> T {
        guard let data = data else {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: [],
                    debugDescription: "Response data is nil"
                )
            )
        }

        let decoder = JSONDecoder()
        return try decoder.decode(type, from: data)
    }

    /// Data を指定された型にデコード（Optional版）
    /// データが空の場合は nil を返す
    /// - Parameters:
    ///   - type: デコード先の型
    ///   - data: デコード元のData
    /// - Returns: デコードされたオブジェクト、またはnil
    /// - Throws: DecodingError
    static func decodeOptional<T: Decodable>(_ type: T.Type, from data: Data?) throws -> T? {
        guard let data = data, !data.isEmpty else {
            return nil
        }

        let decoder = JSONDecoder()
        return try decoder.decode(type, from: data)
    }

    /// デバッグ用: Data を JSON 文字列として出力
    /// - Parameter data: 出力するData
    /// - Returns: JSON文字列（変換失敗時はnil）
    static func debugString(from data: Data?) -> String? {
        guard let data = data else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
