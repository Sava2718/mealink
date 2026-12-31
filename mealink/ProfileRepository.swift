import Foundation

struct UserProfile: Codable, Identifiable, Equatable {
    let id: UUID
    let createdAt: String?
    let updatedAt: String?
    let onboardedAt: String?
    let onboardingVersion: String?

    enum CodingKeys: String, CodingKey {
        case id
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case onboardedAt = "onboarded_at"
        case onboardingVersion = "onboarding_version"
    }
}

protocol ProfileRepositoryProtocol {
    func fetchProfile(userId: UUID) async throws -> UserProfile?
    func ensureProfile(userId: UUID) async throws -> UserProfile
    func markOnboarded(userId: UUID, version: String) async throws -> UserProfile
}

#if canImport(Supabase)
import Supabase

final class ProfileRepository: ProfileRepositoryProtocol {
    private let client: SupabaseClient

    init?(client: SupabaseClient? = SupabaseClients.shared.client) {
        guard let client else { return nil }
        self.client = client
    }

    func fetchProfile(userId: UUID) async throws -> UserProfile? {
        let response = try await client
            .from("profiles")
            .select("id,created_at,updated_at,onboarded_at,onboarding_version")
            .eq("id", value: userId.uuidString)
            .limit(1)
            .execute()

        let rows: [UserProfile] = try JSONDecoderUtil.decode([UserProfile].self, from: response.data)
        return rows.first
    }

    func ensureProfile(userId: UUID) async throws -> UserProfile {
        if let profile = try await fetchProfile(userId: userId) {
            return profile
        }

        do {
            let payload = ProfileInsertPayload(id: userId)
            let response = try await client
                .from("profiles")
                .insert(payload, returning: .representation)
                .single()
                .execute()

            return try JSONDecoderUtil.decode(UserProfile.self, from: response.data)
        } catch {
            // 別の処理が先に作っていた場合（重複エラー）は、できているものを使う
            if let profile = try await fetchProfile(userId: userId) {
                return profile
            }
            throw error
        }
    }

    func markOnboarded(userId: UUID, version: String) async throws -> UserProfile {
        let now = ISO8601DateFormatter().string(from: Date())
        let payload = ProfileOnboardedPayload(
            updated_at: now,
            onboarded_at: now,
            onboarding_version: version
        )

        let response = try await client
            .from("profiles")
            .update(payload, returning: .representation)
            .eq("id", value: userId.uuidString)
            .single()
            .execute()

        return try JSONDecoderUtil.decode(UserProfile.self, from: response.data)
    }
}

private struct ProfileInsertPayload: Encodable {
    let id: UUID
}

private struct ProfileOnboardedPayload: Encodable {
    let updated_at: String
    let onboarded_at: String
    let onboarding_version: String
}
#endif
