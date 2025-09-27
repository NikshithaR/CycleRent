//
//  cycleApp.swift
//  cycle
//
//  Created by Nikshitha Ramakrishnan on 26/9/25.
//

import SwiftUI

@main
struct cycleApp: App {
    @StateObject private var rentalManager = RentalManager()
    
    var body: some Scene {
        WindowGroup {
            if let user = rentalManager.currentUser, user.isStudentValidated {
                // Show the main app interface if user is validated
                TabView {
                    HomeScreenView()
                        .tabItem {
                            Label("Home", systemImage: "house")
                        }
                    MapView()
                        .tabItem {
                            Label("Map", systemImage: "map")
                        }
                    MyRentalsView(rentalManager: rentalManager)
                        .tabItem {
                            Label("Rentals", systemImage: "bicycle")
                        }
                    ProfileView()
                        .tabItem {
                            Label("Profile", systemImage: "person.circle")
                        }
                }
                .environmentObject(rentalManager)
            } else {
                // Show login view if user is not validated
                LoginView()
                    .environmentObject(rentalManager)
            }
        }
    }
}

#Preview {
    // Create a shared RentalManager instance
    let sharedRentalManager = RentalManager()
    
    return TabView {
        HomeScreenView()
            .tabItem {
                Label("Home", systemImage: "house")
            }
            .environmentObject(sharedRentalManager)
        
        MapView()
            .tabItem {
                Label("Map", systemImage: "map")
            }
            .environmentObject(sharedRentalManager)
        
        MyRentalsView(rentalManager: sharedRentalManager)
            .tabItem {
                Label("Rentals", systemImage: "bicycle")
            }
        
        ProfileView()
            .tabItem {
                Label("Profile", systemImage: "person.circle")
            }
            .environmentObject(sharedRentalManager)
    }
    .accentColor(.blue)
}
