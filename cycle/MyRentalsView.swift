//
//  MyRentalsView.swift
//  cycle
//
//  Created by Cycle App Team on 26/9/25.
//

import SwiftUI

struct MyRentalsView: View {
    @ObservedObject var rentalManager: RentalManager
    @State private var showingEndRentalConfirmation = false
    @State private var rentalToEnd: Rental?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("My Rentals")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        Text("Manage your active and past rentals")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                    
                    // Active Rental Section
                    if let activeRental = rentalManager.getActiveRental() {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Active Rental")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)
                            
                            ActiveRentalCard(
                                rental: activeRental,
                                bike: rentalManager.getBike(id: activeRental.bikeId),
                                onEndRental: {
                                    rentalToEnd = activeRental
                                    showingEndRentalConfirmation = true
                                }
                            )
                            .padding(.horizontal)
                        }
                    }
                    
                    // Past Rentals Section
                    let pastRentals = rentalManager.getRentalHistory()
                    if !pastRentals.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Rental History")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)
                            
                            LazyVStack(spacing: 12) {
                                ForEach(pastRentals.sorted(by: { $0.startTime > $1.startTime })) { rental in
                                    PastRentalCard(
                                        rental: rental,
                                        bike: rentalManager.getBike(id: rental.bikeId)
                                    )
                                    .padding(.horizontal)
                                }
                            }
                        }
                    }
                    
                    // Empty State
                    if rentalManager.getActiveRental() == nil && pastRentals.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "clock")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 80, height: 80)
                                .foregroundColor(.gray)
                                .opacity(0.5)
                            
                            Text("No rentals yet")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            Text("Start renting bikes across VIT campus today!")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(40)
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("My Rentals")
            .sheet(isPresented: $showingEndRentalConfirmation) {
                if let rental = rentalToEnd {
                    EndRentalConfirmationView(
                        rental: rental,
                        bike: rentalManager.getBike(id: rental.bikeId),
                        onConfirm: {
                            if let cost = rentalManager.endRental(rentalId: rental.id) {
                                // Show cost confirmation
                                let _ = showCostAlert(totalCost: cost)
                            }
                            showingEndRentalConfirmation = false
                        },
                        onCancel: {
                            showingEndRentalConfirmation = false
                        }
                    )
                }
            }
        }
    }
    
    private func showCostAlert(totalCost: Double) -> Bool {
        // In a real app, this would show a proper alert
        // For now, we'll just print to console
        print("Rental completed. Total cost: ₹\(String(format: "%.2f", totalCost))")
        return true
    }
}

// Active Rental Card Component
struct ActiveRentalCard: View {
    var rental: Rental
    var bike: Bike?
    var onEndRental: () -> Void
    
    private var rentalDuration: String {
        let duration = Date().timeIntervalSince(rental.startTime) / 3600 // in hours
        let hours = Int(duration)
        let minutes = Int((duration - Double(hours)) * 60)
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                if let bike = bike {
                    Image(bike.imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 60)
                        .cornerRadius(8)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(bike?.name ?? "Unknown Bike")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    HStack {
                        Image(systemName: "clock.fill")
                            .foregroundColor(.blue)
                        Text("Started at \(rental.startTime.formattedTime())")
                            .font(.subheadline)
                    }
                    
                    HStack {
                        Image(systemName: "timer")
                            .foregroundColor(.green)
                        Text("Duration: \(rentalDuration)")
                            .font(.subheadline)
                    }
                }
                
                Spacer()
            }
            
            Button("End Rental") {
                onEndRental()
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.red)
            .cornerRadius(12)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(15)
        .shadow(radius: 3)
    }
}

// Past Rental Card Component
struct PastRentalCard: View {
    var rental: Rental
    var bike: Bike?
    
    private var rentalDuration: String {
        guard let endTime = rental.endTime else {
            return "Unknown"
        }
        
        let duration = endTime.timeIntervalSince(rental.startTime) / 3600 // in hours
        let hours = Int(duration)
        let minutes = Int((duration - Double(hours)) * 60)
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    var body: some View {
        HStack {
            if let bike = bike {
                Image(bike.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 60, height: 40)
                    .cornerRadius(8)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(bike?.name ?? "Unknown Bike")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(rental.startTime.formattedDay())
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 16) {
                    Text("Duration: \(rentalDuration)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if let cost = rental.totalCost {
                        Text(String(format: "₹%.2f", cost))
                            .font(.caption)
                            .foregroundColor(.green)
                            .fontWeight(.semibold)
                    }
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

// End Rental Confirmation View
struct EndRentalConfirmationView: View {
    var rental: Rental
    var bike: Bike?
    var onConfirm: () -> Void
    var onCancel: () -> Void
    
    // Calculate current rental duration
    private var rentalDuration: String {
        let duration = Date().timeIntervalSince(rental.startTime) / 3600 // in hours
        let hours = Int(duration)
        let minutes = Int((duration - Double(hours)) * 60)
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Text("End Rental")
                .font(.title)
                .fontWeight(.bold)
                
            Text("Are you sure you want to end your rental?")
                .font(.headline)
                .multilineTextAlignment(.center)
                
            if let bike = bike {
                VStack(spacing: 10) {
                    // Bike information
                    VStack(alignment: .leading) {
                        Text("Bike Information")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(.secondary)
                        Text("Bike: \(bike.name)")
                        Text("Type: \(bike.type.rawValue)")
                        Text("Started at: \(rental.startTime.formattedTime())")
                        Text("Duration: \(rentalDuration)")
                    }
                    .padding()
                    .background(Color(.systemGray5))
                    .cornerRadius(10)
                    
                    // Drop-off location information
                    VStack(alignment: .leading) {
                        Text("Return Information")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(.secondary)
                        Text("Return location: \(rental.endBuilding.rawValue)")
                        Text("Please ensure the bike is properly locked")
                    }
                    .padding()
                    .background(Color(.systemGray5))
                    .cornerRadius(10)
                }
            }
            
            HStack(spacing: 16) {
                Button("Cancel") {
                    onCancel()
                }
                .foregroundColor(.blue)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color(.systemGray5))
                .cornerRadius(12)
                
                Button("Confirm & End Rental") {
                    onConfirm()
                }
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.red)
                .cornerRadius(12)
                .shadow(radius: 3)
            }
        }
        .padding(40)
        .frame(maxWidth: 350)
    }
}

// Preview Provider
struct MyRentalsView_Previews: PreviewProvider {
    static var previews: some View {
        MyRentalsView(rentalManager: RentalManager())
    }
}