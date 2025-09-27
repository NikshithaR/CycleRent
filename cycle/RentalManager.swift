//
//  RentalManager.swift
//  cycle
//
//  Created by Cycle App Team on 26/9/25.
//

import Foundation
import Combine

// Enum for VIT campus buildings
enum Building: String, CaseIterable, Codable, Identifiable {
    var id: String { self.rawValue }
    case mgb = "MGB"
    case prp = "PRP"
    case sjt = "SJT"
    case tt = "TT"
    case smv = "SMV"
    case mb = "MB"
    case cdmm = "CDMM"
    case gdn = "GDN"
    
    // Full names for display
    var fullName: String {
        switch self {
        case .mgb: return "Main Gate Building"
        case .prp: return "Proctor's Office"
        case .sjt: return "SJT Block"
        case .tt: return "TT Block"
        case .smv: return "SMV Block"
        case .mb: return "Main Building"
        case .cdmm: return "CDMM Building"
        case .gdn: return "GDN Block"
        }
    }
}

// Enum for bike status
enum BikeStatus: String, Codable {
    case available = "Available"
    case rented = "Rented"
    case maintenance = "Maintenance"
    case damaged = "Damaged"
}

// Enum for bike types
enum BikeType: String, Codable {
    case city = "City Cruiser"
    case mountain = "Mountain"
    case electric = "Electric"
    case road = "Road"
    case folding = "Folding"
    case hybrid = "Hybrid"
    case comfort = "Comfort"
}

// Distance matrix between buildings (in meters)
struct DistanceMatrix {
    // Distance from row building to column building
    private static let distances: [Building: [Building: Double]] = [
        .mgb: [.mgb: 0, .prp: 150, .sjt: 300, .tt: 450, .smv: 600, .mb: 750, .cdmm: 900, .gdn: 1050],
        .prp: [.mgb: 150, .prp: 0, .sjt: 150, .tt: 300, .smv: 450, .mb: 600, .cdmm: 750, .gdn: 900],
        .sjt: [.mgb: 300, .prp: 150, .sjt: 0, .tt: 150, .smv: 300, .mb: 450, .cdmm: 600, .gdn: 750],
        .tt: [.mgb: 450, .prp: 300, .sjt: 150, .tt: 0, .smv: 150, .mb: 300, .cdmm: 450, .gdn: 600],
        .smv: [.mgb: 600, .prp: 450, .sjt: 300, .tt: 150, .smv: 0, .mb: 150, .cdmm: 300, .gdn: 450],
        .mb: [.mgb: 750, .prp: 600, .sjt: 450, .tt: 300, .smv: 150, .mb: 0, .cdmm: 150, .gdn: 300],
        .cdmm: [.mgb: 900, .prp: 750, .sjt: 600, .tt: 450, .smv: 300, .mb: 150, .cdmm: 0, .gdn: 150],
        .gdn: [.mgb: 1050, .prp: 900, .sjt: 750, .tt: 600, .smv: 450, .mb: 300, .cdmm: 150, .gdn: 0]
    ]
    
    // Get distance between two buildings
    static func getDistance(from startBuilding: Building, to endBuilding: Building) -> Double {
        return distances[startBuilding]?[endBuilding] ?? 0
    }
    
    // Calculate cost based on distance and base rate
    static func calculateCost(from startBuilding: Building, to endBuilding: Building, baseRatePerKm: Double = 10.0) -> Double {
        let distanceInKm = getDistance(from: startBuilding, to: endBuilding) / 1000.0
        // Minimum cost is for 1 km
        let effectiveDistance = max(1.0, distanceInKm)
        return effectiveDistance * baseRatePerKm
    }
    
