import SwiftUI
import Foundation

@MainActor
final class SocialViewModel: ObservableObject {
    @Published var socialSummary: SocialSummaryResponse?
    @Published var searchResults: [UserSimpleResponse] = []
    @Published var searchKeyword: String = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedTab: SocialTab = .friends

    enum SocialTab: String, CaseIterable {
        case friends = "친구"
        case followers = "팔로워"
        case following = "팔로잉"
    }

    private let api = APIClient.shared

    var currentUsers: [UserSimpleResponse] {
        guard let summary = socialSummary else { return [] }
        switch selectedTab {
        case .friends:   return summary.friends
        case .followers: return summary.followers
        case .following: return summary.following
        }
    }

    func loadSocialSummary() {
        Task {
            isLoading = true
            errorMessage = nil
            do {
                socialSummary = try await api.get("/social/me")
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func searchUsers() {
        guard !searchKeyword.trimmingCharacters(in: .whitespaces).isEmpty else {
            searchResults = []
            return
        }
        Task {
            do {
                let query = [URLQueryItem(name: "keyword", value: searchKeyword)]
                searchResults = try await api.get("/social/users", queryItems: query)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    func follow(userId: Int64) {
        Task {
            do {
                let _: FollowActionResponse = try await api.post("/social/follows/\(userId)")
                loadSocialSummary()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    func unfollow(userId: Int64) {
        Task {
            do {
                let _: FollowActionResponse = try await api.delete("/social/follows/\(userId)")
                loadSocialSummary()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
