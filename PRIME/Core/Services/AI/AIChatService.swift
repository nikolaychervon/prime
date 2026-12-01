import Foundation
import SwiftData

struct AISharePermissions: Equatable, Sendable {
    var fitness: Bool
    var nutrition: Bool
    var finance: Bool
    var journal: Bool

    var allowedGates: Set<AIDataShareGate> {
        var set = Set<AIDataShareGate>()
        if fitness { set.insert(.fitness) }
        if nutrition { set.insert(.nutrition) }
        if finance { set.insert(.finance) }
        if journal { set.insert(.journal) }
        return set
    }

    static func from(settings: AppSettings) -> AISharePermissions {
        AISharePermissions(
            fitness: settings.aiShareFitnessAllowed,
            nutrition: settings.aiShareNutritionAllowed,
            finance: settings.aiShareFinanceAllowed,
            journal: settings.aiShareJournalAllowed
        )
    }
}

@MainActor
final class AIChatService {
    private let context: ModelContext
    private let providers: [AIMentorMode: AIProvider]
    private let fallbackProvider: AIProvider

    init(
        context: ModelContext,
        providers: [AIMentorMode: AIProvider] = AIProviderRegistry.disconnectedProvidersByMode(),
        fallbackProvider: AIProvider = DisconnectedAIProvider()
    ) {
        self.context = context
        self.providers = providers
        self.fallbackProvider = fallbackProvider
    }

    func threads() throws -> [AIChatThread] {
        try context.fetch(
            FetchDescriptor<AIChatThread>(sortBy: [SortDescriptor(\.updatedAt, order: .reverse)])
        )
    }

    func messages(threadId: UUID) throws -> [AIChatMessage] {
        let id = threadId
        let predicate = #Predicate<AIChatMessage> { $0.threadId == id }
        return try context.fetch(
            FetchDescriptor(predicate: predicate, sortBy: [SortDescriptor(\.createdAt, order: .forward)])
        )
    }

    func createThread(mode: AIMentorMode) throws -> AIChatThread {
        let thread = AIChatThread(mode: mode)
        context.insert(thread)
        try context.save()
        return thread
    }

    /// Stores user message locally, attempts provider, stores honest system notice on failure.
    /// Never writes fabricated assistant content.
    @discardableResult
    func sendUserMessage(
        thread: AIChatThread,
        text: String,
        permissions: AISharePermissions
    ) async throws -> AIChatMessage {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw AIProviderError.invalidRequest("Пустое сообщение")
        }

        let userMessage = AIChatMessage(threadId: thread.id, role: .user, body: trimmed)
        context.insert(userMessage)
        thread.updatedAt = .now
        try context.save()

        let provider = providers[thread.mode] ?? fallbackProvider
        let request = AITextRequest(
            prompt: trimmed,
            roleHint: thread.mode.systemRoleHint,
            mentorMode: thread.mode,
            allowedShareGates: permissions.allowedGates
        )

        do {
            let response = try await provider.complete(request: request)
            // Only persist assistant text if a real connected provider returned it.
            let assistant = AIChatMessage(
                threadId: thread.id,
                role: .assistant,
                body: response.text,
                isSystemNotice: false
            )
            context.insert(assistant)
            thread.updatedAt = .now
            try context.save()
            return assistant
        } catch {
            let notice = AIChatMessage(
                threadId: thread.id,
                role: .system,
                body: "Провайдер недоступен: \(error.localizedDescription). Ответ ИИ не сгенерирован.",
                isSystemNotice: true
            )
            context.insert(notice)
            thread.updatedAt = .now
            try context.save()
            return notice
        }
    }
}
