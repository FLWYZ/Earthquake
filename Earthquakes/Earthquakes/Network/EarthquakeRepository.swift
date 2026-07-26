//
//  EarthquakeRepository.swift
//  Earthquakes
//
//  Created by fanglei on 2026/7/25.
//

import Foundation

protocol EarthquakeRepositoryProtocol {
    func fetchEarthquakes() async throws -> [Earthquake]
}

final class EarthquakeRepository {
    
    private let networkService: NetworkServiceProtocol
    private let decoder: JSONDecoder
    
    private let baseURL = "https://earthquake.usgs.gov/fdsnws/event/1/query"
    private let queryParameters: [String: String] = [
        "format": "geojson",
        "starttime": "2023-01-01",
        "endtime": "2024-01-01",
        "minmagnitude": "7"
    ]
    
    init(networkService: NetworkServiceProtocol = NetworkService()) {
        self.networkService = networkService
        self.decoder = JSONDecoder()
    }
}

extension EarthquakeRepository: EarthquakeRepositoryProtocol {
    func fetchEarthquakes() async throws -> [Earthquake] {
        guard var urlComponents = URLComponents(string: baseURL) else {
            throw NetworkError.invalidURL
        }
        
        urlComponents.queryItems = queryParameters.map { URLQueryItem(name: $0.key, value: $0.value) }
        
        guard let url = urlComponents.url else {
            throw NetworkError.invalidURL
        }
        
        do {
            let data = try await networkService.fetchData(from: url)
            let response = try decoder.decode(EarthquakeResponse.self, from: data)
            return response.features.map { Earthquake(from: $0) }
        } catch let error as NetworkError {
            throw error
        } catch {
            throw NetworkError.decodingError
        }
    }
}
