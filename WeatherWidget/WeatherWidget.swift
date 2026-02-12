import WidgetKit
import SwiftUI
import WeatherKit
import CoreLocation

// --- 1. DATA ENTRY ---
struct WeatherEntry: TimelineEntry {
    let date: Date
    let temperature: String
    let conditionIcon: String
    let description: String
    let wearItems: [String]
    let bringItems: [String]
}

// --- 2. PROVIDER ---
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> WeatherEntry {
        WeatherEntry(
            date: Date(),
            temperature: "28°",
            conditionIcon: "cloud.rain.fill",
            description: "Rainy",
            wearItems: ["Raincoat"],
            bringItems: ["Umbrella"]
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (WeatherEntry) -> ()) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WeatherEntry>) -> ()) {
        Task {
            // Lokasi Hardcode (Sementara)
            let location = CLLocation(latitude: -6.2088, longitude: 106.8456)
            
            do {
                let weather = try await WeatherService.shared.weather(for: location)
                let current = weather.currentWeather
                let suggestion = OutfitRecommender.suggest(for: current)
                
                let entry = WeatherEntry(
                    date: Date(),
                    temperature: "\(Int(current.temperature.value))°",
                    conditionIcon: current.symbolName,
                    description: current.condition.description,
                    wearItems: suggestion.wear,
                    bringItems: suggestion.bring
                )
                
                let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date())!
                let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
                completion(timeline)
                
            } catch {
                let entry = WeatherEntry(
                    date: Date(),
                    temperature: "--",
                    conditionIcon: "wifi.slash",
                    description: "Offline",
                    wearItems: ["-"],
                    bringItems: ["-"]
                )
                completion(Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(60 * 5))))
            }
        }
    }
}

// --- 3. UI SWITCHER (Home Screen vs Lock Screen) ---
struct WeatherWidgetEntryView : View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        // HOME SCREEN (Dark Mode)
        case .systemSmall:
            SmallOutfitView(entry: entry)
        case .systemMedium:
            MediumOutfitView(entry: entry)
            
        // LOCK SCREEN (Monokrom Simpel)
        case .accessoryCircular:
            LockScreenCircular(entry: entry)
        case .accessoryRectangular:
            LockScreenRectangular(entry: entry)
        case .accessoryInline:
            LockScreenInline(entry: entry)
            
        default:
            SmallOutfitView(entry: entry)
        }
    }
}

// ==========================================
// A. DESAIN HOME SCREEN (DARK MODE)
// ==========================================

struct SmallOutfitView: View {
    var entry: WeatherEntry
    var body: some View {
        ZStack {
            Color(red: 0.11, green: 0.11, blue: 0.12)
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    Text(entry.temperature).font(.system(size: 34, weight: .bold, design: .serif)).foregroundColor(.white)
                    Spacer()
                    Image(systemName: entry.conditionIcon).font(.title3).foregroundColor(.white.opacity(0.7))
                }
                Spacer()
                VStack(alignment: .leading, spacing: 4) {
                    Text("MUST HAVE").font(.system(size: 9, weight: .bold, design: .monospaced)).foregroundColor(Color.gray).tracking(1)
                    Text(entry.bringItems.first ?? entry.wearItems.first ?? "Enjoy").font(.system(size: 15, weight: .medium)).foregroundColor(.white).lineLimit(2)
                }
            }
            .padding(14)
        }
    }
}

struct MediumOutfitView: View {
    var entry: WeatherEntry
    var body: some View {
        ZStack {
            Color(red: 0.11, green: 0.11, blue: 0.12)
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.temperature).font(.system(size: 46, weight: .bold, design: .serif)).foregroundColor(.white)
                    HStack(spacing: 6) {
                        Image(systemName: entry.conditionIcon).foregroundColor(.white)
                        Text(entry.description).font(.system(size: 12, weight: .medium)).foregroundColor(.gray)
                    }
                    Spacer()
                    Text(entry.date.formatted(.dateTime.weekday(.wide))).font(.system(size: 10, weight: .bold)).foregroundColor(.gray.opacity(0.5)).textCase(.uppercase)
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding(18)
                
                Rectangle().fill(Color.white.opacity(0.15)).frame(width: 1).padding(.vertical, 16)
                
                VStack(alignment: .leading, spacing: 12) {
                    if !entry.wearItems.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("WEAR").font(.system(size: 9, weight: .bold)).foregroundColor(.gray)
                            ForEach(entry.wearItems.prefix(2), id: \.self) { Text($0).font(.system(size: 12, weight: .semibold)).foregroundColor(.white) }
                        }
                    }
                    if !entry.bringItems.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("BRING").font(.system(size: 9, weight: .bold)).foregroundColor(.gray)
                            ForEach(entry.bringItems.prefix(1), id: \.self) { Text($0).font(.system(size: 12, weight: .semibold)).foregroundColor(.white) }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding(18)
            }
        }
    }
}

// ==========================================
// B. DESAIN LOCK SCREEN (MONOCHROME)
// ==========================================

// 1. BULAT (Suhu + Ikon)
struct LockScreenCircular: View {
    var entry: WeatherEntry
    var body: some View {
        Gauge(value: 50, in: 0...100) {
            Image(systemName: entry.conditionIcon)
        } currentValueLabel: {
            Text(entry.temperature) // Menampilkan Suhu di tengah
        }
        .gaugeStyle(.accessoryCircular)
    }
}

// 2. KOTAK (Saran Baju - Paling Berguna!)
struct LockScreenRectangular: View {
    var entry: WeatherEntry
    var body: some View {
        HStack {
            // Sisi Kiri: Info Cuaca
            VStack(alignment: .leading) {
                Text(entry.temperature)
                    .font(.headline)
                    .bold()
                Image(systemName: entry.conditionIcon)
                    .font(.caption)
            }
            
            Divider()
            
            // Sisi Kanan: Saran (Wear/Bring)
            VStack(alignment: .leading) {
                Text("ADVICE")
                    .font(.system(size: 9, weight: .bold))
                    .opacity(0.7)
                
                // Tampilkan 1 item terpenting
                Text(entry.bringItems.first ?? entry.wearItems.first ?? "Enjoy")
                    .font(.system(size: 14, weight: .medium))
                    .minimumScaleFactor(0.8) // Kecilkan font jika kepanjangan
            }
        }
    }
}

// 3. INLINE (Teks Baris Atas di atas Jam)
struct LockScreenInline: View {
    var entry: WeatherEntry
    var body: some View {
        // Contoh: ☁️ 28° • Bring Umbrella
        let item = entry.bringItems.first ?? entry.wearItems.first ?? entry.description
        Text("\(entry.temperature) \(entry.conditionIcon) • \(item)")
    }
}

// --- 4. CONFIGURATION ---
@main
struct WeatherWidget: Widget {
    let kind: String = "WeatherWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            WeatherWidgetEntryView(entry: entry)
                .containerBackground(for: .widget) {
                    // Logic Background: Home Screen Dark, Lock Screen Transparan
                    // iOS akan otomatis mengatur ini via .containerBackground
                    if #available(iOS 17.0, *) {
                       Color(red: 0.11, green: 0.11, blue: 0.12)
                    }
                }
        }
        .configurationDisplayName("Outfit Advisor")
        .description("Smart suggestions for Home & Lock Screen.")
        // SUPPORT SEMUA UKURAN
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .accessoryCircular,    // Lock Screen Bulat
            .accessoryRectangular, // Lock Screen Kotak
            .accessoryInline       // Lock Screen Teks Atas
        ])
        .contentMarginsDisabled()
    }
}
