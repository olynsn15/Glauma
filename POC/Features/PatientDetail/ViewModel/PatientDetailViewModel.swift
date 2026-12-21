import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class PatientDetailViewModel {
    var isShowingLensAttachment = false
    var isShowingScanner = false

    func save(
        _ session: ScreeningSession,
        for patient: Patient,
        in modelContext: ModelContext
    ) throws {
        let scan = PatientScan(session: session)
        scan.patient = patient
        modelContext.insert(scan)
        try modelContext.save()
    }
}