    // Get nearby buildings for a given building (within 2 buildings distance)
    static func getNearbyBuildings(for building: Building) -> [Building] {
        let buildingsInOrder: [Building] = [.mgb, .prp, .sjt, .tt, .smv, .mb, .cdmm, .gdn]
        
        guard let buildingIndex = buildingsInOrder.firstIndex(of: building) else {
            return []
        }
        
        var nearbyBuildings: [Building] = []
        
        // Check buildings within 2 positions before and after
        for i in max(0, buildingIndex - 2)...min(buildingsInOrder.count - 1, buildingIndex + 2) {
            if i != buildingIndex { // Exclude the building itself
                nearbyBuildings.append(buildingsInOrder[i])
            }
        }
        
        return nearbyBuildings
    }
}

// Enhanced bike model with status and location
struct Bike: Identifiable, Codable {
    var id = UUID()
    var name: String
    var nonPeakPricePerHour: Double
    var peakPricePerHour: Double
    var imageName: String
    var status: BikeStatus = .available
    var location: Building  // VIT campus building
    var type: BikeType
    var batteryLevel: Int?  // For electric bikes (0-100%)
    var isLocked: Bool = true
    var lastServiced: Date?
    var isDamaged: Bool = false
    var damageReport: String?
    
    // Price per hour based on current time (peak or non-peak)
    var pricePerHour: Double { 
        let predictor = PeakHourPredictor()
        let prediction = predictor.getCurrentPrediction()
        return prediction.isPeakHour ? peakPricePerHour : nonPeakPricePerHour
    }
    
    // Computed property for convenience
    var price: Double { pricePerHour }
}

// Rental model to track active rentals
struct Rental: Identifiable, Codable {
    var id = UUID()
    var bikeId: UUID
    var startTime: Date
    var endTime: Date?
    var totalCost: Double?
    var isActive: Bool = true
    var userId: String  // Simplified user ID
    var startBuilding: Building
    var endBuilding: Building
    var isOverdue: Bool = false
    var fineAmount: Double?
}

// Station model for VIT campus locations
struct Station: Identifiable, Codable {
    var id = UUID()
    var name: String
    var building: Building
    var locationDescription: String
    var latitude: Double
    var longitude: Double
    var availableBikes: Int
    var totalSlots: Int
}

// User model
struct User: Identifiable, Codable {
    let id: UUID
    var name: String
    var email: String
    var phoneNumber: String?
    var activeRentalId: UUID?
    var rentalHistory: [UUID]
    let isPremium: Bool
    var vitId: String? // VIT student ID card number
    var isEmailVerified: Bool = false
    var isStudentValidated: Bool = false
    
    // Validate if email is a VIT student email
    func isValidVitEmail() -> Bool {
        let vitEmailRegex = "^[a-zA-Z0-9._%+-]+@vitstudent\\.ac\\.in$"
        let vitEmailTest = NSPredicate(format: "SELF MATCHES %@", vitEmailRegex)
        return vitEmailTest.evaluate(with: email)
    }
    
    // Validate VIT ID card format (e.g., 23BCE2021)
    func isValidVitId() -> Bool {
        guard let vitId = vitId else { return false }
        let vitIdRegex = "^2[0-9]B[A-Z]{2}[0-9]{4}$"
        let vitIdTest = NSPredicate(format: "SELF MATCHES %@", vitIdRegex)
        return vitIdTest.evaluate(with: vitId)
    }
}

// Main rental management class
class RentalManager: ObservableObject {
    @Published var bikes: [Bike] = []
    @Published var rentals: [Rental] = []
    @Published var stations: [Station] = []
    @Published var currentUser: User?
    
    // Constants for rental rules
    private let maxRentalDurationInMinutes = 20.0 // 20 minutes maximum rental time
    private let finePerExtraMinute = 0.50 // ₹0.50 fine per extra minute
    private let baseRatePerKilometer = 10.0 // Base rate per kilometer
    
    // Mock data initialization
    init() {
        initializeMockData()
    }
    
