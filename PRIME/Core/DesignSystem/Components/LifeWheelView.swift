import SwiftUI

struct LifeWheelSlice: Identifiable, Equatable {
    let area: LifeAreaKind
    let score: Double

    var id: String { area.id }
}

/// Interactive radar-style life wheel. Scores must come from scoring service / cache — never random.
struct LifeWheelView: View {
    let slices: [LifeWheelSlice]
    var selected: LifeAreaKind?
    var onSelect: ((LifeAreaKind) -> Void)?

    private var ordered: [LifeWheelSlice] {
        let map = Dictionary(uniqueKeysWithValues: slices.map { ($0.area, $0) })
        return LifeAreaKind.allCases.map { kind in
            map[kind] ?? LifeWheelSlice(area: kind, score: LifeAreaScoringService.baselineScore)
        }
    }

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let radius = side * 0.42

            ZStack {
                ForEach([0.25, 0.5, 0.75, 1.0], id: \.self) { ring in
                    Circle()
                        .stroke(PRIMEColor.border, lineWidth: 1)
                        .frame(width: radius * 2 * ring, height: radius * 2 * ring)
                        .position(center)
                }

                wheelPolygon(center: center, radius: radius)
                    .fill(PRIMEColor.accentPurple.opacity(0.22))
                wheelPolygon(center: center, radius: radius)
                    .stroke(PRIMEColor.accentElectric, lineWidth: 2)

                ForEach(Array(ordered.enumerated()), id: \.element.id) { index, slice in
                    let angle = angleFor(index: index, total: ordered.count)
                    let labelPoint = point(center: center, radius: radius + 22, angle: angle)
                    let hitPoint = point(
                        center: center,
                        radius: radius * CGFloat(slice.score / 100),
                        angle: angle
                    )

                    Circle()
                        .fill(selected == slice.area ? PRIMEColor.accentElectric : PRIMEColor.accentPurple)
                        .frame(width: 8, height: 8)
                        .position(hitPoint)

                    Text(shortLabel(slice.area))
                        .font(PRIMETypography.caption)
                        .foregroundStyle(
                            selected == slice.area ? PRIMEColor.accentElectric : PRIMEColor.textSecondary
                        )
                        .position(labelPoint)
                        .onTapGesture { onSelect?(slice.area) }
                }
            }
            .contentShape(Rectangle())
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Колесо жизни")
    }

    private func wheelPolygon(center: CGPoint, radius: CGFloat) -> Path {
        Path { path in
            for (index, slice) in ordered.enumerated() {
                let angle = angleFor(index: index, total: ordered.count)
                let point = point(
                    center: center,
                    radius: radius * CGFloat(min(max(slice.score, 0), 100) / 100),
                    angle: angle
                )
                if index == 0 {
                    path.move(to: point)
                } else {
                    path.addLine(to: point)
                }
            }
            path.closeSubpath()
        }
    }

    private func angleFor(index: Int, total: Int) -> Double {
        (-90.0 + (360.0 / Double(total) * Double(index))) * .pi / 180
    }

    private func point(center: CGPoint, radius: CGFloat, angle: Double) -> CGPoint {
        CGPoint(
            x: center.x + radius * CGFloat(cos(angle)),
            y: center.y + radius * CGFloat(sin(angle))
        )
    }

    private func shortLabel(_ area: LifeAreaKind) -> String {
        switch area {
        case .physical: return "Физ"
        case .intellect: return "Инт"
        case .financeCareer: return "Фин"
        case .appearance: return "Внеш"
        case .social: return "Соц"
        case .mental: return "Мент"
        case .lifestyle: return "Быт"
        case .discipline: return "Дисц"
        }
    }
}
