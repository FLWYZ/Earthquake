//
//  EarthquakeDetailViewModel.swift
//  Earthquakes
//
//  Created by fanglei on 2026/7/25.
//

import Foundation
import Combine
import MapKit

@MainActor
final class EarthquakeDetailViewModel: ObservableObject {
    
    let earthquake: Earthquake
    
    var coordinateRegion: MKCoordinateRegion {
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: earthquake.latitude, longitude: earthquake.longitude),
            span: MKCoordinateSpan(latitudeDelta: 0.5, longitudeDelta: 0.5)
        )
    }
    
    var annotation: EarthquakeAnnotation {
        EarthquakeAnnotation(earthquake: earthquake)
    }
    
    var formattedMagnitude: String {
        earthquake.formattedMagnitude
    }
    
    var formattedPlace: String {
        earthquake.place
    }
    
    var formattedTime: String {
        earthquake.formattedTime
    }
    
    var formattedDepth: String {
        earthquake.formattedDepth
    }
    
    var isMajor: Bool {
        earthquake.isMajor
    }
    
    init(earthquake: Earthquake) {
        self.earthquake = earthquake
    }
}
