import Foundation
#if canImport(GoogleGenerativeAI)
import GoogleGenerativeAI
#endif

final class GeminiService {
    #if canImport(GoogleGenerativeAI)
    private let model: GenerativeModel
    #endif

    init() {
        #if canImport(GoogleGenerativeAI)
        // Gunakan API Key langsung agar stabil saat testing
        let apiKey = "AIzaSyCIeNzOIlI53999RNNujLifkOdh9rjPjjw"
        self.model = GenerativeModel(name: "gemini-1.5-flash", apiKey: apiKey)
        #endif
    }

    func getSoundtrackAI(condition: String, temp: Int) async -> LocalSoundtrack? {
        #if canImport(GoogleGenerativeAI)
        let prompt = """
        Weather: \(condition), \(temp)°C.
        Task: Give 1 song recommendation.
        Format: Return ONLY JSON: {"title": "song name", "artist": "artist name"}
        """
        
        do {
            let response = try await model.generateContent(prompt)
            guard let responseText = response.text else { return nil }
            
            let cleanJSON = responseText
                .replacingOccurrences(of: "```json", with: "")
                .replacingOccurrences(of: "```", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            
            guard let data = cleanJSON.data(using: .utf8) else { return nil }
            let decoded = try JSONDecoder().decode(LocalSoundtrack.self, from: data)
            return decoded
        } catch {
            print("🤖 Gemini Error: \(error.localizedDescription)")
            return nil
        }
        #else
        return nil
        #endif
    }
}
