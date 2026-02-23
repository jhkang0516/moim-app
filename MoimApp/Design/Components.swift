import SwiftUI

// MARK: - Primary Button
struct MoimButton: View {
    let title: String
    var icon: String? = nil
    var gradient: LinearGradient = .moimPrimaryGradient
    var textColor: Color = .white
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: {
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
            action()
        }) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .tint(textColor)
                } else {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.system(size: 18, weight: .semibold))
                    }
                    Text(title)
                        .font(.moimHeadline)
                }
            }
            .foregroundColor(textColor)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(gradient)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: Color.moimPrimary.opacity(0.3), radius: 8, y: 4)
        }
        .disabled(isLoading)
    }
}

// MARK: - Secondary Button
struct MoimSecondaryButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .medium))
                }
                Text(title)
                    .font(.moimCallout)
            }
            .foregroundColor(.moimSecondary)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Color.moimSecondary.opacity(0.3), lineWidth: 1.5)
                    .background(Color.moimSecondary.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            )
        }
    }
}

// MARK: - Card Container
struct MoimCard<Content: View>: View {
    let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        content()
            .padding(16)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }
}

// MARK: - Category Chip
struct CategoryChip: View {
    let category: ActivityCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(category.emoji)
                    .font(.system(size: 16))
                Text(category.displayName)
                    .font(.moimCaption2)
                    .fontWeight(.semibold)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                isSelected
                    ? AnyShapeStyle(Color.categoryColor(category))
                    : AnyShapeStyle(Color.moimLightBg)
            )
            .foregroundColor(isSelected ? .white : .moimText)
            .clipShape(Capsule())
            .animation(.spring(response: 0.3), value: isSelected)
        }
    }
}

// MARK: - Participant Badge
struct ParticipantBadge: View {
    let current: Int
    let max: Int?
    let status: MeetupStatus

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "person.2.fill")
                .font(.system(size: 11))
            if let max = max {
                Text("\(current)/\(max)명")
                    .font(.moimCaption2)
            } else {
                Text("\(current)명")
                    .font(.moimCaption2)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(statusColor.opacity(0.15))
        .foregroundColor(statusColor)
        .clipShape(Capsule())
    }

    private var statusColor: Color {
        switch status {
        case .OPEN: return .moimOpen
        case .FULL: return .moimFull
        case .CLOSED: return .moimClosed
        }
    }
}

// MARK: - Status Badge
struct StatusBadge: View {
    let status: MeetupStatus

    var body: some View {
        Text(status.displayName)
            .font(.moimCaption2)
            .fontWeight(.bold)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(statusColor.opacity(0.15))
            .foregroundColor(statusColor)
            .clipShape(Capsule())
    }

    private var statusColor: Color {
        switch status {
        case .OPEN: return .moimOpen
        case .FULL: return .moimFull
        case .CLOSED: return .moimClosed
        }
    }
}

// MARK: - Avatar
struct AvatarView: View {
    let nickname: String
    var size: CGFloat = 40

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.moimSecondary, Color.moimPrimary],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text(String(nickname.prefix(1)))
                .font(.system(size: size * 0.4, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Floating Action Button
struct FloatingActionButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: {
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
            action()
        }) {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
                .background(
                    LinearGradient(
                        colors: [Color.moimPrimary, Color.moimPrimary.opacity(0.85)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(Circle())
                .shadow(color: Color.moimPrimary.opacity(0.4), radius: 12, y: 6)
        }
    }
}

// MARK: - Star Rating
struct StarRatingView: View {
    @Binding var rating: Int
    var maxRating: Int = 5
    var interactive: Bool = true

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...maxRating, id: \.self) { index in
                Image(systemName: index <= rating ? "star.fill" : "star")
                    .font(.system(size: 24))
                    .foregroundColor(index <= rating ? .moimAccent : .moimTextSecondary.opacity(0.3))
                    .onTapGesture {
                        if interactive {
                            withAnimation(.spring(response: 0.2)) {
                                rating = index
                            }
                        }
                    }
                    .scaleEffect(index <= rating ? 1.1 : 1.0)
                    .animation(.spring(response: 0.2), value: rating)
            }
        }
    }
}

// MARK: - Empty State
struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(.moimTextSecondary.opacity(0.4))
            Text(title)
                .font(.moimHeadline)
                .foregroundColor(.moimText)
            Text(subtitle)
                .font(.moimBody)
                .foregroundColor(.moimTextSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}
