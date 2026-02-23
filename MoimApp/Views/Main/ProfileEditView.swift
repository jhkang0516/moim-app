import SwiftUI
import PhotosUI

struct ProfileEditView: View {
    @Environment(\.dismiss) var dismiss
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
                            } else if let imageUrlString = authVM.profileImageUrl, let url = URL(string: imageUrlString) {
                                AsyncImage(url: url) { image in
                                    image
                                        .resizable()
                                        .scaledToFill()
                                } placeholder: {
                                    ProgressView()
                                }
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
                            formField(title: "나이 (선택)", text: $viewModel.ageString, placeholder: "나이를 입력하세요", keyboardType: .numberPad)
                            formField(title: "주요 활동 지역 (선택)", text: $viewModel.location, placeholder: "예) 서울 강남구")
                            formField(title: "관심 취미 (선택)", text: $viewModel.hobbies, placeholder: "예) 등산, 코딩, 영화")
                        }
                        
                        Spacer().frame(height: 20)
                        
                        MoimButton(title: "저장하기",
                                   isLoading: viewModel.isLoading,
                                   action: {
                            Task {
                                let success = await viewModel.submitProfile()
                                if success {
                                    authVM.fetchProfile() // Fetch the latest profile and update state
                                    dismiss()
                                }
                            }
                        })
                        .disabled(viewModel.nickname.isEmpty || viewModel.isLoading)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("프로필 수정")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("취소") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                // Initialize form with existing data
                viewModel.nickname = authVM.currentNickname
                if let age = authVM.age {
                    viewModel.ageString = String(age)
                }
                viewModel.location = authVM.location ?? ""
                viewModel.hobbies = authVM.hobbies ?? ""
            }
            .alert("안내", isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("확인", role: .cancel) { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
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
