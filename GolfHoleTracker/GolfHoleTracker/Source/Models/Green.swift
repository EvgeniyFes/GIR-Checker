//
//  Green.swift
//  GolfHoleTracker
//
//  Created by evgeniyf on 24.02.2026.
//

import CoreLocation

struct Green {
    let front: CLLocationCoordinate2D
    let middle: CLLocationCoordinate2D
    let back: CLLocationCoordinate2D
    
    init(front: (CLLocationDegrees, CLLocationDegrees),
         middle: (CLLocationDegrees, CLLocationDegrees),
         back: (CLLocationDegrees, CLLocationDegrees)) {
        self.front = CLLocationCoordinate2D(latitude: front.0, longitude: front.1)
        self.middle = CLLocationCoordinate2D(latitude: middle.0, longitude: middle.1)
        self.back = CLLocationCoordinate2D(latitude: back.0, longitude: back.1)
    }
    
    // Тут будем строить элипс по координатам.
    // Будем проверять вхождение через уравнение элипса
    func checkShotInside(for shot: Shot) -> Bool {
        let frontLocal = LocalPoint.toLocal(from: front, origin: middle)
        let backLocal  = LocalPoint.toLocal(from: back, origin: middle)
        let shotLocal  = LocalPoint.toLocal(from: shot.coordinate, origin: middle)
        
        // Центр эллипса (0,0)
        let centerX = 0.0
        let centerY = 0.0
        
        // Вектор основной оси
        let dx = backLocal.x - frontLocal.x
        let dy = backLocal.y - frontLocal.y
        
        let angle = atan2(dy, dx)
        
        // Полуоси эллипса
        let a = sqrt(backLocal.x * backLocal.x +
                     backLocal.y * backLocal.y)
        
        let b = sqrt(frontLocal.x * frontLocal.x +
                     frontLocal.y * frontLocal.y)
        
        guard a > 0, b > 0 else { return false }
        
        // Поворачиваем точку в систему эллипса
        let translatedX = shotLocal.x - centerX
        let translatedY = shotLocal.y - centerY
        
        let rotatedX = translatedX * cos(-angle) - translatedY * sin(-angle)
        let rotatedY = translatedX * sin(-angle) + translatedY * cos(-angle)
        
        let value = (rotatedX * rotatedX) / (a * a) +
                    (rotatedY * rotatedY) / (b * b)
        
        return value <= 1.0
    }
}
