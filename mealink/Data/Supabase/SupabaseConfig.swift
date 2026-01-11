import Foundation

/// Supabase の設定を管理する構造体
/// Config.xcconfig から環境変数を読み込む
struct SupabaseConfig {

    /// Supabase の URL
    static let url: String = {
        guard let url = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String,
              !url.isEmpty,
              url != "YOUR_SUPABASE_URL" else {
            fatalError("""
                SUPABASE_URL not configured properly.

                Please follow these steps:
                1. Copy Config-Template.xcconfig to Config.xcconfig
                2. Replace YOUR_SUPABASE_URL with your actual Supabase URL
                3. Make sure Config.xcconfig is added to your Xcode project
                """)
        }
        return url
    }()

    /// Supabase の Anon Key
    static let anonKey: String = {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String,
              !key.isEmpty,
              key != "YOUR_ANON_KEY" else {
            fatalError("""
                SUPABASE_ANON_KEY not configured properly.

                Please follow these steps:
                1. Copy Config-Template.xcconfig to Config.xcconfig
                2. Replace YOUR_ANON_KEY with your actual Supabase Anon Key
                3. Make sure Config.xcconfig is added to your Xcode project
                """)
        }
        return key
    }()
}
