import Foundation

// MARK: - Enums
enum ActivityCategory: String, Codable, CaseIterable, Identifiable {
    case FOOD_CAFE
    case WALKING
    case EXERCISE
    case BOARD_GAMES
    case RANDOM_PLAY
    case STUDYING
    case OTHER

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .FOOD_CAFE:    return "먹기/카페"
        case .WALKING:      return "산책"
        case .EXERCISE:     return "운동"
        case .BOARD_GAMES:  return "보드게임"
        case .RANDOM_PLAY:  return "즉흥놀이"
        case .STUDYING:     return "스터디"
        case .OTHER:        return "기타"
        }
    }

    var emoji: String {
        switch self {
        case .FOOD_CAFE:    return "🍟"
        case .WALKING:      return "🚶"
        case .EXERCISE:     return "🏋️"
        case .BOARD_GAMES:  return "🎲"
        case .RANDOM_PLAY:  return "🎭"
        case .STUDYING:     return "📚"
        case .OTHER:        return "✨"
        }
    }
}

enum MeetupStatus: String, Codable {
    case OPEN
    case FULL
    case CLOSED

    var displayName: String {
        switch self {
        case .OPEN:     return "모집중"
        case .FULL:     return "마감"
        case .CLOSED:   return "종료"
        }
    }
}

enum HomeTimeFilter: String, CaseIterable {
    case NOW
    case TODAY
    case ALL

    var displayName: String {
        switch self {
        case .NOW:   return "지금"
        case .TODAY: return "오늘"
        case .ALL:   return "전체"
        }
    }
}

// MARK: - Meetup Summary
struct MeetupSummaryResponse: Codable, Identifiable {
    let meetupId: Int64
    let title: String
    let activityCategory: ActivityCategory
    let locationName: String
    let startAt: Date
    let participantCount: Int
    let remainingSlots: Int?
    let status: MeetupStatus
    let hostNickname: String

    var id: Int64 { meetupId }
}

// MARK: - Meetup Detail
struct MeetupDetailResponse: Codable {
    let meetupId: Int64
    let title: String
    let activityCategory: ActivityCategory
    let locationName: String
    let latitude: Double?
    let longitude: Double?
    let startAt: Date
    let maxParticipants: Int?
    let description: String?
    let status: MeetupStatus
    let host: HostSummary
    let participants: [ParticipantSummary]
    let participantCount: Int
    let remainingSlots: Int?
    let joinedByMe: Bool
    let meetupRating: RatingSummary?

    struct HostSummary: Codable {
        let userId: Int64
        let nickname: String
    }

    struct ParticipantSummary: Codable, Identifiable {
        let userId: Int64
        let nickname: String
        var id: Int64 { userId }
    }
}

// MARK: - Create Meetup
struct CreateMeetupRequest: Codable {
    let title: String
    let activityCategory: ActivityCategory
    let locationName: String
    let latitude: Double?
    let longitude: Double?
    let startAt: Date
    let maxParticipants: Int?
    let description: String?
}

// MARK: - Meetup Action
struct MeetupActionResponse: Codable {
    let meetupId: Int64
    let action: String
    let message: String
}

// MARK: - My Meetups
struct MyMeetupsResponse: Codable {
    let createdMeetups: [MeetupSummaryResponse]
    let joinedMeetups: [MeetupSummaryResponse]
    let pastMeetups: [MeetupSummaryResponse]
}

// MARK: - Rating Summary
struct RatingSummary: Codable {
    let averageRating: Double
    let reviewCount: Int
}
