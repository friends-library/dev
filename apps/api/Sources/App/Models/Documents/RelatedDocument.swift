import Duet
import DuetSQL

@DuetModel(table: "related_documents")
struct RelatedDocument: Codable, Sendable, Equatable {
  var id: Id
  var description: String
  var documentId: Document.Id
  var parentDocumentId: Document.Id
  var createdAt = Date()
  var updatedAt = Date()

  init(
    id: Id = .init(),
    description: String,
    documentId: Document.Id,
    parentDocumentId: Document.Id,
  ) {
    self.id = id
    self.description = description
    self.documentId = documentId
    self.parentDocumentId = parentDocumentId
  }
}

// extensions

extension RelatedDocument {
  func validate() async throws {
    if self.description.count < 85 || self.description.count > 450 {
      throw self.invalid("Description must be between 85 and 450 characters.")
    }

    if self.description.containsUnpresentableSubstring {
      throw self.invalid("Description contains an unpresentable substring.")
    }
  }
}
