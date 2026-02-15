//
//  Choice.swift
//  QuizMaster
//
//  Model for quiz choices and results
//

import Foundation

struct Choice {
    var text: String
    var category: ResultCategory
}

enum ResultCategory {
    case sport(SportType)
    case country(CountryType)
    
    var sportType: SportType? {
        if case .sport(let type) = self {
            return type
        }
        return nil
    }
    
    var countryType: CountryType? {
        if case .country(let type) = self {
            return type
        }
        return nil
    }
}

// MARK: - Sport Types
enum SportType: String {
    case basketball = "🏀"
    case swimming = "🏊"
    case tennis = "🎾"
    case running = "🏃"
    
    var description: String {
        switch self {
        case .basketball:
            return "You thrive in team environments and love the energy of competitive play. Basketball suits your dynamic personality and quick decision-making skills."
        case .swimming:
            return "You appreciate individual achievement and the meditative rhythm of movement. Swimming matches your disciplined nature and focus on personal growth."
        case .tennis:
            return "You excel at one-on-one challenges and strategic thinking. Tennis fits your competitive spirit and desire for mental and physical balance."
        case .running:
            return "You value freedom, endurance, and pushing your own limits. Running aligns with your independent mindset and love for setting personal goals."
        }
    }
    
    var name: String {
        switch self {
        case .basketball:
            return "Basketball"
        case .swimming:
            return "Swimming"
        case .tennis:
            return "Tennis"
        case .running:
            return "Running"
        }
    }
}

// MARK: - Country Types
enum CountryType: String {
    case japan = "🇯🇵"
    case brazil = "🇧🇷"
    case france = "🇫🇷"
    case australia = "🇦🇺"
    
    var description: String {
        switch self {
        case .japan:
            return "You value harmony, respect, and attention to detail. Your personality reflects the balance of tradition and innovation found in Japanese culture."
        case .brazil:
            return "You're vibrant, social, and passionate about life. Your energetic spirit mirrors the warmth and celebration of Brazilian culture."
        case .france:
            return "You appreciate art, sophistication, and the finer things in life. Your refined tastes align with French elegance and cultural richness."
        case .australia:
            return "You're adventurous, laid-back, and love the outdoors. Your free-spirited nature matches the Australian lifestyle of adventure and friendliness."
        }
    }
    
    var name: String {
        switch self {
        case .japan:
            return "Japan"
        case .brazil:
            return "Brazil"
        case .france:
            return "France"
        case .australia:
            return "Australia"
        }
    }
}

// MARK: - Convenience Initializers
extension Choice {
    init(text: String, sport: SportType) {
        self.text = text
        self.category = .sport(sport)
    }
    
    init(text: String, country: CountryType) {
        self.text = text
        self.category = .country(country)
    }
}
