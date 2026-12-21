import SwiftUI

struct PatientScanCard: View {
    let scan: PatientScan

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label {
                Text(scan.capturedAt, format: .dateTime.day().month(.abbreviated).year())
            } icon: {
                Image(systemName: "clock.fill")
            }
            .font(.caption)
            .foregroundStyle(AppColors.labelSecondary)

            HStack(alignment: .top, spacing: 16) {
                PatientEyeScanTile(
                    title: "Left Eye",
                    shorthand: "OS",
                    image: scan.leftDisplayImage,
                    vcdr: scan.leftVCDR
                )

                PatientEyeScanTile(
                    title: "Right Eye",
                    shorthand: "OD",
                    image: scan.rightDisplayImage,
                    vcdr: scan.rightVCDR
                )
            }
        }
        .padding(16)
        .background(AppColors.cardFills, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

private struct PatientEyeScanTile: View {
    let title: LocalizedStringKey
    let shorthand: String
    let image: UIImage?
    let vcdr: Double?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AppColors.labelPrimary)

                Spacer(minLength: 4)

                Text(shorthand)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppColors.labelSecondary)
            }

            Group {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Color(.tertiarySystemFill)
                        .overlay {
                            Image(systemName: "photo")
                                .foregroundStyle(AppColors.labelSecondary)
                        }
                }
            }
            .frame(maxWidth: .infinity)
            .aspectRatio(3.0 / 4.0, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            HStack(alignment: .lastTextBaseline) {
                Text("vCDR")
                    .font(.subheadline)
                    .foregroundStyle(AppColors.labelSecondary)

                Spacer(minLength: 4)

                if let vcdr {
                    Text(vcdr, format: .number.precision(.fractionLength(2)))
                        .font(.title2.weight(.bold))
                        .foregroundStyle(vcdr >= 0.6 ? AppColors.suspect : AppColors.normal)
                } else {
                    Text("—")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(AppColors.labelSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
