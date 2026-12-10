import Duet
import DuetSQL

@DuetModel(table: "friend_residence_durations")
struct FriendResidenceDuration: Codable, Sendable, Equatable {
  var id: Id
  var friendResidenceId: FriendResidence.Id
  var start: Int
  var end: Int
  var createdAt = Date()

  init(
    id: Id = .init(),
    friendResidenceId: FriendResidence.Id,
    start: Int,
    end: Int,
  ) {
    self.id = id
    self.friendResidenceId = friendResidenceId
    self.start = start
    self.end = end
  }
}

// extensions

extension FriendResidenceDuration {
  func validate() async throws {
    if !self.start.isValidEarlyQuakerYear {
      throw self.invalid("Start year must be between 1600 and 1900.")
    }

    if !self.end.isValidEarlyQuakerYear {
      throw self.invalid("End year must be between 1600 and 1900.")
    }

    if self.start > self.end {
      throw self.invalid("Start year must not be after end year.")
    }
  }
}
