import DuetSQL

extension Edition {
  func validate() async throws {
    // not-found means not yet persisted (create path), so nothing to cross-check
    let loaded: Edition.Joined?
    do {
      loaded = try await self.joined()
    } catch DuetSQLError.notFound {
      loaded = nil
    } catch {
      get(dependency: \.logger).warning("Failed to load joined edition: \(error)")
      throw error
    }

    guard let joined = loaded else {
      if type != .updated, editor != nil {
        throw self.invalid("Only updated editions may have an editor.")
      }
      return
    }

    if !joined.document.friend.outOfBand {
      if type != .updated, editor != nil {
        throw self.invalid("Only updated editions may have an editor.")
      }
      if joined.document.friend.lang == .es, editor != nil {
        throw self.invalid("Spanish editions must not have an editor.")
      }
    }

    // the gapless check below passes vacuously when empty, so guard explicitly
    if deletedAt == nil, !isDraft, joined.chapters.isEmpty {
      throw self.invalid("Non-draft editions must have at least one chapter.")
    }

    let sorted = joined.chapters.sorted { $0.order < $1.order }
    var prev = 0
    for chapter in sorted {
      if chapter.order != prev + 1 {
        throw self.invalid("Chapter order must be sequential, starting at 1.")
      }
      prev = chapter.order
    }
  }
}
