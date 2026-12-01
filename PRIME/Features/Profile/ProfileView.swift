import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.appContainer) private var container
    @Query private var profiles: [UserProfile]
    @Query private var characters: [CharacterProgress]
    @Query private var settingsList: [AppSettings]
    @Query(sort: \AchievementUnlock.unlockedAt, order: .reverse) private var unlocks: [AchievementUnlock]

    @State private var achievementRows: [(AchievementDefinition, Date?)] = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                    let name = profiles.first?.displayName.isEmpty == false
                        ? profiles.first!.displayName
                        : "Охотник"

                    Text(name)
                        .font(PRIMETypography.display)
                        .foregroundStyle(PRIMEColor.textPrimary)

                    if let character = characters.first {
                        let breakdown = container.xpService.progressBreakdown(forTotalXP: character.totalXP)
                        CharacterStatusCard(
                            level: character.level,
                            rankTitle: RankConfig.tier(for: character.rank).titleRU,
                            xpIntoLevel: breakdown.intoLevel,
                            xpForNextLevel: breakdown.forNext
                        )

                        SectionHeader(title: "Ранги", subtitle: "Пороги из RankConfig")
                        ForEach(RankConfig.tiers) { tier in
                            PRIMECard {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(tier.titleRU)
                                            .font(PRIMETypography.headline)
                                            .foregroundStyle(
                                                tier.rank == character.rank
                                                    ? PRIMEColor.accentElectric
                                                    : PRIMEColor.textPrimary
                                            )
                                        Text(tier.summaryRU)
                                            .font(PRIMETypography.caption)
                                            .foregroundStyle(PRIMEColor.textSecondary)
                                    }
                                    Spacer()
                                    Text("ур. \(tier.minLevel)+")
                                        .font(PRIMETypography.mono)
                                        .foregroundStyle(PRIMEColor.textTertiary)
                                }
                            }
                        }
                    }

                    SectionHeader(title: "Достижения", subtitle: "Только реально разблокированные")
                    ForEach(achievementRows, id: \.0.id) { row in
                        AchievementCard(
                            title: row.0.titleRU,
                            subtitle: row.0.subtitleRU,
                            isUnlocked: row.1 != nil
                        )
                    }

                    SectionHeader(title: "Настройки", subtitle: "Локально на устройстве")
                    PRIMECard {
                        VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                            settingsRow(
                                title: "Face ID",
                                value: (settingsList.first?.faceIDEnabled ?? false) ? "Вкл" : "Выкл"
                            )
                            Divider().overlay(PRIMEColor.border)
                            settingsRow(
                                title: "Исключать чувствительные данные из бэкапа",
                                value: (settingsList.first?.excludeSensitiveFromBackup ?? true) ? "Да" : "Нет"
                            )
                        }
                    }

                    NavigationLink { SkillTreeView() } label: {
                        PRIMECard {
                            HStack {
                                Text("Древо навыков")
                                    .font(PRIMETypography.headline)
                                    .foregroundStyle(PRIMEColor.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(PRIMEColor.textTertiary)
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    NavigationLink { RewardsView() } label: {
                        PRIMECard {
                            HStack {
                                Text("Титулы и награды")
                                    .font(PRIMETypography.headline)
                                    .foregroundStyle(PRIMEColor.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(PRIMEColor.textTertiary)
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        SettingsView()
                    } label: {
                        PRIMECard {
                            HStack {
                                Text("Все настройки")
                                    .font(PRIMETypography.headline)
                                    .foregroundStyle(PRIMEColor.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(PRIMEColor.textTertiary)
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        CalendarHomeView()
                    } label: {
                        PRIMECard {
                            HStack {
                                Text("Календарь")
                                    .font(PRIMETypography.headline)
                                    .foregroundStyle(PRIMEColor.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(PRIMEColor.textTertiary)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
                .padding(PRIMESpacing.md)
            }
            .background(PRIMEColor.background.ignoresSafeArea())
            .navigationTitle("Профиль")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                refreshAchievements()
            }
            .onChange(of: unlocks.count) { _, _ in
                refreshAchievements()
            }
        }
    }

    private func refreshAchievements() {
        do {
            achievementRows = try container.achievementService.allWithStatus().map { ($0.definition, $0.unlockedAt) }
        } catch {
            achievementRows = AchievementDefinition.catalog.map { ($0, nil) }
        }
    }

    private func settingsRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(PRIMETypography.callout)
                .foregroundStyle(PRIMEColor.textSecondary)
            Spacer()
            Text(value)
                .font(PRIMETypography.callout)
                .foregroundStyle(PRIMEColor.textPrimary)
        }
    }
}

