import SwiftUI
import Foundation

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessageResponse] = []
    @Published var newMessage: String = ""
    @Published var isLoading = false
    @Published var isSending = false
    @Published var hasMore = false
    @Published var errorMessage: String?

    private var nextCursorId: Int64?
    private let api = APIClient.shared
    let meetupId: Int64

    init(meetupId: Int64) {
        self.meetupId = meetupId
    }

    func loadMessages() {
        Task {
            isLoading = true
            errorMessage = nil
            do {
                let response: ChatMessagesResponse = try await api.get("/meetups/\(meetupId)/chat")
                messages = response.messages.reversed() // 최신순 → 시간순
                nextCursorId = response.nextCursorId
                hasMore = response.hasMore
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func loadMore() {
        guard hasMore, let cursor = nextCursorId else { return }
        Task {
            do {
                let query = [
                    URLQueryItem(name: "cursorId", value: String(cursor)),
                    URLQueryItem(name: "size", value: "30")
                ]
                let response: ChatMessagesResponse = try await api.get("/meetups/\(meetupId)/chat", queryItems: query)
                let olderMessages = response.messages.reversed()
                messages.insert(contentsOf: olderMessages, at: 0)
                nextCursorId = response.nextCursorId
                hasMore = response.hasMore
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    func sendMessage() {
        let text = newMessage.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }

        Task {
            isSending = true
            do {
                let request = SendChatMessageRequest(content: text)
                let response: ChatMessageResponse = try await api.post("/meetups/\(meetupId)/chat", body: request)
                messages.append(response)
                newMessage = ""
            } catch {
                errorMessage = error.localizedDescription
            }
            isSending = false
        }
    }
}
