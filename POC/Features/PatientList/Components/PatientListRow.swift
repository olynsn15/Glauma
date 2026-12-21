import SwiftUI

struct PatientListRow: View {
    let fullName: String
    let lastCheck: Date?

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(fullName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColors.labelPrimary)

                Label {
                    if let lastCheck {
                        Text(lastCheck, format: .dateTime.day().month(.abbreviated).year())
                    } else {
                        Text("No scans yet")
                    }
                } icon: {
                    Image(systemName: "clock.fill")
                }
                .font(.caption)
                .foregroundStyle(AppColors.labelSecondary)
            }

            Spacer(minLength: 8)

            Image(systemName: "chevron.right")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(AppColors.primaryButtons)
                .accessibilityHidden(true)
        }
        .padding(16)
        .background(AppColors.cardFills, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}