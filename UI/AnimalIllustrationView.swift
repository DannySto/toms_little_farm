import SwiftUI

struct AnimalIllustrationView: View {
    let reference: String

    var body: some View {
        if let image = AnimalArtworkStore.image(for: reference) {
            Image(uiImage: image).resizable().scaledToFit().accessibilityHidden(true)
        }
    }
}
