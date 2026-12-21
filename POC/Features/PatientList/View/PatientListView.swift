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
    @State private var navigationPath = NavigationPath()

    var body: some View {
        NavigationStack(path: $navigationPath) {
            Group {
                if patients.isEmpty {
                    PatientListEmptyState()
                } else {
                    List {
                        ForEach(patients) { patient in
                            NavigationLink(value: patient.id) {
                                PatientListRow(
                                    fullName: patient.fullName,
                                    lastCheck: patient.scans
                                        .map(\.capturedAt)
                                        .max()
                                )
                            }
                            .buttonStyle(.plain)
                            .navigationLinkIndicatorVisibility(.hidden)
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
            .navigationDestination(for: UUID.self) { patientID in
                if let patient = patients.first(where: { $0.id == patientID }) {
                    PatientDetailView(
                        patient: patient,
                        onReturnToPatientList: {
                            navigationPath = NavigationPath()
                        }
                    )
                }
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
