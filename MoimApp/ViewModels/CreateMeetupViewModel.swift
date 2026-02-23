import SwiftUI
import Foundation

@MainActor
final class CreateMeetupViewModel: ObservableObject {
    @Published var title: String = ""
    @Published var selectedCategory: ActivityCategory = .FOOD_CAFE
    @Published var locationName: String = ""
    @Published var latitude: String = ""
    @Published var longitude: String = ""
    @Published var startDate: Date = Date().addingTimeInterval(3600) // 1시간 후 기본값
    @Published var maxParticipants: Int = 6
    @Published var description: String = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var createdMeetup: MeetupDetailResponse?
    @Published var isCreated = false

    private let api = APIClient.shared

    var isFormValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        !locationName.trimmingCharacters(in: .whitespaces).isEmpty &&
        startDate > Date()
    }

    func createMeetup() {
        guard isFormValid else {
            errorMessage = "필수 항목을 모두 입력해주세요."
            return
        }

        Task {
            isLoading = true
            errorMessage = nil
            do {
                let lat = Double(latitude)
                let lng = Double(longitude)

                let request = CreateMeetupRequest(
                    title: title.trimmingCharacters(in: .whitespaces),
                    activityCategory: selectedCategory,
                    locationName: locationName.trimmingCharacters(in: .whitespaces),
                    latitude: lat,
                    longitude: lng,
                    startAt: startDate,
                    maxParticipants: maxParticipants,
                    description: description.isEmpty ? nil : description
                )

                createdMeetup = try await api.post("/meetups", body: request)
                isCreated = true
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func reset() {
        title = ""
        selectedCategory = .FOOD_CAFE
        locationName = ""
        latitude = ""
        longitude = ""
        startDate = Date().addingTimeInterval(3600)
        maxParticipants = 6
        description = ""
        errorMessage = nil
        createdMeetup = nil
    }
}
