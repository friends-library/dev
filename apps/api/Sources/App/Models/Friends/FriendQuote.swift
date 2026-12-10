import Duet
import DuetSQL

@DuetModel(table: "friend_quotes")
struct FriendQuote: Codable, Sendable, Equatable {
  var id: Id
  var friendId: Friend.Id
  var source: String
  var text: String
  var order: Int
  var context: String?
  var createdAt = Date()
  var updatedAt = Date()

  init(
    id: Id = .init(),
    friendId: Friend.Id,
    source: String,
    text: String,
    order: Int,
    context: String? = nil,
  ) {
    self.id = id
    self.friendId = friendId
    self.source = source
    self.text = text
    self.order = order
    self.context = context
  }
}

// extensions

extension FriendQuote {
  func validate() async throws {
    if !self.source.firstLetterIsUppercase {
      throw self.invalid("Source must start with an uppercase letter.")
    }

    if !self.text.firstLetterIsUppercase {
      throw self.invalid("Text must start with an uppercase letter.")
    }

    if self.order < 1 {
      throw self.invalid("Order must be at least 1.")
    }
  }
}
