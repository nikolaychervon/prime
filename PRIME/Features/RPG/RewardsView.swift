import SwiftUI
import SwiftData

struct RewardsView: View {
    @Environment(\.appContainer) private var container
    @Query private var settingsList: [AppSettings]
    @Query(sort: \CharacterTitleUnlock.unlockedAt) private var titleUnlocks: [CharacterTitleUnlock]
    @Query(sort: \PersonalReward.createdAt, order: .reverse) private var rewards: [PersonalReward]
    @State private var newTitle = "Фильм / прогулка"
    @State private var banner: String?

    private var settings: AppSettings? { settingsList.first }
    private var unlockedTitleIds: Set<String> { Set(titleUnlocks.map(\.titleId)) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(
                    title: "Титулы и награды",
                    subtitle: "Без валюты магазина — только личные поощрения"
                )
                if let banner { Text(banner).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.success) }

                SectionHeader(title: "Титулы", subtitle: "Открываются по уровню")
                ForEach(TitleDefinition.catalog) { title in
                    let isUnlocked = unlockedTitleIds.contains(title.id)
                    let isActive = settings?.activeTitleId == title.id
                    PRIMECard {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(title.titleRU)
                                    .font(PRIMETypography.headline)
                                    .foregroundStyle(isActive ? PRIMEColor.accentElectric : PRIMEColor.textPrimary)
                                Text(title.detailRU)
                                    .font(PRIMETypography.caption)
                                    .foregroundStyle(PRIMEColor.textSecondary)
                            }
                            Spacer()
                            if isUnlocked {
                                Button(isActive ? "Активен" : "Выбрать") {
                                    setActiveTitle(title.id)
                                }
                                .font(PRIMETypography.callout)
                                .foregroundStyle(PRIMEColor.accentElectric)
                                .disabled(isActive)
                            } else {
                                Text("ур. \(title.minLevel)+")
                                    .font(PRIMETypography.mono)
                                    .foregroundStyle(PRIMEColor.textTertiary)
                            }
                        }
                    }
                    .opacity(isUnlocked ? 1 : 0.7)
                }

                SectionHeader(title: "Личные награды", subtitle: nil)
                ForEach(rewards, id: \.id) { reward in
                    PRIMECard {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(reward.title).font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                                Text(reward.kind.titleRU).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textSecondary)
                            }
                            Spacer()
                            if reward.isClaimed {
                                Text("Получено").foregroundStyle(PRIMEColor.success)
                            } else {
                                Button("Забрать") {
                                    try? container.rewardService.claim(reward)
                                    banner = "Награда отмечена"
                                }
                                .foregroundStyle(PRIMEColor.accentElectric)
                            }
                        }
                    }
                }

                PRIMECard {
                    VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                        TextField("Новая личная награда", text: $newTitle)
                        PRIMEButton(title: "Добавить награду", style: .secondary) {
                            _ = try? container.rewardService.addPersonalReward(
                                title: newTitle,
                                detail: "",
                                kind: .personalTreat
                            )
                            banner = "Награда добавлена"
                        }
                    }
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Награды")
        .task {
            if let level = try? container.xpService.currentSnapshot().level {
                _ = try? container.rewardService.evaluateTitles(level: level)
            }
        }
    }

    private func setActiveTitle(_ id: String) {
        guard let settings else { return }
        settings.activeTitleId = id
        try? container.settingsRepository.saveSettings(settings)
        banner = "Титул выбран"
    }
}
