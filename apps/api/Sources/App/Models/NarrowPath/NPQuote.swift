import DuetSQL
import Foundation

@DuetModel(table: "np_quotes")
struct NPQuote: Codable, Sendable, Equatable {
  var id: Id
  var lang: Lang
  var isFriend: Bool
  var authorName: String?
  var quote: String
  var friendId: Friend.Id? = nil
  var documentId: Document.Id? = nil
  var createdAt = Date()
  var updatedAt = Date()

  init(
    id: Id = .init(),
    lang: Lang,
    quote: String,
    isFriend: Bool = true,
    authorName: String? = nil,
    friendId: Friend.Id? = nil,
    documentId: Document.Id? = nil,
  ) {
    self.id = id
    self.lang = lang
    self.isFriend = isFriend
    self.authorName = authorName
    self.quote = quote
    self.friendId = friendId
    self.documentId = documentId
  }
}

// extensions

extension NPQuote {
  func validate() async throws {
    if self.friendId != nil, !self.isFriend {
      throw self.invalid("Only Friends may have a friend ID.")
    }

    if !self.isFriend, self.authorName == nil {
      throw self.invalid("Non-Friends must have an author name.")
    }

    if self.friendId != nil, self.authorName != nil {
      throw self.invalid("Specify either a friend ID or an author name, not both.")
    }

    if self.quote.isEmpty {
      throw self.invalid("Quote must not be empty.")
    }

    if self.quote.contains("\n\n") {
      throw self.invalid("Quote must not contain consecutive newlines.")
    }

    if self.quote.hasPrefix("\n") {
      throw self.invalid("Quote must not start with a newline.")
    }

    if self.quote.hasSuffix("\n") {
      throw self.invalid("Quote must not end with a newline.")
    }

    if self.quote.count(where: { $0 == "_" }) % 2 != 0 {
      throw self.invalid("Quote must have matching underscores for italics.")
    }

    if self.quote.contains("*") {
      throw self.invalid("Quote must not contain asterisks; use underscores for italics.")
    }
  }
}
