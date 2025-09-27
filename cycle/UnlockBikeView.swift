import SwiftUI

struct UnlockBikeView: View {
    @EnvironmentObject private var rentalManager: RentalManager
    @Environment(\.dismiss) private var dismiss
    @State private var isScanning = false
    @State private var unlockSuccess = false
    @State private var unlockMessage = ""
    @State private var showDamageReport = false
    @State private var damageDescription = ""
    @State private var alternativeBike: Bike?
    
    // Get the current active rental and bike
    private var activeRental: Rental? {
        return rentalManager.getActiveRental()
    }
    
    private var currentBike: Bike? {
        guard let rental = activeRental else {
            return nil
        }
        return rentalManager.getBike(id: rental.bikeId)
    }
    
    // Simulate card scanning process
    private func simulateCardScan() {
        isScanning = true
        unlockMessage = "Scanning VIT ID card..."
        
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            isScanning = false
            
            if let bike = currentBike {
                // Check if bike is available and not damaged
                if bike.status == .rented && !bike.isDamaged {
                    unlockSuccess = true
                    unlockMessage = "Bike unlocked successfully!"
                } else if bike.isDamaged {
                    unlockSuccess = false
                    unlockMessage = "Bike is damaged. Please report it."
                    showDamageReport = true
                } else {
                    unlockSuccess = false
                    unlockMessage = "Bike not available for unlocking."
                }
            } else {
                unlockSuccess = false
                unlockMessage = "No active rental found."
            }
        }
    }
    
    // Report bike damage and find alternative
    private func reportDamage() {
        guard let bike = currentBike else {
            return
        }
        
        // Report the damage
        rentalManager.reportBikeDamage(bikeId: bike.id, description: damageDescription, reporterId: rentalManager.currentUser?.id ?? UUID())
        
        // Find alternative bike at the same building
        if let alternative = rentalManager.findAlternativeBike(preferredBuilding: bike.location) {
            alternativeBike = alternative
            unlockMessage = "Alternative bike found: \(alternative.name)"
            showDamageReport = false
        } else {
            unlockMessage = "No alternative bikes available. Please contact support."
            showDamageReport = false
        }
    }
    
    // Unlock the alternative bike
    private func unlockAlternativeBike() {
        guard let bike = alternativeBike else {
            return
        }
        
        unlockSuccess = true
        unlockMessage = "Alternative bike \(bike.name) unlocked successfully!"
        alternativeBike = nil
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Header
                HStack {
                    Text("Unlock Your Bike")
                        .font(.title)
                        .fontWeight(.bold)
                    Spacer()
                    Button("Back") {
                        // Dismiss the view
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
                .padding()
                
                Spacer()
                
                // Bike Information
                if let bike = currentBike {
                    VStack(spacing: 20) {
                        Image(systemName: "bicycle")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 150)
                            .foregroundColor(.blue)
                            .padding()
                            
                        VStack(alignment: .center, spacing: 10) {
                            Text(bike.name)
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            HStack(spacing: 20) {
                                VStack {
                                    Image(systemName: "location.circle.fill")
                                        .foregroundColor(.secondary)
                                    Text(bike.location.rawValue)
                                        .font(.subheadline)
                                }
                                
                                if let batteryLevel = bike.batteryLevel {
                                    VStack {
                                        Image(systemName: "battery.\(batteryLevel >= 75 ? "100" : batteryLevel >= 50 ? "75" : batteryLevel >= 25 ? "50" : "25")")
                                            .foregroundColor(batteryLevel >= 25 ? .green : .red)
                                        Text("\(batteryLevel)%")
                                            .font(.subheadline)
                                    }
                                }
                            }
                        }
                    }
                } else {
                    VStack(spacing: 20) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 100)
                            .foregroundColor(.orange)
                            .padding()
                        
                        Text("No active rental found")
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                }
                
                Spacer()
                
                // Status Message
                Text(unlockMessage)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .foregroundColor(unlockSuccess ? .green : .red)
                    .padding()
                
                // Card Scan Simulation Button
                if !isScanning && !showDamageReport && alternativeBike == nil && currentBike != nil {
                    Button(action: simulateCardScan) {
                        HStack {
                            Image(systemName: "creditcard")
                            Text("Tap Your VIT ID Card")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(gradient: Gradient(colors: [Color.blue, Color.purple]),
                                           startPoint: .leading,
                                           endPoint: .trailing)
                        )
                        .cornerRadius(15)
                        .shadow(radius: 5)
                    }
                    .padding(.horizontal, 40)
                } else if isScanning {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .scaleEffect(2)
                }
                
                // Alternative Bike Unlock Button
                if let _ = alternativeBike {
                    Button(action: unlockAlternativeBike) {
                        HStack {
                            Image(systemName: "bicycle")
                            Text("Unlock Alternative Bike")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(15)
                        .shadow(radius: 5)
                    }
                    .padding(.horizontal, 40)
                }
            }
            .edgesIgnoringSafeArea(.bottom)
        }
        .sheet(isPresented: $showDamageReport) {
            // Damage Report Form
            VStack(spacing: 20) {
                Text("Report Damage")
                    .font(.title)
                    .fontWeight(.bold)
                    .padding()
                
                Text("Please describe the damage to the bike:")
                    .font(.headline)
                    .padding(.horizontal)
                
                TextEditor(text: $damageDescription)
                    .frame(height: 200)
                    .border(Color.gray, width: 1)
                    .cornerRadius(10)
                    .padding()
                
                Button(action: reportDamage) {
                    Text("Submit Report")
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(15)
                }
                .padding(.horizontal, 40)
                .padding(.bottom)
            }
        }
    }
}

struct UnlockBikeView_Previews: PreviewProvider {
    static var previews: some View {
        UnlockBikeView()
            .environmentObject(RentalManager())
    }
}