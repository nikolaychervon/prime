import SwiftUI
import SwiftData
import PhotosUI

struct VisualProgressView: View {
    @Environment(\.appContainer) private var container
    @Query(sort: \MediaAsset.createdAt, order: .reverse) private var assets: [MediaAsset]
    @Query(sort: \ProgressComparison.createdAt, order: .reverse) private var comparisons: [ProgressComparison]
    @State private var pickerItem: PhotosPickerItem?
    @State private var caption = ""
    @State private var beforeId: UUID?
    @State private var afterId: UUID?
    @State private var comparisonTitle = "Прогресс"
    @State private var banner: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(
                    title: "Визуальный прогресс",
                    subtitle: "Только локальное хранение на устройстве"
                )
                if let banner { Text(banner).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.success) }

                PRIMECard {
                    VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                        TextField("Подпись", text: $caption)
                        PhotosPicker(selection: $pickerItem, matching: .images) {
                            Label("Выбрать фото", systemImage: "photo")
                                .foregroundStyle(PRIMEColor.accentElectric)
                        }
                        Text("Видео можно зарегистрировать позже тем же сервисом (локальный файл).")
                            .font(PRIMETypography.caption)
                            .foregroundStyle(PRIMEColor.textTertiary)
                    }
                }
                .onChange(of: pickerItem) { _, newValue in
                    guard let newValue else { return }
                    Task { await importPhoto(newValue) }
                }

                SectionHeader(title: "Медиатека", subtitle: "\(assets.count) файлов")
                if assets.isEmpty {
                    EmptyState(
                        title: "Медиа пока нет",
                        message: "Импортируйте фото — без облака и демо-галереи.",
                        systemImage: "camera"
                    )
                } else {
                    ForEach(assets, id: \.id) { asset in
                        PRIMECard {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(asset.caption.isEmpty ? asset.relativePath : asset.caption)
                                        .font(PRIMETypography.headline)
                                        .foregroundStyle(PRIMEColor.textPrimary)
                                    Text("\(asset.kind.titleRU) · \(ByteCountFormatter.string(fromByteCount: asset.fileSizeBytes, countStyle: .file))")
                                        .font(PRIMETypography.caption)
                                        .foregroundStyle(PRIMEColor.textSecondary)
                                }
                                Spacer()
                                Button("Удалить", role: .destructive) {
                                    try? container.visualProgressService.deleteAsset(asset)
                                }
                                .font(PRIMETypography.callout)
                            }
                        }
                    }
                }

                if assets.count >= 2 {
                    SectionHeader(title: "До / После", subtitle: nil)
                    PRIMECard {
                        VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                            TextField("Название сравнения", text: $comparisonTitle)
                            Picker("До", selection: Binding(
                                get: { beforeId ?? assets.last?.id },
                                set: { beforeId = $0 }
                            )) {
                                ForEach(assets, id: \.id) { asset in
                                    Text(asset.caption.isEmpty ? asset.relativePath : asset.caption)
                                        .tag(Optional(asset.id))
                                }
                            }
                            Picker("После", selection: Binding(
                                get: { afterId ?? assets.first?.id },
                                set: { afterId = $0 }
                            )) {
                                ForEach(assets, id: \.id) { asset in
                                    Text(asset.caption.isEmpty ? asset.relativePath : asset.caption)
                                        .tag(Optional(asset.id))
                                }
                            }
                            PRIMEButton(title: "Создать сравнение") { createComparison() }
                        }
                    }
                }

                ForEach(comparisons, id: \.id) { row in
                    NavigationLink {
                        BeforeAfterCompareView(
                            title: row.title,
                            beforeName: shortName(row.beforeAssetId),
                            afterName: shortName(row.afterAssetId),
                            notes: row.notes
                        )
                    } label: {
                        PRIMECard {
                            Text(row.title).font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                            Text("До: \(shortName(row.beforeAssetId)) → После: \(shortName(row.afterAssetId))")
                                .font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textSecondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Прогресс")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func shortName(_ id: UUID) -> String {
        assets.first(where: { $0.id == id })?.caption.isEmpty == false
            ? assets.first(where: { $0.id == id })!.caption
            : String(id.uuidString.prefix(8))
    }

    private func importPhoto(_ item: PhotosPickerItem) async {
        do {
            guard let data = try await item.loadTransferable(type: Data.self) else {
                banner = "Не удалось загрузить фото"
                return
            }
            _ = try container.visualProgressService.importMedia(
                data: data,
                kind: .photo,
                fileExtension: "jpg",
                caption: caption,
                area: .appearance
            )
            caption = ""
            pickerItem = nil
            banner = "Фото сохранено локально"
        } catch {
            banner = error.localizedDescription
        }
    }

    private func createComparison() {
        guard
            let beforeId = beforeId ?? assets.last?.id,
            let afterId = afterId ?? assets.first?.id,
            let before = assets.first(where: { $0.id == beforeId }),
            let after = assets.first(where: { $0.id == afterId })
        else { return }
        do {
            _ = try container.visualProgressService.createComparison(
                title: comparisonTitle,
                before: before,
                after: after
            )
            banner = "Сравнение создано"
        } catch {
            banner = error.localizedDescription
        }
    }
}
