import SwiftData
import SwiftUI

struct AddPatientView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = AddPatientViewModel()
    @State private var saveError: String?

    var body: some View {
        @Bindable var viewModel = viewModel

        Form {
            Section {
                TextField("Enter patient name", text: $viewModel.fullName)
                    .textContentType(.name)
                    .autocorrectionDisabled()
            } header: {
                Text("Patient Name")
            }

            Section {
                DatePicker(
                    "Patient Birthday",
                    selection: $viewModel.birthDate,
                    in: ...Date.now,
                    displayedComponents: .date
                )
            } header: {
                Text("Patient Birthday")
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppColors.appBackground)
        .navigationTitle("New Patient")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            AppButton(
                title: "Add Patient",
                tint: AppColors.primaryButtons,
                action: savePatient
            )
            .disabled(!viewModel.canSave)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(AppColors.appBackground)
        }
        .alert("Unable to Add Patient", isPresented: Binding(
            get: { saveError != nil },
            set: { if !$0 { saveError = nil } }
        )) {
            Button("OK", role: .cancel) {
                saveError = nil
            }
        } message: {
            Text(saveError ?? "Please try again.")
        }
    }

    private func savePatient() {
        do {
            try viewModel.save(in: modelContext)
            dismiss()
        } catch {
            saveError = error.localizedDescription
        }
    }
}
