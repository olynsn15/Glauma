import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class UpdatePatientViewModel {
    var fullName: String
    var birthDate: Date

    init(patient: Patient) {
        fullName = patient.fullName
        birthDate = patient.birthDate
    }

    var trimmedName: String {
        fullName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canSave: Bool {
        !trimmedName.isEmpty && birthDate <= .now
    }

    func update(_ patient: Patient, in modelContext: ModelContext) throws {
        guard canSave else { return }

        patient.fullName = trimmedName
        patient.birthDate = birthDate
        try modelContext.save()
    }
}
