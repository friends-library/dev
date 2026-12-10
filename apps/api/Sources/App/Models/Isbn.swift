import Duet
import DuetSQL

@DuetModel(table: "isbns")
struct Isbn: Codable, Sendable, Equatable {
  var id: Id
  var code: ISBN
  var editionId: Edition.Id?
  var createdAt = Date()
  var updatedAt = Date()

  init(id: Id = .init(), code: ISBN, editionId: Edition.Id?) {
    self.id = id
    self.code = code
    self.editionId = editionId
  }
}

// extensions

extension Isbn {
  func validate() async throws {
    if !self.code.rawValue.match(#"^978-1-64476-\d\d\d-\d$"#) {
      throw self.invalid("Code must match the format 978-1-64476-XXX-X, with digits in place of X.")
    }
  }
}
