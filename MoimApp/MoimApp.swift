import SwiftUI
import KakaoSDKCommon
import KakaoSDKAuth

@main
struct MoimApp: App {
    @StateObject private var authVM = AuthViewModel()

    init() {
        // 카카오 SDK 초기화 (Native App Key)
        KakaoSDK.initSDK(appKey: "2d4e8b79f299d235017eb2b948a49610")
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if authVM.isLoggedIn {
                    if authVM.isProfileSetup {
                        MainTabView()
                            .environmentObject(authVM)
                    } else {
                        ProfileSetupView()
                            .environmentObject(authVM)
                    }
                } else {
                    LoginView()
                        .environmentObject(authVM)
                }
            }
            // 카카오톡 로그인 URL 핸들링
            .onOpenURL { url in
                if AuthApi.isKakaoTalkLoginUrl(url) {
                    _ = AuthController.handleOpenUrl(url: url)
                }
            }
        }
    }
}
