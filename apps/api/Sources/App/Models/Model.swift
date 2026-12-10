import DuetSQL
import Foundation
import NIO
import Tagged
import Vapor

extension Model {
  static var isPreloaded: Bool {
    switch tableName {
    case Friend.tableName,
         FriendQuote.tableName,
         FriendResidence.tableName,
         FriendResidenceDuration.tableName,
         Document.tableName,
         DocumentTag.tableName,
         RelatedDocument.tableName,
         Edition.tableName,
         EditionImpression.tableName,
         EditionChapter.tableName,
         Audio.tableName,
         AudioPart.tableName,
         Isbn.tableName:
      true
    default:
      false
    }
  }
}

struct ModelValidationError: Error, Equatable {
  let message: String
}

protocol ApiModel: Model, Equatable {
  func validate() async throws
  func isValid() async -> Bool
}

extension ApiModel {
  func invalid(_ reason: String) -> ModelValidationError {
    let message = "Invalid \(Self.self): \(reason)"
    get(dependency: \.logger).warning("\(message)")
    return ModelValidationError(message: message)
  }

  func validate() async throws {}

  func isValid() async -> Bool {
    do {
      try await self.validate()
      return true
    } catch {
      return false
    }
  }
}

protocol DirectoryPathable {
  var directoryPath: String { get }
}
