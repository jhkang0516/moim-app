import SwiftUI

struct SMSVerifyView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isCodeFocused: Bool

    var body: some View {
        ZStack {
            Color.moimLightBg.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                VStack(spacing: 12) {
                    Image(systemName: "phone.badge.checkmark")
                        .font(.system(size: 44))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.moimSecondary, .moimPrimary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    Text(authVM.smsStep == .enterPhone ? "전화번호 입력" : "인증코드 입력")
                        .font(.moimTitle)
                        .foregroundColor(.moimText)

                    Text(authVM.smsStep == .enterPhone
                         ? "문자로 인증코드를 보내드릴게요"
                         : "\(authVM.phoneNumber)로 전송된\n인증코드를 입력해주세요")
                        .font(.moimBody)
                        .foregroundColor(.moimTextSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 40)
                .padding(.bottom, 40)

                // Input Area
                VStack(spacing: 24) {
                    if authVM.smsStep == .enterPhone {
                        phoneInputSection
                    } else {
                        codeInputSection
                    }
                }
                .padding(.horizontal, 28)

                Spacer()

                // Action button
                VStack(spacing: 16) {
                    if let error = authVM.errorMessage {
                        Text(error)
                            .font(.moimCaption)
                            .foregroundColor(.moimFull)
                            .transition(.opacity)
                    }

                    MoimButton(
                        title: authVM.smsStep == .enterPhone ? "인증코드 받기" : "확인",
                        gradient: LinearGradient(
                            colors: [.moimSecondary, .moimSecondary.opacity(0.85)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        isLoading: authVM.isLoading
                    ) {
                        if authVM.smsStep == .enterPhone {
                            authVM.requestSmsCode()
                        } else {
                            authVM.verifySmsCode()
                        }
                    }
                    .padding(.horizontal, 28)
                }
                .padding(.bottom, 40)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    if authVM.smsStep == .enterCode {
                        authVM.smsStep = .enterPhone
                        authVM.smsCode = ""
                        authVM.errorMessage = nil
                    } else {
                        dismiss()
                    }
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.moimText)
                }
            }
        }
    }

    // MARK: - Phone Input
    private var phoneInputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("전화번호")
                .font(.moimCallout)
                .foregroundColor(.moimTextSecondary)

            HStack(spacing: 12) {
                Text("🇰🇷 +82")
                    .font(.moimBody)
                    .foregroundColor(.moimTextSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 14)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                TextField("010-1234-5678", text: $authVM.phoneNumber)
                    .font(.moimBody)
                    .keyboardType(.phonePad)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(Color.moimSecondary.opacity(0.2), lineWidth: 1)
                    )
            }
        }
    }

    // MARK: - Code Input
    private var codeInputSection: some View {
        VStack(spacing: 20) {
            // Code digits
            HStack(spacing: 12) {
                ForEach(0..<6, id: \.self) { index in
                    let digit = index < authVM.smsCode.count
                        ? String(authVM.smsCode[authVM.smsCode.index(authVM.smsCode.startIndex, offsetBy: index)])
                        : ""

                    Text(digit)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.moimText)
                        .frame(width: 46, height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color.white)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(
                                    digit.isEmpty ? Color.moimTextSecondary.opacity(0.15) : Color.moimSecondary,
                                    lineWidth: digit.isEmpty ? 1 : 2
                                )
                        )
                        .scaleEffect(digit.isEmpty ? 1.0 : 1.05)
                        .animation(.spring(response: 0.2), value: digit)
                }
            }

            // Hidden TextField
            TextField("", text: $authVM.smsCode)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($isCodeFocused)
                .frame(width: 0, height: 0)
                .opacity(0)
                .onChange(of: authVM.smsCode) { _, newValue in
                    if newValue.count > 6 {
                        authVM.smsCode = String(newValue.prefix(6))
                    }
                }

            if !authVM.smsMessage.isEmpty {
                Text(authVM.smsMessage)
                    .font(.moimCaption)
                    .foregroundColor(.moimOpen)
            }

            Button(action: {
                authVM.requestSmsCode()
            }) {
                Text("인증코드 재전송")
                    .font(.moimCallout)
                    .foregroundColor(.moimSecondary)
            }
        }
        .onAppear {
            isCodeFocused = true
        }
        .onTapGesture {
            isCodeFocused = true
        }
    }
}
