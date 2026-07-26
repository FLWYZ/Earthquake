//
//  Earthquake.swift
//  Earthquakes
//
//  Created by fanglei on 2026/7/25.
//

import Foundation

struct EarthquakeResponse: Codable {
    let features: [EarthquakeFeature]
}

struct EarthquakeFeature: Codable {
    let properties: EarthquakeProperties
    let geometry: EarthquakeGeometry
    let id: String
}

struct EarthquakeProperties: Codable {
    let mag: Double?
    let place: String?
    let time: TimeInterval
    let title: String?
    let depth: Double?
    
    enum CodingKeys: String, CodingKey {
        case mag, place, time, title, depth
    }
}

struct EarthquakeGeometry: Codable {
    let coordinates: [Double]
    
    var longitude: Double {
        coordinates.first ?? 0
    }
    
    var latitude: Double {
        coordinates.count > 1 ? coordinates[1] : 0
    }
    
    var depthInKm: Double {
        coordinates.count > 2 ? coordinates[2] : 0
    }
}

struct Earthquake: Codable, Identifiable {
    let id: String
    let magnitude: Double
    let place: String
    let time: Date
    let depth: Double
    let latitude: Double
    let longitude: Double
    let title: String
    
    var isMajor: Bool {
        magnitude >= 7.5
    }
    
    var formattedMagnitude: String {
        String(format: "%.1f", magnitude)
    }
    
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: time)
    }
    
    var formattedDepth: String {
        String(format: "%.1f km", depth)
    }
    
    init(from feature: EarthquakeFeature) {
        self.id = feature.id
        self.magnitude = feature.properties.mag ?? 0
        self.place = feature.properties.place ?? "未知位置"
        self.time = Date(timeIntervalSince1970: feature.properties.time / 1000)
        self.depth = feature.geometry.depthInKm
        self.latitude = feature.geometry.latitude
        self.longitude = feature.geometry.longitude
        self.title = feature.properties.title ?? "地震详情"
    }
    
    init(id: String, magnitude: Double, place: String, time: Date, depth: Double, latitude: Double, longitude: Double, title: String) {
        self.id = id
        self.magnitude = magnitude
        self.place = place
        self.time = time
        self.depth = depth
        self.latitude = latitude
        self.longitude = longitude
        self.title = title
    }
}
