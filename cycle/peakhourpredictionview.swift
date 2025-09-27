import SwiftUI
import Combine
import Foundation
import SwiftUI

// Peak Hour Prediction View Component
struct PeakHourPredictionView: View {
    @Binding var prediction: PeakHourPrediction?
    @Binding var recommendations: [String]
    var predictor: PeakHourPredictor
    @State private var isLoaded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Rental Status")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                Image(systemName: "clock.fill")
                    .foregroundColor(prediction?.isPeakHour == true ? .red : .green)
                    .font(.title)
                    .shadow(radius: 2)
            }
            
            if isLoaded, let prediction = prediction {
                // Modern card design with gradient background
                ZStack {
                    LinearGradient(gradient: Gradient(colors: [
                        prediction.isPeakHour ? Color.red.opacity(0.1) : Color.green.opacity(0.1),
                        prediction.isPeakHour ? Color.red.opacity(0.05) : Color.green.opacity(0.05)
                    ]), startPoint: .topLeading, endPoint: .bottomTrailing)
                    .cornerRadius(20)
                    
                    VStack(alignment: .leading, spacing: 20) {
                        // Status section with large icon
                        HStack(alignment: .center, spacing: 16) {
                            // Large status icon
                            VStack {
                                Image(systemName: prediction.isPeakHour ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                                    .font(.system(size: 48))
                                    .foregroundColor(prediction.isPeakHour ? .orange : .green)
                                    .shadow(radius: 3)
                                Text(prediction.crowdLevel)
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(getCrowdLevelColor(prediction.crowdLevel))
                            }
                            
                            // Status details
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Current Status")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .fontWeight(.semibold)
                                
                                if prediction.isPeakHour {
                                    Text("Peak hour detected")
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.orange)
                                    
                                    if let suggestedTime = prediction.suggestedTime {
                                        HStack(alignment: .center, spacing: 4) {
                                            Image(systemName: "calendar.badge.clock")
                                                .foregroundColor(.secondary)
                                                .font(.caption)
                                            Text("Suggested time: \(suggestedTime)")
                                                .font(.subheadline)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                } else {
                                    Text("Good time to rent")
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.green)
                                }
                            }
                            
                            Spacer()
                        }
                        
                        // Divider
                        Divider()
                        
                        // Recommendations section with improved design
                        if !recommendations.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Today's recommendations")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .fontWeight(.semibold)
                                
                                VStack(spacing: 8) {
                                    ForEach(recommendations, id: \.self) { recommendation in
                                        HStack(alignment: .top, spacing: 8) {
                                            Image(systemName: "lightbulb.fill")
                                                .foregroundColor(.blue)
                                                .font(.caption)
                                                .padding(4)
                                                .background(Color.blue.opacity(0.1))
                                                .cornerRadius(8)
                                                .offset(y: 1)
                                            Text(recommendation)
                                                .font(.body)
                                                .foregroundColor(.primary)
                                                .multilineTextAlignment(.leading)
                                        }
                                    }
                                }
                            }
                        }
                        
                        // Time stamp
                        HStack {
                            Spacer()
                            Text("Last updated: \(Date().formattedTime())")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(20)
                }
                .shadow(radius: 5, x: 0, y: 3)
                .animation(.spring(), value: prediction.isPeakHour)
            } else {
                // Enhanced loading state
                HStack {
                    Spacer()
                    VStack(alignment: .center, spacing: 12) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                            .scaleEffect(1.5)
                        Text("Checking rental status...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .frame(height: 150)
                .background(Color.secondary.opacity(0.1))
                .cornerRadius(20)
            }
        }
        .padding(.horizontal)
        .onAppear {
            loadPrediction()
        }
    }
    
    private func loadPrediction() {
        // Simulate network delay for demo
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            prediction = predictor.getCurrentPrediction()
            recommendations = predictor.getDayRecommendations()
            isLoaded = true
        }
    }
    
    private func getCrowdLevelColor(_ level: String) -> Color {
        switch level {
        case "High":
            return .red
        case "Medium":
            return .orange
        default:
            return .green
        }
    }
}