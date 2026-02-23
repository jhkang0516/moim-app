import SwiftUI
import Foundation

@MainActor
final class MyMeetupsViewModel: ObservableObject {
    @Published var myMeetups: MyMeetupsResponse?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedTab: MyMeetupTab = .created

    enum MyMeetupTab: String, CaseIterable {
        case created = "내가 만든"
        case joined = "참여 중"
        case past = "과거"
    }

    private let api = APIClient.shared

    var currentMeetups: [MeetupSummaryResponse] {
        guard let myMeetups = myMeetups else { return [] }
        switch selectedTab {
        case .created: return myMeetups.createdMeetups
        case .joined:  return myMeetups.joinedMeetups
        case .past:    return myMeetups.pastMeetups
        }
    }

    func loadMyMeetups() {
        Task {
            isLoading = true
            errorMessage = nil
            do {
                myMeetups = try await api.get("/meetups/me")
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}
