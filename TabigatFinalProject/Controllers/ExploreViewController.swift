import UIKit

final class ExploreViewController: UIViewController {

    // MARK: - Outlets
    
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var filterSummaryLabel: UILabel!
    @IBOutlet private weak var stateStackView: UIStackView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var stateTitleLabel: UILabel!
    @IBOutlet private weak var stateMessageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!

    // MARK: - State
    
    private enum ViewState {
        case loading
        case loaded
        case empty(String)
        case failed(String)
    }

    private let service = AppConfig.makeSpeciesService()
    private let spottedStore = SpottedStore.shared
    private let searchController = UISearchController(
        searchResultsController: nil
    )
    private var loadedSpecies: [SpeciesSummary] = []
    private var visibleSpecies: [SpeciesSummary] = []
    private var filter = FilterOptions.standard
    private var searchText = ""
    private var loadTask: Task<Void, Never>?

    private var emptyMessage: String {
        searchText.isEmpty
            ? "Try another group, or switch off “Only species with photos”."
            : "No species match “\(searchText)”."
    }

    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureSearch()
        configureTable()
        subtitleLabel.text = "Wild species seen around \(AppConfig.regionName)"
        filterSummaryLabel.text = filter.summary
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(spottedSpeciesDidChange),
            name: .spottedSpeciesDidChange,
            object: nil
        )
        loadSpecies()
    }
    
    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard let identifier = segue.identifier else { return }
        switch identifier {
        case SegueID.showFilter:
            let navigation = segue.destination as? UINavigationController
            let filterController =
                navigation?.topViewController as? FilterViewController
            filterController?.options = filter
            filterController?.delegate = self
        case SegueID.showDetail:
            DetailViewController.prepare(segue, with: sender)
        default:
            break
        }
    }
    
    // MARK: - Actions

    @IBAction private func retryTapped(_ sender: UIButton) {
        loadSpecies()
    }

    @objc private func refreshPulled() {
        loadSpecies(showsSpinner: false)
    }

    @objc private func spottedSpeciesDidChange() {
        guard !loadedSpecies.isEmpty else { return }
        applyFilter()
    }
    
    // MARK: - Loading

    private func loadSpecies(after delay: UInt64 = 0, showsSpinner: Bool = true)
    {
        loadTask?.cancel()
        if showsSpinner {
            visibleSpecies = []
            tableView.reloadData()
            render(.loading)
        }
        loadTask = Task { [weak self] in
            if delay > 0 {
                try? await Task.sleep(nanoseconds: delay)
            }
            guard let self, !Task.isCancelled else { return }
            do {
                let species = try await service.fetchSpecies(
                    matching: searchText,
                    filter: filter
                )
                guard !Task.isCancelled else { return }
                loadedSpecies = species
                applyFilter()
            } catch {
                guard !Task.isCancelled else { return }
                loadedSpecies = []
                visibleSpecies = []
                tableView.reloadData()
                render(.failed(NetworkError(error).localizedDescription))
            }

            tableView.refreshControl?.endRefreshing()
        }
    }

    private func applyFilter() {
        visibleSpecies = filter.apply(to: loadedSpecies) {
            spottedStore.contains($0.id)
        }
        tableView.reloadData()
        render(visibleSpecies.isEmpty ? .empty(emptyMessage) : .loaded)
    }
    
    // MARK: - Rendering

    private func render(_ state: ViewState) {
        switch state {
        case .loading:
            showStateView(
                title: nil,
                message: "Loading species near \(AppConfig.regionName)…",
                isLoading: true,
                showsRetry: false
            )
        case .loaded:
            activityIndicator.stopAnimating()
            stateStackView.isHidden = true
        case .empty(let message):
            showStateView(
                title: "No species found",
                message: message,
                isLoading: false,
                showsRetry: false
            )
        case .failed(let message):
            showStateView(
                title: "Couldn’t load species",
                message: message,
                isLoading: false,
                showsRetry: true
            )
        }
    }

    private func showStateView(
        title: String?,
        message: String,
        isLoading: Bool,
        showsRetry: Bool
    ) {
        stateStackView.isHidden = false
        stateTitleLabel.text = title
        stateTitleLabel.isHidden = title == nil
        stateMessageLabel.text = message
        retryButton.isHidden = !showsRetry
        if isLoading {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
    }
    
    // MARK: - Setup

    private func configureSearch() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search species"
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
    }

    private func configureTable() {
        tableView.registerSpeciesCell()
        tableView.dataSource = self
        tableView.delegate = self
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(
            self,
            action: #selector(refreshPulled),
            for: .valueChanged
        )
        tableView.refreshControl = refreshControl
    }
}

// MARK: - UITableViewDataSource

extension ExploreViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int)
        -> Int
    {
        visibleSpecies.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)
        -> UITableViewCell
    {
        let cell = tableView.dequeueSpeciesCell(for: indexPath)
        let species = visibleSpecies[indexPath.row]
        cell.configure(
            with: species,
            detail: species.observationCount.observationsText,
            showsGroup: true,
            isSpotted: spottedStore.contains(species.id)
        )
        return cell
    }
}

// MARK: - UITableViewDelegate

extension ExploreViewController: UITableViewDelegate {
    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        tableView.deselectRow(at: indexPath, animated: true)
        performSegue(
            withIdentifier: SegueID.showDetail,
            sender: visibleSpecies[indexPath.row]
        )
    }
}

// MARK: - UISearchResultsUpdating

extension ExploreViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        let text = searchController.searchBar.text ?? ""
        guard text != searchText else { return }
        searchText = text
        loadSpecies(after: 400_000_000)
    }
}

// MARK: - FilterViewControllerDelegate

extension ExploreViewController: FilterViewControllerDelegate {
    func filterViewController(
        _ controller: FilterViewController,
        didApply options: FilterOptions
    ) {
        let needsReload = options.needsReload(comparedTo: filter)
        filter = options
        filterSummaryLabel.text = filter.summary
        if needsReload {
            loadSpecies()
        } else {
            applyFilter()
        }
    }
}