    private func initializeMockData() {
        // Sample bikes with VIT campus buildings with peak and non-peak pricing
        bikes = [
            Bike(name: "City Cruiser", nonPeakPricePerHour: 2.50, peakPricePerHour: 3.25, imageName: "bike1", location: .mgb, type: .city, batteryLevel: nil, lastServiced: Calendar.current.date(byAdding: .day, value: -3, to: Date())),
            Bike(name: "Mountain Rider", nonPeakPricePerHour: 3.00, peakPricePerHour: 3.75, imageName: "bike2", location: .prp, type: .mountain, batteryLevel: nil, lastServiced: Calendar.current.date(byAdding: .day, value: -1, to: Date())),
            Bike(name: "Electric Bike", nonPeakPricePerHour: 4.50, peakPricePerHour: 5.75, imageName: "bike3", location: .sjt, type: .electric, batteryLevel: 85, lastServiced: Calendar.current.date(byAdding: .day, value: -2, to: Date())),
            Bike(name: "Road Bike", nonPeakPricePerHour: 3.50, peakPricePerHour: 4.25, imageName: "bike4", location: .tt, type: .road, batteryLevel: nil, lastServiced: Calendar.current.date(byAdding: .day, value: -5, to: Date())),
            Bike(name: "Folding Bike", nonPeakPricePerHour: 2.75, peakPricePerHour: 3.50, imageName: "bike5", location: .smv, type: .folding, batteryLevel: nil, lastServiced: Calendar.current.date(byAdding: .day, value: -2, to: Date())),
            Bike(name: "Electric City Bike", nonPeakPricePerHour: 4.25, peakPricePerHour: 5.50, imageName: "bike6", location: .mb, type: .electric, batteryLevel: 70, lastServiced: Calendar.current.date(byAdding: .day, value: -4, to: Date())),
            Bike(name: "Hybrid Bike", nonPeakPricePerHour: 3.25, peakPricePerHour: 4.00, imageName: "bike7", location: .cdmm, type: .hybrid, batteryLevel: nil, lastServiced: Calendar.current.date(byAdding: .day, value: -3, to: Date())),
            Bike(name: "Comfort Bike", nonPeakPricePerHour: 2.90, peakPricePerHour: 3.65, imageName: "bike8", location: .gdn, type: .comfort, batteryLevel: nil, lastServiced: Calendar.current.date(byAdding: .day, value: -2, to: Date()))
        ]
        
        // Sample stations on VIT campus (one per building)
        stations = [
            Station(name: "MGB Station", building: .mgb, locationDescription: "Ground floor, Main Gate Building", latitude: 12.9716, longitude: 77.5946, availableBikes: 4, totalSlots: 8),
            Station(name: "PRP Station", building: .prp, locationDescription: "Ground floor, Proctor's Office", latitude: 12.9717, longitude: 77.5947, availableBikes: 3, totalSlots: 6),
            Station(name: "SJT Station", building: .sjt, locationDescription: "Ground floor, SJT Block", latitude: 12.9718, longitude: 77.5948, availableBikes: 3, totalSlots: 6),
            Station(name: "TT Station", building: .tt, locationDescription: "Ground floor, TT Block", latitude: 12.9719, longitude: 77.5949, availableBikes: 3, totalSlots: 6),
            Station(name: "SMV Station", building: .smv, locationDescription: "Ground floor, SMV Block", latitude: 12.9720, longitude: 77.5950, availableBikes: 3, totalSlots: 6),
            Station(name: "MB Station", building: .mb, locationDescription: "Ground floor, Main Building", latitude: 12.9721, longitude: 77.5951, availableBikes: 3, totalSlots: 6),
            Station(name: "CDMM Station", building: .cdmm, locationDescription: "Ground floor, CDMM Building", latitude: 12.9722, longitude: 77.5952, availableBikes: 3, totalSlots: 6),
            Station(name: "GDN Station", building: .gdn, locationDescription: "Ground floor, GDN Block", latitude: 12.9723, longitude: 77.5953, availableBikes: 3, totalSlots: 6)
        ]
        
        // Mock user (valid VIT student)
        currentUser = User(
            id: UUID(),
            name: "Barath S",
            email: "barath.s2023@vitstudent.ac.in",
            phoneNumber: "9876543210",
            activeRentalId: nil,
            rentalHistory: [],
            isPremium: false,
            vitId: "23BCE2021",
            isEmailVerified: true,
            isStudentValidated: true
        )
    }
    
