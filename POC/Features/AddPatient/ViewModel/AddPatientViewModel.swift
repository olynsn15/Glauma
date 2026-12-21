import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class AddPatientViewModel {
    var fullName = ""
    var birthDate = Date.now

    var trimmedName: String {
        fullName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canSave: Bool {
        !trimmedName.isEmpty && birthDate <= .now
    }

    func save(in modelContext: ModelContext) throws {
        guard canSave else { return }

        modelContext.insert(Patient(fullName: trimmedName, birthDate: birthDate))
        try modelContext.save()
    }
}
