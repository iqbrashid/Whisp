//
//  NearbyStoresFetcher.swift
//  Whisp
//
//  Created by Rashid Iqbal on 7/20/25.
//

import Foundation
import CoreLocation
import Combine

class NearbyStoresFetcher: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var isLoading: Bool = false
    @Published var stores: [Store] = []
    private let locationManager = CLLocationManager()

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }

    func fetchNearbyStores() {
        guard let location = locationManager.location else {
            isLoading = false
            print("No location available for fetching stores")
            return
        }
        isLoading = true
        let lat = location.coordinate.latitude
        let lon = location.coordinate.longitude
        let boxDelta = 0.035
        let urlString = """
        https://nominatim.openstreetmap.org/search?format=json&limit=10&extratags=1&viewbox=\(lon-boxDelta),\(lat+boxDelta),\(lon+boxDelta),\(lat-boxDelta)&bounded=1&q=supermarket
        """
        guard let url = URL(string: urlString) else {
            self.stores = []
            self.isLoading = false
            print("Failed to construct Nominatim URL")
            return
        }
        var request = URLRequest(url: url)
        request.setValue("WhispApp/1.0 (test@example.com)", forHTTPHeaderField: "User-Agent")

        URLSession.shared.dataTask(with: request) { data, _, _ in
            DispatchQueue.main.async { self.isLoading = false }
            guard let data = data else { return }
            do {
                let results = try JSONDecoder().decode([NominatimPlace].self, from: data)
                DispatchQueue.main.async {
                    let newStores = results.map { place -> Store in
                        let storeLatitude = Double(place.lat) ?? 0
                        let storeLongitude = Double(place.lon) ?? 0
                        let storeLocation = CLLocation(latitude: storeLatitude, longitude: storeLongitude)
                        let distance = location.distance(from: storeLocation) // meters

                        let nameParts = place.display_name.components(separatedBy: ",")
                        let storeName = place.name ?? nameParts.first ?? "Supermarket"
                        let storeAddress = nameParts.dropFirst().joined(separator: ",").trimmingCharacters(in: .whitespaces)

                        return Store(
                            id: UUID(),
                            name: storeName,
                            address: storeAddress,
                            distance: distance, // Store value as meters
                            latitude: storeLatitude,
                            longitude: storeLongitude,
                            isSelected: false,
                            items: [],
                            userFoodTags: [:],
                            purchaseHistory: []
                        )
                    }
                    // Sort by distance (nearest first)
                    self.stores = newStores.sorted { $0.distance < $1.distance }
                }
            } catch {
                print("Decoding error: \(error)")
            }
        }.resume()
    }
}
