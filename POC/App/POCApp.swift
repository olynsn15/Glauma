//
//  POCApp.swift
//  POC
//
//  Created by Carolyn Santana on 12/10/26.
//

import SwiftData
import SwiftUI

@main
struct POCApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Patient.self, PatientScan.self])
    }
}
