import Foundation
import CoreData

// MARK: - AthleteRepEntity Extensions
extension AthleteRepEntity {
    var splitsArray: [Int] {
        get {
            guard let data = splitsMs else { return [] }
            return (try? JSONDecoder().decode([Int].self, from: data)) ?? []
        }
        set {
            splitsMs = try? JSONEncoder().encode(newValue)
        }
    }
}

// MARK: - RaceEntity Extensions
extension RaceEntity {
    var splitsArray: [Int] {
        get {
            guard let data = splitsMs else { return [] }
            return (try? JSONDecoder().decode([Int].self, from: data)) ?? []
        }
        set {
            splitsMs = try? JSONEncoder().encode(newValue)
        }
    }
}
