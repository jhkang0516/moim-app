import Foundation

// MARK: - Social
struct FollowActionResponse: Codable {
    let message: String
}

struct UserSimpleResponse: Codable, Identifiable {
    let userId: Int64
    let nickname: String
    var id: Int64 { userId }
}

struct SocialSummaryResponse: Codable {
    let followers: [UserSimpleResponse]
    let following: [UserSimpleResponse]
    let friends: [UserSimpleResponse]
}
