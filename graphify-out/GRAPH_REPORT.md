# Graph Report - .  (2026-11-29)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1206 nodes · 2000 edges · 77 communities (54 shown, 23 thin omitted)
- Extraction: 94% EXTRACTED · 6% INFERRED · 0% AMBIGUOUS · INFERRED: 117 edges (avg confidence: 0.77)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `54cf296c`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- [[_COMMUNITY_Audio File Writer|Audio File Writer]]
- [[_COMMUNITY_Audio Format Conversion|Audio Format Conversion]]
- [[_COMMUNITY_Telemetry & Contract Tests|Telemetry & Contract Tests]]
- [[_COMMUNITY_Vox File Export|Vox File Export]]
- [[_COMMUNITY_Codable Generation Context|Codable Generation Context]]
- [[_COMMUNITY_Audio Writer Tests|Audio Writer Tests]]
- [[_COMMUNITY_Diga Synthesis Engine|Diga Synthesis Engine]]
- [[_COMMUNITY_CLI Flag Parsing Tests|CLI Flag Parsing Tests]]
- [[_COMMUNITY_Diga Engine Tests|Diga Engine Tests]]
- [[_COMMUNITY_Voice Lock Chunking Tests|Voice Lock Chunking Tests]]
- [[_COMMUNITY_Diga CLI Command|Diga CLI Command]]
- [[_COMMUNITY_Audio Playback Tests|Audio Playback Tests]]
- [[_COMMUNITY_Apple Silicon Detection|Apple Silicon Detection]]
- [[_COMMUNITY_Voice Store Tests|Voice Store Tests]]
- [[_COMMUNITY_Vox Importer Tests|Vox Importer Tests]]
- [[_COMMUNITY_Agent Documentation|Agent Documentation]]
- [[_COMMUNITY_Generation Context Tests|Generation Context Tests]]
- [[_COMMUNITY_Model Manager Types|Model Manager Types]]
- [[_COMMUNITY_Acervo Test Environment Trait|Acervo Test Environment Trait]]
- [[_COMMUNITY_Voice Store|Voice Store]]
- [[_COMMUNITY_Release & Homebrew Tests|Release & Homebrew Tests]]
- [[_COMMUNITY_Voice Provider Audio Generation|Voice Provider Audio Generation]]
- [[_COMMUNITY_Voice Cache|Voice Cache]]
- [[_COMMUNITY_Vox Voice Provider|Vox Voice Provider]]
- [[_COMMUNITY_Voice Cache Tests|Voice Cache Tests]]
- [[_COMMUNITY_Audio Playback Buffers|Audio Playback Buffers]]
- [[_COMMUNITY_Voice Provider Tests|Voice Provider Tests]]
- [[_COMMUNITY_Telemetry Types|Telemetry Types]]
- [[_COMMUNITY_Round-Trip Consistency Tests|Round-Trip Consistency Tests]]
- [[_COMMUNITY_Async Chunk Playback|Async Chunk Playback]]
- [[_COMMUNITY_VoxAlta Error Types|VoxAlta Error Types]]
- [[_COMMUNITY_VoxAlta Error Tests|VoxAlta Error Tests]]
- [[_COMMUNITY_Vox Importer|Vox Importer]]
- [[_COMMUNITY_Error Path Tests|Error Path Tests]]
- [[_COMMUNITY_Diga Vox Integration Tests|Diga Vox Integration Tests]]
- [[_COMMUNITY_Telemetry Events|Telemetry Events]]
- [[_COMMUNITY_Voice Configuration View|Voice Configuration View]]
- [[_COMMUNITY_ComponentDescriptor Audit Docs|ComponentDescriptor Audit Docs]]
- [[_COMMUNITY_Audio Playback & Telemetry|Audio Playback & Telemetry]]
- [[_COMMUNITY_Generation Settings|Generation Settings]]
- [[_COMMUNITY_Process Memory Utility|Process Memory Utility]]
- [[_COMMUNITY_Model Memory Estimation Tests|Model Memory Estimation Tests]]
- [[_COMMUNITY_Builtin Voices|Builtin Voices]]
- [[_COMMUNITY_Diga Version Tests|Diga Version Tests]]
- [[_COMMUNITY_ComponentDescriptor Registration Tests|ComponentDescriptor Registration Tests]]
- [[_COMMUNITY_Voice Lock Codable Tests|Voice Lock Codable Tests]]
- [[_COMMUNITY_Voice Provider Metadata Tests|Voice Provider Metadata Tests]]
- [[_COMMUNITY_Telemetry Mission Docs|Telemetry Mission Docs]]
- [[_COMMUNITY_Preflight Leak Probe Tests|Preflight Leak Probe Tests]]
- [[_COMMUNITY_Vox Provider Descriptor|Vox Provider Descriptor]]
- [[_COMMUNITY_Voice Provider Duration Tests|Voice Provider Duration Tests]]
- [[_COMMUNITY_Homebrew Formula|Homebrew Formula]]
- [[_COMMUNITY_Model Manager Single-Flight Tests|Model Manager Single-Flight Tests]]
- [[_COMMUNITY_Set Telemetry Tests|Set Telemetry Tests]]
- [[_COMMUNITY_Voice Provider Error Path Tests|Voice Provider Error Path Tests]]
- [[_COMMUNITY_Diga Version|Diga Version]]
- [[_COMMUNITY_Sentence Chunking Design|Sentence Chunking Design]]
- [[_COMMUNITY_Telemetry Reporter Setter|Telemetry Reporter Setter]]
- [[_COMMUNITY_CLI Entry Point|CLI Entry Point]]
- [[_COMMUNITY_Open Questions|Open Questions]]
- [[_COMMUNITY_Package Manifest|Package Manifest]]
- [[_COMMUNITY_DigaCLICore Extraction TODO|DigaCLICore Extraction TODO]]
- [[_COMMUNITY_Community 62|Community 62]]
- [[_COMMUNITY_Community 63|Community 63]]
- [[_COMMUNITY_Community 64|Community 64]]
- [[_COMMUNITY_Community 65|Community 65]]
- [[_COMMUNITY_Community 66|Community 66]]
- [[_COMMUNITY_Community 67|Community 67]]
- [[_COMMUNITY_Community 68|Community 68]]
- [[_COMMUNITY_Community 69|Community 69]]
- [[_COMMUNITY_Community 70|Community 70]]
- [[_COMMUNITY_Community 71|Community 71]]
- [[_COMMUNITY_Community 72|Community 72]]
- [[_COMMUNITY_Community 74|Community 74]]
- [[_COMMUNITY_Community 76|Community 76]]

