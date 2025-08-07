//
//  ReceiptAssignmentHelper.swift
//  Whisp
//
//  Created by Rashid Iqbal on 7/15/25.
//
import Foundation
import CoreLocation

func assignReceiptToStore(receiptText: String, userLocation: CLLocation?, stores: [Store], distanceThreshold: Double = 200) -> Int? {
    // 1. Try by location if available
    if let location = userLocation {
        let closeStores = stores.enumerated().filter {
            let storeLoc = CLLocation(latitude: $0.element.latitude, longitude: $0.element.longitude)
            return storeLoc.distance(from: location) < distanceThreshold
        }
        if let first = closeStores.first {
            return first.offset
        }
    }
    // 2. Try by OCR text match
    for (i, store) in stores.enumerated() {
        if receiptText.localizedCaseInsensitiveContains(store.name) {
            return i
        }
    }
    // 3. No confident match
    return nil
}


