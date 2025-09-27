import SwiftUI
import MapKit

// Map annotation for bike locations
struct BikeAnnotation: Identifiable {
    let id: UUID
    let name: String
    let coordinate: CLLocationCoordinate2D
    let bikeId: Int
    let status: BikeStatus
    let price: Double
    let imageName: String
}

// Custom annotation view for bikes on the map
struct BikeAnnotationView: View {
    var bike: BikeAnnotation
    var isSelected: Bool
    var onSelect: () -> Void
    
    var body: some View {
        VStack {
            Button(action: onSelect) {
                ZStack {
                    Circle()
                        .fill(bike.status == .available ? Color.green : Color.gray)
                        .frame(width: isSelected ? 32 : 24, height: isSelected ? 32 : 24)
                        .shadow(radius: 3)
                    
                    if isSelected {
                        Circle()
                            .stroke(Color.blue, lineWidth: 3)
                            .frame(width: 38, height: 38)
                    }
                    
                    Image(systemName: "bicycle")
                        .resizable()
                        .scaledToFit()
                        .frame(width: isSelected ? 18 : 14, height: isSelected ? 18 : 14)
                        .foregroundColor(.white)
                }
            }
            
            if isSelected {
                VStack {
                    Text(bike.name)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                    Text("¥\(bike.price)/hour")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .padding(4)
                .background(Color.white)
                .cornerRadius(8)
                .shadow(radius: 3)
                .offset(y: 4)
            }
        }
    }
}

// Map view for displaying bike locations
struct MapView: View {
    @EnvironmentObject var rentalManager: RentalManager
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 12.9692, longitude: 79.1559), // VIT Vellore coordinates
        span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
    )
    @State private var selectedBikeId: Int?
    @State private var showBikeDetails = false
    @State private var selectedBike: Bike?
    @State private var userLocation: CLLocationCoordinate2D?
    
    // Create annotations from all bikes
    var bikeAnnotations: [BikeAnnotation] {
        rentalManager.bikes.map {
            BikeAnnotation(
                id: UUID(),
                name: $0.name,
                coordinate: CLLocationCoordinate2D(
                    latitude: buildingToCoordinate($0.location).latitude,
                    longitude: buildingToCoordinate($0.location).longitude
                ),
                bikeId: $0.id.hashValue, // Convert UUID to Int for display purposes
                status: $0.status,
                price: $0.pricePerHour,
                imageName: $0.imageName
            )
        }
    }
    
    // Helper function to convert building to approximate coordinates around VIT Vellore
    func buildingToCoordinate(_ building: Building) -> CLLocationCoordinate2D {
        // Coordinates positioned around the VIT Vellore campus center (12.9692° N, 79.1559° E)
        switch building {
        case .mgb:
            return CLLocationCoordinate2D(latitude: 12.9692, longitude: 79.1559) // Main Gate Building - Center
        case .prp:
            return CLLocationCoordinate2D(latitude: 12.9688, longitude: 79.1548) // Proctor's Office
        case .sjt:
            return CLLocationCoordinate2D(latitude: 12.9700, longitude: 79.1565) // SJT Block
        case .tt:
            return CLLocationCoordinate2D(latitude: 12.9695, longitude: 79.1575) // TT Block
        case .smv:
            return CLLocationCoordinate2D(latitude: 12.9682, longitude: 79.1562) // SMV Block
        case .mb:
            return CLLocationCoordinate2D(latitude: 12.9698, longitude: 79.1545) // Main Building
        case .cdmm:
            return CLLocationCoordinate2D(latitude: 12.9705, longitude: 79.1552) // CDMM Building
        case .gdn:
            return CLLocationCoordinate2D(latitude: 12.9678, longitude: 79.1570) // GDN Block
        }
    }
    
    // Main view body broken into subviews for better type-checking
    var body: some View {
        MapContent(
            region: $region,
            bikeAnnotations: bikeAnnotations,
            selectedBikeId: $selectedBikeId,
            selectedBike: $selectedBike,
            rentalManager: rentalManager,
            userLocation: userLocation
        )
        .overlay(
            BikeDetailsOverlay(
                selectedBike: $selectedBike,
                selectedBikeId: $selectedBikeId,
                showBikeDetails: $showBikeDetails
            ),
            alignment: .bottom
        )
        .sheet(
            isPresented: $showBikeDetails,
            content: {
                BookingNavigation(
                    selectedBikeId: selectedBikeId,
                    rentalManager: rentalManager,
                    dismissAction: { showBikeDetails = false }
                )
            }
        )
        .navigationTitle("Bike Locations")
    }
}

