import SwiftUI
import Foundation

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var meetups: [MeetupSummaryResponse] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedTimeFilter: HomeTimeFilter = .NOW
    @Published var selectedCategory: ActivityCategory? = nil

    private let api = APIClient.shared

    func loadMeetups() {
        Task {
            isLoading = true
            errorMessage = nil
            do {
                var queryItems: [URLQueryItem] = [
                    URLQueryItem(name: "time", value: selectedTimeFilter.rawValue)
                ]
                if let category = selectedCategory {
                    queryItems.append(URLQueryItem(name: "category", value: category.rawValue))
                }
                meetups = try await api.get("/meetups", queryItems: queryItems)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func applyTimeFilter(_ filter: HomeTimeFilter) {
        selectedTimeFilter = filter
        loadMeetups()
    }

    func toggleCategory(_ category: ActivityCategory) {
        if selectedCategory == category {
            selectedCategory = nil
        } else {
            selectedCategory = category
        }
        loadMeetups()
    }
}
