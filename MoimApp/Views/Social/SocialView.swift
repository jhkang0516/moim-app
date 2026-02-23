import SwiftUI

struct SocialView: View {
    @StateObject private var viewModel = SocialViewModel()
    @State private var isSearching = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.moimLightBg.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Search Bar
                    HStack(spacing: 10) {
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.moimTextSecondary)
                                .font(.system(size: 16))
                            TextField("닉네임으로 검색...", text: $viewModel.searchKeyword)
                                .font(.moimBody)
                                .onSubmit {
                                    viewModel.searchUsers()
                                }
                                .onChange(of: viewModel.searchKeyword) { _, newValue in
                                    isSearching = !newValue.isEmpty
                                    if newValue.isEmpty {
                                        viewModel.searchResults = []
                                    }
                                }
                        }
                        .padding(12)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .shadow(color: .black.opacity(0.04), radius: 6, y: 2)

                        if isSearching {
                            Button("취소") {
                                viewModel.searchKeyword = ""
                                isSearching = false
                                viewModel.searchResults = []
                            }
                            .font(.moimCallout)
                            .foregroundColor(.moimSecondary)
                            .transition(.move(edge: .trailing).combined(with: .opacity))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .animation(.spring(response: 0.3), value: isSearching)

                    if isSearching {
                        // Search Results
                        searchResultsSection
                    } else {
                        // Tab Selector
                        HStack(spacing: 4) {
                            ForEach(SocialViewModel.SocialTab.allCases, id: \.rawValue) { tab in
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
                                                ? Color.moimSecondary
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
                        .padding(.top, 16)

                        // User List
                        socialListSection
                    }
                }
            }
            .navigationTitle("소셜")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                viewModel.loadSocialSummary()
            }
        }
    }

    // MARK: - Search Results
    private var searchResultsSection: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                if viewModel.searchResults.isEmpty && !viewModel.searchKeyword.isEmpty {
                    EmptyStateView(
                        icon: "person.slash",
                        title: "검색 결과 없음",
                        subtitle: "다른 닉네임으로 검색해보세요"
                    )
                    .padding(.top, 40)
                } else {
                    ForEach(viewModel.searchResults) { user in
                        userRow(user: user, showFollowButton: true)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
        }
    }

    // MARK: - Social List
    private var socialListSection: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                if viewModel.isLoading {
                    ProgressView()
                        .padding(.top, 40)
                } else if viewModel.currentUsers.isEmpty {
                    EmptyStateView(
                        icon: "person.2",
                        title: emptyTitle,
                        subtitle: emptySubtitle
                    )
                    .padding(.top, 40)
                } else {
                    ForEach(viewModel.currentUsers) { user in
                        userRow(
                            user: user,
                            showFollowButton: viewModel.selectedTab != .friends
                        )
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
        }
        .refreshable {
            viewModel.loadSocialSummary()
        }
    }

    // MARK: - User Row
    private func userRow(user: UserSimpleResponse, showFollowButton: Bool) -> some View {
        HStack(spacing: 12) {
            AvatarView(nickname: user.nickname, size: 44)

            Text(user.nickname)
                .font(.moimHeadline)
                .foregroundColor(.moimText)

            Spacer()

            if showFollowButton {
                let isFollowing = viewModel.socialSummary?.following.contains(where: { $0.userId == user.userId }) ?? false

                Button(action: {
                    if isFollowing {
                        viewModel.unfollow(userId: user.userId)
                    } else {
                        viewModel.follow(userId: user.userId)
                    }
                }) {
                    Text(isFollowing ? "팔로잉" : "팔로우")
                        .font(.moimCaption2)
                        .fontWeight(.bold)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(isFollowing ? Color.moimLightBg : Color.moimSecondary)
                        .foregroundColor(isFollowing ? .moimTextSecondary : .white)
                        .clipShape(Capsule())
                }
            }
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: .black.opacity(0.03), radius: 6, y: 2)
    }

    private var emptyTitle: String {
        switch viewModel.selectedTab {
        case .friends:   return "아직 친구가 없어요"
        case .followers: return "팔로워가 없어요"
        case .following: return "팔로잉이 없어요"
        }
    }

    private var emptySubtitle: String {
        switch viewModel.selectedTab {
        case .friends:   return "서로 팔로우하면 친구가 돼요!"
        case .followers: return "모임에 참여해서 사람들을 만나보세요"
        case .following: return "관심 있는 사람을 팔로우해보세요"
        }
    }
}