## God Nodes (most connected - your core abstractions)
1. `VoxAltaVoiceProvider` - 55 edges
2. `VoxAltaModelManager` - 34 edges
3. `VoiceLockManagerChunkingTests` - 28 edges
4. `AppleSiliconGeneration` - 27 edges
5. `VoxAltaSynthesizer` - 26 edges
6. `SwiftVoxAlta README` - 25 edges
7. `GenerationContextTests` - 23 edges
8. `VoxExporterTests` - 23 edges
9. `VoxFile` - 21 edges
10. `VoxImporterTests` - 21 edges

## Surprising Connections (you probably didn't know these)
- `Building & Testing` --conceptually_related_to--> `Tests Workflow`  [INFERRED]
  docs/BUILDING.md → .github/workflows/tests.yml
- `Tests Workflow` --conceptually_related_to--> `SwiftVoxAlta AGENTS Documentation`  [AMBIGUOUS]
  .github/workflows/tests.yml → AGENTS.md
- `SwiftVoxAlta README` --references--> `SwiftVoxAlta Logo (retro singing mouth, JPG)`  [EXTRACTED]
  README.md → swift-vox-alta.jpg
- `Release Workflow (CD)` --references--> `SwiftAcervo`  [INFERRED]
  .github/workflows/release.yml → AGENTS.md
