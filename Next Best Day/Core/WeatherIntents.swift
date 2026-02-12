import AppIntents
import WeatherKit
import CoreLocation
import MusicKit
import SwiftUI

// MARK: - 1. Intent: Cek Baju
struct CheckOutfitIntent: AppIntent {
    static var title: LocalizedStringResource = "Check Outfit Advice"
    static var description = IntentDescription("Asks for wear and bring suggestions based on current weather.")

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let location = CLLocation(latitude: -6.2088, longitude: 106.8456)
        
        do {
            let weather = try await WeatherService.shared.weather(for: location)
            let current = weather.currentWeather
            let suggestion = OutfitRecommender.suggest(for: current)
            
            let wearText = suggestion.wear.joined(separator: " and ")
            let bringText = suggestion.bring.joined(separator: ", ")
            
            var spokenText = "It is \(Int(current.temperature.value)) degrees. You should wear \(wearText)."
            if !suggestion.bring.isEmpty {
                spokenText += " Don't forget to bring \(bringText)."
            }
            
            return .result(dialog: IntentDialog(stringLiteral: spokenText))
        } catch {
            return .result(dialog: "Sorry, I couldn't check the weather right now.")
        }
    }
}

// MARK: - 2. Intent: Soundtrack of the Day
struct PlaySoundtrackIntent: AppIntent {
    static var title: LocalizedStringResource = "Soundtrack of the Day"
    static var description = IntentDescription("Siri suggests a song and asks to play it.")

    func perform() async throws -> some IntentResult & ProvidesDialog {
        // Ambil data dari UserDefaults
        let songTitle = UserDefaults.standard.string(forKey: "lastGeminiSong") ?? "Banana Pancakes"
        let artistName = UserDefaults.standard.string(forKey: "lastGeminiArtist") ?? "Jack Johnson"
        let fullTrack = "\(songTitle) by \(artistName)"
        
        // Perbaikan pada bagian Confirmation Dialog
        let dialog = IntentDialog("The soundtrack of the day is \(fullTrack). Wanna play that song?")
        
        try await requestConfirmation(result: .result(dialog: dialog) {
            VStack(spacing: 8) {
                Image(systemName: "music.note.list")
                    .font(.largeTitle)
                    .foregroundColor(.blue)
                Text(songTitle)
                    .font(.headline)
                Text(artistName)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding()
        })
        
        // Jika user setuju (Yes)
        let status = await MusicAuthorization.request()
        guard status == .authorized else {
            return .result(dialog: "Akses Apple Music ditolak.")
        }
        
        let request = MusicCatalogSearchRequest(term: "\(songTitle) \(artistName)", types: [Song.self])
        do {
            let response = try await request.response()
            if let song = response.songs.first {
                let player = SystemMusicPlayer.shared
                player.queue = [song]
                try await player.play()
                return .result(dialog: "Ok, playing \(songTitle) now!")
            } else {
                return .result(dialog: "Maaf, saya tidak menemukan lagunya di Apple Music.")
            }
        } catch {
            return .result(dialog: "Terjadi kesalahan saat memutar musik.")
        }
    }
}

// MARK: - 3. Daftar Shortcut (Registrasi ke Siri)
struct WeatherShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: CheckOutfitIntent(),
            phrases: [
                "What should I wear in \(.applicationName)?",
                "Check outfit in \(.applicationName)",
                "Outfit advice \(.applicationName)"
            ],
            shortTitle: "Check Outfit",
            systemImageName: "tshirt.fill"
        )
        
        AppShortcut(
            intent: PlaySoundtrackIntent(),
            phrases: [
                "What's the soundtrack of the day in \(.applicationName)",
                "Soundtrack of the day \(.applicationName)",
                "Play weather soundtrack in \(.applicationName)"
            ],
            shortTitle: "Soundtrack of the Day",
            systemImageName: "music.note"
        )
    }
}
