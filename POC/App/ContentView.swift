//
//  ContentView.swift
//  POC
//

import SwiftUI

struct ContentView: View {
    @AppStorage("hasCompletedPermissionsOnboarding")
    private var hasCompletedPermissionsOnboarding = false

    var body: some View {
        Group {
            if !hasCompletedPermissionsOnboarding {
                OnboardingView(pages: [.camera, .photos]) {
                    hasCompletedPermissionsOnboarding = true
                }
            } else {
                PatientListView()
            }
        }
        //.preferredColorScheme(.light)
    }
}

#Preview {
    ContentView()
}
