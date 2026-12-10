extension Friend {
  func validate() async throws {
    if !name.firstLetterIsUppercase {
      throw self.invalid("Name must start with an uppercase letter.")
    }

    if !slug.match("^[a-z][a-z0-9-]+$") {
      throw self
        .invalid(
          "Slug must start with a lowercase letter and contain only lowercase letters, numbers, and hyphens.",
        )
    }

    if gender == .mixed, !isCompilations {
      throw self.invalid("Only compilations may have mixed gender.")
    }

    if description.containsUnpresentableSubstring {
      throw self.invalid("Description contains an unpresentable substring.")
    }

    if outOfBand {
      return
    }

    if description.count < 50, published != nil {
      throw self.invalid("Published friends must have a description of at least 50 characters.")
    }

    if let joined = try? await joined(),
       published == nil,
       joined.hasNonDraftDocument {
      throw self.invalid("Friends with non-draft documents must be published.")
    }

    if isCompilations, born != nil || died != nil {
      throw self.invalid("Compilations must not have birth or death years.")
    }

    if died == nil, !isCompilations {
      throw self.invalid("A non-compilation friend must have a death year.")
    }

    if let died, let born, died - born < 15 {
      throw self.invalid("Death year must be at least 15 years after birth year.")
    }

    if born?.isValidEarlyQuakerYear == false || died?.isValidEarlyQuakerYear == false {
      throw self.invalid("Birth and death years must be between 1600 and 1900.")
    }

    if let joined = try? await joined() {
      if published == nil, joined.hasNonDraftDocument {
        throw self.invalid("Friends with non-draft documents must be published.")
      }

      let sorted = joined.quotes.sorted { $0.order < $1.order }
      var prev = 0
      for quote in sorted {
        if quote.order != prev + 1 {
          throw self.invalid("Quote order must be sequential, starting at 1.")
        }
        prev = quote.order
      }
    }
  }
}
