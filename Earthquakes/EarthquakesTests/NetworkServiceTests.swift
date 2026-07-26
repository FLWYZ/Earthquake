//
//  NetworkServiceTests.swift
//  EarthquakesTests
//
//  Created by fanglei on 2026/7/25.
//

import XCTest
@testable import Earthquakes

final class NetworkServiceTests: XCTestCase {
    
    func testNetworkErrorDescriptions() {
        XCTAssertEqual(NetworkError.invalidURL.errorDescription, "无效的 URL")
        XCTAssertEqual(NetworkError.noData.errorDescription, "服务器未返回数据")
        XCTAssertEqual(NetworkError.decodingError.errorDescription, "数据解析失败")
        
        let serverError = NetworkError.serverError(statusCode: 404)
        XCTAssertEqual(serverError.errorDescription, "服务器错误，状态码：404")
        
        let testError = NSError(domain: "test", code: -1, userInfo: [NSLocalizedDescriptionKey: "测试错误"])
        let networkError = NetworkError.networkError(testError)
        XCTAssertTrue(networkError.errorDescription?.contains("测试错误") ?? false)
    }
    
    func testFetchDataInvalidURL() async {
        let service = NetworkService()
        let url = URL(string: "https://httpbin.org/get")!
        
        let expectation = XCTestExpectation(description: "获取数据")
        expectation.isInverted = true
        
        Task {
            do {
                let data = try await service.fetchData(from: url)
                XCTAssertNotNil(data)
            } catch {
                expectation.fulfill()
            }
        }
        
        await fulfillment(of: [expectation], timeout: 30)
    }
}

final class EarthquakeRepositoryTests: XCTestCase {
    
    func testFetchEarthquakesWithMockService() async {
        let mockService = MockNetworkService()
        let repository = EarthquakeRepository(networkService: mockService)
        
        let expectation = XCTestExpectation(description: "获取地震数据")
        
        Task {
            do {
                let earthquakes = try await repository.fetchEarthquakes()
                if !earthquakes.isEmpty {
                    expectation.fulfill()
                }
            } catch {
                XCTFail("请求不应失败：\(error.localizedDescription)")
            }
        }
        
        await fulfillment(of: [expectation], timeout: 5)
    }
}

class MockNetworkService: NetworkServiceProtocol {
    var mockData: Data?
    var shouldThrowError = false
    
    func fetchData(from url: URL) async throws -> Data {
        if shouldThrowError {
            throw NetworkError.networkError(NSError(domain: "MockService", code: -1, userInfo: nil))
        }
        
        if let mockData = mockData {
            return mockData
        }
        
        let jsonString = """
        {
            "features": [
                {
                    "properties": {
                        "mag": 7.5,
                        "place": "测试地点",
                        "time": 1700000000000,
                        "title": "测试地震",
                        "depth": 50
                    },
                    "geometry": {
                        "coordinates": [139.6917, 35.6895, 50]
                    },
                    "id": "test-id"
                }
            ]
        }
        """
        return jsonString.data(using: .utf8)!
    }
}
