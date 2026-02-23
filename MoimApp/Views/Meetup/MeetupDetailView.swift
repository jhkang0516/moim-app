import SwiftUI
import MapKit

struct MeetupDetailView: View {
    let meetupId: Int64
    @StateObject private var viewModel = MeetupDetailViewModel()
    @State private var showChat = false
    @State private var showReview = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.moimLightBg.ignoresSafeArea()

            if viewModel.isLoading && viewModel.meetup == nil {
                ProgressView()
                    .scaleEffect(1.2)
            } else if let meetup = viewModel.meetup {
                ScrollView {
                    VStack(spacing: 0) {
                        // Header Banner
                        headerBanner(meetup)

                        // Content
                        VStack(spacing: 20) {
                            infoSection(meetup)
                            if meetup.latitude != nil && meetup.longitude != nil {
                                mapSection(meetup)
                            }
                            hostSection(meetup)
                            participantsSection(meetup)
                            ratingSection(meetup)
                            actionsSection(meetup)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .padding(.bottom, 120)
                    }
                }

                // Bottom Join Button
                bottomActionBar(meetup)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showChat) {
            NavigationStack {
                ChatView(meetupId: meetupId)
            }
        }
        .sheet(isPresented: $showReview) {
            NavigationStack {
                ReviewView(meetupId: meetupId)
            }
        }
        .onAppear {
            viewModel.loadMeetup(meetupId: meetupId)
        }
        .alert("오류", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("확인") {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    // MARK: - Header Banner
    private func headerBanner(_ meetup: MeetupDetailResponse) -> some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: [
                    Color.categoryColor(meetup.activityCategory),
                    Color.categoryColor(meetup.activityCategory).opacity(0.7)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 200)

            VStack(alignment: .leading, spacing: 8) {
                Text(meetup.activityCategory.emoji)
                    .font(.system(size: 48))

                Text(meetup.title)
                    .font(.moimTitle)
                    .foregroundColor(.white)
                    .lineLimit(2)

                StatusBadge(status: meetup.status)
            }
            .padding(24)
        }
    }

    // MARK: - Info Section
    private func infoSection(_ meetup: MeetupDetailResponse) -> some View {
        MoimCard {
            VStack(spacing: 16) {
                infoRow(icon: "mappin.circle.fill", label: "장소", value: meetup.locationName, color: .moimPrimary)

                let dateFormatter: DateFormatter = {
                    let f = DateFormatter()
                    f.locale = Locale(identifier: "ko_KR")
                    f.dateFormat = "M월 d일 (E) HH:mm"
                    return f
                }()
                infoRow(icon: "calendar.circle.fill", label: "일시", value: dateFormatter.string(from: meetup.startAt), color: .moimSecondary)

                if let max = meetup.maxParticipants {
                    infoRow(icon: "person.2.circle.fill", label: "정원", value: "\(meetup.participantCount)/\(max)명", color: .moimAccent)
                }

                if let desc = meetup.description, !desc.isEmpty {
                    Divider()
                    Text(desc)
                        .font(.moimBody)
                        .foregroundColor(.moimText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private func infoRow(icon: String, label: String, value: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(color)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.moimCaption2)
                    .foregroundColor(.moimTextSecondary)
                Text(value)
                    .font(.moimCallout)
                    .foregroundColor(.moimText)
            }

            Spacer()
        }
    }

    // MARK: - Map
    private func mapSection(_ meetup: MeetupDetailResponse) -> some View {
        let lat = meetup.latitude ?? 37.5665
        let lng = meetup.longitude ?? 126.9780
        let coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lng)
        let region = MKCoordinateRegion(center: coordinate, span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005))

        return Map(initialPosition: .region(region)) {
            Marker(meetup.locationName, coordinate: coordinate)
                .tint(Color.moimPrimary)
        }
        .frame(height: 180)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .allowsHitTesting(false)
    }

    // MARK: - Host Section
    private func hostSection(_ meetup: MeetupDetailResponse) -> some View {
        MoimCard {
            HStack(spacing: 12) {
                AvatarView(nickname: meetup.host.nickname, size: 48)

                VStack(alignment: .leading, spacing: 4) {
                    Text("호스트")
                        .font(.moimCaption2)
                        .foregroundColor(.moimTextSecondary)
                    Text(meetup.host.nickname)
                        .font(.moimHeadline)
                        .foregroundColor(.moimText)
                }

                Spacer()

                Image(systemName: "crown.fill")
                    .foregroundColor(.moimAccent)
                    .font(.system(size: 20))
            }
        }
    }

    // MARK: - Participants
    private func participantsSection(_ meetup: MeetupDetailResponse) -> some View {
        MoimCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("참가자")
                        .font(.moimHeadline)
                        .foregroundColor(.moimText)
                    Spacer()
                    Text("\(meetup.participantCount)명")
                        .font(.moimCallout)
                        .foregroundColor(.moimTextSecondary)
                }

                if meetup.participants.isEmpty {
                    Text("아직 참가자가 없어요")
                        .font(.moimBody)
                        .foregroundColor(.moimTextSecondary)
                } else {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 12) {
                        ForEach(meetup.participants) { participant in
                            VStack(spacing: 6) {
                                AvatarView(nickname: participant.nickname, size: 44)
                                Text(participant.nickname)
                                    .font(.moimCaption2)
                                    .foregroundColor(.moimTextSecondary)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Rating
    private func ratingSection(_ meetup: MeetupDetailResponse) -> some View {
        Group {
            if let rating = meetup.meetupRating, rating.reviewCount > 0 {
                MoimCard {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("모임 평점")
                                .font(.moimCallout)
                                .foregroundColor(.moimTextSecondary)
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.moimAccent)
                                Text(String(format: "%.1f", rating.averageRating))
                                    .font(.moimTitle2)
                                    .foregroundColor(.moimText)
                                Text("(\(rating.reviewCount))")
                                    .font(.moimCaption)
                                    .foregroundColor(.moimTextSecondary)
                            }
                        }
                        Spacer()
                    }
                }
            }
        }
    }