- `Tests Workflow (CI)` --references--> `Qwen3-TTS Model`  [AMBIGUOUS]
  .github/workflows/tests.yml → AGENTS.md

## Import Cycles
- None detected.

## Communities (77 total, 23 thin omitted)

### Community 0 - "Audio File Writer"
Cohesion: 0.09
Nodes (10): DigaVoxIntegrationTests, Data, Qwen3TTSModelRepo, String, URL, VoxExporter, VoxExporterTests, VoiceStore (+2 more)

### Community 1 - "Audio Format Conversion"
Cohesion: 0.09
Nodes (26): AudioFormat, GeneratedAudio, GenerationContext, HablareError, PreparedVoices, VoxAltaSynthesizer, Bool, Data (+18 more)

### Community 2 - "Telemetry & Contract Tests"
Cohesion: 0.09
Nodes (15): SpeechRequest, PluginFixtures, VoxAltaModelSizeConfigurationTests, VoxAltaPluginAudioTests, VoxAltaPluginConformanceTests, VoxAltaPluginMetadataTests, VoxAltaPluginVoiceReferenceTests, Bool (+7 more)

### Community 3 - "Vox File Export"
Cohesion: 0.08
Nodes (20): AudioFileWriter, AudioFileWriterError, conversionFailed, invalidWAVData, writeFailed, LocalizedError, AVAudioPCMBuffer, Data (+12 more)

### Community 4 - "Codable Generation Context"
Cohesion: 0.12
Nodes (25): DigaEngine, DigaEngineError, modelNotAvailable, synthesisFailed, voiceDesignFailed, voiceNotFound, wavConcatenationFailed, WAVConcatenator (+17 more)

### Community 5 - "Audio Writer Tests"
Cohesion: 0.09
Nodes (10): AudioFileWriterAIFFOutputTests, AudioFileWriterErrorDescriptionTests, AudioFileWriterErrorTests, AudioFileWriterM4AOutputTests, AudioFileWriterWAVOutputTests, AudioFormatEnumTests, AudioFormatInferenceTests, Data (+2 more)

### Community 6 - "Diga Synthesis Engine"
Cohesion: 0.07
Nodes (14): VoxAltaTelemetryReporter, EndToEndContractTests, AcervoModelLoadGate, LoadUnloadTelemetryTests, StubSpeechGenerationModel, MLXRetentionTests, MockTelemetryReporter, MockTelemetryReporterTests (+6 more)

### Community 7 - "CLI Flag Parsing Tests"
Cohesion: 0.10
Nodes (17): AsyncParsableCommand, DigaCommand, Int32, DigaBinaryIntegrationTests, DigaModelLoadGate, ProcessResult, GenerationSettings, Int32 (+9 more)

### Community 8 - "Diga Engine Tests"
Cohesion: 0.06
Nodes (6): CLIChunkTargetDurationTests, CLICombinedFlagTests, CLIFileInputTests, CLIIntegrationVerificationTests, CLIModelFlagTests, CLIVoiceFlagTests

### Community 9 - "Voice Lock Chunking Tests"
Cohesion: 0.11
Nodes (22): AsyncThrowingStream, AudioGeneration, GenerateParameters, MLXArray, Data, Double, GenerationContext, GenerationSettings (+14 more)

### Community 10 - "Diga CLI Command"
Cohesion: 0.10
Nodes (10): DigaEngine, DigaEngineErrorTests, DigaEngineInstantiationTests, DigaEngineVoiceResolutionTests, WAVConcatenatorBuildTests, WAVConcatenatorTests, Data, Int (+2 more)

### Community 11 - "Audio Playback Tests"
Cohesion: 0.10
Nodes (13): Float, Data, Int, Int16, MLXArray, T, Bool, Int (+5 more)

### Community 13 - "Voice Store Tests"
Cohesion: 0.12
Nodes (20): AsyncStream, AVAudioFormat, CheckedContinuation, AudioPlayback, AudioPlaybackError, bufferCreationFailed, engineStartFailed, invalidWAVData (+12 more)

