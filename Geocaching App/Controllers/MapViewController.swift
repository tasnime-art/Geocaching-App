//
//  MapViewController.swift
//  Geocaching App
//
//  Created by tasnim saidaoui on 15/9/2025.
//

import UIKit
import CoreLocation
import MapKit


class MapViewController: UIViewController, MKMapViewDelegate , CLLocationManagerDelegate {
    
    @IBOutlet weak var mapView: MKMapView!
    let locationManager = CLLocationManager()
    var points: [Point] = []
    var treasureFound : Set<String> = []
    var didInitialZoom = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupMap()
        loadAndAddTreasures()
        startLocationUpdates()
        
    }

    private func setupMap() {
          mapView.delegate = self
          mapView.showsUserLocation = true
          mapView.userTrackingMode = .none
      }
    
    func loadTreasurePoints() -> [Point] {
        guard let url = Bundle.main.url(forResource: "treasure_points", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let points = try? JSONDecoder().decode([Point].self, from: data) else {
            print("Failed to load or decode treasure_points.json")
            return []
        }

        return points
    }
    
    private func loadAndAddTreasures() {
        // i chose points that are near to our local in EagleProjects Tunisia
         points = loadTreasurePoints()
         for point in points {
             let annotation = MKPointAnnotation()
             annotation.coordinate = CLLocationCoordinate2D(latitude: point.latitude , longitude: point.longitude)
             annotation.title = point.name
             mapView.addAnnotation(annotation)
             
         }
    }

   
    private func startLocationUpdates() {
         locationManager.delegate = self
         locationManager.requestWhenInUseAuthorization()
         locationManager.startUpdatingLocation()
     }

    func showPopup(point: Point) {
        let alert = UIAlertController(title: " Yes !!", message: "You are soo near from \(point.name)  keep Going !!" ,  preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)

      }
    
    @IBAction func recenterTapped(_ sender: Any) {
        mapView.setUserTrackingMode(.follow, animated: true)

    }

    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
          if annotation is MKUserLocation { return nil }

          let identifier = "treasurePin"
          var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier)
          if annotationView == nil {
              annotationView = MKAnnotationView(annotation: annotation, reuseIdentifier: identifier)
              annotationView?.canShowCallout = true
              annotationView?.image = UIImage(named: "ic_treasure")
              annotationView?.frame = CGRect(x: 0, y: 0, width: 30, height: 30)
          } else {
              annotationView?.annotation = annotation
          }

          return annotationView
      }


    
       func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
           if let userLocation = locations.last {
               print("didUpdateLocations called ")

               print("Lat: \(userLocation.coordinate.latitude), Lon: \(userLocation.coordinate.longitude)")
              
               if !didInitialZoom {
                     let region = MKCoordinateRegion(
                         center: userLocation.coordinate,
                         latitudinalMeters: 1000,
                         longitudinalMeters: 1000
                     )
                     mapView.setRegion(region, animated: true)
                    didInitialZoom = true
                 }
               for point in points {
                   
                let distanceInMeters = userLocation.distance(from:CLLocation( latitude: point.latitude ,longitude: point.longitude))
                   
                   print("Distance to reference: \(distanceInMeters) meters")
                   print("\(point.name) ")

                   
                   if distanceInMeters <= 50 && !treasureFound.contains(point.name) {
                          treasureFound.insert(point.name)
                       print(" treasureFound : !",treasureFound)

                        print(" You are within 50 meters from the treasure !")
                          showPopup(point: point)

                         } else {
                             print(" Too farr ")
                         }
                  }

               }
               
         
       }
       
     

       func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
           if let clError = error as? CLError {
               switch clError.code {
               case .locationUnknown:
                   print("Location currently unavailable ")
               case .denied:
                   print("Location access denied ")
               default:
                   print("Location error: \(clError.localizedDescription)")
               }
           }
       }
   
 


}

