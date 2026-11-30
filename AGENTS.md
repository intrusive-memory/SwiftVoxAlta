---
type: reference
---

# AGENTS.md

Documentation for AI agents working with the SwiftVoxAlta codebase.

**Current Version**: 0.15.0-dev

---

## Project Overview

SwiftVoxAlta is a **speech synthesis** library. It consumes `.vox` voice identity files and renders text to audio using Qwen3-TTS on Apple Silicon. It does **not** create, design, or clone voices.

### Voice Creation vs Voice Synthesis (Critical Distinction)

| Concern | Handled By | NOT Handled By |
|---------|-----------|----------------|
| Designing a voice from a text description | **SwiftEchada** (`echada cast`) | VoxAlta |
| Cloning a voice from reference audio | **SwiftEchada** (`echada cast`) | VoxAlta |
| Character analysis from screenplays | **SwiftEchada** | VoxAlta |
| Packaging voice identity into `.vox` files | **SwiftEchada** | VoxAlta |
| **Consuming `.vox` files for speech synthesis** | **VoxAlta** | SwiftEchada |
| **Rendering text to audio (WAV)** | **VoxAlta** | SwiftEchada |
| **Preset speaker generation (9 built-in voices)** | **VoxAlta** | SwiftEchada |

The pipeline is: `echada cast` creates a `.vox` file -> `diga --import-vox voice.vox` imports it -> `diga -v voice "text"` synthesizes speech.

### What VoxAlta Provides

- **Speech synthesis** -- text + voiceId -> WAV audio Data (24kHz, 16-bit PCM, mono)
- **`VoxAltaPlugin` for SwiftHablare 7** -- a `HablarePlugin` (id `voxalta`) registered with `PluginRegistry`
- **`.vox` file consumption** -- import `.vox` archives created by SwiftEchada, extract clone prompts
- **9 preset speakers** -- built-in CustomVoice speakers that work without any `.vox` file
- **GenerationSettings** -- tunable sampling parameters (temperature, topP, repetitionPenalty, maxTokens)
- **CLI tool (`diga`)** -- drop-in replacement for `/usr/bin/say` with neural TTS

### What VoxAlta Does NOT Provide

- **Voice creation of any kind** -- no voice design, no voice cloning, no character analysis. Use SwiftEchada (`echada cast`) for all voice creation, which produces `.vox` files for VoxAlta to consume.
- Fountain parsing (SwiftCompartido)
- Voice selection UI (app layer)
- Audio storage/persistence (Produciesta / SwiftData)
- Parallel generation (single GPU thread per generation; hardware limitation)

---

## App Group configuration (required)

