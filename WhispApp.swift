//
//  WhispApp.swift
//  Whisp
//
//  Created by Rashid Iqbal on 7/21/25.
//

import SwiftUI

@main
struct WhispApp: App {
    @StateObject var storeManager = StoreManager()
    @StateObject var locationManager = LocationManager()

    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    init() {
        appDelegate.storeManager = storeManager
    }

    var body: some Scene {
        WindowGroup {
            ContentView(storeManager: storeManager, locationManager: locationManager)
        }
    }
}
