//
//  EarthquakeAnnotation.swift
//  Earthquakes
//
//  Created by fanglei on 2026/7/25.
//

import Foundation
import MapKit

final class EarthquakeAnnotation: NSObject, MKAnnotation {
    let earthquake: Earthquake
    let coordinate: CLLocationCoordinate2D
    let title: String?
    let subtitle: String?
    
    init(earthquake: Earthquake) {
        self.earthquake = earthquake
        self.coordinate = CLLocationCoordinate2D(
            latitude: earthquake.latitude,
            longitude: earthquake.longitude
        )
        self.title = earthquake.title
        self.subtitle = "震级: \(earthquake.formattedMagnitude) | 深度: \(earthquake.formattedDepth)"
        super.init()
    }
}
