import Foundation

@MainActor
@Observable
final class AppsViewModel {
    private let tv: TVControlling

    var apps: [TVApp] = []
    var recents: [TVApp] = []
    var searchText = ""
    var errorMessage: String?

    var filteredApps: [TVApp] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return apps }
        return apps.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    init(tv: TVControlling) {
        self.tv = tv
    }

    func load() async {
        do {
            apps = try await tv.getApps()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func launch(_ app: TVApp) {
        Task { @MainActor in
            do {
                try await tv.launch(app)
                remember(app)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    func clearSearch() {
        searchText = ""
    }

    private func remember(_ app: TVApp) {
        recents.removeAll { $0 == app }
        recents.insert(app, at: 0)
        if recents.count > AppConstants.recentHistoryLimit {
            recents.removeLast(recents.count - AppConstants.recentHistoryLimit)
        }
    }
}
