import SwiftUI
import UIKit

enum ShareCardGenerator {
    static func generate(for catchItem: Catch) -> UIImage {
        let size = CGSize(width: 1080, height: 1920)
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { context in
            let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: [
                    UIColor(red: 0.04, green: 0.09, blue: 0.16, alpha: 1).cgColor,
                    UIColor(red: 0.1, green: 0.2, blue: 0.35, alpha: 1).cgColor
                ] as CFArray,
                locations: [0, 1]
            )!
            context.cgContext.drawLinearGradient(
                gradient,
                start: .zero,
                end: CGPoint(x: 0, y: size.height),
                options: []
            )

            if let photoData = catchItem.photoData, let photo = UIImage(data: photoData) {
                let photoRect = CGRect(x: 90, y: 180, width: 900, height: 900)
                let clippedPath = UIBezierPath(roundedRect: photoRect, cornerRadius: 48)
                context.cgContext.saveGState()
                clippedPath.addClip()
                drawImageCroppedToFill(photo, in: photoRect)
                context.cgContext.restoreGState()
            } else {
                let placeholder = NSAttributedString(
                    string: "🐟",
                    attributes: [.font: UIFont.systemFont(ofSize: 420)]
                )
                placeholder.draw(at: CGPoint(x: 330, y: 420))
            }

            let speciesText = NSAttributedString(
                string: catchItem.speciesName,
                attributes: [
                    .font: UIFont.systemFont(ofSize: 72, weight: .bold),
                    .foregroundColor: UIColor.white
                ]
            )
            speciesText.draw(at: CGPoint(x: 90, y: 1140))

            if let weight = catchItem.weight {
                let weightText = NSAttributedString(
                    string: String(format: "%.1f lbs", weight),
                    attributes: [
                        .font: UIFont.systemFont(ofSize: 96, weight: .heavy),
                        .foregroundColor: UIColor(red: 1, green: 0.84, blue: 0, alpha: 1)
                    ]
                )
                weightText.draw(at: CGPoint(x: 90, y: 1240))
            }

            let dateFormatter = DateFormatter()
            dateFormatter.dateStyle = .medium
            dateFormatter.timeStyle = .none
            let dateText = NSAttributedString(
                string: dateFormatter.string(from: catchItem.date),
                attributes: [
                    .font: UIFont.systemFont(ofSize: 36, weight: .medium),
                    .foregroundColor: UIColor.lightGray
                ]
            )
            dateText.draw(at: CGPoint(x: 90, y: 1400))

            var weatherParts: [String] = []
            if let temp = catchItem.temperature {
                weatherParts.append(String(format: "%.0f°F", temp))
            }
            if let pressure = catchItem.pressure {
                weatherParts.append(String(format: "%.0f hPa", pressure))
            }
            if let moon = catchItem.moonPhaseName {
                weatherParts.append("🌙 \(moon)")
            }
            if !weatherParts.isEmpty {
                let weatherText = NSAttributedString(
                    string: weatherParts.joined(separator: "   "),
                    attributes: [
                        .font: UIFont.systemFont(ofSize: 36, weight: .medium),
                        .foregroundColor: UIColor.lightGray
                    ]
                )
                weatherText.draw(at: CGPoint(x: 90, y: 1470))
            }

            let brandText = NSAttributedString(
                string: "CatchKeeper",
                attributes: [
                    .font: UIFont.systemFont(ofSize: 32, weight: .semibold),
                    .foregroundColor: UIColor.white.withAlphaComponent(0.7)
                ]
            )
            brandText.draw(at: CGPoint(x: 90, y: 1800))
        }
    }

    private static func drawImageCroppedToFill(_ image: UIImage, in rect: CGRect) {
        let imageSize = image.size
        guard imageSize.width > 0, imageSize.height > 0 else {
            image.draw(in: rect)
            return
        }
        let scale = max(rect.width / imageSize.width, rect.height / imageSize.height)
        let scaledSize = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)
        let origin = CGPoint(
            x: rect.origin.x + (rect.width - scaledSize.width) / 2,
            y: rect.origin.y + (rect.height - scaledSize.height) / 2
        )
        image.draw(in: CGRect(origin: origin, size: scaledSize))
    }
}
