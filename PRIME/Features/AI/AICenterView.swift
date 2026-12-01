import SwiftUI
import SwiftData

struct AICenterView: View {
    @Environment(\.appContainer) private var container
    @Query private var settingsList: [AppSettings]
    @Query(sort: \AIChatThread.updatedAt, order: .reverse) private var threads: [AIChatThread]
    @State private var selectedMode: AIMentorMode = .strategist
    @State private var selectedThreadId: UUID?
    @State private var draft = ""
    @State private var messages: [AIChatMessage] = []
    @State private var banner: String?
    @State private var isSending = false

    private var settings: AppSettings? { settingsList.first }
    private var selectedThread: AIChatThread? {
        threads.first(where: { $0.id == selectedThreadId }) ?? threads.first
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                        SectionHeader(
                            title: "AI Center",
                            subtitle: "История локальная. Ответы ИИ не симулируются."
                        )

                        statusCard
                        modePicker
                        threadsSection
                        chatSection
                    }
                    .padding(PRIMESpacing.md)
                }

                composer
            }
            .background(PRIMEColor.background.ignoresSafeArea())
            .navigationTitle("ИИ")
            .navigationBarTitleDisplayMode(.inline)
            .task { await reloadMessages() }
            .onChange(of: selectedThreadId) { _, _ in
                Task { await reloadMessages() }
            }
        }
    }

    private var statusCard: some View {
        PRIMECard {
            VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                Label("ИИ не подключён", systemImage: "wifi.slash")
                    .font(PRIMETypography.headline)
                    .foregroundStyle(PRIMEColor.textPrimary)
                Text("В v1 нет OpenAI и нет ключей в клиенте. Сообщения пользователя сохраняются; вместо фейкового ответа пишется системное уведомление.")
                    .font(PRIMETypography.callout)
                    .foregroundStyle(PRIMEColor.textSecondary)
                if let banner {
                    Text(banner)
                        .font(PRIMETypography.caption)
                        .foregroundStyle(PRIMEColor.warning)
                }
            }
        }
    }

    private var modePicker: some View {
        VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
            SectionHeader(title: "Режим наставника", subtitle: "У каждого режима — disconnected provider")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: PRIMESpacing.xs) {
                    ForEach(AIMentorMode.allCases) { mode in
                        Button {
                            selectedMode = mode
                        } label: {
                            Text(mode.titleRU)
                                .font(PRIMETypography.caption)
                                .padding(.horizontal, PRIMESpacing.sm)
                                .padding(.vertical, PRIMESpacing.xs)
                                .background(selectedMode == mode ? PRIMEColor.accentElectric.opacity(0.25) : PRIMEColor.surfaceElevated)
                                .foregroundStyle(PRIMEColor.textPrimary)
                                .clipShape(RoundedRectangle(cornerRadius: PRIMERadius.sm, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            PRIMEButton(title: "Новый чат · \(selectedMode.titleRU)", style: .secondary) {
                createThread()
            }
        }
    }

    private var threadsSection: some View {
        VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
            SectionHeader(title: "Чаты", subtitle: nil)
            if threads.isEmpty {
                EmptyState(
                    title: "Чатов пока нет",
                    message: "Создайте чат — история останется на устройстве.",
                    systemImage: "bubble.left.and.bubble.right"
                )
            } else {
                ForEach(threads.prefix(8), id: \.id) { thread in
                    Button {
                        selectedThreadId = thread.id
                    } label: {
                        PRIMECard {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(thread.title)
                                        .font(PRIMETypography.headline)
                                        .foregroundStyle(PRIMEColor.textPrimary)
                                    Text(thread.mode.titleRU)
                                        .font(PRIMETypography.caption)
                                        .foregroundStyle(PRIMEColor.textSecondary)
                                }
                                Spacer()
                                if thread.id == selectedThread?.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(PRIMEColor.accentElectric)
                                }
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var chatSection: some View {
        VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
            SectionHeader(title: "Переписка", subtitle: selectedThread.map { $0.mode.titleRU })
            if selectedThread == nil {
                EmptyState(title: "Выберите или создайте чат", message: nil, systemImage: "text.bubble")
            } else if messages.isEmpty {
                EmptyState(
                    title: "Пустой чат",
                    message: "Напишите сообщение. ИИ не ответит, пока провайдер не подключён.",
                    systemImage: "text.bubble"
                )
            } else {
                ForEach(messages, id: \.id) { message in
                    messageBubble(message)
                }
            }
        }
    }

    private func messageBubble(_ message: AIChatMessage) -> some View {
        let isUser = message.role == .user
        return HStack {
            if isUser { Spacer(minLength: 40) }
            VStack(alignment: .leading, spacing: 4) {
                Text(message.body)
                    .font(PRIMETypography.callout)
                    .foregroundStyle(PRIMEColor.textPrimary)
                if message.isSystemNotice {
                    Text("Системное уведомление")
                        .font(PRIMETypography.caption)
                        .foregroundStyle(PRIMEColor.warning)
                }
            }
            .padding(PRIMESpacing.sm)
            .background(isUser ? PRIMEColor.accentPurple.opacity(0.25) : PRIMEColor.surfaceElevated)
            .clipShape(RoundedRectangle(cornerRadius: PRIMERadius.md, style: .continuous))
            if !isUser { Spacer(minLength: 40) }
        }
    }

    private var composer: some View {
        VStack(spacing: PRIMESpacing.xs) {
            Divider().overlay(PRIMEColor.border)
            HStack(spacing: PRIMESpacing.sm) {
                TextField("Сообщение наставнику", text: $draft, axis: .vertical)
                    .lineLimit(1...4)
                    .padding(PRIMESpacing.sm)
                    .background(PRIMEColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: PRIMERadius.md, style: .continuous))
                    .foregroundStyle(PRIMEColor.textPrimary)
                Button {
                    Task { await send() }
                } label: {
                    Image(systemName: "paperplane.fill")
                        .foregroundStyle(PRIMEColor.accentElectric)
                }
                .disabled(isSending || draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || selectedThread == nil)
            }
            .padding(.horizontal, PRIMESpacing.md)
            .padding(.vertical, PRIMESpacing.sm)
        }
        .background(PRIMEColor.surface.opacity(0.95))
    }

    private func createThread() {
        do {
            let thread = try container.aiChatService.createThread(mode: selectedMode)
            selectedThreadId = thread.id
            banner = "Чат создан"
            Task { await reloadMessages() }
        } catch {
            banner = error.localizedDescription
        }
    }

    private func reloadMessages() async {
        guard let thread = selectedThread else {
            messages = []
            return
        }
        messages = (try? container.aiChatService.messages(threadId: thread.id)) ?? []
    }

    private func send() async {
        guard let thread = selectedThread, let settings else { return }
        isSending = true
        defer { isSending = false }
        let text = draft
        draft = ""
        do {
            _ = try await container.aiChatService.sendUserMessage(
                thread: thread,
                text: text,
                permissions: .from(settings: settings)
            )
            await reloadMessages()
            banner = "Сообщение сохранено локально"
        } catch {
            banner = error.localizedDescription
        }
    }
}
