import SwiftUI
import MapKit
import FirebaseAuth

struct ImpactMapView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var cameraPosition: MapCameraPosition = .automatic
    @State private var selectedCampaign: TestCampaign?
    @State private var showDetail = false
    @State private var mapPins: [TestCampaign] = []
    @State private var isLoading = true
    
    // MARK: - Test Campaigns (Shows immediately for testing)
    // These will ALWAYS show on map, even without Firebase data
    let testCampaigns: [TestCampaign] = [
        TestCampaign(
            name: "Clean Water Project",
            district: "Galle",
            coordinate: CLLocationCoordinate2D(latitude: 6.0328, longitude: 80.2168),
            description: "Providing clean drinking water to families in Galle district",
            raised: 2500,
            goal: 10000,
            emoji: "💧"
        ),
        TestCampaign(
            name: "School Building",
            district: "Kandy",
            coordinate: CLLocationCoordinate2D(latitude: 7.2906, longitude: 80.6337),
            description: "Building new classrooms for children in Kandy",
            raised: 5000,
            goal: 15000,
            emoji: "📚"
        ),
        TestCampaign(
            name: "Tree Plantation",
            district: "Colombo",
            coordinate: CLLocationCoordinate2D(latitude: 6.9271, longitude: 79.8612),
            description: "Planting trees across Colombo city",
            raised: 1500,
            goal: 8000,
            emoji: "🌳"
        ),
        TestCampaign(
            name: "Healthcare Center",
            district: "Jaffna",
            coordinate: CLLocationCoordinate2D(latitude: 9.6615, longitude: 80.0255),
            description: "Medical supplies for families in Jaffna",
            raised: 3000,
            goal: 12000,
            emoji: "🏥"
        )
    ]
    
    struct TestCampaign: Identifiable {
        let id = UUID()
        let name: String
        let district: String
        let coordinate: CLLocationCoordinate2D
        let description: String
        let raised: Double
        let goal: Double
        let emoji: String
        
        var progress: Double {
            min(raised / goal, 1.0)
        }
    }
    
    // MARK: - Sri Lanka Coordinates
    let sriLankaCoordinates: [String: CLLocationCoordinate2D] = [
        "Colombo": CLLocationCoordinate2D(latitude: 6.9271, longitude: 79.8612),
        "Gampaha": CLLocationCoordinate2D(latitude: 7.0911, longitude: 79.9944),
        "Kalutara": CLLocationCoordinate2D(latitude: 6.5851, longitude: 79.9607),
        "Kandy": CLLocationCoordinate2D(latitude: 7.2906, longitude: 80.6337),
        "Matale": CLLocationCoordinate2D(latitude: 7.4674, longitude: 80.6220),
        "Nuwara Eliya": CLLocationCoordinate2D(latitude: 6.9497, longitude: 80.7891),
        "Galle": CLLocationCoordinate2D(latitude: 6.0328, longitude: 80.2168),
        "Matara": CLLocationCoordinate2D(latitude: 5.9498, longitude: 80.5353),
        "Hambantota": CLLocationCoordinate2D(latitude: 6.1265, longitude: 81.1192),
        "Jaffna": CLLocationCoordinate2D(latitude: 9.6615, longitude: 80.0255),
        "Kilinochchi": CLLocationCoordinate2D(latitude: 9.3989, longitude: 80.3990),
        "Mannar": CLLocationCoordinate2D(latitude: 8.9808, longitude: 79.9199),
        "Vavuniya": CLLocationCoordinate2D(latitude: 8.7508, longitude: 80.4918),
        "Mullaitivu": CLLocationCoordinate2D(latitude: 9.2698, longitude: 80.8104),
        "Trincomalee": CLLocationCoordinate2D(latitude: 8.5663, longitude: 81.2336),
        "Batticaloa": CLLocationCoordinate2D(latitude: 7.7176, longitude: 81.7003),
        "Ampara": CLLocationCoordinate2D(latitude: 7.2794, longitude: 81.6828),
        "Kurunegala": CLLocationCoordinate2D(latitude: 7.4800, longitude: 80.3600),
        "Puttalam": CLLocationCoordinate2D(latitude: 8.0310, longitude: 79.8354),
        "Anuradhapura": CLLocationCoordinate2D(latitude: 8.3114, longitude: 80.4037),
        "Polonnaruwa": CLLocationCoordinate2D(latitude: 7.9393, longitude: 81.0019),
        "Badulla": CLLocationCoordinate2D(latitude: 6.9931, longitude: 81.0550),
        "Monaragala": CLLocationCoordinate2D(latitude: 6.8736, longitude: 81.3494),
        "Ratnapura": CLLocationCoordinate2D(latitude: 6.6820, longitude: 80.3996),
        "Kegalle": CLLocationCoordinate2D(latitude: 7.2533, longitude: 80.3440)
    ]
    
    // Load campaigns from Firebase OR use test data
    private func loadCampaigns() {
        isLoading = true
        mapPins = []
        
        let firebaseCauses = AppViewModel.shared.causes
        let sriLankaCauses = firebaseCauses.filter { cause in
            cause.location.localizedCaseInsensitiveContains("sri lanka") ||
            cause.location.localizedCaseInsensitiveContains("galle") ||
            cause.location.localizedCaseInsensitiveContains("colombo") ||
            cause.location.localizedCaseInsensitiveContains("kandy")
        }
        
        if sriLankaCauses.isEmpty {
            print("🗺️ No Firebase campaigns found, showing test campaigns")
            mapPins = testCampaigns
        } else {
            print("🗺️ Loading \(sriLankaCauses.count) campaigns from Firebase")
            for cause in sriLankaCauses {
                if let coordinate = getCoordinateFromLocation(cause.location) {
                    let campaign = TestCampaign(
                        name: cause.title,
                        district: extractDistrict(from: cause.location),
                        coordinate: coordinate,
                        description: cause.description,
                        raised: cause.raisedAmount,
                        goal: cause.goalAmount,
                        emoji: cause.categoryEmoji
                    )
                    mapPins.append(campaign)
                    print("📍 Added: \(cause.title) at \(cause.location)")
                }
            }
        }
        
        isLoading = false
        print("🗺️ Total pins loaded: \(mapPins.count)")
        
        if let firstPin = mapPins.first {
            cameraPosition = .region(MKCoordinateRegion(
                center: firstPin.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 3.0, longitudeDelta: 3.0)
            ))
        }
    }
    
    private func getCoordinateFromLocation(_ location: String) -> CLLocationCoordinate2D? {
        var district = location
        if location.contains(",") {
            district = location.components(separatedBy: ",").first ?? location
        }
        district = district.trimmingCharacters(in: .whitespaces)
        
        if let coord = sriLankaCoordinates[district] {
            return coord
        }
        
        for (key, coord) in sriLankaCoordinates {
            if district.localizedCaseInsensitiveContains(key) {
                return coord
            }
            if location.localizedCaseInsensitiveContains(key) {
                return coord
            }
        }
        
        return nil
    }
    
    private func extractDistrict(from location: String) -> String {
        if location.contains(",") {
            return location.components(separatedBy: ",").first ?? location
        }
        return location
    }
    
    var body: some View {
        ZStack {
            if isLoading {
                VStack(spacing: 16) {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Loading Sri Lanka campaigns...")
                        .font(.caption)
                }
            } else if mapPins.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "mappin.slash")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                    Text("No Campaigns Yet")
                        .font(.title2)
                        .fontWeight(.medium)
                    Text("Admin needs to create campaigns in Sri Lanka\n\nTap + to add test campaigns")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Map(position: $cameraPosition) {
                    ForEach(mapPins) { pin in
                        Annotation(pin.name, coordinate: pin.coordinate) {
                            Button {
                                selectedCampaign = pin
                            } label: {
                                VStack(spacing: 0) {
                                    Image(systemName: "mappin.circle.fill")
                                        .font(.system(size: 34))
                                        .foregroundColor(.green)
                                        .background(Color.white)
                                        .clipShape(Circle())
                                        .shadow(radius: 2)
                                    Text(pin.name)
                                        .font(.caption2)
                                        .padding(4)
                                        .background(Color.white)
                                        .cornerRadius(4)
                                        .shadow(radius: 2)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .mapControls {
                    MapUserLocationButton()
                    MapCompass()
                    MapScaleView()
                }
                .overlay(alignment: .bottom) {
                    Text("📍 Tap any pin to view and donate")
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.7))
                        .cornerRadius(20)
                        .padding(.bottom, 10)
                }
            }
            
            // Popup when pin tapped
            if let campaign = selectedCampaign {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .onTapGesture { selectedCampaign = nil }
                
                VStack(spacing: 16) {
                    Text(campaign.emoji)
                        .font(.system(size: 48))
                    
                    Text(campaign.name)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)
                    
                    Text("📍 \(campaign.district), Sri Lanka")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Divider()
                    
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Raised")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("$\(Int(campaign.raised))")
                                .font(.headline.bold())
                                .foregroundColor(AppTheme.primary)
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("Goal")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("$\(Int(campaign.goal))")
                                .font(.headline.bold())
                        }
                    }
                    
                    ProgressView(value: campaign.progress)
                        .tint(AppTheme.primary)
                    
                    Text(campaign.description)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Divider()
                    
                    Text("💡 Tap 'View Details' to donate")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    Button("View Details →") {
                        showDetail = true
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(AppTheme.primary)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    
                    Button("Close") {
                        selectedCampaign = nil
                    }
                    .font(.caption)
                    .foregroundColor(.gray)
                }
                .padding()
                .frame(width: 300)
                .background(Color(.systemBackground))
                .cornerRadius(20)
                .shadow(radius: 20)
                .sheet(isPresented: $showDetail) {
                    // Find the actual cause from Firebase or create a dummy
                    if let cause = AppViewModel.shared.causes.first(where: { $0.title == campaign.name }) {
                        CauseDetailView(cause: cause)
                    } else {
                        // Create a dummy cause for test campaigns
                        let dummyCause = Cause(
                            id: UUID().uuidString,
                            title: campaign.name,
                            description: campaign.description,
                            longDescription: campaign.description,
                            category: "Community",
                            categoryEmoji: campaign.emoji,
                            bannerColor: "#E8F5E9",
                            goalAmount: campaign.goal,
                            raisedAmount: campaign.raised,
                            status: .active,
                            organisation: "GiveTrack",
                            location: "\(campaign.district), Sri Lanka",
                            hoursLeft: 720,
                            donorCount: 5,
                            donationImpacts: []
                        )
                        CauseDetailView(cause: dummyCause)
                    }
                }
            }
        }
        .navigationTitle("Impact Map")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "arrow.left")
                        .foregroundColor(.black)
                        .padding(10)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    loadCampaigns()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(AppTheme.primary)
                        .padding(10)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                }
            }
        }
        .onAppear {
            if let userId = Auth.auth().currentUser?.uid {
                AppViewModel.shared.boot(userId: userId)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                loadCampaigns()
            }
        }
    }
}

#Preview {
    NavigationStack {
        ImpactMapView()
    }
}
