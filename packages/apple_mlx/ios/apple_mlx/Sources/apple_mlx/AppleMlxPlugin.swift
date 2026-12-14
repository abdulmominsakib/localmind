import Flutter
import Foundation
import MLX
import MLXLLM
import MLXLMCommon
import Tokenizers
import UIKit

/// Flutter plugin exposing on-device MLX text generation over platform channels.
///
/// Channel contract:
/// - MethodChannel `apple_mlx/llm`: `load({modelPath})`, `unload()`, `isLoaded()`.
/// - EventChannel `apple_mlx/llm/generate`: every `listen(arguments)` starts one
///   generation. Events are `{type: chunk|reasoning, text}` and finally
///   `{type: done}` followed by end-of-stream. Errors are `generation_failed`.
///
/// Only one generation runs at a time. A new `listen` cancels the previous
/// generation and the new one waits for the old one to finish unwinding.
public final class AppleMlxPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
    private let lock = NSLock()
    private var container: ModelContainer?
    private var loadTask: Task<ModelContainer, Error>?
    private var generationTask: Task<Void, Never>?
    private var generationToken = 0
    private var cacheLimitApplied = false

    public static func register(with registrar: FlutterPluginRegistrar) {
        let instance = AppleMlxPlugin()
        let methods = FlutterMethodChannel(
            name: "apple_mlx/llm", binaryMessenger: registrar.messenger())
        registrar.addMethodCallDelegate(instance, channel: methods)
        let events = FlutterEventChannel(
            name: "apple_mlx/llm/generate", binaryMessenger: registrar.messenger())
        events.setStreamHandler(instance)
    }

    // MARK: - Method channel

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "load":
            guard let args = call.arguments as? [String: Any],
                let path = args["modelPath"] as? String, !path.isEmpty
            else {
                result(
                    FlutterError(
                        code: "load_failed", message: "modelPath is required", details: nil))
                return
            }
            load(path: path, result: result)
        case "unload":
            unload {
                result(nil)
            }
        case "isLoaded":
            lock.lock()
            let loaded = container != nil
            lock.unlock()
            result(loaded)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func load(path: String, result: @escaping FlutterResult) {
        let (pendingLoad, pendingGeneration) = detachCurrentTasksAndContainer()
        applyCacheLimitOnce()
        let url = URL(fileURLWithPath: path, isDirectory: true)
        // Runs off the main thread; the Task is not main-actor isolated.
        let task = Task.detached { () throws -> ModelContainer in
            _ = try? await pendingLoad?.value
            await pendingGeneration?.value
            Memory.clearCache()
            try Task.checkCancellation()
            return try await loadModelContainer(
                from: url, using: TransformersTokenizerLoader())
        }
        lock.lock()
        loadTask = task
        lock.unlock()
        Task.detached { [weak self] in
            do {
                let loaded = try await task.value
                guard let self else { return }
                self.lock.lock()
                let stillCurrent = self.loadTask == task
                if stillCurrent {
                    self.container = loaded
                    self.loadTask = nil
                }
                self.lock.unlock()
                if !stillCurrent {
                    Memory.clearCache()
                }
                DispatchQueue.main.async {
                    if stillCurrent {
                        result(nil)
                    } else {
                        result(
                            FlutterError(
                                code: "load_failed", message: "Load was cancelled", details: nil))
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    result(
                        FlutterError(
                            code: "load_failed", message: "\(error)", details: nil))
                }
            }
        }
    }

    /// Cancels any active load/generation, drops the container reference, and
    /// returns the cancelled tasks so callers can wait for them to release
    /// their strong references to the previous model before clearing MLX's
    /// Metal buffer cache.
    private func detachCurrentTasksAndContainer() -> (
        Task<ModelContainer, Error>?, Task<Void, Never>?
    ) {
        lock.lock()
        let pendingLoad = loadTask
        loadTask = nil
        generationToken += 1
        let pendingGeneration = generationTask
        generationTask = nil
        container = nil
        lock.unlock()
        pendingLoad?.cancel()
        pendingGeneration?.cancel()
        return (pendingLoad, pendingGeneration)
    }

    private func unload(completion: (() -> Void)? = nil) {
        let (pendingLoad, pendingGeneration) = detachCurrentTasksAndContainer()
        Task.detached {
            _ = try? await pendingLoad?.value
            await pendingGeneration?.value
            Memory.clearCache()
            if let completion {
                DispatchQueue.main.async {
                    completion()
                }
            }
        }
    }

    /// Keep the GPU buffer cache small; phones have little memory to spare.
    private func applyCacheLimitOnce() {
        lock.lock()
        defer { lock.unlock() }
        if cacheLimitApplied { return }
        cacheLimitApplied = true
        Memory.cacheLimit = 20 * 1024 * 1024
    }

    // MARK: - Event channel

    public func onListen(
        withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink
    ) -> FlutterError? {
        guard let args = arguments as? [String: Any],
            let rawMessages = args["messages"] as? [[String: Any]]
        else {
            return FlutterError(
                code: "generation_failed", message: "messages are required", details: nil)
        }

        lock.lock()
        guard let model = container else {
            lock.unlock()
            return FlutterError(
                code: "generation_failed", message: "Model is not loaded", details: nil)
        }
        generationToken += 1
        let token = generationToken
        let previous = generationTask
        previous?.cancel()

        let chat: [Chat.Message] = rawMessages.map { raw in
            let content = raw["content"] as? String ?? ""
            switch raw["role"] as? String {
            case "system": return .system(content)
            case "assistant": return .assistant(content)
            default: return .user(content)
            }
        }
        let temperature = (args["temperature"] as? NSNumber)?.floatValue ?? 0.7
        let maxTokens = (args["maxTokens"] as? NSNumber)?.intValue
        let thinking = (args["thinking"] as? Bool) ?? true

        let send: @Sendable ([String: Any]?, FlutterError?, Bool) -> Void = {
            [weak self] event, error, finished in
            DispatchQueue.main.async {
                guard let self else { return }
                self.lock.lock()
                let current = self.generationToken == token
                self.lock.unlock()
                guard current else { return }
                if let error { events(error) }
                if let event { events(event) }
                if finished { events(FlutterEndOfEventStream) }
            }
        }

        generationTask = Task.detached {
            // Let a cancelled predecessor release the model before we start.
            await previous?.value
            do {
                let input = UserInput(
                    chat: chat,
                    additionalContext: ["enable_thinking": thinking])
                let prepared = try await model.prepare(input: input)
                let parameters = GenerateParameters(
                    maxTokens: maxTokens, temperature: temperature)
                let stream = try await model.generate(input: prepared, parameters: parameters)
                for await generation in stream {
                    if Task.isCancelled { return }
                    switch generation {
                    case .chunk(let text):
                        send(["type": "chunk", "text": text], nil, false)
                    case .reasoning(let text):
                        send(["type": "reasoning", "text": text], nil, false)
                    default:
                        break
                    }
                }
                if Task.isCancelled { return }
                send(["type": "done"], nil, true)
            } catch {
                if Task.isCancelled { return }
                send(
                    nil,
                    FlutterError(
                        code: "generation_failed", message: "\(error)", details: nil),
                    true)
            }
        }
        lock.unlock()
        return nil
    }

    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        lock.lock()
        generationToken += 1
        // Keep the reference so a following listen can await the unwinding task.
        generationTask?.cancel()
        lock.unlock()
        return nil
    }
}
