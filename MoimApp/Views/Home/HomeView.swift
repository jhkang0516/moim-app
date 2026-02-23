import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var viewModel = HomeViewModel()
    @State private var showCreateMeetup = false
    @State private var scrollOffset: CGFloat = 0

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                Color.moimLightBg.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        // Header
                        headerSection
                            .padding(.top, 8)

                        // Time Filter
                        timeFilterSection
                            .padding(.top, 20)

                        // Category Chips
                        categoryFilterSection
                            .padding(.top, 16)

                        // Meetup List
                        meetupListSection
                            .padding(.top, 16)
                    }
                    .padding(.bottom, 100)
                }
                .refreshable {
                    viewModel.loadMeetups()
                }

                // FAB
                FloatingActionButton {
                    showCreateMeetup = true
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showCreateMeetup) {
                CreateMeetupView(onCreated: {
                    viewModel.loadMeetups()
                })
            }
            .onAppear {
                viewModel.loadMeetups()
            }
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("안녕, \(authVM.currentNickname)님 👋")
                    .font(.moimTitle)
                    .foregroundColor(.moimText)
                Text("오늘은 어떤 모임에 참여할까요?")
                    .font(.moimBody)
                    .foregroundColor(.moimTextSecondary)
            }
            Spacer()

            AvatarView(nickname: authVM.currentNickname, size: 44)
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Time Filter
    private var timeFilterSection: some View {
        HStack(spacing: 4) {
            ForEach(HomeTimeFilter.allCases, id: \.rawValue) { filter in
                Button(action: {
                    withAnimation(.spring(response: 0.3)) {
                        viewModel.applyTimeFilter(filter)
                    }
                }) {
                    Text(filter.displayName)
                        .font(.moimCallout)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(
                            viewModel.selectedTimeFilter == filter
                                ? Color.moimText
                                : Color.clear
                        )
                        .foregroundColor(
                            viewModel.selectedTimeFilter == filter
                                ? .white
                                : .moimTextSecondary
                        )
                        .clipShape(Capsule())
                }
            }
        }
        .padding(4)
        .background(Color.white)
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
        .padding(.horizontal, 20)
    }

    // MARK: - Category Filter
    private var categoryFilterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ActivityCategory.allCases) { category in
                    CategoryChip(
                        category: category,
                        isSelected: viewModel.selectedCategory == category
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            viewModel.toggleCategory(category)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    // MARK: - Meetup List
    private var meetupListSection: some View {
        LazyVStack(spacing: 12) {
            if viewModel.isLoading && viewModel.meetups.isEmpty {
                ForEach(0..<3, id: \.self) { _ in
                    ShimmerCard()
                }
            } else if viewModel.meetups.isEmpty {
                EmptyStateView(
                    icon: "sparkles",
                    title: "아직 모임이 없어요",
                    subtitle: "첫 번째 모임을 만들어보세요!"
                )
                .padding(.top, 40)
            } else {
                ForEach(viewModel.meetups) { meetup in
                    NavigationLink(destination: MeetupDetailView(meetupId: meetup.meetupId)) {
                        MeetupCardView(meetup: meetup)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Shimmer Loading Card
struct ShimmerCard: View {
    @State private var isAnimating = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.moimTextSecondary.opacity(0.1))
                .frame(height: 20)
                .frame(maxWidth: 200)
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.moimTextSecondary.opacity(0.08))
                .frame(height: 14)
                .frame(maxWidth: 150)
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.moimTextSecondary.opacity(0.06))
                .frame(height: 14)
                .frame(maxWidth: 100)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
        .opacity(isAnimating ? 0.5 : 1.0)
        .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isAnimating)
        .onAppear { isAnimating = true }
    }
}
