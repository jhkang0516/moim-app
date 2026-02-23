import SwiftUI
import Foundation

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var isLoggedIn = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var currentNickname: String = ""
    @Published var currentUserId: Int64 = 0
    @Published var isProfileSetup: Bool = false

    @Published var profileImageUrl: String?
    @Published var age: Int?
    @Published var location: String?
    @Published var hobbies: String?

    // SMS Flow
    @Published var smsStep: SMSStep = .enterPhone
    @Published var phoneNumber: String = ""
    @Published var smsCode: String = ""
    @Published var smsMessage: String = ""
    @Published var currentRequestId: Int64 = 0

    enum SMSStep {
        case enterPhone
        case enterCode
    }

    private let api = APIClient.shared
    private let keychain = KeychainManager.shared

    init() {
        // 자동 로그인 확인
        if let token = keychain.accessToken, !token.isEmpty {
            isLoggedIn = true
            currentNickname = keychain.nickname ?? ""
            currentUserId = keychain.userId ?? 0
        }
    }

    // MARK: - Profile Management
    func fetchProfile() {
        Task {
            do {
                let response: AuthResponse.UserSummary = try await api.get("/users/me/profile")
                handleProfileData(response)
            } catch {
                print("Failed to fetch profile: \(error)")
            }
        }
    }

    // MARK: - Kakao Login
    func loginWithKakao(kakaoAccessToken: String) {
        Task {
            isLoading = true
            errorMessage = nil
            do {
                let request = KakaoLoginRequest(accessToken: kakaoAccessToken)
                let response: AuthResponse = try await api.post("/auth/kakao", body: request, authenticated: false)
                handleAuthResponse(response)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    // MARK: - SMS Login
    func requestSmsCode() {
        Task {
            isLoading = true
            errorMessage = nil
            do {
                let request = SmsCodeRequest(phoneNumber: phoneNumber)
                let response: SmsCodeRequestResponse = try await api.post("/auth/sms/request", body: request, authenticated: false)
                currentRequestId = response.requestId
                if let devCode = response.debugCode {
                    smsMessage = "인증번호: \(devCode)"
                } else {
                    smsMessage = "인증번호가 발송되었습니다."
                }
                smsStep = .enterCode
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func verifySmsCode() {
        Task {
            isLoading = true
            errorMessage = nil
            do {
                let request = SmsCodeVerifyRequest(verifyId: currentRequestId, code: smsCode)
                let response: AuthResponse = try await api.post("/auth/sms/verify", body: request, authenticated: false)
                handleAuthResponse(response)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    // MARK: - Logout
    func logout() {
        keychain.clearAll()
        isLoggedIn = false
        currentNickname = ""
        currentUserId = 0
        profileImageUrl = nil
        age = nil
        location = nil
        hobbies = nil
        phoneNumber = ""
        smsCode = ""
        smsMessage = ""
        currentRequestId = 0
        smsStep = .enterPhone
    }

    // MARK: - Private
    private func handleAuthResponse(_ response: AuthResponse) {
        keychain.accessToken = response.accessToken
        keychain.userId = response.user.id
        keychain.nickname = response.user.nickname
        currentUserId = response.user.id
        handleProfileData(response.user)
        withAnimation(.spring(response: 0.5)) {
            isLoggedIn = true
        }
    }

    private func handleProfileData(_ user: AuthResponse.UserSummary) {
        currentNickname = user.nickname
        isProfileSetup = user.isProfileSetup
        profileImageUrl = user.profileImageUrl
        age = user.age
        location = user.location
        hobbies = user.hobbies
    }
}
