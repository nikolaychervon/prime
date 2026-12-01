import SwiftUI
import Charts

struct MetricChartPoint: Identifiable, Equatable {
    let id: Int
    let label: String
    let value: Double
}

/// Swift Charts–backed metric visualization from real values (never random).
struct MetricChart: View {
    let title: String
    var points: [Double] = []
    var labels: [String] = []

    private var chartPoints: [MetricChartPoint] {
        points.enumerated().map { index, value in
            let label = index < labels.count ? labels[index] : "\(index + 1)"
            return MetricChartPoint(id: index, label: label, value: value)
        }
    }

    var body: some View {
        PRIMECard {
            VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                Text(title)
                    .font(PRIMETypography.callout)
                    .foregroundStyle(PRIMEColor.textSecondary)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)

                if chartPoints.isEmpty {
                    Text("Нет данных для графика")
                        .font(PRIMETypography.caption)
                        .foregroundStyle(PRIMEColor.textTertiary)
                        .frame(maxWidth: .infinity, minHeight: 140, alignment: .center)
                } else {
                    Chart(chartPoints) { point in
                        LineMark(
                            x: .value("Точка", point.label),
                            y: .value("Значение", point.value)
                        )
                        .foregroundStyle(PRIMEColor.accentElectric)
                        .interpolationMethod(.catmullRom)

                        AreaMark(
                            x: .value("Точка", point.label),
                            y: .value("Значение", point.value)
                        )
                        .foregroundStyle(PRIMEColor.accentPurple.opacity(0.18))

                        PointMark(
                            x: .value("Точка", point.label),
                            y: .value("Значение", point.value)
                        )
                        .foregroundStyle(PRIMEColor.accentElectric)
                    }
                    .chartXAxis {
                        AxisMarks(values: .automatic) { _ in
                            AxisValueLabel()
                                .foregroundStyle(PRIMEColor.textTertiary)
                        }
                    }
                    .chartYAxis {
                        AxisMarks { _ in
                            AxisGridLine().foregroundStyle(PRIMEColor.border)
                            AxisValueLabel().foregroundStyle(PRIMEColor.textTertiary)
                        }
                    }
                    .frame(height: 160)
                    .accessibilityLabel(title)
                }
            }
        }
    }
}
