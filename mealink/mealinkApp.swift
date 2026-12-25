//
//  mealinkApp.swift
//  mealink
//
//  Created by Tya NaWa on 2025/12/11.
//

import SwiftUI
#if canImport(Supabase)
import Supabase
#endif

@main
struct mealinkApp: App {
    init() {
        URLCache.shared = URLCache(
            memoryCapacity: 50 * 1024 * 1024,
            diskCapacity: 200 * 1024 * 1024,
            diskPath: "image_cache"
        )
    }

    var body: some Scene {
        WindowGroup {
            SessionGateView()
                // 色トークンがライト前提のため、認証画面含めライト固定（ダーク対応時に見直す）
                .preferredColorScheme(.light)
                .onOpenURL { url in
#if canImport(Supabase)
                    print("[Auth] onOpenURL:", url.absoluteString)
                    let isRecovery = url.absoluteString.contains("type=recovery")
                    Task {
                        do {
                            if let client = SupabaseClients.shared.client {
                                try await client.auth.handle(url)
                                let uid = client.auth.currentSession?.user.id
                                print("[Auth] session user id:", uid?.uuidString ?? "nil")
                                if isRecovery {
                                    NotificationCenter.default.post(name: .authPasswordRecovery, object: nil)
                                } else {
                                    NotificationCenter.default.post(name: .authStateDidChange, object: nil)
                                }
                            } else {
                                print("[Auth] Supabase client not available")
                            }
                        } catch {
                            print("[Auth] handle URL error:", error.localizedDescription)
                        }
                    }
#endif
                }

        }
    }
}
