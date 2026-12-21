import SwiftUI

struct PatientHeaderCard: View {
    let fullName: String
    let birthDate: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text(fullName)
                .font(.title3.weight(.semibold))
                .foregroundStyle(AppColors.labelPrimary)

            VStack(alignment: .leading, spacing: 2) {
                Text("Birthdate")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppColors.labelSecondary)

                Text(birthDate, format: .dateTime.day().month(.wide).year())
                    .font(.subheadline)
                    .foregroundStyle(AppColors.labelPrimary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(AppColors.cardFills, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}