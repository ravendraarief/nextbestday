//
//  SoundtrackRecommender.swift
//  whether app
//
//  Created by arief on 12/2/2026.
//

struct LocalSoundtrack {
    let title: String
    let artist: String
}

struct SoundtrackRecommender {
    static func getRecommendation(condition: String) -> LocalSoundtrack {
        let cond = condition.lowercased()
        
        if cond.contains("rain") || cond.contains("drizzle") {
            return LocalSoundtrack(title: "Banana Pancakes", artist: "Jack Johnson")
        } else if cond.contains("cloud") {
            return LocalSoundtrack(title: "Coffee", artist: "beabadoobee")
        } else if cond.contains("clear") || cond.contains("sun") {
            return LocalSoundtrack(title: "Walking on Sunshine", artist: "Katrina & The Waves")
        } else if cond.contains("snow") {
            return LocalSoundtrack(title: "Winter Wonderland", artist: "Michael Bublé")
        } else {
            return LocalSoundtrack(title: "Skyline Pigeon", artist: "Elton John")
        }
    }
}
