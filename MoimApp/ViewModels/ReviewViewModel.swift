import SwiftUI
import Foundation

@MainActor
final class ReviewViewModel: ObservableObject {
    @Published var reviews: ReviewListResponse?
    @Published var rating: Int = 5
    @Published var comment: String = ""
    @Published var isLoading = false
    @Published var isSubmitting = false
    @Published var errorMessage: String?
    @Published var submitSuccess = false

    private let api = APIClient.shared

    // MARK: - Meetup Reviews
    func loadMeetupReviews(meetupId: Int64) {
        Task {
            isLoading = true
            errorMessage = nil
            do {
                reviews = try await api.get("/meetups/\(meetupId)/reviews")
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func writeMeetupReview(meetupId: Int64) {
        Task {
            isSubmitting = true
            errorMessage = nil
            do {
                let request = ReviewWriteRequest(rating: rating, comment: comment.isEmpty ? nil : comment)
                let _: ReviewItemResponse = try await api.post("/meetups/\(meetupId)/reviews", body: request)
                submitSuccess = true
                loadMeetupReviews(meetupId: meetupId)
                resetForm()
            } catch {
                errorMessage = error.localizedDescription
            }
            isSubmitting = false
        }
    }

    // MARK: - User Reviews
    func loadUserReviews(userId: Int64) {
        Task {
            isLoading = true
            errorMessage = nil
            do {
                reviews = try await api.get("/users/\(userId)/reviews")
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func writeUserReview(userId: Int64, meetupId: Int64) {
        Task {
            isSubmitting = true
            errorMessage = nil
            do {
                let request = UserReviewWriteRequest(meetupId: meetupId, rating: rating, comment: comment.isEmpty ? nil : comment)
                let _: ReviewItemResponse = try await api.post("/users/\(userId)/reviews", body: request)
                submitSuccess = true
                loadUserReviews(userId: userId)
                resetForm()
            } catch {
                errorMessage = error.localizedDescription
            }
            isSubmitting = false
        }
    }

    private func resetForm() {
        rating = 5
        comment = ""
    }
}
