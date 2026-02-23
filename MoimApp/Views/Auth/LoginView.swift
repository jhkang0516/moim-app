import SwiftUI
import KakaoSDKUser
import KakaoSDKAuth

struct LoginView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var showSMSView = false
    @State private var logoScale: CGFloat = 0.5
    @State private var logoOpacity: Double = 0
    @State private var buttonsOffset: CGFloat = 50
    @State private var buttonsOpacity: Double = 0

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LinearGradient.moimLoginBg
                    .ignoresSafeArea()

                // Animated particles
                GeometryReader { geo in
                    ForEach(0..<8, id: \.self) { i in
                        Circle()
                            .fill(Color.moimPrimary.opacity(0.08))
                            .frame(width: CGFloat.random(in: 40...120))
                            .position(
                                x: CGFloat.random(in: 0...geo.size.width),
                                y: CGFloat.random(in: 0...geo.size.height)
                            )
                            .blur(radius: 20)
                    }
                }
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer()

                    // Logo & Title
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [Color.moimPrimary.opacity(0.3), Color.clear],
                                        center: .center,
                                        startRadius: 20,
                                        endRadius: 80
                                    )
                                )
                                .frame(width: 140, height: 140)

                            Image(systemName: "sparkles")
                                .font(.system(size: 56, weight: .light))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.moimPrimary, .moimAccent],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        .scaleEffect(logoScale)
                        .opacity(logoOpacity)

                        VStack(spacing: 8) {
                            Text("모임")
                                .font(.system(size: 42, weight: .bold, design: .rounded))
                                .foregroundColor(.white)

                            Text("가볍게, 즐겁게, 함께")
                                .font(.moimBody)
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .opacity(logoOpacity)
                    }

                    Spacer()
                    Spacer()

                    // Login Buttons
                    VStack(spacing: 14) {
                        // Kakao Login
                        Button(action: {
                            loginWithKakao()
                        }) {
                            HStack(spacing: 10) {
                                Image(systemName: "message.fill")
                                    .font(.system(size: 18))
                                Text("카카오로 시작하기")
                                    .font(.moimHeadline)
                            }
                            .foregroundColor(.black.opacity(0.85))
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.kakaoYellow)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }

                        // SMS Login
                        Button(action: {
                            showSMSView = true
                        }) {
                            HStack(spacing: 10) {
                                Image(systemName: "phone.fill")
                                    .font(.system(size: 18))
                                Text("문자로 시작하기")
                                    .font(.moimHeadline)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                LinearGradient(
                                    colors: [Color.moimSecondary, Color.moimSecondary.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .shadow(color: Color.moimSecondary.opacity(0.3), radius: 8, y: 4)
                        }
                    }
                    .padding(.horizontal, 28)
                    .offset(y: buttonsOffset)
                    .opacity(buttonsOpacity)

                    // Terms
                    Text("시작하면 이용약관 및 개인정보처리방침에 동의합니다")
                        .font(.moimCaption)
                        .foregroundColor(.white.opacity(0.35))
                        .padding(.top, 20)
                        .padding(.bottom, 40)
                        .opacity(buttonsOpacity)
                }
            }
            .navigationDestination(isPresented: $showSMSView) {
                SMSVerifyView()
                    .environmentObject(authVM)
            }
            .onAppear {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.2)) {
                    logoScale = 1.0
                    logoOpacity = 1.0
                }
                withAnimation(.easeOut(duration: 0.6).delay(0.5)) {
                    buttonsOffset = 0
                    buttonsOpacity = 1.0
                }
            }
            .alert("오류", isPresented: Binding(
                get: { authVM.errorMessage != nil },
                set: { if !$0 { authVM.errorMessage = nil } }
            )) {
                Button("확인") { authVM.errorMessage = nil }
            } message: {
                Text(authVM.errorMessage ?? "")
            }
        }
    }

    // MARK: - 카카오 로그인
    private func loginWithKakao() {
        // 카카오톡 앱이 설치되어 있으면 카카오톡으로, 아니면 카카오계정(웹)으로 로그인
        if UserApi.isKakaoTalkLoginAvailable() {
            UserApi.shared.loginWithKakaoTalk { oauthToken, error in
                if let error = error {
                    authVM.errorMessage = "카카오 로그인 실패: \(error.localizedDescription)"
                    return
                }
                if let accessToken = oauthToken?.accessToken {
                    authVM.loginWithKakao(kakaoAccessToken: accessToken)
                }
            }
        } else {
            UserApi.shared.loginWithKakaoAccount { oauthToken, error in
                if let error = error {
                    authVM.errorMessage = "카카오 로그인 실패: \(error.localizedDescription)"
                    return
                }
                if let accessToken = oauthToken?.accessToken {
                    authVM.loginWithKakao(kakaoAccessToken: accessToken)
                }
            }
        }
    }
}
