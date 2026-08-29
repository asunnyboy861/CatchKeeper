import CoreLocation
import SwiftUI

struct WelcomeView: View {
    let onFinish: () -> Void
    @State private var page = 0

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            if page == 0 {
                welcomePage.transition(.opacity)
            } else {
                permissionPage.transition(.opacity)
            }
        }
    }

    private var welcomePage: some View {
        VStack(spacing: 28) {
            Spacer()
            Text("🎣")
                .font(.system(size: 96))
            Text("CatchKeeper")
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .foregroundStyle(Theme.gold)
            Text("Your private fishing journal")
                .font(.title3)
                .foregroundStyle(Theme.textSecondary)
            Text("No account. No subscription.\nYour spots stay yours.")
                .font(.subheadline)
                .foregroundStyle(Theme.textTertiary)
                .multilineTextAlignment(.center)
            Spacer()
            Button {
                HapticManager.shared.tap(.medium)
                withAnimation { page = 1 }
            } label: {
                Text("Start Logging")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(Theme.gold, in: Capsule())
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 48)
            .accessibilityLabel("Start logging catches")
        }
    }

    private var permissionPage: some View {
        VStack(spacing: 24) {
            Spacer()
            Text("Set up in seconds")
                .font(.system(.title, design: .rounded, weight: .bold))
            Text("CatchKeeper records location and weather automatically. You can also add everything manually.")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            VStack(spacing: 14) {
                permissionRow(icon: "location.fill", title: "Location", detail: "Auto-record where you caught fish", color: Theme.ocean)
                permissionRow(icon: "cloud.sun.fill", title: "Weather", detail: "Temperature, pressure and moon phase", color: Theme.success)
                permissionRow(icon: "camera.fill", title: "Camera", detail: "Attach photos to your catches", color: Theme.gold)
            }
            .padding(.horizontal, 32)

            Text("Permissions are optional — denied access still lets you log catches by hand.")
                .font(.caption)
                .foregroundStyle(Theme.textTertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Spacer()

            VStack(spacing: 12) {
                Button {
                    HapticManager.shared.tap(.medium)
                    LocationManager.shared.requestPermission()
                    withAnimation { onFinish() }
                } label: {
                    Text("Allow Location & Continue")
                        .font(.headline)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Theme.gold, in: Capsule())
                }
                Button {
                    withAnimation { onFinish() }
                } label: {
                    Text("Skip")
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                        .padding(.vertical, 8)
                }
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 48)
        }
    }

    private func permissionRow(icon: String, title: String, detail: String, color: Color) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 44, height: 44)
                .background(Theme.surface, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(Theme.textTertiary)
            }
            Spacer()
        }
        .catchCard()
        .accessibilityElement(children: .combine)
    }
}
