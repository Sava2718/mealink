import Foundation

/// アプリ全体で統一されたログ出力ユーティリティ
struct Logger {

    enum Level: String {
        case debug = "🔍"
        case info = "ℹ️"
        case success = "✅"
        case warning = "⚠️"
        case error = "❌"
    }

    /// ログを出力
    /// - Parameters:
    ///   - level: ログレベル
    ///   - module: モジュール名（例: "HomeView", "DataProvider"）
    ///   - message: ログメッセージ
    ///   - file: 呼び出し元ファイル名（自動取得）
    ///   - line: 呼び出し元行番号（自動取得）
    static func log(
        _ level: Level,
        module: String,
        _ message: String,
        file: String = #file,
        line: Int = #line
    ) {
        let fileName = (file as NSString).lastPathComponent
        let timestamp = DateFormatter.localizedString(
            from: Date(),
            dateStyle: .none,
            timeStyle: .medium
        )

        print("\(level.rawValue) [\(module)] \(message) (\(fileName):\(line) @ \(timestamp))")
    }

    /// デバッグログ
    static func debug(module: String, _ message: String, file: String = #file, line: Int = #line) {
        log(.debug, module: module, message, file: file, line: line)
    }

    /// 情報ログ
    static func info(module: String, _ message: String, file: String = #file, line: Int = #line) {
        log(.info, module: module, message, file: file, line: line)
    }

    /// 成功ログ
    static func success(module: String, _ message: String, file: String = #file, line: Int = #line) {
        log(.success, module: module, message, file: file, line: line)
    }

    /// 警告ログ
    static func warning(module: String, _ message: String, file: String = #file, line: Int = #line) {
        log(.warning, module: module, message, file: file, line: line)
    }

    /// エラーログ
    static func error(module: String, _ message: String, file: String = #file, line: Int = #line) {
        log(.error, module: module, message, file: file, line: line)
    }
}
