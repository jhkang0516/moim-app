import SwiftUI

struct ChatView: View {
    let meetupId: Int64
    @StateObject private var viewModel: ChatViewModel
    @Environment(\.dismiss) private var dismiss

    init(meetupId: Int64) {
        self.meetupId = meetupId
        self._viewModel = StateObject(wrappedValue: ChatViewModel(meetupId: meetupId))
    }

    var body: some View {
        ZStack {
            Color.moimLightBg.ignoresSafeArea()

            VStack(spacing: 0) {
                // Messages
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            if viewModel.hasMore {
                                Button(action: {
                                    viewModel.loadMore()
                                }) {
                                    Text("이전 메시지 불러오기")
                                        .font(.moimCaption)
                                        .foregroundColor(.moimSecondary)
                                        .padding(.vertical, 8)
                                }
                            }

                            ForEach(viewModel.messages) { message in
                                messageBubble(message)
                                    .id(message.messageId)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    }
                    .onChange(of: viewModel.messages.count) { _, _ in
                        if let last = viewModel.messages.last {
                            withAnimation(.easeOut(duration: 0.2)) {
                                proxy.scrollTo(last.messageId, anchor: .bottom)
                            }
                        }
                    }
                }

                // Input Bar
                inputBar
            }
        }
        .navigationTitle("채팅")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.moimText)
                }
            }
        }
        .onAppear {
            viewModel.loadMessages()
        }
    }

    // MARK: - Message Bubble
    private func messageBubble(_ message: ChatMessageResponse) -> some View {
        let isMe = message.senderUserId == (KeychainManager.shared.userId ?? 0)

        return HStack(alignment: .bottom, spacing: 8) {
            if isMe { Spacer(minLength: 60) }

            if !isMe {
                AvatarView(nickname: message.senderNickname, size: 32)
            }

            VStack(alignment: isMe ? .trailing : .leading, spacing: 4) {
                if !isMe {
                    Text(message.senderNickname)
                        .font(.moimCaption2)
                        .foregroundColor(.moimTextSecondary)
                }

                HStack(alignment: .bottom, spacing: 6) {
                    if isMe {
                        timeLabel(message.createdAt)
                    }

                    Text(message.content)
                        .font(.moimBody)
                        .foregroundColor(isMe ? .white : .moimText)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(
                            Group {
                                if isMe {
                                    LinearGradient(
                                        colors: [Color.moimPrimary, Color.moimPrimary.opacity(0.85)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                } else {
                                    Color.white
                                }
                            }
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                        )
                        .shadow(color: .black.opacity(0.04), radius: 4, y: 2)

                    if !isMe {
                        timeLabel(message.createdAt)
                    }
                }
            }

            if !isMe { Spacer(minLength: 60) }
        }
    }

    private func timeLabel(_ date: Date) -> some View {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return Text(formatter.string(from: date))
            .font(.system(size: 10))
            .foregroundColor(.moimTextSecondary)
    }

    // MARK: - Input Bar
    private var inputBar: some View {
        VStack(spacing: 0) {
            Divider()
            HStack(spacing: 10) {
                TextField("메시지 입력...", text: $viewModel.newMessage, axis: .vertical)
                    .font(.moimBody)
                    .lineLimit(1...4)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                Button(action: {
                    viewModel.sendMessage()
                }) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 34))
                        .foregroundColor(
                            viewModel.newMessage.trimmingCharacters(in: .whitespaces).isEmpty
                                ? .moimTextSecondary.opacity(0.3)
                                : .moimPrimary
                        )
                }
                .disabled(viewModel.newMessage.trimmingCharacters(in: .whitespaces).isEmpty || viewModel.isSending)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial)
        }
    }
}
