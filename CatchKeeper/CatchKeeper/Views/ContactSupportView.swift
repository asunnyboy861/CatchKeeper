import SwiftUI

struct FeedbackRequest: Codable {
    let name: String
    let email: String
    let subject: String
    let message: String
    let app_name: String
}

struct ContactSupportView: View {
    @State private var selectedSubject: FeedbackSubject = .general
    @State private var customSubject = ""
    @State private var name = ""
    @State private var email = ""
    @State private var message = ""
    @State private var isSubmitting = false
    @State private var submitStatus: SubmitStatus?
    @FocusState private var messageFocused: Bool

    private let backendURL = URL(string: "https://feedback-board.iocompile67692.workers.dev/api/feedback")!
    private let maxMessageLength = 1000

    enum FeedbackSubject: String, CaseIterable, Identifiable {
        case general = "General"
        case feature = "Feature Suggestion"
        case bug = "Bug Report"
        case usage = "Usage Question"
        case performance = "Performance Issue"
        case ui = "UI Improvement"
        case other = "Other"

        var id: String { rawValue }

        var icon: String {
            switch self {
            case .general: return "bubble.left.fill"
            case .feature: return "lightbulb.fill"
            case .bug: return "ant.fill"
            case .usage: return "questionmark.circle.fill"
            case .performance: return "gauge.with.dots.needle.67percent"
            case .ui: return "paintpalette.fill"
            case .other: return "ellipsis.circle.fill"
            }
        }
    }

    enum SubmitStatus {
        case success
        case failure(String)
    }

    private var isFormValid: Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        let trimmedEmail = email.trimmingCharacters(in: .whitespaces)
        let trimmedMessage = message.trimmingCharacters(in: .whitespaces)
        let effectiveSubject = selectedSubject == .other ? customSubject.trimmingCharacters(in: .whitespaces) : selectedSubject.rawValue
        return !trimmedName.isEmpty
            && isValidEmail(trimmedEmail)
            && !trimmedMessage.isEmpty
            && !effectiveSubject.isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                subjectSection
                nameField
                emailField
                messageField
                submitButton
                privacyMicrocopy
                statusBanner
            }
            .padding(20)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background)
        .navigationTitle("Contact Support")
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
    }

    private var subjectSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What's this about?")
                .font(.headline)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach([FeedbackSubject.general, .feature, .bug, .usage, .performance, .ui]) { subject in
                    subjectTile(subject)
                }
            }
            subjectTile(.other)
            if selectedSubject == .other {
                TextField("Describe your topic…", text: $customSubject)
                    .textFieldStyle(.roundedBorder)
            }
        }
    }

    private func subjectTile(_ subject: FeedbackSubject) -> some View {
        let isSelected = selectedSubject == subject
        return Button {
            HapticManager.shared.selectionTick()
            selectedSubject = subject
        } label: {
            VStack(spacing: 6) {
                HStack {
                    Spacer()
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption2)
                            .foregroundStyle(Theme.gold)
                    }
                }
                .frame(height: 10)
                Image(systemName: subject.icon)
                    .font(.title3)
                    .foregroundStyle(isSelected ? .black : Theme.textSecondary)
                Text(subject.rawValue)
                    .font(.caption)
                    .foregroundStyle(isSelected ? .black : .primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .padding(.horizontal, 8)
            .background(
                isSelected ? Theme.gold : Theme.surface,
                in: Theme.cardShape
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isSelected ? Theme.gold : Theme.textTertiary.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Subject: \(subject.rawValue)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var nameField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Name")
                .font(.caption)
                .foregroundStyle(Theme.textTertiary)
            TextField("Your name", text: $name)
                .textFieldStyle(.roundedBorder)
        }
    }

    private var emailField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Email")
                .font(.caption)
                .foregroundStyle(Theme.textTertiary)
            TextField("yourname@example.com", text: $email)
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .textFieldStyle(.roundedBorder)
        }
    }

    private var messageField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Message")
                .font(.caption)
                .foregroundStyle(Theme.textTertiary)
            TextField("Tell us what's on your mind…", text: $message, axis: .vertical)
                .lineLimit(6...10)
                .textFieldStyle(.roundedBorder)
                .focused($messageFocused)
                .onChange(of: message) { _, newValue in
                    if newValue.count > maxMessageLength {
                        message = String(newValue.prefix(maxMessageLength))
                    }
                }
            Text("\(message.count) / \(maxMessageLength)")
                .font(.caption2)
                .foregroundStyle(Theme.textTertiary)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private var submitButton: some View {
        Button {
            submit()
        } label: {
            HStack {
                if isSubmitting {
                    ProgressView()
                        .tint(.black)
                } else {
                    Text("Submit")
                        .font(.headline)
                }
            }
            .foregroundStyle(isFormValid ? .black : Theme.textTertiary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isFormValid ? Theme.gold : Theme.surface, in: Capsule())
        }
        .disabled(!isFormValid || isSubmitting)
        .accessibilityLabel("Submit feedback")
    }

    private var privacyMicrocopy: some View {
        Text("We only use your email to respond to this feedback.")
            .font(.caption2)
            .foregroundStyle(Theme.textTertiary)
            .frame(maxWidth: .infinity, alignment: .center)
    }

    @ViewBuilder
    private var statusBanner: some View {
        if let status = submitStatus {
            switch status {
            case .success:
                Label("Thank you! Your feedback has been sent.", systemImage: "checkmark.circle.fill")
                    .font(.callout)
                    .foregroundStyle(Theme.success)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Theme.surface, in: Theme.cardShape)
            case .failure(let errorText):
                Label(errorText, systemImage: "exclamationmark.triangle.fill")
                    .font(.callout)
                    .foregroundStyle(.orange)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Theme.surface, in: Theme.cardShape)
            }
        }
    }

    private func isValidEmail(_ value: String) -> Bool {
        value.contains("@") && value.contains(".") && !value.hasPrefix("@") && !value.hasSuffix(".")
    }

    private func submit() {
        let effectiveSubject = selectedSubject == .other ? customSubject.trimmingCharacters(in: .whitespaces) : selectedSubject.rawValue
        let request = FeedbackRequest(
            name: name.trimmingCharacters(in: .whitespaces),
            email: email.trimmingCharacters(in: .whitespaces),
            subject: effectiveSubject,
            message: message.trimmingCharacters(in: .whitespaces),
            app_name: "CatchKeeper"
        )

        isSubmitting = true
        submitStatus = nil

        Task {
            do {
                var urlRequest = URLRequest(url: backendURL)
                urlRequest.httpMethod = "POST"
                urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
                urlRequest.timeoutInterval = 30
                urlRequest.httpBody = try JSONEncoder().encode(request)

                let (data, response) = try await URLSession.shared.data(for: urlRequest)
                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                    submitStatus = .success
                    HapticManager.shared.success()
                    clearForm()
                } else {
                    let errorText = extractError(from: data) ?? "Something went wrong. Please try again."
                    submitStatus = .failure(errorText)
                }
            } catch {
                submitStatus = .failure("Network error. Please check your connection and try again.")
            }
            isSubmitting = false
        }
    }

    private func extractError(from data: Data) -> String? {
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let errorText = json["error"] as? String {
            return errorText
        }
        return nil
    }

    private func clearForm() {
        name = ""
        email = ""
        message = ""
        customSubject = ""
        selectedSubject = .general
    }
}
