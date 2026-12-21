import Foundation
import SwiftData

@Model
final class Patient {
    @Attribute(.unique) var id: UUID
    var fullName: String
    var birthDate: Date
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \PatientScan.patient)
    var scans: [PatientScan] = []

    init(
        id: UUID = UUID(),
        fullName: String,
        birthDate: Date,
        createdAt: Date = .now
    ) {
        self.id = id
        self.fullName = fullName
        self.birthDate = birthDate
        self.createdAt = createdAt
    }
}