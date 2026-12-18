import UIKit

final class SpottedViewController: UIViewController {

    // MARK: - Outlets
    
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var emptyLabel: UILabel!

    // MARK: - Data
    
    private let spottedStore = SpottedStore.shared

    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.registerSpeciesCell()
        tableView.dataSource = self
        tableView.delegate = self
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(spottedSpeciesDidChange),
            name: .spottedSpeciesDidChange,
            object: nil
        )
        reload()
    }
    
    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == SegueID.showDetail {
            DetailViewController.prepare(segue, with: sender)
        }
    }
    
    // MARK: - Updates

    @objc private func spottedSpeciesDidChange() {
        reload()
    }

    private func reload() {
        let count = spottedStore.items.count
        subtitleLabel.text =
            count == 0
            ? "Species you mark as seen appear here"
            : "\(count) species you’ve seen"
        emptyLabel.isHidden = count > 0
        tableView.reloadData()
    }
}

// MARK: - UITableViewDataSource

extension SpottedViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int)
        -> Int
    {
        spottedStore.items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)
        -> UITableViewCell
    {
        let cell = tableView.dequeueSpeciesCell(for: indexPath)
        let item = spottedStore.items[indexPath.row]
        let note = item.note.isEmpty ? "No note yet" : "“\(item.note)”"
        cell.configure(
            with: item.species,
            detail: note,
            showsGroup: false,
            isSpotted: false
        )
        return cell
    }

    func tableView(
        _ tableView: UITableView,
        titleForFooterInSection section: Int
    ) -> String? {
        spottedStore.items.isEmpty
            ? nil : "Swipe left on a species to remove it."
    }

    func tableView(
        _ tableView: UITableView,
        commit editingStyle: UITableViewCell.EditingStyle,
        forRowAt indexPath: IndexPath
    ) {
        guard editingStyle == .delete else { return }
        spottedStore.remove(at: indexPath.row)
    }
}

// MARK: - UITableViewDelegate

extension SpottedViewController: UITableViewDelegate {
    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        tableView.deselectRow(at: indexPath, animated: true)
        performSegue(
            withIdentifier: SegueID.showDetail,
            sender: spottedStore.items[indexPath.row].species
        )
    }

    func tableView(
        _ tableView: UITableView,
        titleForDeleteConfirmationButtonForRowAt indexPath: IndexPath
    ) -> String? {
        "Remove"
    }
}
