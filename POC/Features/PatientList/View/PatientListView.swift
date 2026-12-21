import SwiftData
import SwiftUI

struct PatientListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Patient.createdAt, order: .reverse)
    private var patients: [Patient]
    @State private var isShowingAddPatient = false
    @State private var isShowingUpdatePatient = false
    @State private var patientToDelete: Patient?
    @State private var patientToUpdate: Patient?

    var body: some View {
        NavigationStack {
            Group {
                if patients.isEmpty {
                    PatientListEmptyState()
                } else {
                    List {
                        ForEach(patients) { patient in
                            NavigationLink {
                                PatientDetailView(patient: patient)
                            } label: {
                                PatientListRow(
                                    fullName: patient.fullName,
                                    lastCheck: patient.scans
                                        .map(\.capturedAt)
                                        .max()
                                )
                            }
                            .buttonStyle(.plain)
                            .listRowSeparator(.hidden)
                            .listRowBackground(AppColors.appBackground)
                            .swipeActions(edge: .leading, allowsFullSwipe: false) {
                                Button {
                                    patientToUpdate = patient
                                    isShowingUpdatePatient = true
                                } label: {
                                    Label("Update", systemImage: "pencil")
                                }
                                .tint(AppColors.primaryButtons)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    patientToDelete = patient
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(AppColors.appBackground)
            .navigationTitle("Patient List")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        AddPatientView()
                    } label: {
                        Label("Add Patient", systemImage: "plus")
                    }
                    .labelStyle(.iconOnly)
                }
            }
            .safeAreaInset(edge: .bottom) {
                AppButton(
                    title: "Add Patient",
                    tint: AppColors.primaryButtons,
                    action: { isShowingAddPatient = true }
                )
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(AppColors.appBackground)
            }
            .navigationDestination(isPresented: $isShowingAddPatient) {
                AddPatientView()
            }
            .navigationDestination(isPresented: $isShowingUpdatePatient) {
                if let patientToUpdate {
                    UpdatePatientView(patient: patientToUpdate)
                }
            }
            .confirmationDialog(
                "Delete Patient?",
                isPresented: Binding(
                    get: { patientToDelete != nil },
                    set: { if !$0 { patientToDelete = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive, action: deletePatient)
                Button("Cancel", role: .cancel) {
                    patientToDelete = nil
                }
            } message: {
                Text("This also deletes all scans for this patient.")
            }
        }
    }

    private func deletePatient() {
        guard let patient = patientToDelete else { return }

        modelContext.delete(patient)
        patientToDelete = nil
    }
}

#Preview {
    PatientListView()
        .modelContainer(for: [Patient.self, PatientScan.self], inMemory: true)
}