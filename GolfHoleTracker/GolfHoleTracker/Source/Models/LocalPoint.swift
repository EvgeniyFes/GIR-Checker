//
//  LocalPoint.swift
//  GolfHoleTracker
//
//  Created by evgeniyf on 24.02.2026.
//

import CoreLocation

struct LocalPoint {
    let x: Double
    let y: Double
    
    private static let earthRadius = 6378137.0
    
    static func toLocal(from coordinate: CLLocationCoordinate2D,
                        origin: CLLocationCoordinate2D) -> LocalPoint {
        
        let dLat = (coordinate.latitude - origin.latitude) * .pi / 180
        let dLon = (coordinate.longitude - origin.longitude) * .pi / 180
        
        let x = dLon * earthRadius * cos(origin.latitude * .pi / 180)
        let y = dLat * earthRadius
        
        return LocalPoint(x: x, y: y)
    }
}
