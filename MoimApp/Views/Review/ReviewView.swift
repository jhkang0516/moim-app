import SwiftUI

struct ReviewView: View {
    let meetupId: Int64
    @StateObject private var viewModel = ReviewViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showWriteForm = false

    var body: some View {
        ZStack {
            Color.moimLightBg.ignoresSafeArea()

            VStack(spacing: 0) {
                // Summary Header
                if let reviews = viewModel.reviews, reviews.reviewCount > 0 {
                    ratingSummaryHeader(reviews)
                }

                ScrollView {
                    VStack(spacing: 16) {
                        // Write Review Button
                        Button(action: {
                            withAnimation(.spring(response: 0.3)) {
                                showWriteForm.toggle()
                            }
                        }) {
                            HStack {
                                Image(systemName: showWriteForm ? "chevron.up.circle" : "square.and.pencil")
                                    .font(.system(size: 16))
                                Text(showWriteForm ? "접기" : "리뷰 작성하기")
                                    .font(.moimCallout)
                            }
                            .foregroundColor(.moimSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(14)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }

                        // Write Form
                        if showWriteForm {
                            writeFormSection
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        // Review List
                        if let reviews = viewModel.reviews {
                            if reviews.reviews.isEmpty {
                                EmptyStateView(
                                    icon: "star.bubble",
                                    title: "아직 리뷰가 없어요",
                                    subtitle: "첫 번째 리뷰를 작성해보세요!"
                                )
                                .padding(.top, 20)
                            } else {
                                ForEach(reviews.reviews) { review in
                                    reviewCard(review)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 20)
                }
            }
        }
        .navigationTitle("리뷰")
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
            viewModel.loadMeetupReviews(meetupId: meetupId)
        }
        .alert("알림", isPresented: $viewModel.submitSuccess) {
            Button("확인") {}
        } message: {
            Text("리뷰가 등록되었습니다!")
        }
    }

    // MARK: - Rating Summary Header
    private func ratingSummaryHeader(_ reviews: ReviewListResponse) -> some View {
        HStack(spacing: 16) {
            VStack(spacing: 4) {
                Text(String(format: "%.1f", reviews.averageRating))
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.moimText)

                HStack(spacing: 2) {
                    ForEach(1...5, id: \.self) { i in
                        Image(systemName: i <= Int(reviews.averageRating.rounded()) ? "star.fill" : "star")
                            .font(.system(size: 12))
                            .foregroundColor(.moimAccent)
                    }
                }

                Text("\(reviews.reviewCount)개의 리뷰")
                    .font(.moimCaption)
                    .foregroundColor(.moimTextSecondary)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(20)
        .background(Color.white)
    }

    // MARK: - Write Form
    private var writeFormSection: some View {
        MoimCard {
            VStack(spacing: 16) {
                Text("이 모임 어땠나요?")
                    .font(.moimHeadline)
                    .foregroundColor(.moimText)

                StarRatingView(rating: $viewModel.rating)

                TextField("한줄 후기를 남겨주세요 (선택)", text: $viewModel.comment, axis: .vertical)
                    .font(.moimBody)
                    .lineLimit(2...4)
                    .padding(12)
                    .background(Color.moimLightBg)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                MoimButton(
                    title: "리뷰 등록",
                    icon: "checkmark.circle",
                    isLoading: viewModel.isSubmitting
                ) {
                    viewModel.writeMeetupReview(meetupId: meetupId)
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.moimCaption)
                        .foregroundColor(.moimFull)
                }
            }
        }
    }

    // MARK: - Review Card
    private func reviewCard(_ review: ReviewItemResponse) -> some View {
        MoimCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    AvatarView(nickname: review.reviewerNickname, size: 36)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(review.reviewerNickname)
                            .font(.moimCallout)
                            .foregroundColor(.moimText)

                        HStack(spacing: 2) {
                            ForEach(1...5, id: \.self) { i in
                                Image(systemName: i <= review.rating ? "star.fill" : "star")
                                    .font(.system(size: 10))
                                    .foregroundColor(.moimAccent)
                            }
                        }
                    }

                    Spacer()

                    let formatter: DateFormatter = {
                        let f = DateFormatter()
                        f.locale = Locale(identifier: "ko_KR")
                        f.dateFormat = "M.d"
                        return f
                    }()
                    Text(formatter.string(from: review.createdAt))
                        .font(.moimCaption2)
                        .foregroundColor(.moimTextSecondary)
                }

                if let comment = review.comment, !comment.isEmpty {
                    Text(comment)
                        .font(.moimBody)
                        .foregroundColor(.moimText)
                }
            }
        }
    }
}
