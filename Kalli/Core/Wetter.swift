import Foundation

/// Reine Logik des Wetter-Widgets (0.24.0, K5 in docs/SECURE-DESIGN.md): Adressen bauen, Antworten von Open-Meteo
/// streng lesen, Texte. Der Abruf selbst steht im Widget (`WetterAbruf`). Vorlage: Punkti `PunktiWeather.swift`.
enum Wetter {
    /// Antworten über dieser Größe werden verworfen (eine Vorhersage ist ~3 KB).
    static let maxBytes = 64 * 1024
    static let maxOrt = 80
    /// Ohne Netz zeigt das Widget den letzten Stand höchstens so lange; älter wäre „jetzt 3°“ von gestern.
    static let maxAlter: TimeInterval = 6 * 3600

    /// Letzter Stand, solange er nicht zu alt ist (und nicht aus der Zukunft, falls die Uhr sprang).
    static func nochGueltig(_ stand: Stand?, jetzt: Date) -> Stand? {
        guard let stand, jetzt.timeIntervalSince(stand.geholt) < maxAlter,
              stand.geholt.timeIntervalSince(jetzt) < 300 else { return nil }
        return stand
    }

    struct Ort: Codable, Equatable, Sendable {
        var name: String
        var lat: Double
        var lon: Double
    }

    struct Tag: Codable, Equatable, Sendable {
        var datum: Date
        var hoch: Int
        var tief: Int
        var code: Int
    }

    struct Stand: Codable, Equatable, Sendable {
        var ort: String
        var temp: Int
        var hoch: Int
        var tief: Int
        var code: Int
        var tag: Bool
        /// Stunden von heute (0..<24) mit Regenwahrscheinlichkeit ab 50 %.
        var regenStunden: [Int]
        var geholt: Date
        var tage: [Tag]
    }

    /// Ortseingabe säubern: Steuerzeichen raus, Leerraum zusammen, Länge begrenzt. Leer → `nil`.
    static func ortEingabe(_ text: String) -> String? {
        let ohne = String(String.UnicodeScalarView(text.unicodeScalars.filter { !CharacterSet.controlCharacters.contains($0) }))
        let t = ohne.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        return t.isEmpty ? nil : String(t.prefix(maxOrt))
    }

    /// Koordinaten auf zwei Nachkommastellen (~1 km): mehr braucht eine Stadt-Vorhersage nicht.
    static func runden(_ v: Double) -> String { String(format: "%.2f", (v * 100).rounded() / 100) }

    static func suchAdresse(_ ort: String) -> URL? {
        var c = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")
        c?.queryItems = [.init(name: "name", value: ort), .init(name: "count", value: "1"),
                         .init(name: "language", value: "de"), .init(name: "format", value: "json")]
        return c?.url
    }

    static func vorhersageAdresse(_ ort: Ort) -> URL? {
        var c = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        c?.queryItems = [
            .init(name: "latitude", value: runden(ort.lat)), .init(name: "longitude", value: runden(ort.lon)),
            .init(name: "current", value: "temperature_2m,weather_code,is_day"),
            .init(name: "hourly", value: "precipitation_probability"),
            .init(name: "daily", value: "weather_code,temperature_2m_max,temperature_2m_min"),
            .init(name: "timezone", value: "auto"), .init(name: "forecast_days", value: "5"),
        ]
        return c?.url
    }

    /// Erster Treffer der Ortssuche; unplausible Koordinaten oder zu große Antwort → `nil`.
    static func ort(aus data: Data) -> Ort? {
        guard data.count <= maxBytes, let r = (try? JSONDecoder().decode(OpenMeteoSuche.self, from: data))?.results?.first,
              (-90...90).contains(r.latitude), (-180...180).contains(r.longitude) else { return nil }
        return Ort(name: String(r.name.prefix(maxOrt)), lat: r.latitude, lon: r.longitude)
    }