    // Start a new rental with start and end buildings
    func startRental(bikeId: UUID, startBuilding: Building, endBuilding: Building) -> Rental? {
        // Find the bike
        guard let bikeIndex = bikes.firstIndex(where: { $0.id == bikeId }),
              bikes[bikeIndex].status == .available,
              let user = currentUser,
              user.isStudentValidated,
              user.isValidVitEmail() else {
            return nil
        }
        
        // Create a new rental with building information
        let newRental = Rental(
            bikeId: bikeId,
            startTime: Date(),
            endTime: nil,
            totalCost: nil,
            isActive: true,
            userId: user.id.uuidString,
            startBuilding: startBuilding,
            endBuilding: endBuilding,
            isOverdue: false,
            fineAmount: nil
        )
        
        // Update bike status
        bikes[bikeIndex].status = .rented
        
        // Add rental to list
        rentals.append(newRental)
        
        // Update user's active rental
        currentUser?.activeRentalId = newRental.id
        
        return newRental
    }
    
    // End an active rental with distance-based pricing and time limits
    func endRental(rentalId: UUID, actualEndBuilding: Building? = nil, reportDamage: Bool = false, damageDescription: String? = nil) -> Double? {
        guard let rentalIndex = rentals.firstIndex(where: { $0.id == rentalId }),
              rentals[rentalIndex].isActive,
              let bikeIndex = bikes.firstIndex(where: { $0.id == rentals[rentalIndex].bikeId }) else {
            return nil
        }
        
        // Update rental
        let endTime = Date()
        rentals[rentalIndex].endTime = endTime
        rentals[rentalIndex].isActive = false
        
        // Use actual end building if provided, otherwise use the one from the rental
        let endBuilding = actualEndBuilding ?? rentals[rentalIndex].endBuilding
        
        // Calculate distance and base cost using DistanceMatrix
        let distanceInMeters = DistanceMatrix.getDistance(from: rentals[rentalIndex].startBuilding, to: endBuilding)
        let distanceInKilometers = distanceInMeters / 1000.0
        // Minimum cost is for 1 km
        let effectiveDistance = max(1.0, distanceInKilometers)
        let baseCost = effectiveDistance * baseRatePerKilometer
        
        // Check if the rental is overdue and calculate fines
        let durationInSeconds = endTime.timeIntervalSince(rentals[rentalIndex].startTime)
        let durationInMinutes = durationInSeconds / 60
        var fineAmount: Double = 0.0
        
        if durationInMinutes > maxRentalDurationInMinutes {
            let extraMinutes = durationInMinutes - maxRentalDurationInMinutes
            fineAmount = extraMinutes * finePerExtraMinute
            rentals[rentalIndex].isOverdue = true
            rentals[rentalIndex].fineAmount = fineAmount
        }
        
        // Calculate total cost
        let totalCost = baseCost + fineAmount
        rentals[rentalIndex].totalCost = totalCost
        
        // Update bike status
        if reportDamage {
            bikes[bikeIndex].status = .damaged
            bikes[bikeIndex].isDamaged = true
            bikes[bikeIndex].damageReport = damageDescription
        } else {
            bikes[bikeIndex].status = .available
        }
        
        // Update bike's location to the end building
        bikes[bikeIndex].location = endBuilding
        
        // Update user's active rental and rental history
        currentUser?.activeRentalId = nil
        if !currentUser!.rentalHistory.contains(rentalId) {
            currentUser?.rentalHistory.append(rentalId)
        }
        
        return totalCost
    }
    
    // Find available bikes (excluding damaged ones)
    func getAvailableBikes() -> [Bike] {
        return bikes.filter { $0.status == .available && !$0.isDamaged }
    }
    
