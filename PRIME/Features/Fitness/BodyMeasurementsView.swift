import SwiftUI
import SwiftData

struct BodyMeasurementsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \BodyMeasurement.recordedAt, order: .reverse) private var rows: [BodyMeasurement]
    @State private var weight = 75.0
    @State private var waist = 80.0
    @State private var banner: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(title: "Замеры тела", subtitle: "Локальная история без HealthKit")
                if let banner { Text(banner).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.success) }

                if !rows.isEmpty {
                    MetricChart(
                        title: "Вес (кг)",
                        points: rows.prefix(12).reversed().compactMap(\.weightKg),
                        labels: rows.prefix(12).reversed().map { $0.recordedAt.formatted(date: .numeric, time: .omitted) }
                    )
                }

                PRIMECard {
                    VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                        HStack {
                            Text(String(format: "Вес %.1f кг", weight)).foregroundStyle(PRIMEColor.textPrimary)
                            Slider(value: $weight, in: 40...160, step: 0.5)
                        }
                        HStack {
                            Text(String(format: "Талия %.0f см", waist)).foregroundStyle(PRIMEColor.textPrimary)
                            Slider(value: $waist, in: 50...150, step: 1)
                        }
                        PRIMEButton(title: "Сохранить замер") {
                            let row = BodyMeasurement(weightKg: weight, waistCm: waist)
                            modelContext.insert(row)
                            try? modelContext.save()
                            banner = "Замер сохранён"
                        }
                    }
                }

                ForEach(rows.prefix(20), id: \.id) { row in
                    PRIMECard {
                        Text(row.recordedAt.formatted(date: .abbreviated, time: .omitted))
                            .font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textTertiary)
                        Text(String(format: "Вес: %@", row.weightKg.map { String(format: "%.1f кг" , $0) } ?? "—"))
                            .foregroundStyle(PRIMEColor.textPrimary)
                        Text(String(format: "Талия: %@", row.waistCm.map { String(format: "%.0f см", $0) } ?? "—"))
                            .font(PRIMETypography.callout).foregroundStyle(PRIMEColor.textSecondary)
                    }
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Замеры")
    }
}