### Community 14 - "Vox Importer Tests"
Cohesion: 0.12
Nodes (11): GenerationSettings, Qwen3TTSModelRepo, VoxAltaModelManager, VoxAltaVoiceCache, VoxAltaVoiceProvider, VoiceProviderErrorPathTests, VoxAltaVoiceProviderMetadataTests, VoxAltaVoiceProviderVoiceTests (+3 more)

### Community 15 - "Agent Documentation"
Cohesion: 0.11
Nodes (8): AudioPlaybackErrorTests, AudioPlaybackPCMBufferTests, AudioPlaybackStreamingTests, DigaCommandInputRoutingTests, WAVHeaderParserTests, Data, Int, Int16

### Community 16 - "Generation Context Tests"
Cohesion: 0.08
Nodes (24): DeviceCapability, Bool, AppleSiliconGeneration, m1, m1Max, m1Pro, m1Ultra, m2 (+16 more)

### Community 17 - "Model Manager Types"
Cohesion: 0.14
Nodes (5): BuiltinVoicesTests, CLIVoiceListingTests, StoredVoiceCodableTests, VoiceStoreTests, VoiceStore

### Community 18 - "Acervo Test Environment Trait"
Cohesion: 0.25
Nodes (5): VoxImporterTests, Bool, Data, String, URL

### Community 19 - "Voice Store"
Cohesion: 0.15
Nodes (11): MLXRetentionReport, Bool, Double, Error, Int, MLXAudioTelemetryReporter, URL, VoxAltaTelemetryEvent (+3 more)

### Community 21 - "Voice Provider Audio Generation"
Cohesion: 0.11
Nodes (17): HablarePlugin, LocalModelAvailability, VoxAltaPlugin, PluginStatus, SettingsSchema, GenerationSettings, MLXAudioTelemetryReporter, ModelDescriptor (+9 more)

### Community 22 - "Voice Cache"
Cohesion: 0.19
Nodes (12): Data, Double, ProcessedAudio, Data, Double, GenerationContext, String, TimeInterval (+4 more)

### Community 23 - "Vox Voice Provider"
Cohesion: 0.11
Nodes (21): SwiftAcervo Usage Audit, ACERVO_APP_GROUP_ID App Group configuration, AGENTS.md Agent Documentation, graphify Codemap, Makefile Build Targets, Makefile targets, xcodebuild required for Metal shaders, API Surface (+13 more)

### Community 24 - "Voice Cache Tests"
Cohesion: 0.12
Nodes (14): AcervoEnvironmentTrait, Trait, SuiteTrait, AcervoEnvironmentTrait, Trait, Bool, Self, Sendable (+6 more)

### Community 25 - "Audio Playback Buffers"
Cohesion: 0.11
Nodes (15): Locale, TTSLanguage, auto, beijingDialect, chinese, english, french, german (+7 more)

### Community 26 - "Voice Provider Tests"
Cohesion: 0.19
Nodes (10): StoredVoice, VoiceStore, VoiceType, builtin, cloned, designed, preset, Bool (+2 more)

### Community 28 - "Round-Trip Consistency Tests"
Cohesion: 0.21
Nodes (7): Data, Int, String, CachedVoice, VoxAltaVoiceCache, VoiceCacheTelemetry, VoiceClonePrompt

### Community 29 - "Async Chunk Playback"
Cohesion: 0.18
Nodes (18): AudioConversion, Dual-mode routing (preset vs clone prompt), GenerationContext, GenerationSettings, 9 CustomVoice preset speakers, SwiftHablare, VoiceLock, VoiceLockManager (+10 more)

### Community 30 - "VoxAlta Error Types"
Cohesion: 0.12
Nodes (3): BuildWAVDataTests, EdgeCaseTests, RoundTripTests

### Community 31 - "VoxAlta Error Tests"
Cohesion: 0.12
Nodes (4): VoxAltaVoiceCacheCachedVoiceTests, VoxAltaVoiceCacheQueryTests, VoxAltaVoiceCacheRemoveTests, VoxAltaVoiceCacheStorageTests

