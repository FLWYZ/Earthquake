//
//  EarthquakeModelTests.swift
//  EarthquakesTests
//
//  Created by fanglei on 2026/7/25.
//

import XCTest
@testable import Earthquakes

final class EarthquakeModelTests: XCTestCase {
    
    func testEarthquakeProperties() {
        let date = Date()
        let earthquake = Earthquake(
            id: "test123",
            magnitude: 8.2,
            place: "日本东京",
            time: date,
            depth: 35.5,
            latitude: 35.6895,
            longitude: 139.6917,
            title: "日本发生强烈地震"
        )
        
        XCTAssertEqual(earthquake.id, "test123")
        XCTAssertEqual(earthquake.magnitude, 8.2)
        XCTAssertEqual(earthquake.place, "日本东京")
        XCTAssertEqual(earthquake.depth, 35.5)
        XCTAssertEqual(earthquake.latitude, 35.6895)
        XCTAssertEqual(earthquake.longitude, 139.6917)
    }
    
    func testIsMajorEarthquake() {
        let majorEarthquake = Earthquake(
            id: "1",
            magnitude: 7.5,
            place: "测试位置",
            time: Date(),
            depth: 10,
            latitude: 0,
            longitude: 0,
            title: "测试"
        )
        
        let minorEarthquake = Earthquake(
            id: "2",
            magnitude: 6.8,
            place: "测试位置",
            time: Date(),
            depth: 10,
            latitude: 0,
            longitude: 0,
            title: "测试"
        )
        
        XCTAssertTrue(majorEarthquake.isMajor, "震级 >= 7.5 应标记为主要地震")
        XCTAssertFalse(minorEarthquake.isMajor, "震级 < 7.5 不应标记为主要地震")
    }
    
    func testFormattedMagnitude() {
        let earthquake = Earthquake(
            id: "1",
            magnitude: 7.567,
            place: "测试",
            time: Date(),
            depth: 10,
            latitude: 0,
            longitude: 0,
            title: "测试"
        )
        
        XCTAssertEqual(earthquake.formattedMagnitude, "7.6", "震级应保留一位小数")
    }
    
    func testFormattedDepth() {
        let earthquake = Earthquake(
            id: "1",
            magnitude: 7.0,
            place: "测试",
            time: Date(),
            depth: 45.3,
            latitude: 0,
            longitude: 0,
            title: "测试"
        )
        
        XCTAssertEqual(earthquake.formattedDepth, "45.3 km")
    }
    
    func testEarthquakeFromFeature() {
        let feature = EarthquakeFeature(
            properties: EarthquakeProperties(
                mag: 7.8,
                place: "测试地点",
                time: 1700000000000,
                title: "测试地震",
                depth: 50
            ),
            geometry: EarthquakeGeometry(
                coordinates: [139.6917, 35.6895, 50]
            ),
            id: "test-id"
        )
        
        let earthquake = Earthquake(from: feature)
        
        XCTAssertEqual(earthquake.id, "test-id")
        XCTAssertEqual(earthquake.magnitude, 7.8)
        XCTAssertEqual(earthquake.place, "测试地点")
        XCTAssertEqual(earthquake.latitude, 35.6895)
        XCTAssertEqual(earthquake.longitude, 139.6917)
        XCTAssertEqual(earthquake.depth, 50)
    }
    
    func testFormattedTime() {
        let earthquake = Earthquake(
            id: "1",
            magnitude: 7.0,
            place: "测试",
            time: Date(timeIntervalSince1970: 1700000000),
            depth: 10,
            latitude: 0,
            longitude: 0,
            title: "测试"
        )
        
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        let expectedTime = formatter.string(from: Date(timeIntervalSince1970: 1700000000))
        
        XCTAssertEqual(earthquake.formattedTime, expectedTime)
    }
}
