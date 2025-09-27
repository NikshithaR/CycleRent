import SwiftUI
import AVFoundation
import Foundation
import SwiftUI

struct BikeDetailsView: View {
    var bike: Bike
    var onBook: () -> Void
    var onClose: () -> Void
    @State private var currentImageIndex = 0
    @State private var isAnimating = false
    @State private var timer: Timer?
    
    // Sample bike images - in a real app these would be loaded from a server
    var bikeImages: [String] {
        if bike.imageName.isEmpty {
            return ["bike_default", "bike_detail_1", "bike_detail_2"]
        }
        return [bike.imageName, bike.imageName + "_1", bike.imageName + "_2"]
    }
    
    var body: some View {
        VStack {
            // Bike images carousel
            ZStack {
                Image(bikeImages[currentImageIndex])
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 200)
                    .clipped()
                    .cornerRadius(10)
                    .padding()
                    
                // Page indicators
                HStack {
                    ForEach(0..<bikeImages.count, id: \.self) {
                        Circle()
                            .frame(width: 8, height: 8)
                            .foregroundColor(currentImageIndex == $0 ? .blue : .gray)
                            .opacity(currentImageIndex == $0 ? 1 : 0.5)
                    }
                }
                .offset(y: 90)
            }
            
            // Bike details
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading) {
                        Text(bike.name)
                            .font(.title2)
                            .fontWeight(.bold)
                        Text(bike.type.rawValue)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    
                    // Price tags with peak and non-peak pricing
                    VStack(alignment: .trailing, spacing: 4) {
                        // Current price (highlighted)
                        VStack(alignment: .trailing) {
                            let predictor = PeakHourPredictor()
                            let prediction = predictor.getCurrentPrediction()
                            let isPeakHour = prediction.isPeakHour
                            
                            HStack(alignment: .center, spacing: 4) {
                                Text("¥\(String(format: "%.0f", bike.price))/hour")
                                    .font(.headline)
                                    .fontWeight(.bold)
                                Image(systemName: isPeakHour ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                                    .foregroundColor(isPeakHour ? .orange : .green)
                                    .font(.caption)
                            }
                            Text(isPeakHour ? "Peak price" : "Non-peak price")
                                .font(.caption)
                                .foregroundColor(isPeakHour ? .orange : .green)
                        }
                        
                        // Price comparison
                        VStack(alignment: .trailing) {
                            let predictor = PeakHourPredictor()
                            let prediction = predictor.getCurrentPrediction()
                            let isPeakHour = prediction.isPeakHour
                            let otherPrice = isPeakHour ? bike.nonPeakPricePerHour : bike.peakPricePerHour
                            
                            Text("\(isPeakHour ? "Non-peak:" : "Peak:") ¥\(String(format: "%.0f", otherPrice))/hour")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .strikethrough()
                        }
                        
                        Text("Includes helmet")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Bike features
                VStack(alignment: .leading, spacing: 8) {
                    Text("Features")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    HStack(spacing: 16) {
                        FeatureIcon(name: "battery.100", label: bike.batteryLevel != nil ? "\(bike.batteryLevel!)% Battery" : "Not applicable")
                        FeatureIcon(name: "lock", label: bike.isLocked ? "Locked" : "Unlocked")
                        FeatureIcon(name: "bolt", label: bike.type == .electric ? "Electric" : "Manual")
                    }
                }
                
                // Bike availability status
                HStack {
                    Image(systemName: bike.status == .available ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(bike.status == .available ? .green : .red)
                    Text(bike.status == .available ? "Available for rental" : "Currently rented")
                        .font(.subheadline)
                        .foregroundColor(bike.status == .available ? .green : .red)
                }
                
                // Location information
                VStack(alignment: .leading) {
                    Text("Location")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    HStack {
                        Image(systemName: "location.fill")
                            .foregroundColor(.secondary)
                        Text(bike.location.rawValue)
                            .font(.subheadline)
                    }
                }
                
                // Action buttons
                HStack(spacing: 12) {
                    Button(action: onClose) {
                        Text("Cancel")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .border(Color.secondary, width: 1)
                            .cornerRadius(15)
                    }
                    
                    Button(action: { 
                        // Play selection sound effect
                        AudioServicesPlaySystemSound(1306) // System click sound
                        
                        // Add animation to button
                        withAnimation {
                            isAnimating = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                isAnimating = false
                                onBook()
                            }
                        }
                    }) {
                        Text("Book Now")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(15)
                            .shadow(radius: 3)
                            .scaleEffect(isAnimating ? 0.95 : 1.0)
                    }
                    .disabled(bike.status != .available)
                    .opacity(bike.status != .available ? 0.5 : 1.0)
                }
            }
            .padding()
            .padding(.bottom, 40) // Extra padding at bottom for better UX
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            // Start image carousel auto rotation
            startImageCarousel()
        }
        .onDisappear {
            // Clean up timer when view disappears
            stopImageCarousel()
        }
    }
    
    // Feature icon component
    struct FeatureIcon: View {
        var name: String
        var label: String
        
        var body: some View {
            VStack {
                Image(systemName: name)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundColor(.blue)
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    // Image carousel timer
    private func startImageCarousel() {
        timer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) {
            _ in 
            withAnimation {
                currentImageIndex = (currentImageIndex + 1) % bikeImages.count
            }
        }
    }
    
    private func stopImageCarousel() {
        timer?.invalidate()
        timer = nil
    }
}