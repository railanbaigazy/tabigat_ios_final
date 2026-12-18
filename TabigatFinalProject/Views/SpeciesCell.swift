import UIKit

final class SpeciesCell: UITableViewCell {

    static let reuseIdentifier = "SpeciesCell"
    static let nib = UINib(nibName: "SpeciesCell", bundle: nil)

    // MARK: - Outlets
    
    @IBOutlet private weak var photoImageView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var scientificNameLabel: UILabel!
    @IBOutlet private weak var groupLabel: PillLabel!
    @IBOutlet private weak var detailLabel: UILabel!
    @IBOutlet private weak var spottedImageView: UIImageView!

    // MARK: - Lifecycle
    
    override func awakeFromNib() {
        super.awakeFromNib()
        photoImageView.layer.cornerRadius = 10
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        photoImageView.cancelSpeciesPhoto()
    }

    // MARK: - Configuration
    
    func configure(
        with species: SpeciesSummary,
        detail: String,
        showsGroup: Bool,
        isSpotted: Bool
    ) {
        nameLabel.text = species.commonName
        scientificNameLabel.text = species.scientificName
        groupLabel.text = species.group.title
        groupLabel.isHidden = !showsGroup
        detailLabel.text = detail
        spottedImageView.isHidden = !isSpotted
        photoImageView.setSpeciesPhoto(species.photoURL)
    }
}

// MARK: - Table view helpers

extension UITableView {
    func registerSpeciesCell() {
        register(
            SpeciesCell.nib,
            forCellReuseIdentifier: SpeciesCell.reuseIdentifier
        )
    }

    func dequeueSpeciesCell(for indexPath: IndexPath) -> SpeciesCell {
        dequeueReusableCell(
            withIdentifier: SpeciesCell.reuseIdentifier,
            for: indexPath
        ) as! SpeciesCell
    }
}
