//
//  GIRCheckViewModel.swift
//  GolfHoleTracker
//
//  Created by evgeniyf on 24.02.2026.
//

import Combine
import CoreLocation

final class GIRCheckViewModel {
    @Published private(set) var shots: [Shot] = []
    @Published private(set) var girResult: Bool = false
    
    private let hole = GlobalConstants.hole
    
    var parNumber: Int {
        hole.par
    }
    
    var isButtonEnabled: AnyPublisher<Bool, Never> {
        $shots.map { !$0.isEmpty }
              .eraseToAnyPublisher()
    }
}

extension GIRCheckViewModel {
    
    func addNewShot(_ shot: CLLocationCoordinate2D) {
        shots.append(Shot(coordinate: shot))
    }
    
    func removeShow(index: Int) {
        shots.remove(at: index)
    }
    
    func calculateGIR() {
        var result = false
        
        defer {
            girResult = result
        }
        
        guard let lastShot = shots.last else { return }
        
        if hole.green.checkShotInside(for: lastShot),
           checkForShotsCount() {
            result = true
        }
    }
    
    private func checkForShotsCount() -> Bool {
        shots.count <= parNumber - 2
    }
}