This package depends on [SwiftAcervo](https://github.com/intrusive-memory/SwiftAcervo) for shared model storage. SwiftAcervo resolves its App Group ID in this order: `ACERVO_APP_GROUP_ID` env var → `com.apple.security.application-groups` entitlement (macOS only) → `fatalError`. There is **no silent fallback**.

- **Signed UI apps (macOS / iOS)**: declare `com.apple.security.application-groups` with `group.intrusive-memory.models` in your `.entitlements` file. iOS apps additionally need `ACERVO_APP_GROUP_ID=group.intrusive-memory.models` in the launch environment.
- **CLI tools, scripts, CI jobs, test runners**: export `ACERVO_APP_GROUP_ID=group.intrusive-memory.models` in the shell or job environment. The standard place is `~/.zprofile`:

    ```sh
    export ACERVO_APP_GROUP_ID=group.intrusive-memory.models
    ```

Without this, `Acervo.sharedModelsDirectory` traps with `fatalError`. See [SwiftAcervo's USAGE.md](https://github.com/intrusive-memory/SwiftAcervo/blob/main/USAGE.md) for full details.

---

## Build and Test

**CRITICAL**: Use `xcodebuild` or the Makefile. Metal shaders required by Qwen3-TTS do not compile with `swift build`.

### Makefile Targets

```bash
make build           # Development build (xcodebuild debug)
make install         # Debug build + copy binary and Metal bundle to ./bin
make release         # Release build + copy to ./bin
make test            # Run all tests (unit + integration)
make test-unit       # Fast unit tests only (~5-10 seconds, no binary required)
make test-integration # Binary integration tests (requires binary + cached voices)
make resolve         # Resolve SPM dependencies
make clean           # Clean build artifacts + DerivedData
make setup-voices    # One-time: download CustomVoice model (~3.4GB)
make help            # Show all targets
```

### Direct xcodebuild

```bash
xcodebuild build -scheme SwiftVoxAlta -destination 'platform=macOS,arch=arm64'
xcodebuild build -scheme diga -destination 'platform=macOS,arch=arm64'
xcodebuild test -scheme SwiftVoxAlta-Package -destination 'platform=macOS,arch=arm64'
```

### Platform Requirements

- **macOS 26.0+** / **iOS 26.0+** (Apple Silicon only)
- **Swift 6.2+** / **Xcode 26+**
- **NEVER** add `@available` attributes for older platforms
- CI runner: `macos-26`

---

## Queryable Codemap

A prebuilt [graphify](https://pypi.org/project/graphifyy/) knowledge graph of this
codebase lives in [`graphify-out/`](graphify-out/) (948 nodes · 1502 edges). **Prefer
querying it before grepping** for architecture or "what connects to what" questions:

```bash
graphify query "How does X flow through the system?"
graphify path "TypeA" "TypeB"      # shortest path between two nodes
graphify explain "SomeType"        # plain-language node explanation
```

Human-readable summary: [`graphify-out/GRAPH_REPORT.md`](graphify-out/GRAPH_REPORT.md).
Refresh after significant changes with `/codemap` (or `graphify . --update`).

---

## Project Structure

```
SwiftVoxAlta/
├── Sources/
│   ├── SwiftVoxAlta/                  # Library target
│   │   ├── AppleSiliconInfo.swift     # M1-M5 generation detection (21 cases)
│   │   ├── AudioConversion.swift      # MLXArray <-> WAV Data conversion
│   │   ├── GenerationContext.swift    # TTS generation envelope (phrase + metadata)
│   │   ├── GenerationSettings.swift   # Sampling parameters (temperature, topP, etc.)
│   │   ├── VoiceLock.swift            # Locked voice identity (clone prompt + metadata)
│   │   ├── VoiceLockManager.swift     # Audio generation from locked voices
│   │   ├── VoxAltaConfig.swift        # Configuration (model IDs, output format)
│   │   ├── VoxAltaError.swift         # Error types (7 cases)
│   │   ├── VoxAltaModelManager.swift  # Qwen3-TTS model lifecycle (actor)
│   │   ├── Plugin/                    # VoxAltaPlugin, VoxAltaSynthesizer, VoxAltaModelSize (Hablare 7)
│   │   ├── VoxAltaVoiceCache.swift    # Thread-safe voice + clone prompt cache (actor)
│   │   ├── VoxAltaVoiceProvider.swift # VoxAlta engine (preset + clone-prompt routing)
│   │   ├── VoxExporter.swift          # Add/update clone prompts and sample audio in .vox
│   │   └── VoxImporter.swift          # Import .vox archives, extract voice identity data
│   └── diga/                          # CLI executable target
│       ├── AudioFileWriter.swift      # WAV/AIFF/M4A file output
│       ├── AudioPlayback.swift        # Speaker playback + streaming chunked playback
│       ├── BuiltinVoices.swift        # 9 built-in CustomVoice preset speakers
│       ├── DigaCommand.swift          # CLI entry point (@main, ArgumentParser)
│       ├── DigaEngine.swift           # Synthesis orchestrator (text -> chunked WAV)
│       ├── Version.swift              # Version constant (0.15.0-dev)
│       └── VoiceStore.swift           # Persistent custom voice storage (~/.diga/voices/)
├── Tests/
│   ├── SwiftVoxAltaTests/             # 11 test files (library)
│   └── DigaTests/                     # 8 test files (CLI)
├── .github/workflows/
│   ├── tests.yml                      # CI: unit tests on PR (macos-26)
│   └── release.yml                    # CD: build tarball, upload assets, trigger Homebrew tap
├── Formula/diga.rb                    # Reference Homebrew formula
├── Makefile                           # Build targets (xcodebuild wrapper)
├── Package.swift                      # Swift 6.2, macOS 26+, iOS 26+
├── AGENTS.md                          # This file
├── CLAUDE.md                          # Claude Code-specific instructions
├── GEMINI.md                          # Gemini-specific instructions
├── CHANGELOG.md                       # Release history
└── README.md
```

---

## Dependencies

| Package | Source | Branch/Version | Purpose |
|---------|--------|---------------|---------|
| [SwiftHablare](https://github.com/intrusive-memory/SwiftHablare) | intrusive-memory | `.upToNextMajor(from: "7.1.0")` | `HablarePlugin` contract, `VoiceAsset`, registry; `SwiftHablareTesting` conformance kit in tests |
| [mlx-audio-swift](https://github.com/intrusive-memory/mlx-audio-swift) | intrusive-memory (fork) | `.upToNextMajor(from: "0.10.1")` | Qwen3-TTS inference engine (MLXAudioTTS) |
| [SwiftAcervo](https://github.com/intrusive-memory/SwiftAcervo) | intrusive-memory | `.upToNextMajor(from: "0.26.0")` | Shared model management and caching |
| [vox-format](https://github.com/intrusive-memory/vox-format) | intrusive-memory | `development` | Portable `.vox` voice identity file format |
| [swift-argument-parser](https://github.com/apple/swift-argument-parser) | apple | `>= 1.5.0` | CLI argument parsing |
| [EventSource](https://github.com/intrusive-memory/EventSource) | intrusive-memory | `xcode26-transitive-fix` | Override: fixes Xcode 26 transitive dep issue with swift-huggingface |

### mlx-audio-swift Fork

Fork from `intrusive-memory` org (not upstream). Includes:
- Voice cloning: reference audio -> clone prompt generation (Base models)
- `VoiceClonePrompt.serialize()` / `.deserialize(from:)` for clone prompt persistence
- `Qwen3TTSModel.generateWithClonePrompt()` for clone-prompt-based generation
- Preset speakers: CustomVoice model with 9 built-in speakers
- `instruct` parameter support for performance directions

### mlx-audio-swift `0.9.0` — cap lifted (2026-07-02)

`Package.swift` now pins mlx-audio-swift to `.upToNextMajor(from: "0.9.0")`. The
earlier `< 0.9.0` cap was **forward-looking speculation** that turned out wrong:
it assumed mlx-audio-swift 0.9.0 would adopt the breaking **swift-tokenizers 0.6.x**
(UniFFI/Rust-artifactbundle) tokenizer. The shipped **v0.9.0 (2026-06-16) keeps
swift-tokenizers pinned to `.upToNextMinor(from: "0.5.0")` (`>= 0.5.0, < 0.6.0`)** —
the pure-Swift tokenizer. So the toolchain risk the cap guarded against never
materialized, and SwiftVoxAlta builds + unit tests pass clean against 0.9.0.

**The real transitive-tokenizer constraint now lives with SwiftTuberia, not
mlx-audio.** SwiftTuberia `0.7.5+` moved to **swift-tokenizers 0.7.x**, which cannot
coexist with mlx-audio-swift's `0.5.x` in the same resolution graph. SPM backtracks
SwiftTuberia to **0.7.4** (still on 0.5.x) to keep the graph resolvable. Practical
effect: **while mlx-audio-swift stays on swift-tokenizers 0.5.x, SwiftVoxAlta is
effectively capped at SwiftTuberia ≤ 0.7.4.** Do not bump the SwiftTuberia floor past
0.7.4 until either mlx-audio-swift adopts tokenizers 0.7.x or the SwiftTuberia
dependency is decoupled from the mlx-audio graph.

> **Local-sibling gotcha:** a plain `make resolve`/`make build` fails here because the
> local `../SwiftTuberia` sibling is ahead (0.7.8, tokenizers 0.7.x). Resolve/build
> with `CI=true` to exercise the released-floor graph that shipping consumers actually
> get.

---

## Library API Surface

### VoxAltaPlugin (SwiftHablare 7 plugin)

VoxAlta integrates with SwiftHablare 7 as a `HablarePlugin`. The 6.x `VoiceProvider`
conformance and `VoxAltaProviderDescriptor` were removed with Hablare 7.

```swift
public final class VoxAltaPlugin: HablarePlugin, VoiceListing, @unchecked Sendable {
    public static let id = "voxalta"                 // kind .local, no credentials
    public static var models: [ModelDescriptor]      // "1.7b", "1.7b-customvoice", "0.6b", "0.6b-customvoice"
    public static var settingsSchema: SettingsSchema // per-plugin "model_size": "1.7b" (default) | "0.6b"
    public static let sharedModelManager: VoxAltaModelManager
    public static var presetVoiceIds: [String]

    public init(context: PluginContext) async throws // uses sharedModelManager; loads no model
    public init(context: PluginContext, modelManager: VoxAltaModelManager,
                generationSettings: GenerationSettings = .default) throws
    public let modelSize: VoxAltaModelSize
    public var synthesizer: (any VoiceSynthesizer)?  // VoxAltaSynthesizer
    public func status() async -> PluginStatus       // .needsModel([Base model of modelSize]) when not on disk
    public func setTelemetry(_:) async; public func setMLXTelemetry(_:) async
}
```

- **Synthesizer** (`VoxAltaSynthesizer`): capabilities `[.instruct, .onDevice]` (no `.seed`, so
  `cacheKey` is `nil`), `nativeFormats [.pcm24kMono16]` (headerless PCM; the WAV header is
  stripped), `maxConcurrentRequests 1`, `droppedInstruct` always `false`.
- **Voices**: `.asset(URL)` reads `embeddings/qwen3-tts/<size>/[<lang>/]clone-prompt.bin` through
  Hablare's `VoiceAsset` (`readiness` → `.needsPreparation(source:)` until `prepare`, which loads
  the clone prompt; `release` drops it). `.catalog(pluginId: "voxalta", voiceId:)` addresses the
  nine CustomVoice presets (always `.ready(source: nil)`).
- **Model size**: `VoxAltaModelSize` (`.large` = `"1.7b"` → `.base1_7B` / `.customVoice1_7B`,
  `.small` = `"0.6b"` → `.base0_6B` / `.customVoice0_6B`). `VoxAltaModelSize.small.configuration`
  builds the `PluginConfiguration`.
- Errors are `HablareError` (categorised). Models still download on demand through
  `VoxAltaModelManager` (SwiftAcervo) on first synthesis.

```swift
let registry = PluginRegistry.default
await registry.register(VoxAltaPlugin.self)
let plugin = try await registry.plugin(id: "voxalta", configuration: VoxAltaModelSize.small.configuration)
let audio = try await plugin.synthesizer!.synthesize(
    SpeechRequest(text: "Hello", voice: .asset(voxURL), languageCode: "en", instruct: "softly"))
```

### VoxAltaVoiceProvider (engine)

The VoxAlta-native engine the plugin drives. No longer a SwiftHablare `VoiceProvider`; kept for
direct callers (Produciesta's `LiveSwiftVoxAlta`, telemetry tests). `generateProcessedAudio` and
`makeConfigurationView` were removed with Hablare 7 (`ProcessedAudio` and SwiftUI are gone there).

```swift
public final class VoxAltaVoiceProvider: @unchecked Sendable {
    public init(
        modelManager: VoxAltaModelManager = VoxAltaModelManager(),
        baseModelRepo: Qwen3TTSModelRepo = .base1_7B,
        customVoiceModelRepo: Qwen3TTSModelRepo = .customVoice1_7B,
        generationSettings: GenerationSettings = .default
    )
    public func fetchVoices(languageCode: String) async throws -> [Voice]
    public func generateAudio(text: String, voiceId: String, languageCode: String) async throws -> Data
    public func generateAudio(text: String, voiceId: String, languageCode: String, instruct: String?) async throws -> Data
    public func generateAudio(context: GenerationContext, voiceId: String, languageCode: String) async throws -> Data
    public func isVoiceAvailable(voiceId: String) async -> Bool
    public func loadVoice(id: String, clonePromptData: Data, gender: String? = nil) async
    public func unloadVoice(id: String) async
    public func unloadAllVoices() async
}
```

#### Dual-Mode Routing

**Route 1 -- Preset speakers** (no clone prompt needed):
```swift
let audio = try await provider.generateAudio(text: "Hello", voiceId: "ryan", languageCode: "en")
```
Preset IDs: `ryan`, `aiden`, `vivian`, `serena`, `uncle_fu`, `dylan`, `eric`, `anna`, `sohee`

**Route 2 -- Clone prompts** (custom voices loaded via `loadVoice()`):
```swift
await provider.loadVoice(id: "ELENA", clonePromptData: lockData, gender: "female")
let audio = try await provider.generateAudio(text: "Hello", voiceId: "ELENA", languageCode: "en")
```

#### Preset Speaker Mapping

| User-facing name | CustomVoice speaker name | Notes |
|-----------------|------------------------|-------|
| `anna` | `ono_anna` | Only name that differs from its speaker ID |
| All others | Same as user name | `ryan` -> `"ryan"`, etc. |

### GenerationSettings

Controls sampling behavior for Qwen3-TTS audio generation.

```swift
public struct GenerationSettings: Codable, Sendable, Equatable {
    public let temperature: Float       // Default: 0.7 (0.3-0.5 stable, 0.8-1.0 expressive)
    public let topP: Float              // Default: 0.9 (nucleus sampling threshold)
    public let repetitionPenalty: Float  // Default: 1.3 (1.0 = none, 1.5+ = aggressive)
    public let maxTokens: Int           // Default: 16384 (~22 min audio at 12Hz token rate)

    // Auto-chunking (transparent, on by default)
    public let enableAutoChunking: Bool       // Default: true
    public let chunkTargetDuration: TimeInterval  // Default: 12.0 seconds
    public let chunkPauseDuration: TimeInterval   // Default: 0.25 seconds

    public static let `default` = GenerationSettings()
}
```

Passed to `VoiceLockManager.generateAudio()`, stored on `VoxAltaVoiceProvider`, and accepted by `DigaEngine.init`. Every entry point that ends in an `mlx-audio-swift` `generate(...)` / `generateWithClonePrompt(...)` call honors the same `chunkTargetDuration` knob.

#### Auto-Sentence Chunking

When `enableAutoChunking` is `true` and a phrase's estimated duration exceeds `chunkTargetDuration`, the relevant entry point splits the text at sentence boundaries (Foundation's ICU-backed `enumerateSubstrings(.bySentences)`), generates each chunk through the same Qwen3-TTS path (clone prompt for ICL, preset speaker for CustomVoice), and concatenates the results with `chunkPauseDuration` of silence between chunks. This defeats reference-anchor dilution ("TRIM ratio drift") in long ICL voice cloning generations, where the reference audio codes become a vanishing fraction of the model's context past ~10 seconds and prosody drifts away from the reference pattern.

Chunking is **transparent to callers** — same input, same output type, no API change. To opt out, pass `GenerationSettings(enableAutoChunking: false)`. Tune `chunkTargetDuration` lower (e.g. 8.0s) for stronger anchors with more pauses; the default (`12.0`s) is the sweet spot for ICL stability with minimal pause overhead. Higher values (e.g. 20s) reduce pauses further at the cost of weaker anchoring.

`chunkTargetDuration` is the single handle that controls chunk granularity at every MLX call site:

| Surface | How `chunkTargetDuration` is supplied |
|---------|----------------------------------------|
| `VoxAltaVoiceProvider.generateAudio` (CustomVoice + ICL routes) | `GenerationSettings` passed to `VoxAltaVoiceProvider.init`, default `.default` (12.0s). |
| `VoiceLockManager.generateAudio` (ICL clone path) | `settings:` argument, default `.default`. |
| `DigaEngine.synthesize` / `synthesizeFromVox` / preset-speaker path | `GenerationSettings` passed to `DigaEngine.init`, default `.default`. |
| `diga` CLI | `--chunk-target-duration <seconds>` flag (Optional `TimeInterval`); when omitted, `DigaEngine` uses `GenerationSettings.default` (12.0s). |

##### Library example

```swift
import SwiftVoxAlta

// Tighten chunks for stronger ICL prosody anchors at the cost of more pauses.
let tightSettings = GenerationSettings(chunkTargetDuration: 8.0)
let provider = VoxAltaVoiceProvider(generationSettings: tightSettings)

let audio = try await provider.generateAudio(
    text: "A long paragraph that will be split at sentence boundaries...",
    voiceId: "ryan",
    languageCode: "en"
)
```

The `GenerationSettings` initializer is memberwise with defaults, so a one-knob override leaves every other parameter at its `.default` value:

```swift
// Override only chunkTargetDuration; temperature/topP/etc. stay at .default.
let custom = GenerationSettings(chunkTargetDuration: 6.0)
```

Tests: see `Tests/SwiftVoxAltaTests/VoiceLockManagerChunkingTests.swift` (26 cases covering passthrough, packing, ICU correctness on abbreviations/decimals/version-tokens/ellipses/em-dashes, silence array, settings round-trip, and end-to-end `chunkTargetDuration` granularity control) and `Tests/DigaTests/DigaCLIIntegrationTests.swift` → `CLIChunkTargetDurationTests` (CLI flag parsing + DigaEngine plumbing). Historical context lives in `docs/complete/SENTENCE_CHUNKING_DISCUSSION.md` and `docs/complete/FIXME-sentence-chunking.md`. The cross-package contract for GLOSA-AV is documented in `glosa-av/REQUIREMENTS.md` §4.8.

### GenerationContext

Envelope carrying a phrase and optional metadata through the TTS pipeline.

```swift
public struct GenerationContext: Codable, Sendable {
    public let phrase: String
    public let metadata: [String: AnyCodableValue]  // Keys normalized to snake_case

    public init(phrase: String, metadata: [String: AnyCodableValue] = [:])
    public init(phrase: String, instruct: String?, metadata: [String: AnyCodableValue] = [:])

    public var instruct: String?       // Extracted from metadata["instruct"]
    public var serializedSize: Int     // JSON byte count for logging
}
```

### VoiceLock

Locked voice identity for consistent TTS rendering. Created by extracting a clone prompt from audio provided by SwiftEchada (via `.vox` files).

```swift
public struct VoiceLock: Codable, Sendable {
    public let characterName: String
    public let clonePromptData: Data       // Serialized speaker embedding
    public let designInstruction: String
    public let lockedAt: Date
}
```

### VoiceLockManager

Enum namespace for clone prompt extraction and audio generation. **This is NOT voice creation** -- `createLock` extracts a clone prompt from audio that already exists (e.g., sample audio embedded in a `.vox` file by SwiftEchada). Voice creation happens upstream in SwiftEchada.

```swift
public enum VoiceLockManager: Sendable {
    // Extract a clone prompt from existing audio (NOT voice creation)
    // Used when switching models or re-extracting from .vox sample audio
    public static func createLock(
        characterName: String,
        candidateAudio: Data,         // WAV audio from .vox file or SwiftEchada output
        designInstruction: String,
        modelManager: VoxAltaModelManager,
        sampleSentence: String? = nil,
        modelRepo: Qwen3TTSModelRepo = .base1_7B
    ) async throws -> VoiceLock

    // Generate audio from GenerationContext envelope
    public static func generateAudio(
        context: GenerationContext,
        voiceLock: VoiceLock,
        language: String = "en",
        modelManager: VoxAltaModelManager,
        modelRepo: Qwen3TTSModelRepo = .base1_7B,
        cache: VoxAltaVoiceCache? = nil,
        settings: GenerationSettings = .default
    ) async throws -> Data

    // Generate audio from plain text
    public static func generateAudio(
        text: String,
        voiceLock: VoiceLock,
        language: String = "en",
        instruct: String? = nil,
        modelManager: VoxAltaModelManager,
        modelRepo: Qwen3TTSModelRepo = .base1_7B,
        cache: VoxAltaVoiceCache? = nil,
        settings: GenerationSettings = .default
    ) async throws -> Data
}
```

**Performance:**
- First generation: ~20-40s per line (includes clone prompt deserialization)
- Subsequent generations: ~10-20s per line (2x speedup via clone prompt caching in VoxAltaVoiceCache)

### VoxAltaVoiceCache

Actor-based thread-safe cache with two layers:

```swift
public actor VoxAltaVoiceCache {
    // Layer 1: Raw clone prompt data (serialized bytes)
    public struct CachedVoice: Sendable {
        public let clonePromptData: Data
        public let gender: String?
    }

    public func store(id: String, data: Data, gender: String?)
    public func remove(id: String)
    public func removeAll()                    // Clears both voice AND clone prompt caches
    public func get(id: String) -> CachedVoice?
    public func allVoiceIds() -> [String]
    public func allVoices() -> [(id: String, voice: CachedVoice)]
    public var count: Int

    // Layer 2: Deserialized clone prompts (avoids repeated deserialization)
    public func getClonePrompt(id: String) -> VoiceClonePrompt?
    public func storeClonePrompt(id: String, clonePrompt: VoiceClonePrompt)
}
```

### VoxAltaModelManager

Actor managing Qwen3-TTS model lifecycle.

```swift
public actor VoxAltaModelManager {
    public init(allowsDownload: Bool = true)  // false: no download, no network on any load
    public nonisolated let allowsDownload: Bool
    public var isModelLoaded: Bool
    public var currentModelRepo: String?
    public var totalPhysicalMemory: UInt64
    public var availableMemory: UInt64

    public func loadModel(repo: String) async throws -> any SpeechGenerationModel
    public func loadModel(_ modelRepo: Qwen3TTSModelRepo) async throws -> any SpeechGenerationModel
    public func unloadModel()
    public nonisolated func isModelInAcervo(_ modelId: String) -> Bool  // traps without an App Group
    public static func isModelOnDisk(_ repo: Qwen3TTSModelRepo, in modelsDirectory: URL) -> Bool  // never traps, no network
    public func checkMemory(forModelSizeBytes: Int) -> Bool   // Warning only, non-blocking
    public func validateMemory(forModelSizeBytes: Int) throws // Hard gate
}
```

With `allowsDownload: false`, every load runs inside `Acervo.withOfflineMode`. A model that
isn't fully on disk in `Acervo.resolvedSharedModelsDirectory` (or no models directory at all)
throws `VoxAltaError.modelNotAvailable` naming the model, with no network request; a model
that is on disk loads from its files and local manifest. The scope is a task-local, so it
reaches mlx-audio-swift's own `ensureComponentReady` call (there is no `Task.detached` on the
load path). Tests: `Tests/SwiftVoxAltaTests/NoDownloadLoadTests.swift` (CI runs this suite; it
touches no MLX).

### Qwen3TTSModelRepo

```swift
public enum Qwen3TTSModelRepo: String, CaseIterable, Sendable {
    case voiceDesign1_7B  // mlx-community/Qwen3-TTS-12Hz-1.7B-VoiceDesign-bf16  (~4.2GB, used by SwiftEchada)
    case base1_7B         // mlx-community/Qwen3-TTS-12Hz-1.7B-Base-bf16         (~4.3GB)
    case base0_6B         // mlx-community/Qwen3-TTS-12Hz-0.6B-Base-bf16         (~2.4GB)
    case customVoice1_7B  // mlx-community/Qwen3-TTS-12Hz-1.7B-CustomVoice-bf16  (~4.3GB)
    case customVoice0_6B  // mlx-community/Qwen3-TTS-12Hz-0.6B-CustomVoice-bf16  (~2.4GB)
    case base1_7B_8bit    // mlx-community/Qwen3-TTS-12Hz-1.7B-Base-8bit         (~1.7GB)
    case base1_7B_4bit    // mlx-community/Qwen3-TTS-12Hz-1.7B-Base-4bit         (~850MB, NOT recommended)

    public var slug: String              // "0.6b" or "1.7b"
    public var displayName: String
    public static let supportedSlugs: Set<String> = ["0.6b", "1.7b"]
    public init?(slug: String)           // Resolves to default Base model for that size
}
```

### VoxImporter / VoxExporter

```swift
// Import
public struct VoxImportResult: Sendable {
    public let name: String
    public let description: String
    public let method: String?               // "designed", "synthesized", "cloned", "preset", "hybrid"
    public let clonePromptData: Data?        // Model-aware lookup
    public let sampleAudioData: Data?
    public let referenceAudio: [String: Data]
    public let createdAt: Date
    public let manifest: VoxManifest
    public let supportedModels: [String]     // e.g. ["1.7b", "0.6b"]
}

public enum VoxImporter: Sendable {
    public static func importVox(from url: URL, modelQuery: String = "1.7b") throws -> VoxImportResult
}

// Export
public enum VoxExporter: Sendable {
    public static func addClonePrompt(to vox: VoxFile, data: Data, modelRepo: Qwen3TTSModelRepo = .base1_7B) throws
    public static func addSampleAudio(to vox: VoxFile, data: Data, modelRepo: Qwen3TTSModelRepo = .base1_7B) throws
    public static func updateClonePrompt(in voxURL: URL, clonePromptData: Data, modelRepo: Qwen3TTSModelRepo = .base1_7B) throws
    public static func updateSampleAudio(in voxURL: URL, sampleAudioData: Data, modelRepo: Qwen3TTSModelRepo = .base1_7B) throws
    public static func modelSizeSlug(for repo: Qwen3TTSModelRepo) -> String
}
```

### AudioConversion

```swift
public enum AudioConversion: Sendable {
    public static func mlxArrayToWAVData(_ audio: MLXArray, sampleRate: Int = 24000) throws -> Data
    public static func wavDataToMLXArray(_ data: Data) throws -> MLXArray
}
```

### VoxAltaError

```swift
public enum VoxAltaError: Error, LocalizedError, Sendable {
    case cloningFailed(String)
    case modelNotAvailable(String)
    case voiceNotLoaded(String)
    case insufficientMemory(available: Int, required: Int)
    case audioExportFailed(String)
    case voxExportFailed(String)
    case voxImportFailed(String)
}
```

### AppleSiliconGeneration

21 cases: m1, m1Pro, m1Max, m1Ultra, m2, m2Pro, m2Max, m2Ultra, m3, m3Pro, m3Max, m3Ultra, m4, m4Pro, m4Max, m4Ultra, m5, m5Pro, m5Max, m5Ultra, unknown.

```swift
public enum AppleSiliconGeneration: String, Sendable, CaseIterable {
    public var hasNeuralAccelerators: Bool   // true for M5 variants only
    public static var current: AppleSiliconGeneration  // Cached, detected via sysctlbyname
}
```

---

## Telemetry

SwiftVoxAlta provides a pluggable telemetry pipeline so that consumers (Produciesta and others) can observe model load/unload events and voice-cache growth in production without coupling to internal implementation details. The public contract consists of five types: `VoxAltaTelemetryEvent` (six-case enum covering model and cache lifecycle), `VoxAltaTelemetryReporter` (async `Sendable` protocol consumers implement), `VoiceCacheTelemetry` and `MLXRetentionReport` (value snapshots carried by events), and `getCurrentProcessMemory()` (process RSS in MB for delta measurements). Attach a reporter via `await provider.setTelemetry(reporter)` and detach with `nil`; a nil reporter is always a no-op. An empirical 3-cycle preflight probe (`Tests/SwiftVoxAltaTests/Preflight/PreflightLeakProbeTests.swift`) established a **NO LEAK** verdict for `unloadModel()` — marginal residual of ~12 MB per cycle (well below the 50 MB threshold), confirming the ~340 MB first-cycle residual is one-time MLX/Metal framework overhead, not a progressive leak. See [`docs/telemetry.md`](docs/telemetry.md) for the full API reference, Produciesta integration example, preflight probe results, and known limitations.

---

## CLI Tool (`diga`)

Drop-in replacement for `/usr/bin/say` with neural TTS.

### Usage

```bash
diga "Hello, world!"                    # Play through speakers
diga -f input.txt                       # Read from file
echo "Hello" | diga                     # Read from stdin
diga -o output.wav "Hello"              # Write WAV file
diga -o output.m4a "Hello"              # Write AAC file
diga -o output.aiff "Hello"             # Write AIFF file
diga -v elena "Hello"                   # Use specific voice
diga -v voice.vox "Hello"              # Synthesize directly from .vox file
diga --instruct "whisper" "Hello"       # Performance direction
diga --voices                           # List all voices
diga -v ?                               # List all voices (shorthand)
diga --import-vox voice.vox             # Import voice from .vox file
diga --model 0.6b "Hello"              # Override model (smaller, faster)
diga --model 1.7b "Hello"              # Override model (larger, better quality)
diga --chunk-target-duration 8 "Long paragraph..."   # Tighter chunks (stronger ICL anchor)
```

### CLI Flags

| Flag | Short | Purpose |
|------|-------|---------|
| `--voices` | | List all available voices |
| `--voice <name>` | `-v` | Select voice (name or .vox file path) |
| `--import-vox <file>` | | Import voice from a `.vox` file |
| `--output <path>` | `-o` | Write to file (WAV/AIFF/M4A) |
| `--file <path>` | `-f` | Read input from file (`-` for stdin) |
| `--file-format <fmt>` | | Override output format (wav, aiff, m4a) |
| `--instruct <text>` | | Performance direction (e.g., "speak softly") |
| `--model <id>` | | Override model (0.6b, 1.7b, or HuggingFace repo) |
| `--chunk-target-duration <seconds>` | | Target maximum duration (seconds) per TTS chunk. Must be > 0. Defaults to `GenerationSettings.default.chunkTargetDuration` (12.0s) when omitted. To pass a value beginning with `-`, use the `=` form: `--chunk-target-duration=-5`. |
| `--version` | | Show version |
| `--help` | `-h` | Show help |

### Parenthetical-to-Instruct Mapping

Screenplay parentheticals map directly to `instruct` values. Strip enclosing parentheses, pass inner text verbatim:
- `(softly)` -> `"softly"`
- `(angry)` -> `"angry"`
- `(with a French accent)` -> `"with a French accent"`
- `(hushed, conspiratorial)` -> `"hushed, conspiratorial"`

The `instruct` parameter is per-phrase and conditions audio generation suggestively.

### CLI Internal Types (diga target, not public API)

| Type | Purpose |
|------|---------|
| `DigaEngine` (actor) | Orchestrates model loading, voice resolution, chunked synthesis |
| `VoiceStore` (struct) | JSON-based voice registry at `~/.diga/voices/index.json` |
| `StoredVoice` (struct) | Voice entry: name, type, designDescription, clonePromptPath, createdAt |
| `VoiceType` (enum) | `.builtin`, `.designed`, `.cloned`, `.preset` |
| `BuiltinVoices` (enum) | 9 preset speaker definitions |
| `WAVConcatenator` (enum) | Concatenate multiple WAV segments into single output |
| `AudioPlayback` (class) | AVAudioEngine-based speaker output + streaming chunked playback |
| `AudioFileWriter` (enum) | Write WAV/AIFF/M4A files (AIFF via AudioFile API, M4A via ExtAudioFile) |
| `AudioFormat` (enum) | `.wav`, `.aiff`, `.m4a` with extension inference |
| `DigaEngineError` (enum) | `.voiceNotFound`, `.voiceDesignFailed`, `.synthesisFailed`, `.wavConcatenationFailed`, `.modelNotAvailable` |

---

## Clone Prompt Resolution (DigaEngine)

When synthesizing with an existing voice (`diga "Hello" -v alice`), `DigaEngine.loadOrCreateClonePrompt()` checks five sources in order. **VoxAlta never creates a voice from scratch** -- it only resolves clone prompts that were originally created by SwiftEchada and packaged in `.vox` files.

```
1. Memory cache: cachedClonePrompts["alice:1.7b"]       -> HIT? use it
2. Disk cache: ~/.diga/voices/alice-1.7b.cloneprompt     -> HIT? use it, cache in memory
3. Legacy disk: ~/.diga/voices/alice.cloneprompt          -> HIT? use it (1.7b only), migrate
4. .vox re-extraction: alice.vox -> sample audio or ref audio -> re-extract clone prompt for current model
   (This is re-extraction for a different model size, not voice creation)
5. Error: "No clone prompt found. Use `echada cast` to create one, then --import-vox."
```

Steps 2-4 also update the `.vox` file with the clone prompt if present on disk.

---

## Synthesis Flow

VoxAlta consumes `.vox` files produced by SwiftEchada and renders speech:

```
.vox file (from echada cast) -> VoxImporter -> clone prompt Data
Text -> TextChunker.chunk() -> ["sentence 1", "sentence 2", ...]

For each chunk:
  VoiceLockManager.generateAudio()
    -> check VoxAltaVoiceCache for deserialized clone prompt (Layer 2)
    -> cache MISS: VoiceClonePrompt.deserialize() -> store in cache
    -> Qwen3TTSModel.generateWithClonePrompt(text, prompt, instruct, settings)
    -> MLXArray -> AudioConversion.mlxArrayToWAVData() -> WAV segment
    -> Stream.defaultStream(.gpu).synchronize() + Memory.clearCache()

WAVConcatenator.concatenate(segments) -> final WAV

Output:
  -o file.wav  -> AudioFileWriter (wav/aiff/m4a)
  (default)    -> AudioPlayback (speakers)
```

---

## VoxFormat (.vox) Integration

### Embedding Paths

| Path | Purpose |
|------|---------|
| `embeddings/qwen3-tts/{size}/clone-prompt.bin` | Model-specific clone prompt (e.g., `1.7b/`, `0.6b/`) |
| `embeddings/qwen3-tts/{size}/sample-audio.wav` | Model-specific engine-generated voice sample |
| `reference/` | Optional reference audio files |
| `manifest.json` | Voice metadata (name, description, provenance) |

### CLI Usage

```bash
diga --import-vox voice.vox            # Import to ~/.diga/voices/
diga -v voice.vox "Hello, world!"      # Synthesize directly (no import needed)
```

---

## Disk Layout

```
~/.diga/voices/
├── index.json                    # Voice registry (JSON array of StoredVoice)
├── alice-1.7b.cloneprompt        # Model-specific serialized speaker embedding (~5-10KB)
├── alice.cloneprompt             # Legacy (treated as 1.7b only)
└── alice.vox                     # Portable container (ZIP)
    ├── manifest.json
    ├── reference/                # (optional reference audio)
    └── embeddings/qwen3-tts/
        ├── 1.7b/clone-prompt.bin
        ├── 0.6b/clone-prompt.bin # (optional second model)
        └── 1.7b/sample-audio.wav # Engine-generated voice sample

~/Library/SharedModels/           # Model weights (shared via SwiftAcervo)
├── mlx-community_Qwen3-TTS-12Hz-1.7B-Base-bf16/         (~4.3GB)
├── mlx-community_Qwen3-TTS-12Hz-0.6B-Base-bf16/         (~2.4GB)
└── mlx-community_Qwen3-TTS-12Hz-1.7B-CustomVoice-bf16/  (~4.3GB, preset speakers)
```

### App Group / ACERVO_APP_GROUP_ID (REQUIRED for all integrators)

The `~/Library/SharedModels/` path above is the App Group container `group.intrusive-memory.models`. SwiftAcervo resolves its App Group ID in this order: `ACERVO_APP_GROUP_ID` env var → `com.apple.security.application-groups` entitlement (macOS only) → `fatalError`. **There is no silent fallback.** If neither source is configured, `Acervo.sharedModelsDirectory` calls `fatalError` and the process traps immediately.

#### Signed UI apps (macOS / iOS)

Every app target that links SwiftVoxAlta (or any SwiftAcervo consumer) must enable the App Group capability:

1. Target → **Signing & Capabilities** → **+ Capability** → **App Groups**.
2. Check or add `group.intrusive-memory.models`.
3. Rebuild.

iOS apps additionally need `ACERVO_APP_GROUP_ID=group.intrusive-memory.models` in the launch environment (the entitlement alone is not sufficient on iOS).

Verify at runtime by printing `Acervo.sharedModelsDirectory`. A correctly entitled app shows a path under `~/Library/Group Containers/group.intrusive-memory.models/...`.

#### CLI tools, scripts, CI jobs, test runners

Unsigned binaries (including the `diga` CLI in this repo), scripts, CI jobs, and Swift test runners cannot join an App Group via entitlement. These processes must export `ACERVO_APP_GROUP_ID` instead:

```sh
export ACERVO_APP_GROUP_ID=group.intrusive-memory.models
```

The standard place for developer machines is `~/.zprofile`. For CI, set it as a job-level environment variable. Without this export, `diga` and any test that exercises a SwiftAcervo path will trap with `fatalError` at the point `Acervo.sharedModelsDirectory` is first accessed.

See [SwiftAcervo USAGE.md](https://github.com/intrusive-memory/SwiftAcervo/blob/main/USAGE.md) for the full integration checklist.

---

## Design Patterns

- **Hablare plugin** -- `VoxAltaPlugin` implements SwiftHablare 7's `HablarePlugin` contract
- **Actor isolation** -- `VoxAltaModelManager` and `VoxAltaVoiceCache` are actors for thread safety; `DigaEngine` is also an actor
- **Two-layer clone prompt cache** -- Layer 1: raw `Data` in `VoxAltaVoiceCache.voices`; Layer 2: deserialized `VoiceClonePrompt` in `clonePromptCache`
- **Lazy model loading** -- Models loaded on-demand, cached, auto-unloaded on model switch
- **Memory-aware loading** -- Warns on low memory (non-blocking); macOS manages swap
- **GPU state cleanup** -- `Stream.defaultStream(.gpu).synchronize()` + `Memory.clearCache()` after every generation to prevent stale Metal buffers
- **Container-first .vox API** -- `VoxFile(contentsOf:)` + `add()` + `write(to:)` for all .vox operations
- **Strict concurrency** -- Swift 6 language mode with `StrictConcurrency` enabled

---

## Testing

### Test Structure

- **SwiftVoxAltaTests/** (13 files): VoiceProvider, model manager, voice cache, error paths, audio conversion, voice lock, VoxImporter/VoxExporter, generation context, generation settings, consistency, Apple Silicon info, type tests
- **DigaTests/** (11 files): CLI integration, audio file writer, audio playback, engine, model manager, voice store, version, release, vox integration, dual model
- **~328 tests** across 24 test files using Swift Testing `@Test` macro

### Running Tests

```bash
make test-unit            # Fast: all unit tests (~5-10 seconds)
make test-integration     # Slow: requires binary + cached voices
make test                 # Both
```

### CI Behavior

On CI (`GITHUB_ACTIONS` set):
- `SwiftVoxAltaTests` are **skipped** (Metal compiler on GitHub runners doesn't support MLX features)
- Only `DigaTests` run, excluding `DigaBinaryIntegrationTests` and `DigaDualModelIntegrationTests`
- Integration tests commented out entirely in `.github/workflows/tests.yml`

---

## Development Workflow

- **Branch**: `development` -> PR -> `main`
- **Never commit directly to `main`**
- **CI Required**: Unit tests must pass before merge

## Release Process

1. Bump version in `Sources/diga/Version.swift` and `VoxAltaVoiceProvider.swift`
2. Tag on `main` (e.g., `v0.9.5`)
3. GitHub Release triggers `.github/workflows/release.yml`
4. Release workflow: `make release` -> tarball (`diga-{version}-arm64-macos.tar.gz`) -> upload assets
5. Homebrew tap (`intrusive-memory/homebrew-tap`) reconciles formulas against latest releases on a 6-hour cron (`reconcile-formulas.yml`) — no dispatch from this repo

---

## Recent Changes

### Unreleased

- **feat**: `VoxAltaModelManager(allowsDownload: false)` loads a Qwen3-TTS model with no download and no network: each load runs inside `Acervo.withOfflineMode`, and a model that isn't on disk throws `VoxAltaError.modelNotAvailable` naming it. The default (`true`) is unchanged.
- **feat**: `VoxAltaModelManager.isModelOnDisk(_:in:)`, a non-trapping, network-free on-disk check built on `Acervo.isComponentReady(_:in:)`. `isModelInAcervo` now documents that it traps without an App Group.
- **chore**: Floors raised: SwiftAcervo `0.25.0` -> `0.26.0` (offline scope, local-manifest hydration); mlx-audio-swift `0.10.0` -> `0.10.1` (0.10.0 doesn't build against mlx-swift-lm 3.33.0).
- **ci**: `make test-unit` on CI also runs `SwiftVoxAltaTests/NoDownloadLoadTests` (no MLX).

### v0.15.0

- **breaking**: VoxAlta is now a SwiftHablare 7 plugin (`VoxAltaPlugin` / `VoxAltaSynthesizer`, `model_size` setting). `VoiceProvider` conformance on `VoxAltaVoiceProvider`, `VoxAltaProviderDescriptor`, `generateProcessedAudio` and `makeConfigurationView` removed. Requires SwiftHablare 7.x (`from: "7.1.0"`).
- **test**: 4 model-loading tests skip-gated on `ACERVO_CDN_BASE_URL` + model on disk.

### v0.14.2

- **feat**: New `VoxAltaMemoryPolicy` (`Sources/SwiftVoxAlta/VoxAltaMemoryPolicy.swift`) exposing an MLX allocator policy for TTS hosts.
- **chore**: Dependency floors refreshed — SwiftTuberia `0.8.0`, swift-argument-parser `1.8.2`; SwiftAcervo `0.25.0`, mlx-audio-swift `0.10.0`, SwiftHablare `6.2.0`, vox-format `0.4.1` confirmed latest.
- **test**: Drop the stale Homebrew-dispatch assertion left behind when the dead dispatch step was removed from `release.yml`.

### v0.14.1

- **chore**: Refresh `intrusive-memory/*` dependency pins to their latest published releases — SwiftHablare `6.2.0`, SwiftAcervo `0.23.0`, vox-format `0.4.1`.
- **fix**: Hold SwiftTuberia at `.upToNextMajor(from: "0.7.4")`. SwiftTuberia `0.7.5+` moved to `swift-tokenizers 0.7.x`, which is incompatible with `mlx-audio-swift 0.9.0` (pins `swift-tokenizers 0.5.x`); `0.7.4` is the last version that co-resolves. Package.swift documents the constraint inline.
- **docs**: Move `REQUIREMENTS-glosa-integration.md` under `docs/`.

### v0.14.0

- **feat**: New `TTSLanguage` enum (`Sources/SwiftVoxAlta/TTSLanguage.swift`) whose cases mirror the model's on-device `codec_language_id` keys exactly. Resolves from BCP-47 tags, `Locale`, and loose aliases, and exposes `modelName` (the key the model conditions on) plus `logConsumption(stage:detail:)` tracing.
- **feat**: Thread a model-aligned language through the synthesis pipeline. `VoiceLockManager.createLock` and both `generateAudio` overloads now take `language: TTSLanguage` instead of a stringly-typed `language: String`, forwarding `language.modelName` to the speaker encoder so the tokenizer conditions on a key the model actually recognizes (fixes silent fall-through to un-conditioned generation).
- **fix**: `DigaEngine` synthesis paths pass `.english` / `TTSLanguage.english.modelName` explicitly rather than the bare `"en"` literal.
- **breaking**: `VoiceLockManager.generateAudio(...)` no longer defaults `language`; callers must pass an explicit `TTSLanguage`. `createLock`'s `language:` parameter changed type from `String` to `TTSLanguage` (defaults to `.english`).

### v0.13.1

- **feat**: `diga --import-vox` now honors `--model` and imports clone prompts for **both** model sizes by default. With no `--model`, every supported size the `.vox` carries (`0.6b` and `1.7b`) is persisted as `<name>-<slug>.cloneprompt`, so the voice works regardless of which model later synthesizes it. `--model 0.6b`/`1.7b` narrows to that single size — fixing the prior behavior that always wrote only the `1.7b` prompt.
- **feat**: `-l/--language` composes per-size at import time — each size's clone prompt is selected for the requested BCP-47 tag via vox-format's language-aware matchers. The legacy unsuffixed cache continues to mirror the `1.7b` data only (the engine treats it as 1.7B-only).

### v0.13.0

- **feat**: Optional per-language voices. `VoiceLockManager.createLock` gains a `language:` parameter (BCP 47, defaults to `"en"`) that is forwarded to the speaker encoder — the load-bearing fix for non-English (e.g. Spanish) clone-prompt pronunciation.
- **feat**: `VoxExporter` write paths (`clonePromptPath`/`sampleAudioPath`, `addClonePrompt`/`addSampleAudio`, and the `update*` wrappers) accept an optional `language:`; non-nil inserts a `<lang>` path segment, sets `metadata["language"]`, and keeps embedding keys language-distinct. `nil`/`"default"` is byte-for-byte the prior behavior.
- **feat**: `VoxImporter.importVox(from:modelQuery:language:)` overload delegates language selection and fallback to vox-format's matchers; the legacy 2-arg form is preserved as a forwarder. Exposes `availableLanguages` via vox-format's discovery helper.
- **chore**: Bump vox-format pin `0.3.1` -> `0.4.0` (per-language `EmbeddingEntry.language` + language-aware matchers).

### Unreleased

- **chore**: Bump SwiftAcervo pin `0.14.0` -> `0.16.0`
- **refactor**: Remove `VoxAltaModelManager.migrateIfNeeded()` and its call site; `Acervo.migrateFromLegacyPaths()` is no longer part of the SwiftAcervo 0.16.x public surface. App Group resolution handles fresh installs directly.
- **docs**: Drop stale "SwiftAcervo v0.10.0" version string from README and AGENTS

### v0.10.1

- **docs**: Rewrite `ARCHITECTURE.md` and trim `ACERVO_AUDIT.md` to reflect current architecture and Acervo v2 reality
- **docs**: Audit hygiene cleanup; move Character Studio out of VoxAlta scope (lives in SwiftEchada)
- **chore**: Bump library version to 0.10.1

### v0.10.0

- **chore**: Adopt sibling dependency pattern for intrusive-memory/* deps; bump intrusive-memory dependency versions
- **test**: Add Diga binary integration suite (`DigaBinaryIntegrationTests`); delegate model paths to SwiftAcervo
- **ci**: Exclude `DigaBinaryIntegrationTests` from `test-unit` (binary/model not provisioned on CI runners)
- **docs**: Stop hardcoding model cache paths in active docs; defer to `Acervo.sharedModelsDirectory`

### v0.9.9

- **feat**: Adopt SwiftAcervo v2 `withComponentAccess` for validated model loading
- **refactor**: Manifest-first `ComponentDescriptor` model registration
- **ci**: Standardized R2 CDN upload workflow for all 7 Qwen3-TTS models
- **test**: Replace download-workflow tests with focused registration tests; CDN availability is SwiftAcervo's concern
- **fix**: Restore mlx-audio-swift to git URL dependency so CI resolves cleanly

### v0.9.7

- **fix**: Replace tokenizer.json with vocab.json in required files list
- Qwen3-TTS models use BPE tokenizer format (vocab.json + merges.txt), not tokenizer.json
- Fixes fileNotInManifest errors on every voice generation attempt

### v0.9.6

- Bump SwiftTuberia dependency to 0.2.6

### v0.9.5

- Bumped SwiftTuberia dependency to 0.2.7

### v0.9.4

- Bumped SwiftTuberia minimum dependency from 0.2.0 to 0.2.6
- SwiftTuberia 0.2.6 fixes the compiled silu op in the SDXL VAE decoder (replaces `MLXNN.silu()` with `h * MLX.sigmoid(h)`)

---

## Documentation Index

| Document | Purpose |
|----------|---------|
| [AGENTS.md](AGENTS.md) | This file -- complete project documentation |
| [CLAUDE.md](CLAUDE.md) | Claude Code-specific build instructions |
| [GEMINI.md](GEMINI.md) | Gemini-specific instructions |
| [CHANGELOG.md](CHANGELOG.md) | Release history |
| [docs/OVERVIEW.md](docs/OVERVIEW.md) | High-level project overview |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Architecture and design decisions |
| [docs/API-SURFACE.md](docs/API-SURFACE.md) | API surface reference |
| [docs/AVAILABLE_VOICES.md](docs/AVAILABLE_VOICES.md) | Built-in voices with descriptions |
| [docs/BUILDING.md](docs/BUILDING.md) | Build from source, test suites |
| [docs/CLI.md](docs/CLI.md) | CLI usage and voice management |
| [docs/OPEN-QUESTIONS.md](docs/OPEN-QUESTIONS.md) | Open design questions |
| [docs/PRODUCIESTA_INTEGRATION.md](docs/PRODUCIESTA_INTEGRATION.md) | Integration with Produciesta app |
