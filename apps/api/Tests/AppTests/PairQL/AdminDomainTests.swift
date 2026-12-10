import DuetSQL
import XCTest
import XExpect

@testable import App

final class AdminDomainTests: AppTestCase, @unchecked Sendable {
  func testCreateFriendValidationError() async throws {
    let id = Friend.Id()
    let input = AdminRoute.Upsert.friend(entity: .init(
      id: id,
      description: "",
      died: 1691,
      born: 1624,
      gender: .male,
      lang: .en,
      name: "george fox",
      slug: "george-fox",
      published: nil,
    ))

    do {
      _ = try await CreateEntity.resolve(with: input, in: .authed)
      XCTFail("Expected friend validation to fail")
    } catch let error as ModelValidationError {
      let response = error.pqlError(in: Context(requestId: "friend-validation-test"))
      XCTAssertEqual(response.type, .badRequest)
      XCTAssertEqual(response.statusCode, 400)
      XCTAssertEqual(response.detail, "Invalid Friend: Name must start with an uppercase letter.")
      let json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(response))
        as? [String: Any]
      XCTAssertEqual(json?["detail"] as? String, response.detail)
    }

    let saved: Friend? = try? await self.db.find(id)
    XCTAssertNil(saved)
  }

  func testUpdateFriendValidationError() async throws {
    let friend = try await self.db.create(Friend.valid)
    let input = AdminRoute.Upsert.friend(entity: .init(
      id: friend.id,
      description: friend.description,
      died: nil,
      born: friend.born,
      gender: friend.gender,
      lang: friend.lang,
      name: friend.name,
      slug: friend.slug,
      published: friend.published,
    ))

    do {
      _ = try await UpdateEntity.resolve(with: input, in: .authed)
      XCTFail("Expected friend validation to fail")
    } catch let error as ModelValidationError {
      XCTAssertEqual(
        error.pqlError(in: Context(requestId: "friend-validation-test")).detail,
        "Invalid Friend: A non-compilation friend must have a death year.",
      )
    }

    let saved: Friend = try await self.db.find(friend.id)
    XCTAssertEqual(saved.died, friend.died)
  }

  func testCreateEditionAlsoAssociatesIsbn() async throws {
    try await self.db.create(Isbn.random) // will be assigned to new edition
    let entities = await Entities.create()
    let newId = Edition.Id()

    let output = try await CreateEntity.resolve(
      with: .edition(entity: .init(
        id: newId,
        documentId: entities.document.id,
        type: .updated,
        editor: nil,
        isDraft: false,
        paperbackOverrideSize: nil,
        paperbackSplits: nil,
      )),
      in: .authed,
    )

    expect(output).toEqual(.success)
    let edition: Edition = try await self.db.find(newId)
    let isbn = try? await Isbn.query()
      .where(.editionId == edition.id)
      .first(in: self.db)
    expect(isbn).not.toBeNil()
  }
}
