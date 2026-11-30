//
//  NoDownloadLoadTests.swift
//  SwiftVoxAltaTests
//
//  `VoxAltaModelManager(allowsDownload: false)` and
//  `VoxAltaModelManager.isModelOnDisk(_:in:)`.
//
//  No network and no model weights: every check runs against a temporary
//  models directory, empty or holding a fake component layout plus the local
//  `manifest.json` SwiftAcervo stores next to downloaded files (the layout
//  SwiftAcervo's own `OfflineLocalHydrationTests` builds). These tests don't
//  touch MLX or Metal, so CI runs this suite.
//
//  SwiftAcervo's download session is internal, so no URL stub can count its
//  requests from here. "No request" is shown two ways instead: a missing model
//  is refused before any Acervo network call (the component stays
//  un-hydrated, so no manifest was fetched), and inside the offline scope a
//  fetch fails with `AcervoError.offlineModeActive`, which SwiftAcervo throws
//  before any `URLSession` call.
//

import CryptoKit
import Foundation
import SwiftAcervo
import Testing

@testable import SwiftVoxAlta

@Suite("VoxAltaModelManager — no-download loads")
struct NoDownloadLoadTests {

  // MARK: - Fixtures

  private static func makeTempRoot() throws -> URL {
    let root = FileManager.default.temporaryDirectory
      .appendingPathComponent("NoDownloadLoadTests-\(UUID().uuidString)")
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    return root
  }

