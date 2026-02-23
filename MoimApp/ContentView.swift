import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Image(systemName: selectedTab == 0 ? "sparkles" : "sparkles")
                    Text("홈")
                }
                .tag(0)

            MyMeetupsView()
                .tabItem {
                    Image(systemName: selectedTab == 1 ? "calendar.circle.fill" : "calendar.circle")
                    Text("내 모임")
                }
                .tag(1)

            SocialView()
                .tabItem {
                    Image(systemName: selectedTab == 2 ? "person.2.fill" : "person.2")
                    Text("소셜")
                }
                .tag(2)

            ProfileView()
                .tabItem {
                    Image(systemName: selectedTab == 3 ? "person.crop.circle.fill" : "person.crop.circle")
                    Text("프로필")
                }
                .tag(3)
        }
        .tint(.moimPrimary)
    }
}

// MARK: - Profile View
struct ProfileView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var showingEditProfile = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.moimLightBg.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Avatar & Info
                        VStack(spacing: 16) {
                            if let imageUrlString = authVM.profileImageUrl, let url = URL(string: imageUrlString) {
                                AsyncImage(url: url) { image in
                                    image
                                        .resizable()
                                        .scaledToFill()
                                } placeholder: {
                                    ProgressView()
                                }
                                .frame(width: 100, height: 100)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.moimPrimary, lineWidth: 2))
                            } else {
                                AvatarView(nickname: authVM.currentNickname, size: 100)
                            }

                            VStack(spacing: 4) {
                                Text(authVM.currentNickname)
                                    .font(.title2.bold())
                                    .foregroundColor(.moimText)
                                
                                Text("ID: \(authVM.currentUserId)")
                                    .font(.moimCaption)
                                    .foregroundColor(.moimTextSecondary)
                            }
                            
                            Button(action: {
                                showingEditProfile = true
                            }) {
                                Text("프로필 수정")
                                    .font(.moimCallout)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 10)
                                    .background(Color.moimSecondary)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(.top, 40)
                        
                        // User Details
                        VStack(spacing: 16) {
                            HStack {
                                detailItem(icon: "calendar", title: "나이", value: authVM.age.map { "\($0)세" } ?? "입력 안됨")
                                Divider()
                                detailItem(icon: "map", title: "지역", value: authVM.location ?? "입력 안됨")
                            }
                            .frame(height: 60)
                            .padding(.vertical, 8)
                            .background(Color.white)
                            .cornerRadius(16)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("관심 취미")
                                    .font(.moimCallout)
                                    .foregroundColor(.moimTextSecondary)
                                Text(authVM.hobbies ?? "입력 안됨")
                                    .font(.moimBody)
                                    .foregroundColor(.moimText)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(16)
                        }
                        .padding(.horizontal, 20)

                        // Menu Items
                        VStack(spacing: 2) {
                            profileMenuItem(icon: "bell.badge", title: "알림 설정", color: .moimAccent)
                            profileMenuItem(icon: "questionmark.circle", title: "도움말", color: .moimSecondary)
                            profileMenuItem(icon: "doc.text", title: "이용약관", color: .moimTextSecondary)
                            profileMenuItem(icon: "shield.checkered", title: "개인정보처리방침", color: .moimTextSecondary)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)

                        // Logout
                        Button(action: {
                            withAnimation {
                                authVM.logout()
                            }
                        }) {
                            HStack {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                Text("로그아웃")
                            }
                            .font(.moimCallout)
                            .foregroundColor(.moimFull)
                            .frame(maxWidth: .infinity)
                            .padding(14)
                            .background(Color.moimFull.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                        .padding(.top, 16)
                    }
                }
            }
            .navigationTitle("내 프로필")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                authVM.fetchProfile()
            }
            .sheet(isPresented: $showingEditProfile) {
                ProfileEditView()
                    .environmentObject(authVM)
            }
        }
    }

    private func detailItem(icon: String, title: String, value: String) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                Text(title)
                    .font(.system(size: 13))
            }
            .foregroundColor(.moimTextSecondary)
            
            Text(value)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.moimText)
        }
        .frame(maxWidth: .infinity)
    }

    private func profileMenuItem(icon: String, title: String, color: Color) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
                .frame(width: 28)
            Text(title)
                .font(.moimBody)
                .foregroundColor(.moimText)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.moimTextSecondary.opacity(0.5))
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
