//
//  ContentView.swift
//  TestMVVM-Repository
//
//  Created by IBArts on 09/12/25.
//


import SwiftUI

struct RootView: View {
   
    @EnvironmentObject var geometry: GeometryGlobal
    @EnvironmentObject var authViewModel: AuthViewModel
    
    @AppStorage("HAS_COMPLETED_ONBOARDING") private var hasCompletedOnboarding: Bool = false
    @AppStorage("HAS_SELECTED_LANGUAGE") private var hasSelectedLanguage: Bool = false
    
    var body: some View {
        Group {
           
             if !authViewModel.IS_USER_LOGGED_IN {
               LoginView()
            } else {
                HomeView()
            }
        }
    }
}

#Preview {
    NavigationStack {
        RootView()
    }
    .environmentObject(AuthViewModel())
    .environmentObject(GeometryGlobal.shared)
}


