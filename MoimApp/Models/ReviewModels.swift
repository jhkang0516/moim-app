import Foundation

// MARK: - Review
struct ReviewWriteRequest: Codable {
    let rating: Int
    let comment: String?
}

struct UserReviewWriteRequest: Codable {
    let meetupId: Int64
    let rating: Int
    let comment: String?
}

struct ReviewItemResponse: Codable, Identifiable {
    let reviewId: Int64
    let reviewerNickname: String
    let rating: Int
    let comment: String?
    let createdAt: Date

    var id: Int64 { reviewId }
}

struct ReviewListResponse: Codable {
    let averageRating: Double
    let reviewCount: Int
    let reviews: [ReviewItemResponse]
}
