import SwiftUI

struct MyMeetupsView: View {
    @StateObject private var viewModel = MyMeetupsViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.moimLightBg.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Tab Selector
                    HStack(spacing: 4) {
                        ForEach(MyMeetupsViewModel.MyMeetupTab.allCases, id: \.rawValue) { tab in
                            Button(action: {
                                withAnimation(.spring(response: 0.3)) {
                                    viewModel.selectedTab = tab
                                }
                            }) {
                                Text(tab.rawValue)
                                    .font(.moimCallout)
                                    .fontWeight(.semibold)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 10)
                                    .background(
                                        viewModel.selectedTab == tab
                                            ? Color.moimText
                                            : Color.clear
                                    )
                                    .foregroundColor(
                                        viewModel.selectedTab == tab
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
                    .padding(.top, 12)

                    // List
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            if viewModel.isLoading {
                                ForEach(0..<3, id: \.self) { _ in ShimmerCard() }
                            } else if viewModel.currentMeetups.isEmpty {
                                EmptyStateView(
                                    icon: emptyIcon,
                                    title: emptyTitle,
                                    subtitle: emptySubtitle
                                )
                                .padding(.top, 60)
                            } else {
                                ForEach(viewModel.currentMeetups) { meetup in
                                    NavigationLink(destination: MeetupDetailView(meetupId: meetup.meetupId)) {
                                        MeetupCardView(meetup: meetup)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 20)
                    }
                    .refreshable {
                        viewModel.loadMyMeetups()
                    }
                }
            }
            .navigationTitle("내 모임")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                viewModel.loadMyMeetups()
            }
        }
    }

    private var emptyIcon: String {
        switch viewModel.selectedTab {
        case .created: return "plus.circle"
        case .joined: return "person.badge.plus"
        case .past: return "clock"
        }
    }

    private var emptyTitle: String {
        switch viewModel.selectedTab {
        case .created: return "만든 모임이 없어요"
        case .joined: return "참여 중인 모임이 없어요"
        case .past: return "과거 모임이 없어요"
        }
    }

    private var emptySubtitle: String {
        switch viewModel.selectedTab {
        case .created: return "새로운 모임을 만들어보세요!"
        case .joined: return "관심 있는 모임에 참여해보세요!"
        case .past: return "모임 활동을 시작해보세요!"
        }
    }
}
