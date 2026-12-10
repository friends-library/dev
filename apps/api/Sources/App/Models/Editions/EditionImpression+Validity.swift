extension EditionImpression {
  func validate() async throws {
    if !paperbackVolumes.allSatisfy({ $0 >= 2 && $0 <= 720 }) {
      throw self.invalid("Each paperback volume must have between 2 and 720 pages.")
    }

    if adocLength < 500 || adocLength > 5_000_000 {
      throw self.invalid("AsciiDoc length must be between 500 and 5,000,000 characters.")
    }

    if !productionToolchainRevision.rawValue.isValidGitCommitFullSha {
      throw self
        .invalid("Production toolchain revision must be a full 40-character Git commit SHA.")
    }

    if !publishedRevision.rawValue.isValidGitCommitFullSha {
      throw self.invalid("Published revision must be a full 40-character Git commit SHA.")
    }
  }
}
