import SwiftUI
import SwiftData

struct CalendarHomeView: View {
    @Environment(\.appContainer) private var container
    @Query(sort: \CalendarEvent.startsAt, order: .forward) private var allEvents: [CalendarEvent]
    @State private var selectedDay = Date()
    @State private var showCreate = false
    @State private var banner: String?

    private var dayEvents: [CalendarEvent] {
        let cal = Calendar.current
        return allEvents.filter { cal.isDate($0.startsAt, inSameDayAs: selectedDay) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(
                    title: "Календарь",
                    subtitle: "Локальные события на устройстве"
                )

                DatePicker(
                    "День",
                    selection: $selectedDay,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical)
                .tint(PRIMEColor.accentElectric)
                .padding(PRIMESpacing.sm)
                .background(PRIMEColor.surface)
                .clipShape(RoundedRectangle(cornerRadius: PRIMERadius.lg, style: .continuous))

                if let banner {
                    Text(banner)
                        .font(PRIMETypography.caption)
                        .foregroundStyle(PRIMEColor.success)
                }

                SectionHeader(
                    title: selectedDay.formatted(date: .complete, time: .omitted),
                    subtitle: "События выбранного дня"
                )

                if dayEvents.isEmpty {
                    EmptyState(
                        title: "Событий нет",
                        message: "Добавьте событие — без демо-записей из шаблонов.",
                        systemImage: "calendar"
                    )
                } else {
                    ForEach(dayEvents, id: \.id) { event in
                        PRIMECard {
                            VStack(alignment: .leading, spacing: PRIMESpacing.xs) {
                                HStack {
                                    Text(event.title)
                                        .font(PRIMETypography.headline)
                                        .foregroundStyle(PRIMEColor.textPrimary)
                                    Spacer()
                                    Text(event.kind.titleRU)
                                        .font(PRIMETypography.caption)
                                        .foregroundStyle(PRIMEColor.accentPurple)
                                }
                                if !event.detail.isEmpty {
                                    Text(event.detail)
                                        .font(PRIMETypography.callout)
                                        .foregroundStyle(PRIMEColor.textSecondary)
                                }
                                Text(
                                    event.isAllDay
                                        ? "Весь день"
                                        : event.startsAt.formatted(date: .omitted, time: .shortened)
                                )
                                .font(PRIMETypography.caption)
                                .foregroundStyle(PRIMEColor.textTertiary)

                                Button("Удалить", role: .destructive) {
                                    try? container.calendarService.delete(event)
                                }
                                .font(PRIMETypography.callout)
                            }
                        }
                    }
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Календарь")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showCreate = true
                } label: {
                    Image(systemName: "plus")
                        .foregroundStyle(PRIMEColor.accentElectric)
                }
            }
        }
        .sheet(isPresented: $showCreate) {
            CreateCalendarEventSheet(defaultDay: selectedDay) { title, detail, allDay, date in
                do {
                    _ = try container.calendarService.create(
                        title: title,
                        detail: detail,
                        kind: .general,
                        startsAt: date,
                        endsAt: nil,
                        isAllDay: allDay
                    )
                    banner = "Событие сохранено"
                    selectedDay = date
                } catch {
                    banner = error.localizedDescription
                }
            }
        }
    }
}

struct CreateCalendarEventSheet: View {
    @Environment(\.dismiss) private var dismiss
    let defaultDay: Date
    @State private var title = ""
    @State private var detail = ""
    @State private var isAllDay = true
    @State private var date: Date

    let onCreate: (String, String, Bool, Date) -> Void

    init(defaultDay: Date, onCreate: @escaping (String, String, Bool, Date) -> Void) {
        self.defaultDay = defaultDay
        self.onCreate = onCreate
        _date = State(initialValue: defaultDay)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Название", text: $title)
                TextField("Описание", text: $detail, axis: .vertical)
                Toggle("Весь день", isOn: $isAllDay)
                DatePicker(
                    "Когда",
                    selection: $date,
                    displayedComponents: isAllDay ? [.date] : [.date, .hourAndMinute]
                )
            }
            .scrollContentBackground(.hidden)
            .background(PRIMEColor.background)
            .navigationTitle("Новое событие")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Создать") {
                        onCreate(title, detail, isAllDay, date)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
