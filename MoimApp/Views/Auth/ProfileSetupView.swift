import SwiftUI
import PhotosUI

struct ProfileSetupView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var viewModel = ProfileSetupViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.moimLightBg.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        // Profile Image Picker
                        PhotosPicker(selection: $viewModel.imageSelection,
                                     matching: .images,
                                     photoLibrary: .shared()) {
                            if let selectedImage = viewModel.selectedImage {
                                Image(uiImage: selectedImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 120, height: 120)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(Color.moimPrimary, lineWidth: 2))
                            } else {
                                ZStack {
                                    Circle()
                                        .fill(Color.gray.opacity(0.1))
                                        .frame(width: 120, height: 120)
                                    
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 32))
                                        .foregroundColor(.gray)
                                        .offset(y: 4)
                                }
                            }
                        }
                        .onChange(of: viewModel.imageSelection) { _ in
                            viewModel.loadTransferable(from: viewModel.imageSelection)
                        }
                        
                        // Input Form
                        VStack(spacing: 20) {
                            formField(title: "닉네임", text: $viewModel.nickname, placeholder: "닉네임을 입력하세요")
                                .onAppear {
                                    // 기본 닉네임 자동 세팅
                                    if viewModel.nickname.isEmpty {
                                        viewModel.nickname = authVM.currentNickname
                                    }
                                }
                            
                            formField(title: "나이 (선택)", text: $viewModel.ageString, placeholder: "나이를 입력하세요", keyboardType: .numberPad)
                            
                            formField(title: "주요 활동 지역 (선택)", text: $viewModel.location, placeholder: "예) 서울 강남구")
                            
                            formField(title: "관심 취미 (선택)", text: $viewModel.hobbies, placeholder: "예) 등산, 코딩, 영화")
                        }
                        
                        Spacer().frame(height: 20)
                        
                        MoimButton(title: "프로필 완성하기",
                                   isLoading: viewModel.isLoading,
                                   action: {
                            Task {
                                let success = await viewModel.submitProfile()
                                if success {
                                    // 상태 갱신하여 MainTabView로 넘어갈 수 있도록
                                    authVM.isProfileSetup = true
                                    authVM.currentNickname = viewModel.nickname
                                    KeychainManager.shared.nickname = viewModel.nickname
                                }
                            }
                        })
                        .disabled(viewModel.nickname.isEmpty || viewModel.isLoading)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("프로필 설정")
            .navigationBarTitleDisplayMode(.large)
            .alert("안내", isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("확인", role: .cancel) { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("로그아웃") {
                        authVM.logout()
                    }
                    .font(.moimBody)
                    .foregroundColor(.gray)
                }
            }
        }
    }
    
    private func formField(title: String, text: Binding<String>, placeholder: String, keyboardType: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.moimCallout)
                .foregroundColor(.moimTextSecondary)
            
            TextField(placeholder, text: text)
                .font(.moimBody)
                .keyboardType(keyboardType)
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                )
        }
    }
}