### Community 32 - "Vox Importer"
Cohesion: 0.21
Nodes (4): NoDownloadLoadTests, Task, Qwen3TTSModelRepo, URL

### Community 33 - "Error Path Tests"
Cohesion: 0.18
Nodes (10): Decoder, Encoder, Int, String, AnyCodableValue, bool, double, int (+2 more)

### Community 34 - "Diga Vox Integration Tests"
Cohesion: 0.13
Nodes (3): VoxAltaProviderDescriptorTests, VoxAltaVoiceProviderConfigTests, VoxAltaVoiceProviderWAVDurationTests

### Community 35 - "Telemetry Events"
Cohesion: 0.21
Nodes (13): SwiftVoxAlta AGENTS Documentation, Graphify codemap (graphify-out), SwiftAcervo, Available Voices, Building & Testing, Changelog (Stub), Claude Code Instructions, diga CLI Reference (+5 more)

### Community 36 - "Voice Configuration View"
Cohesion: 0.15
Nodes (11): Set, Set, Qwen3TTSModelRepo, base0_6B, base1_7B, base1_7B_4bit, base1_7B_8bit, customVoice0_6B (+3 more)

### Community 37 - "ComponentDescriptor Audit Docs"
Cohesion: 0.32
Nodes (8): Equatable, Double, Int, String, MLXRetentionReport, TopVoice, VoiceCacheTelemetry, TopVoice

### Community 38 - "Audio Playback & Telemetry"
Cohesion: 0.21
Nodes (9): Sendable, Data, Date, String, URL, VoxImporter, VoxImportResult, VoxAltaTelemetryReporter (+1 more)

### Community 39 - "Generation Settings"
Cohesion: 0.40
Nodes (4): SpeechGenerationModel, String, LoadedModelBox, VoxAltaError

### Community 42 - "Builtin Voices"
Cohesion: 0.39
Nodes (9): diga CLI Tool, EventSource (Xcode 26 Transitive Fix), swift-argument-parser, SwiftEchada, SwiftVoxAlta Library, .vox voice identity file, vox-format, VoxExporter (+1 more)

### Community 43 - "Diga Version Tests"
Cohesion: 0.33
Nodes (5): AnyView, Bool, Bool, Void, Void

### Community 44 - "ComponentDescriptor Registration Tests"
Cohesion: 0.33
Nodes (7): Codable, Int, AudioOutputFormat, aiff, m4a, wav, VoxAltaConfig

### Community 45 - "Voice Lock Codable Tests"
Cohesion: 0.25
Nodes (7): Hashable, VoxAltaModelSize, large, small, ModelDescriptor, PluginConfiguration, Qwen3TTSModelRepo

### Community 47 - "Telemetry Mission Docs"
Cohesion: 0.25
Nodes (7): VoxAltaTelemetryEvent, metalBufferState, modelLoadComplete, modelLoadStart, modelUnloadComplete, modelUnloadStart, voiceCacheGrowth

### Community 48 - "Preflight Leak Probe Tests"
Cohesion: 0.33
Nodes (7): DigaEngine, Produciesta, Qwen3TTSModel, SwiftCompartido, Generation Pipeline Phases, Glosa Integration Requirements, GuionElementModel

### Community 49 - "Vox Provider Descriptor"
Cohesion: 0.38
Nodes (7): mlx-audio-swift, mlx-audio-swift 0.9.0 cap lifted rationale, Qwen3-TTS Model, swift-tokenizers, SwiftTuberia, SwiftTuberia <= 0.7.4 tokenizer constraint, M5 Neural Accelerator support

### Community 50 - "Voice Provider Duration Tests"
Cohesion: 0.33
Nodes (5): CaseIterable, AudioFormat, aiff, m4a, wav

