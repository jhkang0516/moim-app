import SwiftUI

struct CreateMeetupView: View {
    @StateObject private var viewModel = CreateMeetupViewModel()
    @Environment(\.dismiss) private var dismiss
    var onCreated: (() -> Void)?

    var body: some View {
        NavigationStack {
            ZStack {
                Color.moimLightBg.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Title
                        inputSection(title: "모임 이름", icon: "pencil.circle.fill") {
                            TextField("감튀 한잔 모임", text: $viewModel.title)
                                .font(.moimBody)
                                .padding(14)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }

                        // Category
                        inputSection(title: "카테고리", icon: "tag.circle.fill") {
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                                ForEach(ActivityCategory.allCases) { category in
                                    Button(action: {
                                        withAnimation(.spring(response: 0.3)) {
                                            viewModel.selectedCategory = category
                                        }
                                    }) {
                                        VStack(spacing: 6) {
                                            Text(category.emoji)
                                                .font(.system(size: 28))
                                            Text(category.displayName)
                                                .font(.moimCaption2)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            viewModel.selectedCategory == category
                                                ? Color.categoryColor(category).opacity(0.15)
                                                : Color.white
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .strokeBorder(
                                                    viewModel.selectedCategory == category
                                                        ? Color.categoryColor(category)
                                                        : Color.clear,
                                                    lineWidth: 2
                                                )
                                        )
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    }
                                    .foregroundColor(.moimText)
                                }
                            }
                        }

                        // Location
                        inputSection(title: "장소", icon: "mappin.circle.fill") {
                            TextField("강남역 2번 출구 앞", text: $viewModel.locationName)
                                .font(.moimBody)
                                .padding(14)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                            HStack(spacing: 10) {
                                TextField("위도 (선택)", text: $viewModel.latitude)
                                    .font(.moimCaption)
                                    .keyboardType(.decimalPad)
                                    .padding(10)
                                    .background(Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                                TextField("경도 (선택)", text: $viewModel.longitude)
                                    .font(.moimCaption)
                                    .keyboardType(.decimalPad)
                                    .padding(10)
                                    .background(Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                        }

                        // Date & Time
                        inputSection(title: "일시", icon: "calendar.circle.fill") {
                            DatePicker(
                                "",
                                selection: $viewModel.startDate,
                                in: Date()...,
                                displayedComponents: [.date, .hourAndMinute]
                            )
                            .datePickerStyle(.graphical)
                            .tint(.moimPrimary)
                            .padding(12)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }

                        // Max Participants
                        inputSection(title: "최대 인원", icon: "person.2.circle.fill") {
                            HStack {
                                Text("\(viewModel.maxParticipants)명")
                                    .font(.moimTitle2)
                                    .foregroundColor(.moimText)
                                    .frame(width: 60)

                                Slider(
                                    value: Binding(
                                        get: { Double(viewModel.maxParticipants) },
                                        set: { viewModel.maxParticipants = Int($0) }
                                    ),
                                    in: 2...30,
                                    step: 1
                                )
                                .tint(.moimPrimary)
                            }
                            .padding(14)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }

                        // Description
                        inputSection(title: "설명 (선택)", icon: "text.alignleft") {
                            TextEditor(text: $viewModel.description)
                                .font(.moimBody)
                                .frame(minHeight: 80)
                                .padding(10)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .scrollContentBackground(.hidden)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 100)
                }

                // Bottom Create Button
                VStack {
                    Spacer()
                    VStack(spacing: 0) {
                        Divider()
                        if let error = viewModel.errorMessage {
                            Text(error)
                                .font(.moimCaption)
                                .foregroundColor(.moimFull)
                                .padding(.top, 8)
                        }
                        MoimButton(
                            title: "모임 만들기 ✨",
                            isLoading: viewModel.isLoading
                        ) {
                            viewModel.createMeetup()
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                    }
                    .background(.ultraThinMaterial)
                }
            }
            .navigationTitle("새 모임")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.moimText)
                    }
                }
            }
            .onChange(of: viewModel.isCreated) { _, created in
                if created {
                    onCreated?()
                    dismiss()
                }
            }
        }
    }

    // MARK: - Input Section
    private func inputSection<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.moimCallout)
                .foregroundColor(.moimText)
            content()
        }
    }
}
