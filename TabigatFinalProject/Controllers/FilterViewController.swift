import UIKit

protocol FilterViewControllerDelegate: AnyObject {
    func filterViewController(
        _ controller: FilterViewController,
        didApply options: FilterOptions
    )
}

final class FilterViewController: UIViewController {

    // MARK: - Outlets
    
    @IBOutlet private weak var groupControl: UISegmentedControl!
    @IBOutlet private weak var sortControl: UISegmentedControl!
    @IBOutlet private weak var photosSwitch: UISwitch!
    @IBOutlet private weak var hideSpottedSwitch: UISwitch!

    // MARK: - Data
    
    weak var delegate: FilterViewControllerDelegate?
    var options = FilterOptions.standard

    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        display(options)
    }
    
    // MARK: - Actions

    @IBAction private func cancelTapped(_ sender: UIBarButtonItem) {
        dismiss(animated: true)
    }

    @IBAction private func applyTapped(_ sender: UIBarButtonItem) {
        delegate?.filterViewController(self, didApply: selectedOptions)
        dismiss(animated: true)
    }

    @IBAction private func resetTapped(_ sender: UIButton) {
        display(.standard)
    }
    
    // MARK: - Mapping between controls and options

    private func display(_ options: FilterOptions) {
        let groupIndex = options.group.flatMap {
            SpeciesGroup.filterable.firstIndex(of: $0)
        }
        groupControl.selectedSegmentIndex = groupIndex.map { $0 + 1 } ?? 0
        sortControl.selectedSegmentIndex = options.sortOrder.rawValue
        photosSwitch.isOn = options.onlyWithPhotos
        hideSpottedSwitch.isOn = options.hideSpotted
    }

    private var selectedOptions: FilterOptions {
        let groupIndex = groupControl.selectedSegmentIndex - 1
        let group =
            SpeciesGroup.filterable.indices.contains(groupIndex)
            ? SpeciesGroup.filterable[groupIndex] : nil
        return FilterOptions(
            group: group,
            sortOrder: SortOrder(rawValue: sortControl.selectedSegmentIndex)
                ?? .mostObserved,
            onlyWithPhotos: photosSwitch.isOn,
            hideSpotted: hideSpottedSwitch.isOn
        )
    }
}