### Community 51 - "Homebrew Formula"
Cohesion: 0.38
Nodes (7): SwiftVoxAlta ComponentDescriptor Audit Report, Execution Plan: Infrastructure Adoption, Execution Plan: Reference Implementation Audit, ComponentDescriptor Pattern Reference for Other Libraries, Requirements: SwiftTubería Integration, SwiftVoxAlta Acervo Integration Requirements (Reference), SwiftVoxAlta Acervo Integration Requirements

### Community 52 - "Model Manager Single-Flight Tests"
Cohesion: 0.33
Nodes (3): Double, getCurrentProcessMemory(), ProcessMemoryTests

### Community 54 - "Voice Provider Error Path Tests"
Cohesion: 0.47
Nodes (3): BuiltinVoices, StoredVoice, String

### Community 57 - "Telemetry Reporter Setter"
Cohesion: 0.53
Nodes (4): Data, Date, String, VoiceLock

### Community 61 - "DigaCLICore Extraction TODO"
Cohesion: 0.50
Nodes (5): Auto-Sentence Chunking (chunkTargetDuration), diga CLI, Reference-anchor dilution (TRIM ratio drift) rationale, Homebrew install (intrusive-memory/tap diga), diga arm64 macOS tarball + SHA256

### Community 62 - "Community 62"
Cohesion: 0.70
Nodes (5): Execution Plan: Telemetry Instrumentation, Preflight Leak Probe Result, Operation Leaking Stethoscope Iteration 01 Brief, SwiftVoxAlta Telemetry Requirements, Supervisor State: Operation Leaking Stethoscope

### Community 65 - "Community 65"
Cohesion: 0.83
Nodes (4): ComponentDescriptor Adoption Template, ComponentDescriptor Implementation Checklist, ComponentDescriptor Quick Reference, ComponentDescriptor Audit Report

## Ambiguous Edges - Review These
- `Tests Workflow` → `SwiftVoxAlta AGENTS Documentation`  [AMBIGUOUS]
  .github/workflows/tests.yml · relation: conceptually_related_to
- `Tests Workflow (CI)` → `Qwen3-TTS Model`  [AMBIGUOUS]
  .github/workflows/tests.yml · relation: references

## Knowledge Gaps
- **199 isolated node(s):** `wav`, `aiff`, `m4a`, `AVAudioPCMBuffer`, `playbackFailed` (+194 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **23 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **What is the exact relationship between `Tests Workflow` and `SwiftVoxAlta AGENTS Documentation`?**
  _Edge tagged AMBIGUOUS (relation: conceptually_related_to) - confidence is low._
- **What is the exact relationship between `Tests Workflow (CI)` and `Qwen3-TTS Model`?**
  _Edge tagged AMBIGUOUS (relation: references) - confidence is low._
- **Why does `VoxAltaVoiceProvider` connect `Vox Importer Tests` to `Community 64`, `Diga Vox Integration Tests`, `Community 68`, `Community 69`, `Community 70`, `Audio Playback & Telemetry`, `CLI Flag Parsing Tests`, `Diga Synthesis Engine`, `Diga Version Tests`, `Voice Cache`?**
  _High betweenness centrality (0.141) - this node is a cross-community bridge._
- **Why does `VoxFile` connect `Audio File Writer` to `Acervo Test Environment Trait`, `Audio Playback & Telemetry`?**
  _High betweenness centrality (0.059) - this node is a cross-community bridge._
- **Why does `VoxAltaModelManager` connect `Voice Store` to `Vox Importer`, `Voice Configuration View`, `Audio Playback & Telemetry`, `Generation Settings`?**
  _High betweenness centrality (0.045) - this node is a cross-community bridge._
- **Are the 25 inferred relationships involving `VoxAltaVoiceProvider` (e.g. with `.generateAudioEmptyVoiceId()` and `.generateAudioUnloadedVoice()`) actually correct?**
  _`VoxAltaVoiceProvider` has 25 INFERRED edges - model-reasoned connections that need verification._
- **What connects `wav`, `aiff`, `m4a` to the rest of the system?**
  _200 weakly-connected nodes found - possible documentation gaps or missing edges._