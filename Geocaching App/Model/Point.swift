//
//  Point.swift
//  Geocaching App
//
//  Created by tasnim saidaoui on 16/9/2025.
//

import CoreLocation

struct Point : Codable {
    let name: String
    let latitude: Double
    let longitude: Double
    
    var coordinate: CLLocationCoordinate2D {
         CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
     }
}
