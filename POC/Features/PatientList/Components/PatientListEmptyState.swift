import SwiftUI

struct PatientListEmptyState: View {
    var body: some View {
        ContentUnavailableView {
            Label("No Patients Yet", systemImage: "person.crop.circle.badge.plus")
        } description: {
            Text("Add a patient to begin a new screening.")
        }
        .foregroundStyle(AppColors.labelSecondary)
        .padding(.horizontal, Layout.horizontalPadding)
    }
}