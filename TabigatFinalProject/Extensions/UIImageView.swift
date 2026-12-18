import Kingfisher
import UIKit

extension UIImageView {

    func setSpeciesPhoto(_ url: URL?) {
        guard let url else {
            cancelSpeciesPhoto()
            return
        }
        let scale =
            traitCollection.displayScale > 0 ? traitCollection.displayScale : 3
        let targetSize =
            bounds.size == .zero ? CGSize(width: 600, height: 600) : bounds.size
        kf.setImage(
            with: url,
            options: [
                .processor(DownsamplingImageProcessor(size: targetSize)),
                .scaleFactor(scale),
                .transition(.fade(0.2)),
                .cacheOriginalImage,
            ]
        )
    }

    func cancelSpeciesPhoto() {
        kf.cancelDownloadTask()
        image = nil
    }
}
