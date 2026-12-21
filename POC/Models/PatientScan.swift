import Foundation
import SwiftData
import UIKit

@Model
final class PatientScan {
    @Attribute(.unique) var id: UUID
    var capturedAt: Date

    @Attribute(.externalStorage) var leftImageData: Data?
    @Attribute(.externalStorage) var rightImageData: Data?
    @Attribute(.externalStorage) var leftAnnotatedImageData: Data?
    @Attribute(.externalStorage) var rightAnnotatedImageData: Data?

    var leftVCDR: Double?
    var rightVCDR: Double?
    var leftStatus: String
    var rightStatus: String

    var patient: Patient?

    init(
        id: UUID = UUID(),
        capturedAt: Date = .now,
        leftImageData: Data?,
        rightImageData: Data?,
        leftAnnotatedImageData: Data? = nil,
        rightAnnotatedImageData: Data? = nil,
        leftVCDR: Double?,
        rightVCDR: Double?,
        leftStatus: String,
        rightStatus: String
    ) {
        self.id = id
        self.capturedAt = capturedAt
        self.leftImageData = leftImageData
        self.rightImageData = rightImageData
        self.leftAnnotatedImageData = leftAnnotatedImageData
        self.rightAnnotatedImageData = rightAnnotatedImageData
        self.leftVCDR = leftVCDR
        self.rightVCDR = rightVCDR
        self.leftStatus = leftStatus
        self.rightStatus = rightStatus
    }

    convenience init(session: ScreeningSession) {
        self.init(
            capturedAt: session.examDate,
            leftImageData: session.leftEye.image?.jpegData(compressionQuality: 0.85),
            rightImageData: session.rightEye.image?.jpegData(compressionQuality: 0.85),
            leftAnnotatedImageData: Self.annotatedImageData(for: session.leftEye),
            rightAnnotatedImageData: Self.annotatedImageData(for: session.rightEye),
            leftVCDR: session.leftEye.verticalCDR,
            rightVCDR: session.rightEye.verticalCDR,
            leftStatus: session.leftEye.verticalCDR == nil ? "unavailable" : "available",
            rightStatus: session.rightEye.verticalCDR == nil ? "unavailable" : "available"
        )
    }

    var leftImage: UIImage? {
        leftImageData.flatMap(UIImage.init(data:))
    }

    var rightImage: UIImage? {
        rightImageData.flatMap(UIImage.init(data:))
    }

    var leftDisplayImage: UIImage? {
        leftAnnotatedImageData.flatMap(UIImage.init(data:)) ?? leftImage
    }

    var rightDisplayImage: UIImage? {
        rightAnnotatedImageData.flatMap(UIImage.init(data:)) ?? rightImage
    }

    private static func annotatedImageData(for record: EyeExaminationRecord) -> Data? {
        guard let image = record.image,
              let segmentation = record.segmentationResult,
              let roi = segmentation.roiRectNormalized,
              let cgImage = image.cgImage,
              let overlay = SegmentationOverlay.makeImage(
                from: segmentation.mask,
                width: segmentation.width,
                height: segmentation.height,
                canvasSize: CGSize(width: cgImage.width, height: cgImage.height),
                roiRectNormalized: roi
              ) else {
            return imageData(for: record.image)
        }

        let format = UIGraphicsImageRendererFormat()
        format.scale = image.scale
        format.opaque = true

        let annotatedImage = UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
            overlay.draw(in: CGRect(origin: .zero, size: image.size))
        }

        return annotatedImage.jpegData(compressionQuality: 0.85)
    }

    private static func imageData(for image: UIImage?) -> Data? {
        image?.jpegData(compressionQuality: 0.85)
    }
}
