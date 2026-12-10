import DuetSQL

@DuetModel(table: "friend_residences")
struct FriendResidence: Codable, Sendable, Equatable {
  var id: Id
  var friendId: Friend.Id
  var city: String
  var region: String
  var createdAt = Date()
  var updatedAt = Date()

  init(id: Id = .init(), friendId: Friend.Id, city: String, region: String) {
    self.id = id
    self.friendId = friendId
    self.city = city
    self.region = region
  }
}

// extensions

extension FriendResidence {
  func validate() async throws {
    if !self.city.firstLetterIsUppercase {
      throw self.invalid("City must start with an uppercase letter.")
    }

    if !self.region.firstLetterIsUppercase {
      throw self.invalid("Region must start with an uppercase letter.")
    }
  }
}
