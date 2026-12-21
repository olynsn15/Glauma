import SwiftUI

struct SingleReportExportPage: View {
    let report: ReportData

    private let pageWidth: CGFloat = 700

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                if let patientName = report.patientName {
                    Text(patientName)
                        .font(.system(.title3, weight: .bold))
                }

                if let patientBirthDate = report.patientBirthDate {
                    Text("Birth date: \(patientBirthDate, format: .dateTime.day().month(.wide).year())")
                        .font(.system(.subheadline, weight: .regular))
                }

                Text(report.capturedLine)
                    .font(.system(.subheadline, weight: .regular))
            }
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)

            HStack(spacing: 0) {
                eyePhotoCell(eye: report.left)
                eyePhotoCell(eye: report.right)
            }
            .frame(width: pageWidth)
            .background(Color.white)
            .clipped()

            VStack(alignment: .leading, spacing: 6) {
                Text("AI Disclaimer")
                    .font(.system(.body, weight: .black))
                    .foregroundStyle(Color.black)

//                Text("\(ReportCopy.disclaimer) \(ReportCopy.aiDisclaimer)")
                Text("\(ReportCopy.disclaimer)")
                    .font(.system(.caption,weight: .regular))
                    .foregroundStyle(Color.black.opacity(0.75))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(red: 0.86, green: 0.86, blue: 0.86))
        }
        .frame(width: pageWidth)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }

    @ViewBuilder
    private func eyePhotoCell(eye: EyeReport) -> some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottomLeading) {
                if let image = eye.image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()

                    if let mask = eye.segmentationMask,
                       let roi = eye.roiRectNormalized,
                       let cgImage = image.cgImage,
                       let overlay = SegmentationOverlay.makeImage(
                        from: mask,
                        width: eye.maskWidth,
                        height: eye.maskHeight,
                        canvasSize: CGSize(width: cgImage.width, height: cgImage.height),
                        roiRectNormalized: roi
                       ) {
                        Image(uiImage: overlay)
                            .resizable()
                            .scaledToFill()
                            .frame(width: geometry.size.width, height: geometry.size.height)
                            .clipped()
                    }
                } else {
                    Color(white: 0.94)
                    Text("No Image")
                        .font(.headline)
                        .foregroundStyle(.gray)
                }

                Text("CDR : \(eye.cdrText)")
                    .font(.system(size: 26, weight: .heavy))
                    .foregroundStyle(.white)
                    .padding(16)
                    .shadow(color: .black.opacity(0.85), radius: 4, x: 2, y: 2)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(3.0 / 4.0, contentMode: .fit)
        .clipped()
    }
}
