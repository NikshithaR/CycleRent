import SwiftUI
import Combine
import Foundation

struct HomeScreenView: View {
    @State private var searchText = ""
    @State private var peakPrediction: PeakHourPrediction?
    @State private var recommendations: [String] = []
    @EnvironmentObject private var rentalManager: RentalManager
    @State private var showingBookingSheet = false
    @State private var selectedBike: Bike?
    private let peakHourModel = PeakHourPredictor()

    var filteredBikes: [Bike] {
        if searchText.isEmpty {
            return rentalManager.getAvailableBikes()
        } else {
            let lowercaseSearch = searchText.lowercased()
            return rentalManager.getAvailableBikes().filter {
                $0.name.lowercased().contains(lowercaseSearch) ||
                $0.location.rawValue.lowercased().contains(lowercaseSearch)
            }
        }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Peak Hour Prediction Section
                    PeakHourPredictionView(prediction: $peakPrediction, recommendations: $recommendations, predictor: peakHourModel)
                    
                    // Header Texts
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Welcome to VIT CycleRent")
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        Text("Find your ride across campus!")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)

                    // Search Bar with magnifying glass icon
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        TextField("Search bikes, stations...", text: $searchText)
                            .autocapitalization(.none)
                    }
                    .padding(12)
                    .background(Color(uiColor: .systemGray6))
                    .cornerRadius(10)
                    .padding(.horizontal)

                    // "Find Bikes Near Me" Button - Placeholder functionality
                    Button(action: {
                        // In a real app, this would use location services
                        // For now, just show all available bikes
                    }) {
                        HStack {
                            Image(systemName: "location.fill")
                                .foregroundColor(.white)
                            Text("Find Bikes Near Me")
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .cornerRadius(10)
                        .padding(.horizontal)
                    }

                    // Bike List Section Heading
                    HStack {
                        Text("Available Bikes")
                            .font(.headline)
                            .fontWeight(.bold)
                        Spacer()
                        Text("\(filteredBikes.count) available")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)

                    // Bike List
                    if filteredBikes.isEmpty {
                        // Empty State View
                        VStack(spacing: 16) {
                            Image(systemName: "bicycle")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 100, height: 100)
                                .foregroundColor(.gray)
                                .opacity(0.5)
                            Text("No bikes found")
                                .font(.title)
                                .foregroundColor(.secondary)
                            Text("Try changing your search or check back later")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(40)
                        .multilineTextAlignment(.center)
                    } else {
                        ForEach(filteredBikes) { bike in
                            BikeCardView(bike: bike) {
                                selectedBike = bike
                                showingBookingSheet = true
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Home")
            .sheet(isPresented: $showingBookingSheet) {
                if let bike = selectedBike {
                    BikeBookingSheet(bike: bike, rentalManager: rentalManager, onDismiss: { showingBookingSheet = false })
                }
            }
        }
    }
}

// Custom Bike Card View
struct BikeCardView: View {
    var bike: Bike
    var onBook: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            // Using system image since custom bike images don't exist in assets
            Image(systemName: "bicycle")
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 70)
                .clipped()
                .cornerRadius(10)
                .shadow(radius: 4)
                .foregroundColor(.blue)

            VStack(alignment: .leading, spacing: 4) {
                Text(bike.name)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(String(format: "₹%.2f per hour", bike.pricePerHour))
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    
                Text("Location: \(bike.location.rawValue)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    
                if let batteryLevel = bike.batteryLevel {
                    HStack {
                        Image(systemName: "battery.\(getBatteryIconName(batteryLevel))")
                            .foregroundColor(getBatteryColor(batteryLevel))
                        Text("\(batteryLevel)%")
                            .font(.caption)
                            .foregroundColor(getBatteryColor(batteryLevel))
                    }
                }
            }

            Spacer()
        }
        .padding()
        .background(Color(uiColor: .systemBackground))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 6)
        .onTapGesture {
            onBook()
        }
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.blue, lineWidth: 2)
                .opacity(0.3)
        )
    }
    
    private func getBatteryIconName(_ level: Int) -> String {
        switch level {
        case 0..<20: return "25"
        case 20..<50: return "50"
        case 50..<75: return "75"
        default: return "100"
        }
    }
    
    private func getBatteryColor(_ level: Int) -> Color {
        switch level {
        case 0..<20: return .red
        case 20..<50: return .orange
        default: return .green
        }
    }
}

// Bike Booking Sheet
struct BikeBookingSheet: View {
    var bike: Bike
    var rentalManager: RentalManager
    var onDismiss: () -> Void
    @State private var showingConfirmation = false
    @State private var bookingSuccess = false
    @State private var selectedStartBuilding: Building = .mb
    @State private var selectedEndBuilding: Building = .sjt
    
