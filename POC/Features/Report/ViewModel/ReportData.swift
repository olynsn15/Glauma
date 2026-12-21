
//
//  ReportData.swift
//  POC
//
//  Created by Harley Ganisson on 20/10/26.
//

import Foundation
import UIKit

struct EyeReport: Identifiable {
    let side: EyeSide
    let cdr: Double?
    let status: CDRStatus
    let image: UIImage?
    let segmentationMask: [UInt8]?
    let maskWidth: Int
    let maskHeight: Int
    let roiRectNormalized: CGRect?

    let debugStages: [String: UIImage]
    let confidence: Double?

    init(
        side: EyeSide,
        cdr: Double?,
        thresholds: CDRThresholds = .standard,
        image: UIImage? = nil,
        segmentationMask: [UInt8]? = nil,
        maskWidth: Int = 512,
        maskHeight: Int = 512,
        roiRectNormalized: CGRect? = nil,
        debugStages: [String: UIImage] = [:],
        confidence: Double? = nil
    ) {
        self.side = side
        self.cdr = cdr
        self.status = CDRStatus(cdr: cdr, thresholds: thresholds)
        self.image = image
        self.segmentationMask = segmentationMask
        self.maskWidth = maskWidth
        self.maskHeight = maskHeight
        self.roiRectNormalized = roiRectNormalized
        self.debugStages = debugStages
        self.confidence = confidence
    }

    var id: EyeSide { side }
    var cdrText: String {
        cdr.map { String(format: "%.2f", $0) } ?? "—"
    }

    /// The segmentation mask is generated from this square model input, not
    /// from the original 3:4 camera photo.
    var segmentationReferenceImage: UIImage? {
        debugStages["7. Final input 512x512"]
    }
}

struct ReportRecommendation: Equatable {
    let title: String
    let message: String
}

/// Plain value type holding everything the report screens and JPG exports need.
struct ReportData {
    let patientName: String?
    let patientBirthDate: Date?
    let capturedLine: String
    let left: EyeReport
    let right: EyeReport

    var overall: CDRStatus {
        max(left.status, right.status)
    }

    func eye(_ side: EyeSide) -> EyeReport {
        side == .left ? left : right
    }

    static func make(
        session: ScreeningSession,
        patientName: String? = nil,
        patientBirthDate: Date? = nil,
        thresholds: CDRThresholds = .standard
    ) -> ReportData {

        func report(
            _ side: EyeSide,
            _ record: EyeExaminationRecord
        ) -> EyeReport {
            let cdr = record.verticalCDR
            let result = record.segmentationResult

            return EyeReport(
                side: side,
                cdr: cdr,
                thresholds: thresholds,
                image: record.image,
                segmentationMask: result?.mask,
                maskWidth: result?.width ?? 512,
                maskHeight: result?.height ?? 512,
                roiRectNormalized: result?.roiRectNormalized,
                debugStages: record.debugStages,
                confidence: record.confidence
            )
        }

        let formatter = DateFormatter()
        formatter.locale = .autoupdatingCurrent
        formatter.dateStyle = .medium
        formatter.timeStyle = .short

        let date = formatter.string(from: session.examDate)

        let capturedLine = String(
            localized: "Captured %@"
        )

        let formattedCapturedLine = String.localizedStringWithFormat(
            capturedLine,
            date
        )

        return ReportData(
            patientName: patientName,
            patientBirthDate: patientBirthDate,
            capturedLine: formattedCapturedLine,
            left: report(.left, session.leftEye),
            right: report(.right, session.rightEye)
        )
    }

    static func make(
        scan: PatientScan,
        patientName: String?,
        patientBirthDate: Date?,
        thresholds: CDRThresholds = .standard
    ) -> ReportData {
        let capture = scan.capturedAt.formatted(date: .abbreviated, time: .shortened)

        return ReportData(
            patientName: patientName,
            patientBirthDate: patientBirthDate,
            capturedLine: String(localized: "Captured \(capture)"),
            left: EyeReport(
                side: .left,
                cdr: scan.leftVCDR,
                thresholds: thresholds,
                image: scan.leftDisplayImage
            ),
            right: EyeReport(
                side: .right,
                cdr: scan.rightVCDR,
                thresholds: thresholds,
                image: scan.rightDisplayImage
            )
        )
    }

    // MARK: - Recommended next step (follows the worse eye)

    var recommendation: ReportRecommendation {

        if left.status == .unavailable && right.status == .unavailable {
            return ReportRecommendation(
                title: String(localized: "vCDR Not Detected"),
                message: String(localized: "Retake photos of both eyes to get a screening result.")
            )
        }

        if left.status == .unavailable || right.status == .unavailable {
            return ReportRecommendation(
                title: CDRStatus.unavailable.nextStepTitle,
                message: CDRStatus.unavailable.nextStepBody
            )
        }

        if left.status == .normal && right.status == .normal {
            return ReportRecommendation(
                title: String(localized: "Both Eyes Within Normal Range"),
                message: String(localized: "Continue with routine eye exams.")
            )
        }

        guard overall == .suspect || overall == .highRisk else {
            return ReportRecommendation(
                title: overall.nextStepTitle,
                message: overall.nextStepBody
            )
        }

        let flagged = [left, right].filter { $0.status == overall }

        let side = flagged.first?.side == .left
            ? String(localized: "Left Eye")
            : String(localized: "Right Eye")

        let titleFormat = String(
            localized: "Elevated vCDR Detected on %@"
        )

        let title = String.localizedStringWithFormat(
            titleFormat,
            side
        )

        return ReportRecommendation(
            title: title,
            message: String(localized: "Schedule a more detailed eye exam and discuss follow-ups with an eye specialist.")
        )
    }
}

#if DEBUG
extension ReportData {
    static let sample = ReportData(
        patientName: nil,
        patientBirthDate: nil,
        capturedLine: String.localizedStringWithFormat(
            String(localized: "Captured %@"),
            "17 Oct 2026, 9:38 AM"
        ),
        left: EyeReport(side: .left, cdr: 0.60),
        right: EyeReport(side: .right, cdr: 0.42)
    )
}
#endif
