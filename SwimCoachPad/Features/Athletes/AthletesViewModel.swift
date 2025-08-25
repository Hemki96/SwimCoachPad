import Foundation
import Combine

@MainActor
final class AthletesViewModel: ObservableObject {
    @Published var athletes: [Athlete] = []
    @Published var isLoading = true
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var selectedLaneGroup: String?
    
    private let athleteRepository: any AthleteRepositoryProtocol
    
    init(athleteRepository: any AthleteRepositoryProtocol = AthleteRepository()) {
        self.athleteRepository = athleteRepository
    }
    
    func loadAthletes() async {
        isLoading = true
        do {
            athletes = try await athleteRepository.list()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    func searchAthletes() async {
        guard !searchText.isEmpty else {
            await loadAthletes()
            return
        }
        
        do {
            athletes = try await athleteRepository.searchByName(searchText)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func filterByLaneGroup(_ laneGroup: String?) async {
        selectedLaneGroup = laneGroup
        guard let laneGroup = laneGroup else {
            await loadAthletes()
            return
        }
        
        do {
            athletes = try await athleteRepository.findByLaneGroup(laneGroup)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func addAthlete(_ athlete: Athlete) async {
        do {
            let savedAthlete = try await athleteRepository.create(athlete)
            athletes.append(savedAthlete)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func updateAthlete(_ athlete: Athlete) async {
        do {
            let updatedAthlete = try await athleteRepository.update(athlete)
            if let index = athletes.firstIndex(where: { $0.id == athlete.id }) {
                athletes[index] = updatedAthlete
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func deleteAthlete(_ athlete: Athlete) async {
        do {
            try await athleteRepository.delete(id: athlete.id)
            athletes.removeAll { $0.id == athlete.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
