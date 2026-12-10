extension EditionChapter {
  func validate() async throws {
    if order < 1 || order > 300 {
      throw self.invalid("Order must be between 1 and 300.")
    }

    if !shortHeading.firstLetterIsUppercase {
      throw self.invalid("Short heading must start with an uppercase letter.")
    }

    if sequenceNumber == nil, nonSequenceTitle == nil {
      throw self.invalid("A sequence number or non-sequence title is required.")
    }

    if let seqNum = sequenceNumber, seqNum < 1 || seqNum > 200 {
      throw self.invalid("Sequence number must be between 1 and 200.")
    }

    if let nsTitle = nonSequenceTitle, !nsTitle.firstLetterIsUppercase {
      throw self.invalid("Non-sequence title must start with an uppercase letter.")
    }
  }
}
