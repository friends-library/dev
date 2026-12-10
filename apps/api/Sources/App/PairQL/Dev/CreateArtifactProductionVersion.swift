import PairQL

struct CreateArtifactProductionVersion: Pair {
  static let auth: Scope = .mutateArtifactProductionVersions

  struct Input: PairInput {
    var version: String
  }

  struct Output: PairOutput {
    var id: ArtifactProductionVersion.Id
  }
}

extension CreateArtifactProductionVersion: Resolver {
  static func resolve(with input: Input, in context: AuthedContext) async throws -> Output {
    try context.verify(self.auth)
    let apf = ArtifactProductionVersion(version: .init(input.version))
    try await apf.validate()
    try await context.db.create(apf)
    return Output(id: apf.id)
  }
}
