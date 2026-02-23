import Foundation

// MARK: - Auth Requests
struct KakaoLoginRequest: Codable {
    let accessToken: String
}

struct SmsCodeRequest: Codable {
    let phoneNumber: String
}

struct SmsCodeVerifyRequest: Codable {
    let verifyId: Int64
    let code: String
}

// MARK: - Auth Responses
struct AuthResponse: Codable {
    let accessToken: String
    let tokenType: String
    let expiresIn: Int
    let user: UserSummary

    struct UserSummary: Codable {
        let id: Int64
        let nickname: String
        let profileImageUrl: String?
        let isProfileSetup: Bool
        let age: Int?
        let location: String?
        let hobbies: String?
    }
}

struct SmsCodeRequestResponse: Codable {
    let requestId: Int64
    let expiresAt: String
    let debugCode: String?
}
