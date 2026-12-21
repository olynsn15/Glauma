import SwiftData
import SwiftUI

struct PatientDetailView: View {
    let patient: Patient
    private let onReturnToPatientList: () -> Void

    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = PatientDetailViewModel()
    @State private var saveError: String?
    @State private var shouldReturnToPatientList = false

    init(
        patient: Patient,
        onReturnToPatientList: @escaping () -> Void = {}
    ) {
        self.patient = patient
        self.onReturnToPatientList = onReturnToPatientList
    }

    private var scans: [PatientScan] {
        patient.scans.sorted { $0.capturedAt > $1.capturedAt }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PatientHeaderCard(
                    fullName: patient.fullName,
                    birthDate: patient.birthDate
                )

                Text("Previous Scans")
                    .font(.headline)
                    .foregroundStyle(AppColors.labelPrimary)

                if scans.isEmpty {
                    PatientScansEmptyState()
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(scans) { scan in
                            NavigationLink {
                                ReportOverviewView(
                                    report: ReportData.make(
                                        scan: scan,
                                        patientName: patient.fullName,
                                        patientBirthDate: patient.birthDate
                                    ),
                                    onDone: onReturnToPatientList
                                )
                            } label: {
                                PatientScanCard(scan: scan)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .background(AppColors.appBackground)
        .navigationTitle("Patient Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    UpdatePatientView(patient: patient)
                } label: {
                    Label("Update Patient", systemImage: "pencil")
                }
                .labelStyle(.iconOnly)
            }
        }
        .safeAreaInset(edge: .bottom) {
            AppButton(
                title: "Start Scan",
                tint: AppColors.primaryButtons,
                action: { viewModel.isShowingLensAttachment = true }
            )
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(AppColors.appBackground)
        }
        .fullScreenCover(isPresented: $viewModel.isShowingLensAttachment) {
            OnboardingView(pages: [.attachLens]) {
                viewModel.isShowingLensAttachment = false
                viewModel.isShowingScanner = true
            }
        }
        .fullScreenCover(
            isPresented: $viewModel.isShowingScanner,
            onDismiss: {
                guard shouldReturnToPatientList else { return }
                shouldReturnToPatientList = false
                onReturnToPatientList()
            }
        ) {
            ScanView(
                patientName: patient.fullName,
                patientBirthDate: patient.birthDate,
                onScanCompleted: saveCompletedScan,
                onFinish: {
                    shouldReturnToPatientList = true
                    viewModel.isShowingScanner = false
                }
            )
        }
        .alert("Unable to Save Scan", isPresented: Binding(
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

    private func saveCompletedScan(_ session: ScreeningSession) {
        do {
            try viewModel.save(session, for: patient, in: modelContext)
        } catch {
            saveError = error.localizedDescription
        }
    }
}

private struct PatientScansEmptyState: View {
    var body: some View {
        ContentUnavailableView {
            Label("No Scans yet", systemImage: "magnifyingglass")
        } description: {
            Text("There are no scans available for this patient yet. Tap Start Scan to add a new scan.")
        }
        .foregroundStyle(AppColors.labelSecondary)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 96)
    }
}