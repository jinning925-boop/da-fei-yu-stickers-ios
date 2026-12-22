import SwiftUI
import UIKit

struct Sticker: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let set: String
    var fileName: String { id + ".webp" }
}

final class StickerStore: ObservableObject {
    @Published var stickers: [Sticker] = []
    var sets: [String] {
        var seen: [String] = []
        for s in stickers where !seen.contains(s.set) { seen.append(s.set) }
        return seen
    }
    init() {
        if let url = Bundle.main.url(forResource: "manifest", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let list = try? JSONDecoder().decode([Sticker].self, from: data) {
            stickers = list
        }
    }
    func image(for sticker: Sticker) -> UIImage? {
        guard let url = Bundle.main.url(forResource: sticker.id, withExtension: "webp", subdirectory: "Stickers")
                ?? Bundle.main.url(forResource: sticker.id, withExtension: "webp") else { return nil }
        return UIImage(contentsOfFile: url.path)
    }
}
