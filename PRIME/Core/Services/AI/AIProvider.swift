import Foundation

struct AITextRequest: Sendable {
    let prompt: String
    let roleHint: String?
    let mentorMode: AIMentorMode?
    let maxTokens: Int
    /// Explicit opt-in flags snapshot — provider must not assume access.
    let allowedShareGates: Set<AIDataShareGate>

    init(
        prompt: String,
        roleHint: String? = nil,
        mentorMode: AIMentorMode? = nil,
        maxTokens: Int = 512,
        allowedShareGates: Set<AIDataShareGate> = []
    ) {
        self.prompt = prompt
        self.roleHint = roleHint
        self.mentorMode = mentorMode
        self.maxTokens = maxTokens
        self.allowedShareGates = allowedShareGates
    }
}

struct AITextResponse: Sendable {
    let text: String
    let providerName: String
    let mentorMode: AIMentorMode?
}

enum AIProviderError: Error, LocalizedError, Equatable {
    case notConnected
    case rateLimited
    case invalidRequest(String)
    case shareGateDenied(AIDataShareGate)

    var errorDescription: String? {
        switch self {
        case .notConnected:
            return "ИИ-провайдер не подключён"
        case .rateLimited:
            return "Превышен лимит запросов"
        case .invalidRequest(let message):
            return message
        case .shareGateDenied(let gate):
            return "Нет разрешения на доступ: \(gate.titleRU)"
        }
    }
}

struct AIVisionRequest: Sendable {
    let prompt: String
    let imageData: Data
    let mentorMode: AIMentorMode?
}

struct AIFunctionCallHook: Sendable {
    let name: String
    let argumentsJSON: String
}

protocol AIProvider: Sendable {
    var isConnected: Bool { get }
    var displayName: String { get }
    var supportedModes: [AIMentorMode] { get }
    /// Optional cost/rate-limit metadata for future server mediation.
    var rateLimitRemaining: Int? { get }
    func complete(request: AITextRequest) async throws -> AITextResponse
    func completeVision(request: AIVisionRequest) async throws -> AITextResponse
    func invokeFunctionHook(_ hook: AIFunctionCallHook) async throws -> AITextResponse
}

/// Honest disconnected provider for all mentor modes — never invents answers.
struct DisconnectedAIProvider: AIProvider {
    let isConnected = false
    let displayName = "Не подключён"
    let supportedModes: [AIMentorMode] = AIMentorMode.allCases
    let rateLimitRemaining: Int? = nil

    func complete(request: AITextRequest) async throws -> AITextResponse {
        if let mode = request.mentorMode,
           let gate = mode.requiredShareGate,
           !request.allowedShareGates.contains(gate) {
            throw AIProviderError.shareGateDenied(gate)
        }
        _ = request.prompt
        throw AIProviderError.notConnected
    }

    func completeVision(request: AIVisionRequest) async throws -> AITextResponse {
        _ = request
        throw AIProviderError.notConnected
    }

    func invokeFunctionHook(_ hook: AIFunctionCallHook) async throws -> AITextResponse {
        _ = hook
        throw AIProviderError.notConnected
    }
}

/// Per-mode disconnected facade — same honest failure, labeled by mentor.
struct DisconnectedMentorAIProvider: AIProvider {
    let mode: AIMentorMode
    let isConnected = false
    let rateLimitRemaining: Int? = nil

    var displayName: String { "\(mode.titleRU) · не подключён" }
    var supportedModes: [AIMentorMode] { [mode] }

    func complete(request: AITextRequest) async throws -> AITextResponse {
        let adjusted: AITextRequest
        if request.mentorMode == nil {
            adjusted = AITextRequest(
                prompt: request.prompt,
                roleHint: mode.systemRoleHint,
                mentorMode: mode,
                maxTokens: request.maxTokens,
                allowedShareGates: request.allowedShareGates
            )
        } else {
            adjusted = request
        }
        return try await DisconnectedAIProvider().complete(request: adjusted)
    }

    func completeVision(request: AIVisionRequest) async throws -> AITextResponse {
        try await DisconnectedAIProvider().completeVision(request: request)
    }

    func invokeFunctionHook(_ hook: AIFunctionCallHook) async throws -> AITextResponse {
        try await DisconnectedAIProvider().invokeFunctionHook(hook)
    }
}

enum AIProviderRegistry {
    static func disconnectedProvidersByMode() -> [AIMentorMode: AIProvider] {
        Dictionary(uniqueKeysWithValues: AIMentorMode.allCases.map { mode in
            (mode, DisconnectedMentorAIProvider(mode: mode) as AIProvider)
        })
    }
}
