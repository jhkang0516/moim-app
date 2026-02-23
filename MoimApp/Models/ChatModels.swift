import Foundation

// MARK: - Chat
struct SendChatMessageRequest: Codable {
    let content: String
}

struct ChatMessageResponse: Codable, Identifiable {
    let messageId: Int64
    let senderUserId: Int64
    let senderNickname: String
    let content: String
    let createdAt: Date

    var id: Int64 { messageId }
}

struct ChatMessagesResponse: Codable {
    let messages: [ChatMessageResponse]
    let nextCursorId: Int64?
    let hasMore: Bool
}
