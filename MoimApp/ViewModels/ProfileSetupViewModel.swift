import SwiftUI
import PhotosUI

@MainActor
final class ProfileSetupViewModel: ObservableObject {
    @Published var imageSelection: PhotosPickerItem? = nil
    @Published var selectedImage: UIImage? = nil
    
    @Published var nickname: String = ""
    @Published var ageString: String = ""
    @Published var location: String = ""
    @Published var hobbies: String = ""
    
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    
    private let api = APIClient.shared
    
    func loadTransferable(from imageSelection: PhotosPickerItem?) {
        guard let imageSelection = imageSelection else { return }
        Task {
            do {
                if let data = try await imageSelection.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    self.selectedImage = uiImage
                }
            } catch {
                self.errorMessage = "이미지를 불러오는 중 오류가 발생했습니다."
            }
        }
    }
    
    func submitProfile() async -> Bool {
        isLoading = true
        errorMessage = nil
        
        var uploadedImageUrl: String? = nil
        
        // 1. 이미지가 선택되었다면 먼저 업로드
        if let selectedImage = selectedImage, let jpegData = selectedImage.jpegData(compressionQuality: 0.7) {
            do {
                let response: UploadResponse = try await api.uploadImage("/uploads", imageData: jpegData)
                uploadedImageUrl = response.url
            } catch {
                errorMessage = "이미지 업로드 실패: \(error.localizedDescription)"
                isLoading = false
                return false
            }
        }
        
        // 2. 프로필 정보 업데이트
        let age = Int(ageString)
        let request = ProfileUpdateRequest(
            nickname: nickname,
            age: age,
            location: location.isEmpty ? nil : location,
            hobbies: hobbies.isEmpty ? nil : hobbies,
            profileImageUrl: uploadedImageUrl
        )
        
        do {
            let response: AuthResponse.UserSummary = try await api.put("/users/me/profile", body: request)
            
            // 프로필 이미지 URL 업데이트 (홈/프로필용 전역 뷰에서 쓰일수 있음)
            await MainActor.run {
                KeychainManager.shared.nickname = response.nickname
            }
            
            isLoading = false
            return true
        } catch {
            errorMessage = "프로필 설정 실패: \(error.localizedDescription)"
            isLoading = false
            return false
        }
    }
}

// MARK: - Models
struct UploadResponse: Codable {
    let url: String
}

struct ProfileUpdateRequest: Codable {
    let nickname: String
    let age: Int?
    let location: String?
    let hobbies: String?
    let profileImageUrl: String?
}
