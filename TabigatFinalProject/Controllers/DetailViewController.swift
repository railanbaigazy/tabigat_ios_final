import SafariServices
import UIKit

final class DetailViewController: UIViewController {

    // MARK: - Outlets
    
    @IBOutlet private weak var scrollView: UIScrollView!
    @IBOutlet private weak var photoImageView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var scientificNameLabel: UILabel!
    @IBOutlet private weak var groupLabel: PillLabel!
    @IBOutlet private weak var rankLabel: PillLabel!
    @IBOutlet private weak var observationsCaptionLabel: UILabel!
    @IBOutlet private weak var observationsLabel: UILabel!
    @IBOutlet private weak var familyLabel: UILabel!
    @IBOutlet private weak var aboutActivityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var aboutLabel: UILabel!
    @IBOutlet private weak var creditLabel: UILabel!
    @IBOutlet private weak var spottedSwitch: UISwitch!
    @IBOutlet private weak var noteTextField: UITextField!

    // MARK: - Data
    
    var species: SpeciesSummary?
    private let service = AppConfig.makeSpeciesService()
    private let spottedStore = SpottedStore.shared

    static func prepare(_ segue: UIStoryboardSegue, with sender: Any?) {
        guard let detail = segue.destination as? DetailViewController,
            let species = sender as? SpeciesSummary
        else { return }
        detail.species = species
    }
    
    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.largeTitleDisplayMode = .never
        noteTextField.delegate = self
        observeKeyboard()
        guard let species else { return }
        display(species)
        loadDetail(for: species)
    }
    
    // MARK: - Actions

    @IBAction private func spottedChanged(_ sender: UISwitch) {
        guard let species else { return }
        spottedStore.setSpotted(sender.isOn, species: species)
        if !sender.isOn {
            noteTextField.text = ""
        }
        updateNoteField()
    }

    @IBAction private func openTapped(_ sender: UIButton) {
        guard let url = species?.iNaturalistURL else { return }
        present(SFSafariViewController(url: url), animated: true)
    }
    
    // MARK: - Content

    private func display(_ species: SpeciesSummary) {
        nameLabel.text = species.commonName
        scientificNameLabel.text = species.scientificName
        groupLabel.text = species.group.title
        rankLabel.text = species.rank.capitalized
        rankLabel.isHidden = species.rank.isEmpty
        observationsCaptionLabel.text =
            "Observations near \(AppConfig.regionName)"
        observationsLabel.text = species.observationCount.groupedText
        familyLabel.text = "–"
        aboutLabel.text = nil
        updateCredits(hasWikipediaText: false)
        photoImageView.setSpeciesPhoto(species.largePhotoURL)
        spottedSwitch.isOn = spottedStore.contains(species.id)
        noteTextField.text = spottedStore.note(for: species.id)
        updateNoteField()
    }

    private func loadDetail(for species: SpeciesSummary) {
        aboutActivityIndicator.startAnimating()
        Task { [weak self] in
            guard let self else { return }
            do {
                let detail = try await service.fetchDetail(for: species.id)
                familyLabel.text = detail.family ?? "–"
                aboutLabel.text =
                    detail.summary
                    ?? "There’s no Wikipedia description for this species yet."
                updateCredits(hasWikipediaText: detail.summary != nil)
            } catch {
                aboutLabel.text =
                    "Couldn’t load the description. \(NetworkError(error).localizedDescription)"
            }
            aboutActivityIndicator.stopAnimating()
        }
    }

    private func updateCredits(hasWikipediaText: Bool) {
        var parts: [String] = []
        if let attribution = species?.photoAttribution {
            parts.append("Photo \(attribution).")
        }
        if hasWikipediaText {
            parts.append("Text from Wikipedia.")
        }
        creditLabel.text = parts.joined(separator: " ")
        creditLabel.isHidden = parts.isEmpty
    }

    private func updateNoteField() {
        noteTextField.isEnabled = spottedSwitch.isOn
        noteTextField.alpha = spottedSwitch.isOn ? 1 : 0.4
    }
    
    // MARK: - Keyboard

    private func observeKeyboard() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame(_:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard
            let frame = notification.userInfo?[
                UIResponder.keyboardFrameEndUserInfoKey
            ] as? CGRect
        else { return }
        let overlap = max(
            0,
            view.bounds.maxY - view.convert(frame, from: nil).minY
        )
        scrollView.contentInset.bottom = overlap
        scrollView.verticalScrollIndicatorInsets.bottom = overlap
        if noteTextField.isFirstResponder {
            scrollView.scrollRectToVisible(
                noteTextField.convert(noteTextField.bounds, to: scrollView),
                animated: true
            )
        }
    }

    @objc private func keyboardWillHide() {
        scrollView.contentInset.bottom = 0
        scrollView.verticalScrollIndicatorInsets.bottom = 0
    }
}

// MARK: - UITextFieldDelegate

extension DetailViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    func textFieldDidEndEditing(_ textField: UITextField) {
        guard let species else { return }
        spottedStore.setNote(textField.text ?? "", for: species.id)
    }
}
