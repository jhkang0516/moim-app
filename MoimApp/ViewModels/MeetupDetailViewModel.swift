import SwiftUI
import Foundation

@MainActor
final class MeetupDetailViewModel: ObservableObject {
    @Published var meetup: MeetupDetailResponse?
    @Published var isLoading = false
    @Published var isJoining = false
    @Published var errorMessage: String?
    @Published var actionMessage: String?

    private let api = APIClient.shared

    func loadMeetup(meetupId: Int64) {
        Task {
            isLoading = true
            errorMessage = nil
            do {
                meetup = try await api.get("/meetups/\(meetupId)")
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func joinMeetup(meetupId: Int64) {
        Task {
            isJoining = true
            actionMessage = nil
            errorMessage = nil
            do {
                let response: MeetupActionResponse = try await api.post("/meetups/\(meetupId)/join")
                actionMessage = response.message
                // Reload to get updated state
                loadMeetup(meetupId: meetupId)
            } catch {
                errorMessage = error.localizedDescription
            }
            isJoining = false
        }
    }

    func leaveMeetup(meetupId: Int64) {
        Task {
            isJoining = true
            actionMessage = nil
            errorMessage = nil
            do {
                let response: MeetupActionResponse = try await api.delete("/meetups/\(meetupId)/join")
                actionMessage = response.message
                loadMeetup(meetupId: meetupId)
            } catch {
                errorMessage = error.localizedDescription
            }
            isJoining = false
        }
    }
}