// Subview for the main map content with annotations
struct MapContent: View {
    @Binding var region: MKCoordinateRegion
    var bikeAnnotations: [BikeAnnotation]
    @Binding var selectedBikeId: Int?
    @Binding var selectedBike: Bike?
    var rentalManager: RentalManager
    var userLocation: CLLocationCoordinate2D?
    
    var body: some View {
        Map(
            coordinateRegion: $region,
            interactionModes: [.all],
            showsUserLocation: true,
            userTrackingMode: nil,
            annotationItems: bikeAnnotations
        ) { bike in
            MapAnnotation(coordinate: bike.coordinate) {
                BikeAnnotationView(
                    bike: bike,
                    isSelected: selectedBikeId == bike.bikeId,
                    onSelect: { 
                        selectedBikeId = bike.bikeId
                        selectedBike = rentalManager.bikes.first { $0.id.hashValue == bike.bikeId }
                    }
                )
            }
        }
        .edgesIgnoringSafeArea(.all)
        .onAppear {
            // Center map on user location if available
            if let location = userLocation {
                region.center = location
            }
        }
    }
}

// Subview for the bike details bottom sheet
struct BikeDetailsOverlay: View {
    @Binding var selectedBike: Bike?
    @Binding var selectedBikeId: Int?
    @Binding var showBikeDetails: Bool
    
    var body: some View {
        Group {
            if selectedBike != nil {
                BottomSheetView(
                    isVisible: Binding(get: {
                        selectedBike != nil
                    }, set: {
                        if !$0 {
                            selectedBike = nil
                            selectedBikeId = nil
                        }
                    })
                ) {
                    BikeDetailsView(
                        bike: selectedBike!, 
                        onBook: {
                            selectedBike = nil
                            selectedBikeId = nil
                            showBikeDetails = true
                        },
                        onClose: {
                            selectedBike = nil
                            selectedBikeId = nil
                        }
                    )
                }
            }
        }
    }
}

// Subview for the booking sheet navigation
struct BookingNavigation: View {
    var selectedBikeId: Int?
    var rentalManager: RentalManager
    var dismissAction: () -> Void
    
    var body: some View {
        if let bikeId = selectedBikeId, let bike = rentalManager.bikes.first(where: { $0.id.hashValue == bikeId }) {
            BikeBookingSheet(bike: bike, rentalManager: rentalManager, onDismiss: dismissAction)
        }
    }
    
    // Simple initializer without environment object
    init(
        selectedBikeId: Int?,
        rentalManager: RentalManager,
        dismissAction: @escaping () -> Void
    ) {
        self.selectedBikeId = selectedBikeId
        self.rentalManager = rentalManager
        self.dismissAction = dismissAction
    }
}

// Bottom sheet view component
struct BottomSheetView<Content: View>: View {
    @Binding var isVisible: Bool
    let content: Content
    
    init(isVisible: Binding<Bool>, @ViewBuilder content: () -> Content) {
        self._isVisible = isVisible
        self.content = content()
    }
    
    var body: some View {
        if isVisible {
            ZStack {
                // Background dimmer
                Color.black.opacity(0.4)
                    .edgesIgnoringSafeArea(.all)
                    .onTapGesture {
                        isVisible = false
                    }
                
                // Bottom sheet
                VStack {
                    Spacer()
                    VStack {
                        // Handle bar
                        HStack {
                            Spacer()
                            Rectangle()
                                .fill(Color.secondary)
                                .frame(width: 40, height: 4)
                                .cornerRadius(2)
                                .padding()
                            Spacer()
                        }
                        
                        // Content
                        content
                    }
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .transition(.move(edge: .bottom))
                }
            }
            .animation(.easeInOut, value: isVisible)
        }
    }
}

// Note: Original corner radius extension with specific corners has been removed
// to avoid UIKit dependency when compiling directly with swiftc