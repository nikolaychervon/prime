import SwiftUI
import SwiftData

struct SkillTreeView: View {
    @Environment(\.appContainer) private var container
    @Query private var unlocks: [SkillUnlock]
    @State private var banner: String?

    private var unlockedIds: Set<String> {
        Set(unlocks.map(\.skillId))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(
                    title: "Древо навыков",
                    subtitle: "Открывается по уровню, XP, квестам, сериям и достижениям"
                )
                if let banner {
                    Text(banner).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.success)
                }
                PRIMEButton(title: "Пересчитать разблокировки", style: .secondary) {
                    recalculate()
                }

                let branches = Dictionary(grouping: SkillDefinition.catalog, by: \.branchRU)
                ForEach(branches.keys.sorted(), id: \.self) { branch in
                    SectionHeader(title: branch, subtitle: nil)
                    ForEach(branches[branch] ?? []) { skill in
                        let unlocked = unlockedIds.contains(skill.id)
                        PRIMECard {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(skill.titleRU)
                                        .font(PRIMETypography.headline)
                                        .foregroundStyle(unlocked ? PRIMEColor.accentElectric : PRIMEColor.textPrimary)
                                    Text(skill.detailRU)
                                        .font(PRIMETypography.callout)
                                        .foregroundStyle(PRIMEColor.textSecondary)
                                    Text(requirementText(skill))
                                        .font(PRIMETypography.caption)
                                        .foregroundStyle(PRIMEColor.textTertiary)
                                    if !skill.prerequisiteSkillIds.isEmpty {
                                        Text("Требует: " + skill.prerequisiteSkillIds.joined(separator: ", "))
                                            .font(PRIMETypography.caption)
                                            .foregroundStyle(PRIMEColor.textTertiary)
                                    }
                                }
                                Spacer()
                                Image(systemName: unlocked ? "lock.open.fill" : "lock.fill")
                                    .foregroundStyle(unlocked ? PRIMEColor.success : PRIMEColor.textTertiary)
                            }
                        }
                        .opacity(unlocked ? 1 : 0.75)
                    }
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Навыки")
        .navigationBarTitleDisplayMode(.inline)
        .task { recalculate() }
    }

    private func requirementText(_ skill: SkillDefinition) -> String {
        switch skill.unlockKind {
        case .reachLevel: return "Уровень ≥ \(skill.threshold)"
        case .earnTotalXP: return "XP ≥ \(skill.threshold)"
        case .habitStreak: return "Серия привычки ≥ \(skill.threshold)"
        case .completeQuests: return "Квестов ≥ \(skill.threshold)"
        case .unlockAchievement: return "Достижение: \(skill.achievementId ?? "—")"
        }
    }

    private func recalculate() {
        do {
            _ = try container.progressHooks.refreshAchievements()
            banner = "Навыки и достижения обновлены"
        } catch {
            banner = error.localizedDescription
        }
    }
}