  /// Writes a complete fake layout for `repo` under `root`: a few small files
  /// and the local manifest that lists them with matching sizes and hashes.
  /// If another test in this process has already hydrated the component, its
  /// declared files are written too (sparse, at their declared sizes), so the
  /// layout is complete either way.
  private static func writeFakeLayout(for repo: Qwen3TTSModelRepo, in root: URL) throws {
    let modelDir = root.appendingPathComponent(Acervo.slugify(repo.rawValue))
    let fm = FileManager.default

    let files: [String: Data] = [
      "config.json": Data(#"{"model_type":"qwen3_tts"}"#.utf8),
      "tokenizer.json": Data(repeating: 0x41, count: 512),
      "speech_tokenizer/model.safetensors": Data(repeating: 0x42, count: 2048),
    ]
    for (path, data) in files {
      let url = modelDir.appendingPathComponent(path)
      try fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
      try data.write(to: url)
    }

    let entries = files.keys.sorted().map { path in
      CDNManifestFile(
        path: path,
        sha256: SHA256.hash(data: files[path]!).map { String(format: "%02x", $0) }.joined(),
        sizeBytes: Int64(files[path]!.count)
      )
    }
    let manifest = CDNManifest(
      manifestVersion: CDNManifest.supportedVersion,
      modelId: repo.rawValue,
      slug: Acervo.slugify(repo.rawValue),
      updatedAt: "2026-11-29T00:00:00Z",
      files: entries,
      manifestChecksum: CDNManifest.computeChecksum(from: entries.map(\.sha256))
    )
    try JSONEncoder().encode(manifest).write(to: modelDir.appendingPathComponent("manifest.json"))

    if let descriptor = Acervo.component(repo.componentId), descriptor.isHydrated {
      for file in descriptor.files
      where !fm.fileExists(atPath: modelDir.appendingPathComponent(file.relativePath).path) {
        let url = modelDir.appendingPathComponent(file.relativePath)
        try fm.createDirectory(
          at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        fm.createFile(atPath: url.path, contents: nil)
        let handle = try FileHandle(forWritingTo: url)
        try handle.truncate(atOffset: UInt64(file.expectedSizeBytes ?? 0))
        try handle.close()
      }
    }
  }

  private static func expectNotDownloaded(
    _ error: any Error,
    naming repo: Qwen3TTSModelRepo,
    sourceLocation: SourceLocation = #_sourceLocation
  ) {
    guard case VoxAltaError.modelNotAvailable(let message) = error else {
      Issue.record(
        "expected VoxAltaError.modelNotAvailable, got \(error)", sourceLocation: sourceLocation)
      return
    }
    #expect(message.contains(repo.rawValue), sourceLocation: sourceLocation)
    #expect(message.contains("isn't downloaded"), sourceLocation: sourceLocation)
  }

  // MARK: - Policy

  @Test("Downloads are allowed by default")
  func defaultAllowsDownload() {
    #expect(VoxAltaModelManager().allowsDownload)
    #expect(VoxAltaModelManager(allowsDownload: false).allowsDownload == false)
  }

  // MARK: - Offline loads

  @Test("A missing model throws modelNotAvailable naming it, with no manifest fetch")
  func missingModelThrowsWithoutFetching() async throws {
    let root = try Self.makeTempRoot()
    defer { try? FileManager.default.removeItem(at: root) }

    let repo = Qwen3TTSModelRepo.voiceDesign1_7B
    let manager = VoxAltaModelManager(allowsDownload: false) { root }
    let wasHydrated = Acervo.component(repo.componentId)?.isHydrated ?? false

    do {
      try await manager._loadModelDiscardingResult(repo: repo.rawValue)
      Issue.record("an offline load of a model that isn't on disk must throw")
    } catch {
      Self.expectNotDownloaded(error, naming: repo)
    }

    #expect(await manager.isModelLoaded == false)
    #expect(await manager.performLoadInvocationCount == 1)
    // A CDN manifest fetch would have hydrated the bare descriptor.
    if !wasHydrated {
      #expect(Acervo.component(repo.componentId)?.isHydrated == false)
    }
  }

  @Test("With no models directory (no App Group) the load throws instead of trapping")
  func noModelsDirectoryThrows() async {
    let repo = Qwen3TTSModelRepo.customVoice0_6B
    let manager = VoxAltaModelManager(allowsDownload: false) { nil }

    do {
      try await manager._loadModelDiscardingResult(repo: repo.rawValue)
      Issue.record("an offline load with no models directory must throw")
    } catch {
      Self.expectNotDownloaded(error, naming: repo)
    }
  }

  @Test("The not-downloaded error names the model")
  func notDownloadedMessage() {
    for repo in Qwen3TTSModelRepo.allCases {
      Self.expectNotDownloaded(VoxAltaModelManager.notDownloadedError(repo), naming: repo)
    }
  }

  // MARK: - Offline scope

  @Test("Inside the offline scope a manifest fetch fails with offlineModeActive")
  func offlineScopeRefusesFetch() async throws {
    try #require(ProcessInfo.processInfo.environment[Acervo.offlineModeEnvironmentVariable] != "1")
    let uid = UUID().uuidString.prefix(8)
    let componentId = "voxalta-no-download-\(uid)"
    Acervo.register(
      ComponentDescriptor(
        id: componentId,
        type: .languageModel,
        displayName: "VoxAlta no-download test",
        repoId: "voxalta-tests/missing-\(uid)",
        minimumMemoryBytes: 0
      ))
    defer { Acervo.unregister(componentId) }

    do {
      try await Acervo.withOfflineMode {
        try await Acervo.hydrateComponent(componentId)
      }
      Issue.record("hydration inside the offline scope must not succeed for a missing model")
    } catch AcervoError.offlineModeActive {
      // Expected: refused before any request.
    } catch {
      Issue.record("expected AcervoError.offlineModeActive, got \(error)")
    }
    #expect(Acervo.component(componentId)?.isHydrated == false)
  }

  @Test("The offline scope reaches unstructured tasks, as on the load path")
  func offlineScopeReachesChildTasks() async throws {
    try #require(ProcessInfo.processInfo.environment[Acervo.offlineModeEnvironmentVariable] != "1")
    #expect(Acervo.isOfflineModeActive == false)
    let inherited = await Acervo.withOfflineMode {
      await Task { Acervo.isOfflineModeActive }.value
    }
    #expect(inherited)
    #expect(Acervo.isOfflineModeActive == false)
  }

  // MARK: - isModelOnDisk

  @Test("isModelOnDisk is false for an empty directory")
  func onDiskFalseForEmptyDirectory() throws {
    let root = try Self.makeTempRoot()
    defer { try? FileManager.default.removeItem(at: root) }

    for repo in Qwen3TTSModelRepo.allCases {
      #expect(VoxAltaModelManager.isModelOnDisk(repo, in: root) == false)
    }
  }

  @Test("isModelOnDisk is true for a complete layout with its local manifest")
  func onDiskTrueForCompleteLayout() throws {
    let root = try Self.makeTempRoot()
    defer { try? FileManager.default.removeItem(at: root) }

    let repo = Qwen3TTSModelRepo.base1_7B_4bit
    try Self.writeFakeLayout(for: repo, in: root)

    #expect(VoxAltaModelManager.isModelOnDisk(repo, in: root))
    // Only that model is there.
    #expect(VoxAltaModelManager.isModelOnDisk(.base0_6B, in: root) == false)
  }

  @Test("isModelOnDisk is false when a listed file is missing")
  func onDiskFalseForIncompleteLayout() throws {
    let root = try Self.makeTempRoot()
    defer { try? FileManager.default.removeItem(at: root) }

    let repo = Qwen3TTSModelRepo.base1_7B_4bit
    try Self.writeFakeLayout(for: repo, in: root)
    try FileManager.default.removeItem(
      at: root.appendingPathComponent(Acervo.slugify(repo.rawValue))
        .appendingPathComponent("config.json"))

    #expect(VoxAltaModelManager.isModelOnDisk(repo, in: root) == false)
  }
}
