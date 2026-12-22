import SwiftUI
import UIKit

private let deepSea = Color(red: 0.03, green: 0.10, blue: 0.22)
private let cardBlue = Color(red: 0.06, green: 0.17, blue: 0.34)
private let accentBlue = Color(red: 0.35, green: 0.75, blue: 1.0)

struct ContentView: View {
    @StateObject private var store = StickerStore()
    @State private var query = ""
    @State private var selectedSet: String? = nil
    @State private var detail: Sticker? = nil

    private var filtered: [Sticker] {
        store.stickers.filter { s in
            (selectedSet == nil || s.set == selectedSet) &&
            (query.isEmpty || s.name.localizedCaseInsensitiveContains(query) || s.set.contains(query))
        }
    }
    private let columns = [GridItem(.adaptive(minimum: 96), spacing: 12)]

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [deepSea, Color(red: 0.02, green: 0.05, blue: 0.13)],
                               startPoint: .top, endPoint: .bottom).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        header
                        searchBar
                        setChips
                        Text("\(filtered.count) 张 · 共 \(store.stickers.count) 张")
                            .font(.caption).foregroundStyle(.white.opacity(0.6))
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(filtered) { sticker in
                                Button { detail = sticker } label: { cell(sticker) }
                                    .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $detail) { sticker in
                DetailView(store: store, sticker: sticker,
                           siblings: filtered.isEmpty ? store.stickers : filtered)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("大肥鱼表情包").font(.title.bold()).foregroundStyle(.white)
                Text("呜哇 · 深海珍藏").font(.subheadline).foregroundStyle(accentBlue)
            }
            Spacer()
            Button {
                if let random = filtered.randomElement() ?? store.stickers.randomElement() { detail = random }
            } label: {
                Label("随机抽", systemImage: "shuffle")
                    .font(.subheadline.bold()).foregroundStyle(.white)
                    .padding(.horizontal, 14).padding(.vertical, 9)
                    .background(accentBlue.opacity(0.35), in: Capsule())
                    .overlay(Capsule().stroke(accentBlue.opacity(0.6)))
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(.white.opacity(0.6))
            TextField("搜表情包名字", text: $query)
                .foregroundStyle(.white).autocorrectionDisabled()
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.white.opacity(0.5))
                }
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 11)
        .background(.white.opacity(0.08), in: Capsule())
        .overlay(Capsule().stroke(.white.opacity(0.15)))
    }

    private var setChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(title: "全部", selected: selectedSet == nil) { selectedSet = nil }
                ForEach(store.sets, id: \.self) { name in
                    chip(title: name, selected: selectedSet == name) { selectedSet = name }
                }
            }
        }
    }

    private func chip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.subheadline.bold())
                .foregroundStyle(selected ? .white : .white.opacity(0.75))
                .padding(.horizontal, 14).padding(.vertical, 8)
                .background(selected ? accentBlue.opacity(0.55) : .white.opacity(0.08), in: Capsule())
                .overlay(Capsule().stroke(selected ? accentBlue : .white.opacity(0.15)))
        }
    }

    private func cell(_ sticker: Sticker) -> some View {
        VStack(spacing: 6) {
            Group {
                if let img = store.image(for: sticker) {
                    Image(uiImage: img).resizable().scaledToFit()
                } else {
                    Image(systemName: "photo").foregroundStyle(.white.opacity(0.4))
                }
            }
            .frame(height: 84)
            Text(sticker.name).font(.caption).foregroundStyle(.white.opacity(0.85))
                .lineLimit(1)
            Text(sticker.set).font(.caption2).foregroundStyle(accentBlue)
                .padding(.horizontal, 7).padding(.vertical, 2)
                .background(accentBlue.opacity(0.18), in: Capsule())
        }
        .padding(10)
        .background(cardBlue.opacity(0.75), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.08)))
    }
}

struct DetailView: View {
    let store: StickerStore
    let siblings: [Sticker]
    @State private var current: Sticker
    @State private var saved = false
    @Environment(\.dismiss) private var dismiss

    init(store: StickerStore, sticker: Sticker, siblings: [Sticker]) {
        self.store = store; self.siblings = siblings; _current = State(initialValue: sticker)
    }
    private var index: Int { siblings.firstIndex(of: current) ?? 0 }

    var body: some View {
        ZStack {
            deepSea.ignoresSafeArea()
            VStack(spacing: 18) {
                HStack {
                    Button { dismiss() } label: { Image(systemName: "xmark.circle.fill") }
                    Spacer()
                    Text("\(current.set) · \(current.name)").font(.headline)
                    Spacer()
                    Button { shuffle() } label: { Image(systemName: "shuffle") }
                }
                .foregroundStyle(.white).font(.title3)
                Spacer()
                if let img = store.image(for: current) {
                    Image(uiImage: img).resizable().scaledToFit()
                        .frame(maxHeight: 380)
                        .gesture(DragGesture(minimumDistance: 40).onEnded { v in
                            if v.translation.width < 0 { step(1) } else { step(-1) }
                        })
                }
                Text("\(index + 1) / \(siblings.count) · 左右滑翻张")
                    .font(.caption).foregroundStyle(.white.opacity(0.6))
                Spacer()
                HStack(spacing: 12) {
                    Button { step(-1) } label: { Label("上一张", systemImage: "chevron.left") }
                    Button { save() } label: {
                        Label(saved ? "已保存" : "保存到相册", systemImage: saved ? "checkmark" : "arrow.down.to.line")
                    }
                    if let img = store.image(for: current) {
                        ShareLink(item: Image(uiImage: img),
                                  preview: SharePreview(current.name, image: Image(uiImage: img))) {
                            Label("分享", systemImage: "square.and.arrow.up")
                        }
                    }
                    Button { step(1) } label: { Label("下一张", systemImage: "chevron.right") }
                }
                .font(.subheadline.bold()).foregroundStyle(.white)
                .buttonStyle(.borderedProminent).tint(accentBlue.opacity(0.55))
            }
            .padding(20)
        }
        .preferredColorScheme(.dark)
    }

    private func step(_ delta: Int) {
        guard !siblings.isEmpty else { return }
        current = siblings[(index + delta + siblings.count) % siblings.count]
        saved = false
    }
    private func shuffle() {
        if let r = siblings.randomElement() { current = r; saved = false }
    }
    private func save() {
        guard let img = store.image(for: current) else { return }
        UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
        saved = true
    }
}
