import Foundation
import CoreLocation
import Combine // <--- WAJIB ADA untuk ObservableObject & @Published

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    
    // Publikasikan perubahan agar ViewModel bisa mendengarkan
    @Published var location: CLLocation?
    @Published var cityName: String = "Detecting..."
    @Published var isLoading = false
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.requestWhenInUseAuthorization()
    }
    
    func requestLocation() {
        isLoading = true
        manager.requestLocation()
    }
    
    // Delegate: Saat lokasi ditemukan
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        // PENTING: Update UI state di Main Thread
        DispatchQueue.main.async {
            self.location = location
            self.isLoading = false
            self.fetchCityName(from: location)
        }
    }
    
    // Delegate: Saat gagal
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location Error: \(error.localizedDescription)")
        DispatchQueue.main.async {
            self.isLoading = false
        }
    }
    
    // Reverse Geocoding (Koordinat -> Nama Kota)
    // Ganti fungsi fetchCityName yang lama dengan ini:
        private func fetchCityName(from location: CLLocation) {
            print("🗺️ Sedang mencari nama kota untuk: \(location.coordinate.latitude), \(location.coordinate.longitude)")
            
            let geocoder = CLGeocoder()
            // Pakai locale identifier agar nama kota konsisten (opsional)
            let locale = Locale(identifier: "en_US")
            
            if geocoder.isGeocoding { geocoder.cancelGeocode() }
            
            geocoder.reverseGeocodeLocation(location, preferredLocale: locale) { placemarks, error in
                if let error = error {
                    print("❌ Gagal mencari nama kota: \(error.localizedDescription)")
                    DispatchQueue.main.async {
                        self.cityName = "Unknown Location"
                    }
                    return
                }
                
                if let placemark = placemarks?.first {
                    DispatchQueue.main.async {
                        // Prioritas: Locality (Kota) -> SubLocality (Kecamatan) -> Name (Nama Jalan/Gedung)
                        let city = placemark.locality ?? placemark.subLocality ?? placemark.name ?? "Unknown City"
                        self.cityName = city
                        print("✅ Kota Ditemukan: \(city)")
                    }
                } else {
                    print("⚠️ Tidak ada data placemark (lokasi antah berantah)")
                }
            }
        }}