    // MARK: - Actions
    private func actionsSection(_ meetup: MeetupDetailResponse) -> some View {
        VStack(spacing: 12) {
            MoimSecondaryButton(title: "채팅", icon: "bubble.left.and.bubble.right") {
                showChat = true
            }
            MoimSecondaryButton(title: "리뷰", icon: "star.bubble") {
                showReview = true
            }
        }
    }

    // MARK: - Bottom Action Bar
    private func bottomActionBar(_ meetup: MeetupDetailResponse) -> some View {
        VStack(spacing: 0) {
            Divider()

            if meetup.joinedByMe {
                MoimButton(
                    title: "나가기",
                    icon: "arrow.left.circle",
                    gradient: LinearGradient(
                        colors: [Color.moimTextSecondary, Color.moimTextSecondary.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    isLoading: viewModel.isJoining
                ) {
                    viewModel.leaveMeetup(meetupId: meetupId)
                }
                .padding(.horizontal, 20)
            } else if meetup.status == .OPEN {
                MoimButton(
                    title: "1탭 참여하기 ✨",
                    isLoading: viewModel.isJoining
                ) {
                    viewModel.joinMeetup(meetupId: meetupId)
                }
                .padding(.horizontal, 20)
            } else {
                MoimButton(
                    title: meetup.status == .FULL ? "정원 마감" : "모임 종료",
                    gradient: LinearGradient(
                        colors: [Color.moimTextSecondary.opacity(0.5), Color.moimTextSecondary.opacity(0.3)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                ) {}
                .disabled(true)
                .padding(.horizontal, 20)
            }
        }
        .padding(.vertical, 16)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()
        )
    }
}
