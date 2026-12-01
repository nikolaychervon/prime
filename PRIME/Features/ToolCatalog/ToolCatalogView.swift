import SwiftUI

struct ToolCatalogItem: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let systemImage: String
    let destination: ToolDestination
}

enum ToolDestination: Hashable {
    case fitness, nutrition, finance, learning
    case appearance, social, mental, lifestyle
    case visualProgress, analytics, skills, rewards
}

struct ToolCatalogView: View {
    private let items: [ToolCatalogItem] = [
        .init(id: "fitness", title: "Фитнес-центр", subtitle: "Программы, журнал, рекорды", systemImage: "dumbbell.fill", destination: .fitness),
        .init(id: "nutrition", title: "Питание", subtitle: "Продукты, макросы, цели дня", systemImage: "fork.knife", destination: .nutrition),
        .init(id: "finance", title: "Финансы", subtitle: "Транзакции, бюджет, инвестиции", systemImage: "banknote", destination: .finance),
        .init(id: "learning", title: "Обучение", subtitle: "Книги, курсы, сессии", systemImage: "book.fill", destination: .learning),
        .init(id: "appearance", title: "Внешность", subtitle: "Заметки и оценки", systemImage: "sparkles", destination: .appearance),
        .init(id: "social", title: "Социальное", subtitle: "Встречи и энергия", systemImage: "person.2.fill", destination: .social),
        .init(id: "mental", title: "Ментальное", subtitle: "Дневник настроения", systemImage: "heart.circle", destination: .mental),
        .init(id: "lifestyle", title: "Образ жизни", subtitle: "Сон и рутины", systemImage: "leaf.fill", destination: .lifestyle),
        .init(id: "progress", title: "Визуальный прогресс", subtitle: "Локальные фото до/после", systemImage: "camera.fill", destination: .visualProgress),
        .init(id: "analytics", title: "Аналитика", subtitle: "Агрегаты из реальных данных", systemImage: "chart.xyaxis.line", destination: .analytics),
        .init(id: "skills", title: "Древо навыков", subtitle: "Разблокировки по прогрессу", systemImage: "point.3.connected.trianglepath.dotted", destination: .skills),
        .init(id: "rewards", title: "Титулы и награды", subtitle: "Без валюты магазина", systemImage: "gift.fill", destination: .rewards)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(
                    title: "Каталог модулей",
                    subtitle: "Специализированные центры PRIME"
                )
                ForEach(items) { item in
                    NavigationLink(value: item.destination) {
                        PRIMECard {
                            HStack(spacing: PRIMESpacing.sm) {
                                Image(systemName: item.systemImage)
                                    .foregroundStyle(PRIMEColor.accentElectric)
                                    .frame(width: 28)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.title)
                                        .font(PRIMETypography.headline)
                                        .foregroundStyle(PRIMEColor.textPrimary)
                                    Text(item.subtitle)
                                        .font(PRIMETypography.caption)
                                        .foregroundStyle(PRIMEColor.textSecondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(PRIMEColor.textTertiary)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Инструменты")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: ToolDestination.self) { destination in
            switch destination {
            case .fitness: FitnessCenterView()
            case .nutrition: NutritionCenterView()
            case .finance: FinanceCenterView()
            case .learning: LearningCenterView()
            case .appearance: AppearanceModuleView()
            case .social: SocialModuleView()
            case .mental: MentalModuleView()
            case .lifestyle: LifestyleModuleView()
            case .visualProgress: VisualProgressView()
            case .analytics: AnalyticsView()
            case .skills: SkillTreeView()
            case .rewards: RewardsView()
            }
        }
    }
}
