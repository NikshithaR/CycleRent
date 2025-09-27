import Foundation
import CoreML

// Struct to represent prediction input
struct PeakHourInput {
    let dayOfWeek: Int  // 1 = Sunday, 2 = Monday, ..., 7 = Saturday
    let hour: Int       // 0-23
}

// Struct to represent prediction output
struct PeakHourPrediction {
    let isPeakHour: Bool
    let crowdLevel: String  // Low, Medium, High
    let confidence: Double  // 0.0-1.0
    let suggestedTime: String?  // Alternative time if current is peak
}

// Training data structure
struct TrainingSample {
    let dayOfWeek: Double
    let hour: Double
    let isPeakHour: Double
    let crowdLevel: Double // 0: Low, 1: Medium, 2: High
}

// Simple ML model implementation using logistic regression principles
// In a real app, this would be replaced with a CreateML-generated Core ML model
class PeakHourMLModel {
    private let weights: [Double]
    private let bias: Double
    private let crowdLevelWeights: [Double]
    private let crowdLevelBias: Double

    // Sigmoid activation function
    private static func sigmoid(_ x: Double) -> Double {
        return 1.0 / (1.0 + exp(-x))
    }
    
    init(trainingData: [TrainingSample]) {
        // Train model weights using simplified gradient descent
        // For peak hour classification
        var peakWeights = [0.0, 0.0] // dayOfWeek, hour
        var peakBias = 0.0
        
        // For crowd level regression
        var crowdWeights = [0.0, 0.0] // dayOfWeek, hour
        var crowdBias = 0.0
        
        // Simple training with fixed learning rate
        let learningRate = 0.01
        let epochs = 1000
        
        for _ in 0..<epochs {
            // Shuffle data for better training
            let shuffledData = trainingData.shuffled()
            
            for sample in shuffledData {
                // Update peak hour weights
                let peakPrediction = PeakHourMLModel.sigmoid(peakWeights[0] * sample.dayOfWeek + peakWeights[1] * sample.hour + peakBias)
                let peakError = peakPrediction - sample.isPeakHour
                
                peakWeights[0] -= learningRate * peakError * sample.dayOfWeek
                peakWeights[1] -= learningRate * peakError * sample.hour
                peakBias -= learningRate * peakError
                
                // Update crowd level weights
                let crowdPrediction = crowdWeights[0] * sample.dayOfWeek + crowdWeights[1] * sample.hour + crowdBias
                let crowdError = crowdPrediction - sample.crowdLevel
                
                crowdWeights[0] -= learningRate * crowdError * sample.dayOfWeek
                crowdWeights[1] -= learningRate * crowdError * sample.hour
                crowdBias -= learningRate * crowdError
            }
        }
        
        self.weights = peakWeights
        self.bias = peakBias
        self.crowdLevelWeights = crowdWeights
        self.crowdLevelBias = crowdBias
    }

    // Make prediction based on input features
    func predict(dayOfWeek: Double, hour: Double) -> (isPeakHour: Double, crowdLevel: Double) {
        // Peak hour prediction using sigmoid activation
        let peakLogit = weights[0] * dayOfWeek + weights[1] * hour + bias
        let isPeakHour = PeakHourMLModel.sigmoid(peakLogit)
        
        // Crowd level prediction (linear regression)
        let crowdLevel = crowdLevelWeights[0] * dayOfWeek + crowdLevelWeights[1] * hour + crowdLevelBias
        
        return (isPeakHour: isPeakHour, crowdLevel: crowdLevel)
    }
}

// Create individual training sample
private func createSample(for dayOfWeek: Int, hour: Int) -> TrainingSample {
    var isPeakHour = 0.0
    var crowdLevel = 0.0 // Default to Low (0)
    
    // Weekday patterns
    if dayOfWeek >= 2 && dayOfWeek <= 6 {
        // Morning peak (8-10 AM)
        if hour >= 8 && hour < 10 {
            isPeakHour = 1.0
            crowdLevel = 2.0 // High
        }
        // Afternoon peak (4-6 PM)
        else if hour >= 16 && hour < 18 {
            isPeakHour = 1.0
            crowdLevel = 2.0 // High
        }
        // Lunch hour (12-1 PM)
        else if hour >= 12 && hour < 13 {
            isPeakHour = 1.0
            crowdLevel = 1.0 // Medium
        }
        // Evening (7-9 PM)
        else if hour >= 19 && hour < 21 {
            isPeakHour = 0.0
            crowdLevel = 1.0 // Medium
        }
    }
    // Weekend patterns
    else {
        // Midday peak (10 AM-12 PM)
        if hour >= 10 && hour < 12 {
            isPeakHour = 1.0
            crowdLevel = 1.0 // Medium
        }
        // Afternoon peak (3-5 PM)
        else if hour >= 15 && hour < 17 {
            isPeakHour = 1.0
            crowdLevel = 1.0 // Medium
        }
    }
    
    return TrainingSample(
        dayOfWeek: Double(dayOfWeek),
        hour: Double(hour),
        isPeakHour: isPeakHour,
        crowdLevel: crowdLevel
    )
}