    /// Vorhersage lesen. Temperaturen auf −99…99 begrenzt (passt in zwei LED-Ziffern).
    static func stand(aus data: Data, ort: String, jetzt: Date, zeitzone: TimeZone = .current) -> Stand? {
        guard data.count <= maxBytes, let w = try? JSONDecoder().decode(OpenMeteoVorhersage.self, from: data) else { return nil }
        let regen = w.hourly.regen.prefix(24).enumerated()
            .compactMap { ($0.element ?? 0) >= 50 ? $0.offset : nil }
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = zeitzone
        let d = w.daily
        var tage: [Tag] = d.time.indices.compactMap { i in
            guard let datum = f.date(from: d.time[i]), i < d.code.count,
                  i < d.hoch.count, i < d.tief.count else { return nil }
            return Tag(datum: datum, hoch: grad(d.hoch[i]), tief: grad(d.tief[i]), code: d.code[i])
        }
        // „Heute“ zeigt das Wetter von jetzt wie die Scheibe, nicht den Tagescode.
        if !tage.isEmpty { tage[0].code = w.current.code }
        return Stand(ort: ort, temp: grad(w.current.temp),
                     hoch: grad(d.hoch.first ?? 0), tief: grad(d.tief.first ?? 0),
                     code: w.current.code, tag: w.current.tag == 1, regenStunden: Array(regen),
                     geholt: jetzt, tage: Array(tage.prefix(5)))
    }

    static func grad(_ v: Double) -> Int {
        guard v.isFinite else { return 0 }
        return Int(min(99, max(-99, v.rounded())))
    }

    /// Kurzbeschreibung nach WMO-Wettercode.
    static func zustand(code: Int, tag: Bool) -> String {
        switch code {
        case 0: tag ? "SONNIG" : "KLAR"
        case 1: "HEITER"
        case 2: "WOLKIG"
        case 3: "BEWÖLKT"
        case 45, 48: "NEBEL"
        case 51...57: "NIESELN"
        case 61...67: "REGEN"
        case 71...77: "SCHNEE"
        case 80...82: "SCHAUER"
        case 85, 86: "SCHNEESCHAUER"
        case 95...99: "GEWITTER"
        default: "WETTER"
        }
    }

    /// SF-Symbol zum WMO-Wettercode.
    static func symbol(code: Int, tag: Bool = true) -> String {
        switch code {
        case 0: tag ? "sun.max" : "moon.stars"
        case 1: tag ? "cloud.sun" : "cloud.moon"
        case 2: "cloud.sun"
        case 3: "cloud"
        case 45, 48: "cloud.fog"
        case 51...57: "cloud.drizzle"
        case 61...67: "cloud.rain"
        case 71...77, 85, 86: "cloud.snow"
        case 80...82: "cloud.heavyrain"
        case 95...99: "cloud.bolt"
        default: "cloud"
        }
    }
}

// Antwortformate von Open-Meteo, streng: fehlt ein Feld, scheitert das Lesen.
private struct OpenMeteoSuche: Decodable {
    let results: [OpenMeteoTreffer]?
}

private struct OpenMeteoTreffer: Decodable {
    let name: String
    let latitude: Double
    let longitude: Double
}

private struct OpenMeteoVorhersage: Decodable {
    let current: OpenMeteoJetzt
    let hourly: OpenMeteoStunden
    let daily: OpenMeteoTage
}

private struct OpenMeteoJetzt: Decodable {
    let temp: Double
    let code: Int
    let tag: Int
    enum CodingKeys: String, CodingKey { case temp = "temperature_2m", code = "weather_code", tag = "is_day" }
}

private struct OpenMeteoStunden: Decodable {
    let regen: [Int?]
    enum CodingKeys: String, CodingKey { case regen = "precipitation_probability" }
}

private struct OpenMeteoTage: Decodable {
    let time: [String]
    let code: [Int]
    let hoch: [Double]
    let tief: [Double]
    enum CodingKeys: String, CodingKey {
        case time, code = "weather_code", hoch = "temperature_2m_max", tief = "temperature_2m_min"
    }
}
