extension Document {
  func validate() async throws {
    if !title.firstLetterIsUppercase {
      throw self.invalid("Title does not start with uppercase letter")
    }

    if !filename.firstLetterIsUppercase {
      throw self.invalid("Filename does not start with uppercase letter")
    }

    if title.count < 5 {
      throw self.invalid("Title is too short")
    }

    if !slug.match("^[a-z][a-z0-9-]+$") {
      throw self.invalid("Slug is invalid")
    }

    if description.containsUnpresentableSubstring {
      throw self.invalid("Description contains unpresentable substring")
    }

    if partialDescription.containsUnpresentableSubstring {
      throw self.invalid("Partial description contains unpresentable substring")
    }

    if featuredDescription?.containsUnpresentableSubstring == true {
      throw self.invalid("Featured description contains unpresentable substring")
    }

    if let originalTitle {
      if !originalTitle.firstLetterIsUppercase {
        throw self.invalid("Original title does not start with uppercase letter")
      }

      if originalTitle.count < 7 {
        throw self.invalid("Original title is too short")
      }
    }

    if filename.contains(" ") {
      throw self.invalid("Filename contains space")
    }

    guard let joined = try? await joined() else {
      if published?.isValidEarlyQuakerYear == false {
        throw self.invalid("Published date is not a valid early Quaker year")
      }
      return
    }

    if !joined.friend.outOfBand, published?.isValidEarlyQuakerYear == false {
      throw self.invalid("Published date is not a valid early Quaker year")
    }

    if joined.hasNonDraftEdition {
      if description.count < 5 || partialDescription.count < 5 {
        throw self.invalid("Description or partial description is too short")
      }
      if let featured = featuredDescription, featured.count < 5 {
        throw self.invalid("Featured description is too short")
      }
    }

    if joined.friend.lang == .en, !filename.match("^[A-Z][A-Za-z0-9_]+$") {
      throw self.invalid("Filename is invalid (en)")
    }
  }
}
