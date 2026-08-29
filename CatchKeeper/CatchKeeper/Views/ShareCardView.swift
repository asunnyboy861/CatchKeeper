import SwiftUI

struct ShareCardView: View {
    @Environment(\.dismiss) private var dismiss
    let catchItem: Catch
    @State private var cardImage: UIImage?
    @State private var showShareSheet = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if let cardImage {
                    Image(uiImage: cardImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 480)
                        .clipShape(Theme.cardShape)
                        .accessibilityLabel("Location-safe share card preview")
                } else {
                    ProgressView("Generating card…")
                }
                Text("Your spot stays secret — no location, no coordinates, no exact time.")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding()
            .background(Theme.background)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Share") {
                        showShareSheet = true
                    }
                    .disabled(cardImage == nil)
                    .accessibilityLabel("Share card")
                }
            }
            .task {
                cardImage = ShareCardGenerator.generate(for: catchItem)
            }
            .sheet(isPresented: $showShareSheet) {
                if let cardImage {
                    ShareSheet(items: [cardImage])
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
