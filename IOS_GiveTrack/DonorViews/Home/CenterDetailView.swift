import SwiftUI
import MapKit

struct CenterDetailView: View {
    let cause: Cause
    @Environment(\.dismiss) private var dismiss
    
    // Real coordinates for each cause based on location string
    private func getCoordinates(for location: String) -> CLLocationCoordinate2D? {
        let locationMap: [String: CLLocationCoordinate2D] = [
            "Kenya, East Africa": CLLocationCoordinate2D(latitude: -1.2921, longitude: 36.8219),
            "Ghana, West Africa": CLLocationCoordinate2D(latitude: 5.6037, longitude: -0.1870),
            "Amazon Basin, Brazil": CLLocationCoordinate2D(latitude: -3.4653, longitude: -62.2159),
            "Somalia, East Africa": CLLocationCoordinate2D(latitude: 2.0469, longitude: 45.3182)
        ]
        
        // Try exact match
        if let coords = locationMap[location] {
            return coords
        }
        
        // Try partial match
        for (key, coords) in locationMap {
            if location.contains(key.components(separatedBy: ",").first ?? "") {
                return coords
            }
        }
        
        // Default to center of Africa
        return CLLocationCoordinate2D(latitude: 4.0, longitude: 21.0)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    // MARK: - Organization Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text(cause.organisation)
                            .font(.title2.bold())
                            .foregroundColor(AppTheme.primary)
                        
                        HStack {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(.blue)
                                .font(.caption)
                            Text("Verified Nonprofit Organization")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.horizontal)
                    
                    // MARK: - Center Location Map
                    VStack(alignment: .leading, spacing: 8) {
                        Text("📍 Center Location")
                            .font(.headline)
                        
                        Text(cause.location)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        if let coordinate = getCoordinates(for: cause.location) {
                            Map(initialPosition: .region(MKCoordinateRegion(
                                center: coordinate,
                                span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
                            ))) {
                                Marker(cause.title, coordinate: coordinate)
                                    .tint(.green)
                            }
                            .frame(height: 250)
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                            )
                        } else {
                            VStack {
                                Image(systemName: "mappin.and.ellipse")
                                    .font(.largeTitle)
                                    .foregroundColor(.gray)
                                Text(cause.location)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .frame(height: 150)
                            .frame(maxWidth: .infinity)
                            .background(Color(.systemGray6))
                            .cornerRadius(16)
                        }
                    }
                    .padding(.horizontal)
                    
                    // MARK: - Where Your Donation Goes
                    VStack(alignment: .leading, spacing: 12) {
                        Text("💚 Where Your Donation Goes")
                            .font(.headline)
                        
                        Text("100% of your donation goes directly to \(cause.organisation)'s work in \(cause.location).")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Divider()
                        
                        // Impact breakdown
                        if let impact = cause.donationImpacts.first {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("For every $\(Int(impact.amount)):")
                                    .font(.subheadline.bold())
                                Text("✓ \(impact.description)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    
                    // MARK: - Progress
                    VStack(alignment: .leading, spacing: 12) {
                        Text("📊 Campaign Progress")
                            .font(.headline)
                        
                        HStack {
                            Text("Raised: $\(Int(cause.raisedAmount))")
                                .font(.subheadline.bold())
                                .foregroundColor(AppTheme.primary)
                            Spacer()
                            Text("Goal: $\(Int(cause.goalAmount))")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        ProgressView(value: cause.progress)
                            .tint(AppTheme.primary)
                        
                        Text("\(cause.progressPercent) funded • \(cause.donorCount) donors")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    
                    // MARK: - Contact & Support
                    VStack(alignment: .leading, spacing: 12) {
                        Text("📞 Get Involved")
                            .font(.headline)
                        
                        HStack(spacing: 20) {
                            let websiteURL = "https://www.\(cause.organisation.lowercased().replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "Foundation", with: "")).org"
                            
                            if let url = URL(string: websiteURL) {
                                Link(destination: url) {
                                    Label("Visit Website", systemImage: "safari")
                                        .font(.caption)
                                }
                            }
                            
                            let emailURL = "mailto:info@\(cause.organisation.lowercased().replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "Foundation", with: "")).org"
                            if let url = URL(string: emailURL) {
                                Link(destination: url) {
                                    Label("Contact", systemImage: "envelope")
                                        .font(.caption)
                                }
                            }
                        }
                        .foregroundColor(AppTheme.primary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    
                    Spacer().frame(height: 40)
                }
                .padding(.vertical)
            }
            .navigationTitle("Center Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    CenterDetailView(cause: Cause.samples[0])
}