// Generate training data based on campus patterns
private func generateTrainingData() -> [TrainingSample] {
    var samples: [TrainingSample] = []
    
    // Weekday patterns (Monday to Friday)
    for dayOfWeek in 2...6 {
        for hour in 0...23 {
            let sample = createSample(for: dayOfWeek, hour: hour)
            samples.append(sample)
        }
    }
    
    // Weekend patterns (Saturday and Sunday)
    for dayOfWeek in [1, 7] {
        for hour in 0...23 {
            let sample = createSample(for: dayOfWeek, hour: hour)
            samples.append(sample)
        }
    }
    
    return samples
}

// ML model class for peak hour prediction
class PeakHourPredictor {
    // We'll use CoreML for prediction
    // In this implementation, we'll create a training dataset and train a model
    // using CreateML techniques within the app
    
    // Internal ML model representation
    private let trainingData: [TrainingSample]
    private let model: PeakHourMLModel

    // Convert crowd level score to string
    private func getCrowdLevelFromScore(_ score: Double) -> String {
        if score >= 1.5 {
            return "High"
        } else if score >= 0.5 {
            return "Medium"
        } else {
            return "Low"
        }
    }
    
    // Generate suggested time based on peak hour patterns
    private func getSuggestedTime(_ dayOfWeek: Int, _ hour: Int, _ isPeakHour: Bool) -> String? {
        if !isPeakHour {
            return nil
        }
        
        // Weekday patterns
        if dayOfWeek >= 2 && dayOfWeek <= 6 {
            if hour >= 8 && hour < 10 {
                return "Before 7:30 AM or after 10:30 AM"
            } else if hour >= 16 && hour < 18 {
                return "Before 3:30 PM or after 6:30 PM"
            } else if hour >= 12 && hour < 13 {
                return "Before 11:30 AM or after 1:30 PM"
            }
        }
        // Weekend patterns
        else {
            if hour >= 10 && hour < 12 {
                return "Before 9:30 AM or after 12:30 PM"
            } else if hour >= 15 && hour < 17 {
                return "Before 2:30 PM or after 5:30 PM"
            }
        }
        
        return nil
    }

    // Initialize with pre-trained model or create a new one
    init() {
        // Create training data based on campus bike rental patterns
        let data = generateTrainingData()
        self.trainingData = data
        
        // Create and train our ML model
        self.model = PeakHourMLModel(trainingData: data)
    }

    // CoreML-based prediction function
    func predictPeakHour(for input: PeakHourInput) -> PeakHourPrediction {
        // Use our ML model to make prediction
        let prediction = model.predict(dayOfWeek: Double(input.dayOfWeek), hour: Double(input.hour))
        
        // Convert the model output to our app's PeakHourPrediction format
        let isPeakHour = prediction.isPeakHour > 0.5
        let crowdLevel = getCrowdLevelFromScore(prediction.crowdLevel)
        let confidence = max(prediction.isPeakHour, 1.0 - prediction.isPeakHour)
        let suggestedTime = getSuggestedTime(input.dayOfWeek, input.hour, isPeakHour)
        
        return PeakHourPrediction(
            isPeakHour: isPeakHour,
            crowdLevel: crowdLevel,
            confidence: confidence,
            suggestedTime: suggestedTime
        )
    }

    // Helper method to get current prediction
    func getCurrentPrediction() -> PeakHourPrediction {
        let now = Date()
        let calendar = Calendar.current
        let dayOfWeek = calendar.component(.weekday, from: now)
        let hour = calendar.component(.hour, from: now)
        
        let input = PeakHourInput(dayOfWeek: dayOfWeek, hour: hour)
        return predictPeakHour(for: input)
    }

    // Helper method to get time-based recommendations for the day
    func getDayRecommendations() -> [String] {
        let now = Date()
        let calendar = Calendar.current
        let dayOfWeek = calendar.component(.weekday, from: now)
        
        var recommendations: [String]
        
        if dayOfWeek >= 2 && dayOfWeek <= 6 { // Weekdays
            recommendations = [
                "Best times: 7-8 AM, 10 AM-12 PM, 1-4 PM, 6-7 PM",
                "Avoid: 8-10 AM, 12-1 PM, 4-6 PM"
            ]
        } else { // Weekends
            recommendations = [
                "Best times: 9-10 AM, 12-3 PM, 5-7 PM",
                "Avoid: 10 AM-12 PM, 3-5 PM"
            ]
        }
        
        return recommendations
    }
}