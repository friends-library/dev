import XCTest

@testable import App

final class ModelValidationTests: AppTestCase, @unchecked Sendable {
  func testValidationReasonsThroughApiModel() async throws {
    var audio = Audio.valid
    audio.reader = ""
    var part = AudioPart.valid
    part.order = 0
    var document = Document.valid
    document.title = "lowercase"
    var edition = Edition.valid
    edition.editor = "Editor"
    var chapter = EditionChapter.valid
    chapter.order = 0
    var impression = EditionImpression.valid
    impression.adocLength = 0
    var quote = FriendQuote.valid
    quote.order = 0
    var duration = FriendResidenceDuration.valid
    duration.start = 1800
    var npQuote = NPQuote.mock
    npQuote.quote = "_Unclosed italics"

    let cases: [(any ApiModel, String)] = [
      (audio, "Invalid Audio: reader is empty"),
      (part, "Invalid AudioPart: order < 1 0"),
      (document, "Invalid Document: Title does not start with uppercase letter"),
      (edition, "Invalid Edition: Only updated editions may have an editor."),
      (chapter, "Invalid EditionChapter: Order must be between 1 and 300."),
      (
        impression,
        "Invalid EditionImpression: AsciiDoc length must be between 500 and 5,000,000 characters.",
      ),
      (quote, "Invalid FriendQuote: Order must be at least 1."),
      (
        FriendResidence(friendId: .init(), city: "london", region: "England"),
        "Invalid FriendResidence: City must start with an uppercase letter.",
      ),
      (duration, "Invalid FriendResidenceDuration: Start year must not be after end year."),
      (
        RelatedDocument.empty,
        "Invalid RelatedDocument: Description must be between 85 and 450 characters.",
      ),
      (
        ArtifactProductionVersion.empty,
        "Invalid ArtifactProductionVersion: Version must be a full 40-character Git commit SHA.",
      ),
      (
        Isbn.empty,
        "Invalid Isbn: Code must match the format 978-1-64476-XXX-X, with digits in place of X.",
      ),
      (npQuote, "Invalid NPQuote: Quote must have matching underscores for italics."),
    ]

    for (model, message) in cases {
      let valid = await model.isValid()
      XCTAssertFalse(valid, message)
      do {
        try await model.validate()
        XCTFail("Expected validation failure: \(message)")
      } catch let error as ModelValidationError {
        XCTAssertEqual(error.message, message)
        let response = error.pqlError(in: Context(requestId: "validation-test"))
        XCTAssertEqual(response.detail, message)
        XCTAssertEqual(response.statusCode, 400)
      }
    }
  }

  func testInlineValidatorsAcceptValidModels() async throws {
    let models: [any ApiModel] = [
      FriendQuote.valid,
      FriendResidence(friendId: .init(), city: "London", region: "England"),
      FriendResidenceDuration.valid,
      RelatedDocument(
        description: String(repeating: "A", count: 85),
        documentId: .init(),
        parentDocumentId: .init(),
      ),
      ArtifactProductionVersion(version: "d3a484ceb896aadd21adae7cad1a2f6debf05671"),
      Isbn.valid,
      NPQuote.mock,
    ]
    for model in models {
      try await model.validate()
      let valid = await model.isValid()
      XCTAssertTrue(valid)
    }
  }
}
