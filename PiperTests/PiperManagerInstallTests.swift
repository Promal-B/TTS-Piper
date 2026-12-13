// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Ihor Shevchuk

import XCTest
@testable import Piper
import PiperAppUtils

final class PiperManagerInstallTests: XCTestCase {
    func testFailedDownloadedInstallKeepsSourceConfig() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let json = directory.appendingPathComponent("voice.onnx.json")
        try Data("{}".utf8).write(to: json)
        let missingModel = directory.appendingPathComponent("voice.onnx")
        guard let paths = FileManager.ModelPaths(model: missingModel, json: json) else {
            XCTFail("Model paths should be created from URLs")
            return
        }

        do {
            try await PiperManager().installDownloaded(paths: paths, catalogKey: "test-voice")
            XCTFail("An install without model files should fail")
        } catch {
            XCTAssertTrue(FileManager.default.fileExists(atPath: json.path))
        }
    }
}
