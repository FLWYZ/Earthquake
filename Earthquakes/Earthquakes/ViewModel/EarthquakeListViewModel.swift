//
//  EarthquakeListViewModel.swift
//  Earthquakes
//
//  Created by fanglei on 2026/7/25.
//

import Foundation
import Combine

@MainActor
final class EarthquakeListViewModel: ObservableObject {
    
    enum State {
        case idle
        case loading
        case success([Earthquake])
        case failure(String)
    }
    
    @Published private(set) var state: State = .idle
    @Published private(set) var earthquakes: [Earthquake] = []
    
    private let repository: EarthquakeRepositoryProtocol
    
    init(repository: EarthquakeRepositoryProtocol? = nil) {
        self.repository = repository ?? EarthquakeRepository()
    }
    
    func fetchEarthquakes() async {
        state = .loading
        
        do {
            let result = try await repository.fetchEarthquakes()
            earthquakes = result.sorted(by: { $0.magnitude > $1.magnitude })
            state = .success(earthquakes)
        } catch {
            state = .failure(error.localizedDescription)
        }
    }
    
    func earthquake(at index: Int) -> Earthquake? {
        guard index >= 0 && index < earthquakes.count else { return nil }
        return earthquakes[index]
    }
}
