import SwiftUI

struct MeetupCardView: View {
    let meetup: MeetupSummaryResponse

    private var timeText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")

        let calendar = Calendar.current
        if calendar.isDateInToday(meetup.startAt) {
            formatter.dateFormat = "오늘 HH:mm"
        } else if calendar.isDateInTomorrow(meetup.startAt) {
            formatter.dateFormat = "내일 HH:mm"
        } else {
            formatter.dateFormat = "M/d(E) HH:mm"
        }
        return formatter.string(from: meetup.startAt)
    }

    var body: some View {
        HStack(spacing: 14) {
            // Category Emoji Circle
            ZStack {
                Circle()
                    .fill(Color.categoryColor(meetup.activityCategory).opacity(0.12))
                    .frame(width: 52, height: 52)
                Text(meetup.activityCategory.emoji)
                    .font(.system(size: 24))
            }

            VStack(alignment: .leading, spacing: 6) {
                // Title + Status
                HStack {
                    Text(meetup.title)
                        .font(.moimHeadline)
                        .foregroundColor(.moimText)
                        .lineLimit(1)

                    Spacer()

                    StatusBadge(status: meetup.status)
                }

                // Location & Time
                HStack(spacing: 12) {
                    Label(meetup.locationName, systemImage: "mappin")
                        .font(.moimCaption)
                        .foregroundColor(.moimTextSecondary)
                        .lineLimit(1)

                    Label(timeText, systemImage: "clock")
                        .font(.moimCaption)
                        .foregroundColor(.moimTextSecondary)
                }

                // Bottom row
                HStack {
                    ParticipantBadge(
                        current: meetup.participantCount,
                        max: meetup.remainingSlots.map { meetup.participantCount + $0 },
                        status: meetup.status
                    )

                    Spacer()

                    Text("by \(meetup.hostNickname)")
                        .font(.moimCaption2)
                        .foregroundColor(.moimTextSecondary)
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
    }
}
