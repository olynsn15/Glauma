import SwiftData
import SwiftUI

struct UpdatePatientView: View {
    let patient: Patient

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: UpdatePatientViewModel
    @State private var saveError: String?

    init(patient: Patient) {
        self.patient = patient
        _viewModel = State(initialValue: UpdatePatientViewModel(patient: patient))
    }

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
                .datePickerStyle(.compact)
            } header: {
                Text("Patient Birthday")
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppColors.appBackground)
        .navigationTitle("Update Patient")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            AppButton(
                title: "Update Patient",
                tint: AppColors.primaryButtons,
                action: updatePatient
            )
            .disabled(!viewModel.canSave)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(AppColors.appBackground)
        }
        .alert("Unable to Update Patient", isPresented: Binding(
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

    private func updatePatient() {
        do {
            try viewModel.update(patient, in: modelContext)
            dismiss()
        } catch {
            saveError = error.localizedDescription
        }
    }
}
