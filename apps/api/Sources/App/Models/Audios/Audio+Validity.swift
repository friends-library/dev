import DuetSQL

extension Audio {
  func validate() async throws {
    if reader.isEmpty {
      throw self.invalid("reader is empty")
    }

    if mp3ZipSizeLq != 0, mp3ZipSizeLq < 2_000_000 {
      throw self.invalid("mp3ZipSizeLq is too small: \(mp3ZipSizeLq)")
    }

    if mp3ZipSizeHq != 0, mp3ZipSizeHq < 5_000_000 {
      throw self.invalid("mp3ZipSizeHq is too small: \(mp3ZipSizeHq)")
    }

    if m4bSizeLq != 0, m4bSizeLq < 3_000_000 {
      throw self.invalid("m4bSizeLq is too small: \(m4bSizeLq)")
    }

    if m4bSizeHq != 0, m4bSizeHq < 8_000_000 {
      throw self.invalid("m4bSizeHq is too small: \(m4bSizeHq)")
    }

    if m4bSizeLq >= m4bSizeHq, m4bSizeLq != 0 {
      throw self.invalid("m4bSizeLq is greater than m4bSizeHq: \(m4bSizeLq)")
    }

    if mp3ZipSizeLq >= mp3ZipSizeHq, mp3ZipSizeLq != 0 {
      throw self.invalid("mp3ZipSizeLq is greater than mp3ZipSizeHq: \(mp3ZipSizeLq)")
    }

    // not-found means not yet persisted (create path), so nothing to cross-check
    let loaded: Audio.Joined?
    do {
      loaded = try await self.joined()
    } catch DuetSQLError.notFound {
      loaded = nil
    } catch {
      get(dependency: \.logger).warning("Failed to load joined audio: \(error)")
      throw error
    }

    if let loaded {
      let sorted = loaded.parts.sorted { $0.order < $1.order }
      var prev = 0
      for part in sorted {
        if part.order != prev + 1 {
          throw self.invalid("part order is not sequential: \(part.order)")
        }
        prev = part.order
      }
    }
  }
}
