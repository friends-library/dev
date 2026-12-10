import XCTest

@testable import App

final class VerifyEntityValidityJobTests: AppTestCase, @unchecked Sendable {
  func testReportsReasonsAndContinuesCheckingModels() async throws {
    try await self.db.delete(all: ArtifactProductionVersion.self)
    let invalid = try await self.db.create([
      ArtifactProductionVersion(version: "invalid"),
      ArtifactProductionVersion(version: ""),
    ])
    try await self.db.create(ArtifactProductionVersion(
      version: "d3a484ceb896aadd21adae7cad1a2f6debf05671",
    ))

    try await VerifyEntityValidityJob().checkModelsValidity(
      ArtifactProductionVersion.self,
      "ArtifactProductionVersion",
    )

    XCTAssertEqual(self.sent.slacks.count, 2)
    for model in invalid {
      XCTAssertTrue(self.sent.slacks.contains(.error(
        "ArtifactProductionVersion `\(model.id.lowercased)` invalid: Invalid ArtifactProductionVersion: Version must be a full 40-character Git commit SHA.",
      )))
    }
  }
}