    // Find available bikes at a specific building
    func getAvailableBikes(at building: Building) -> [Bike] {
        return bikes.filter { $0.status == .available && $0.location == building && !$0.isDamaged }
    }
    
    // Get active rental for current user
    func getActiveRental() -> Rental? {
        guard let activeRentalId = currentUser?.activeRentalId else {
            return nil
        }
        return rentals.first(where: { $0.id == activeRentalId && $0.isActive })
    }
    
    // Get bike by ID
    func getBike(id: UUID) -> Bike? {
        return bikes.first { $0.id == id }
    }
    
    // Report bike damage
    func reportBikeDamage(bikeId: UUID, description: String, reporterId: UUID) {
        guard let bikeIndex = bikes.firstIndex(where: { $0.id == bikeId }) else {
            return
        }
        
        bikes[bikeIndex].status = .damaged
        bikes[bikeIndex].isDamaged = true
        bikes[bikeIndex].damageReport = description
        
        // If this bike was part of an active rental, end the rental and mark as damaged
        if let activeRental = rentals.first(where: { $0.bikeId == bikeId && $0.isActive }) {
            let _ = endRental(rentalId: activeRental.id, reportDamage: true, damageDescription: description)
        }
    }
    
    // Find alternative bike when one is damaged
    func findAlternativeBike(preferredBuilding: Building) -> Bike? {
        // First try to find an available bike at the preferred building
        let availableAtPreferredBuilding = getAvailableBikes(at: preferredBuilding)
        if let alternativeBike = availableAtPreferredBuilding.randomElement() {
            return alternativeBike
        }
        
        // If none available at preferred building, look for nearby buildings
        let nearbyBuildings = DistanceMatrix.getNearbyBuildings(for: preferredBuilding)
        for building in nearbyBuildings {
            let availableBikes = getAvailableBikes(at: building)
            if let alternativeBike = availableBikes.randomElement() {
                return alternativeBike
            }
        }
        
        // If no bikes available nearby, return any available bike
        let allAvailableBikes = getAvailableBikes()
        return allAvailableBikes.randomElement()
    }
    
    // Get rental history for current user
    func getRentalHistory() -> [Rental] {
        guard let userId = currentUser?.id.uuidString else {
            return []
        }
        return rentals.filter { $0.userId == userId && !$0.isActive }
    }
    
    // Get stations sorted by distance (mock implementation)
    func getStationsSortedByDistance() -> [Station] {
        // In a real app, this would use actual location data
        // For now, just return stations in a fixed order
        return stations
    }
    
    // Get bikes at a specific station
    func getBikesAtStation(station: Station) -> [Bike] {
        return bikes.filter { $0.location == station.building && $0.status == .available && !$0.isDamaged }
    }
    
    // Logout user
    func logoutUser() {
        // In a real app, this would handle actual logout logic
        // For now, we'll just reset to a default user
        resetToDefaultUser()
    }
    
    // Validate student credentials (for use in login flow)
    func validateStudentCredentials(email: String, vitId: String) -> Bool {
        let tempUser = User(
            id: UUID(),
            name: "",
            email: email,
            phoneNumber: nil,
            activeRentalId: nil,
            rentalHistory: [],
            isPremium: false,
            vitId: vitId,
            isEmailVerified: false,
            isStudentValidated: false
        )
        
        return tempUser.isValidVitEmail() && tempUser.isValidVitId()
    }
    
    // Update user information
    func updateUser(_ updatedUser: User) {
        // In a real app, this would update the user data on a server
        // For now, we'll just update the local user object
        if currentUser?.id == updatedUser.id {
            currentUser = updatedUser
        }
    }
    
    // Reset to default user (for demo purposes)
    private func resetToDefaultUser() {
        let defaultUser = User(
            id: UUID(),
            name: "VIT Student",
            email: "student@vit.ac.in",
            phoneNumber: nil,
            activeRentalId: nil,
            rentalHistory: [],
            isPremium: false,
            vitId: nil,
            isEmailVerified: false,
            isStudentValidated: false
        )
        currentUser = defaultUser
    }
}