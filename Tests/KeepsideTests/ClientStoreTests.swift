import XCTest
@testable import Keepside

@MainActor
final class ClientStoreTests: XCTestCase {
    private func temporaryURL() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
            .appendingPathComponent("workspace.json")
    }

    func testClientPersistsAndReloads() {
        let url = temporaryURL()
        let store = ClientStore(storageURL: url)
        store.upsertClient(ClientRecord(name: "Field Notes", status: .active))

        let reloaded = ClientStore(storageURL: url)
        XCTAssertEqual(reloaded.workspace.clients.map(\.name), ["Field Notes"])
    }

    func testDeletingClientCascadesRelatedRecords() {
        let store = ClientStore(storageURL: temporaryURL())
        let client = ClientRecord(name: "Aperture")
        store.upsertClient(client)
        store.upsertWork(WorkItem(clientID: client.id, title: "Follow up"))
        store.upsertEmail(EmailRecord(clientID: client.id, subject: "Hello"))

        store.deleteClient(client.id)

        XCTAssertTrue(store.workspace.clients.isEmpty)
        XCTAssertTrue(store.workspace.workItems.isEmpty)
        XCTAssertTrue(store.workspace.emails.isEmpty)
    }

    func testSampleWorkspaceUsesOneCanonicalClientRelationship() {
        let store = ClientStore(storageURL: temporaryURL())
        store.loadSampleWorkspace()
        let clientIDs = Set(store.workspace.clients.map(\.id))

        XCTAssertTrue(store.workspace.workItems.compactMap(\.clientID).allSatisfy(clientIDs.contains))
        XCTAssertTrue(store.workspace.emails.compactMap(\.clientID).allSatisfy(clientIDs.contains))
        XCTAssertTrue(store.workspace.contacts.allSatisfy { clientIDs.contains($0.clientID) })
    }
}