    // Calculate estimated cost based on distance between buildings
    private var estimatedCost: Double {
        let distanceInMeters = DistanceMatrix.getDistance(from: selectedStartBuilding, to: selectedEndBuilding)
        let distanceInKilometers = distanceInMeters / 1000.0
        let effectiveDistance = max(1.0, distanceInKilometers)
        return effectiveDistance * 5.0 // Base rate per kilometer
    }
    
    // Get distance information for display
    private var distanceInfo: String {
        let distanceInMeters = DistanceMatrix.getDistance(from: selectedStartBuilding, to: selectedEndBuilding)
        if distanceInMeters >= 1000 {
            return String(format: "%.1f km", distanceInMeters / 1000.0)
        } else {
            return "\(Int(distanceInMeters)) m"
        }
    }
    
    var body: some View {
        VStack {
            HStack {
                Text("Book Bike")
                    .font(.title)
                    .fontWeight(.bold)
                Spacer()
                Button("Close") {
                    onDismiss()
                }
                .foregroundColor(.blue)
            }
            .padding()
            
            Divider()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Bike Image
                    Image(systemName: "bicycle")
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 200)
                        .cornerRadius(10)
                        .padding()
                        .foregroundColor(.blue)
                    
                    // Bike Details
                    VStack(alignment: .leading, spacing: 12) {
                        Text(bike.name)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        HStack {
                            Text(String(format: "₹%.2f per hour", bike.pricePerHour))
                                .font(.headline)
                        }
                        
                        Text("Location: \(bike.location.rawValue)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    // Booking Details
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Booking Details")
                            .font(.headline)
                            .fontWeight(.bold)
                        
                        // Start Building Selection
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Pick-up Location")
                                .font(.subheadline)
                            Picker("Start Building", selection: $selectedStartBuilding) {
                                ForEach(Building.allCases) {
                                    building in
                                    Text(building.rawValue)
                                        .tag(building)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        
                        // End Building Selection
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Drop-off Location")
                                .font(.subheadline)
                            Picker("End Building", selection: $selectedEndBuilding) {
                                ForEach(Building.allCases.filter { $0 != selectedStartBuilding }) {
                                    building in
                                    Text(building.rawValue)
                                        .tag(building)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        
                        // Distance and Estimated Cost Information
                        VStack(alignment: .leading, spacing: 8) {
                            Divider()
                            Text("Rental Information")
                                .font(.headline)
                                .fontWeight(.medium)
                            
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("Distance")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    Text(distanceInfo)
                                        .font(.headline)
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .leading) {
                                    Text("Estimated Cost")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    Text(String(format: "₹%.2f", estimatedCost))
                                        .font(.headline)
                                        .foregroundColor(.blue)
                                }
                            }
                            
                            Text("(Minimum charge for 1 km distance)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // Important Information
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Important Information")
                            .font(.headline)
                            .fontWeight(.bold)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("• You have 20 minutes to start your rental")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                            Text("• Return the bike to the designated drop-off location")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                            Text("• Late returns may incur additional charges")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // Terms and Conditions
                    Text("By booking, you agree to our terms and conditions.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
            }
            
            Divider()
            
            // Bottom Action Buttons
            HStack {
                Button("Cancel") {
                    onDismiss()
                }
                .padding()
                .foregroundColor(.blue)
                
                Spacer()
                
                Button("Book Now") {
                    // In a real app, this would handle the booking logic
                    // For now, just simulate a successful booking
                    if let _ = rentalManager.startRental(bikeId: bike.id, startBuilding: selectedStartBuilding, endBuilding: selectedEndBuilding) {
                        bookingSuccess = true
                    } else {
                        bookingSuccess = false
                    }
                    showingConfirmation = true
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 24)
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            .padding()
        }
        .sheet(isPresented: $showingConfirmation) {
            BookingConfirmationView(success: bookingSuccess, onDismiss: onDismiss)
        }
    }
}

// Booking Confirmation View
struct BookingConfirmationView: View {
    var success: Bool
    var onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            if success {
                Image(systemName: "checkmark.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(.green)
                
                Text("Booking Successful!")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Please go to the specified location to pick up your bike.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            } else {
                Image(systemName: "xmark.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(.red)
                
                Text("Booking Failed")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Sorry, we couldn't process your booking.")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
            
            Button("OK") {
                onDismiss()
            }
            .foregroundColor(.white)
            .frame(maxWidth: 200)
            .padding()
            .background(Color.blue)
            .cornerRadius(15)
        }
        .padding(40)
        .frame(maxWidth: 400)
    }
}

struct HomeScreenView_Previews: PreviewProvider {
    static var previews: some View {
        HomeScreenView()
            .environmentObject(RentalManager())
            .preferredColorScheme(.light)
    }
}
