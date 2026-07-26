//
//  EarthquakeListViewModelTests.swift
//  EarthquakesTests
//
//  Created by fanglei on 2026/7/25.
//

import XCTest
@testable import Earthquakes

@MainActor
final class EarthquakeListViewModelTests: XCTestCase {
    
    func testInitialStateIsIdle() async {
        let mockRepository = MockEarthquakeRepository()
        let viewModel = EarthquakeListViewModel(repository: mockRepository)
        
        let state = await viewModel.state
        if case .idle = state {
            XCTAssertTrue(true)
        } else {
            XCTFail("初始状态应为 idle")
        }
    }
    
    func testFetchEarthquakesSuccess() async {
        let mockRepository = MockEarthquakeRepository()
        mockRepository.mockEarthquakes = [
            Earthquake(id: "1", magnitude: 8.0, place: "地点1", time: Date(), depth: 10, latitude: 35.0, longitude: 139.0, title: "地震1"),
            Earthquake(id: "2", magnitude: 6.5, place: "地点2", time: Date(), depth: 20, latitude: 36.0, longitude: 140.0, title: "地震2")
        ]
        
        let viewModel = EarthquakeListViewModel(repository: mockRepository)
        await viewModel.fetchEarthquakes()
        
        if case .success(let earthquakes) = viewModel.state {
            XCTAssertEqual(earthquakes.count, 2)
            XCTAssertEqual(earthquakes.first?.magnitude, 8.0, "应按震级降序排列")
        } else {
            XCTFail("状态应为 success")
        }
    }
    
    func testFetchEarthquakesFailure() async {
        let mockRepository = MockEarthquakeRepository()
        mockRepository.shouldThrowError = true
        
        let viewModel = EarthquakeListViewModel(repository: mockRepository)
        await viewModel.fetchEarthquakes()
        
        if case .failure(let errorMessage) = viewModel.state {
            XCTAssertFalse(errorMessage.isEmpty, "错误信息不应为空")
        } else {
            XCTFail("状态应为 failure")
        }
    }
    
    func testEarthquakeAtIndex() async {
        let mockRepository = MockEarthquakeRepository()
        let testEarthquakes = [
            Earthquake(id: "1", magnitude: 8.0, place: "地点1", time: Date(), depth: 10, latitude: 35.0, longitude: 139.0, title: "地震1"),
            Earthquake(id: "2", magnitude: 6.5, place: "地点2", time: Date(), depth: 20, latitude: 36.0, longitude: 140.0, title: "地震2")
        ]
        mockRepository.mockEarthquakes = testEarthquakes
        
        let viewModel = EarthquakeListViewModel(repository: mockRepository)
        await viewModel.fetchEarthquakes()
        
        let earthquake = viewModel.earthquake(at: 0)
        XCTAssertNotNil(earthquake)
        XCTAssertEqual(earthquake?.id, "1")
        
        let invalidEarthquake = viewModel.earthquake(at: 99)
        XCTAssertNil(invalidEarthquake, "无效索引应返回 nil")
    }
}

class MockEarthquakeRepository: EarthquakeRepositoryProtocol {
    var mockEarthquakes: [Earthquake] = []
    var shouldThrowError = false
    
    func fetchEarthquakes() async throws -> [Earthquake] {
        if shouldThrowError {
            throw NSError(domain: "MockRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "模拟错误"])
        }
        return mockEarthquakes
    }
}
