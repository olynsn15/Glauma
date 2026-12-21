import Foundation
import SwiftData
import UIKit

@Model
final class PatientScan {
    @Attribute(.unique) var id: UUID
    var capturedAt: Date

    @Attribute(.externalStorage) var leftImageData: Data?
    @Attribute(.externalStorage) var rightImageData: Data?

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
        leftVCDR: Double?,
        rightVCDR: Double?,
        leftStatus: String,
        rightStatus: String
    ) {
        self.id = id
        self.capturedAt = capturedAt
        self.leftImageData = leftImageData
        self.rightImageData = rightImageData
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
}