import Testing
@testable import MinutesCore

struct PersonNamesTests {
    @Test("Names derived from addresses")
    func fromEmail() {
        #expect(PersonNames.fromEmail("ana.lopez@stripe.com") == "Ana Lopez")
        #expect(PersonNames.fromEmail("mailto:John_Doe2+tag@apple.com") == "John Doe")
        #expect(PersonNames.fromEmail("synergy@example.com") == "Synergy")
        #expect(PersonNames.fromEmail("  ") == "Unknown")
    }

    @Test("Placeholder detection and upgrade")
    func placeholders() {
        #expect(PersonNames.isPlaceholder("Synergy", emails: ["synergy@example.com"]))
        #expect(PersonNames.isPlaceholder(" synergy@example.com ", emails: ["synergy@example.com"]))
        #expect(PersonNames.isPlaceholder("Unknown invitee", emails: []))
        #expect(!PersonNames.isPlaceholder("Sam Lee", emails: ["synergy@example.com"]))
        let placeholder = Person(id: "p", displayName: "Synergy", emails: ["synergy@example.com"])
        #expect(PersonNames.upgrade(placeholder, to: "  Sam Lee ") == "Sam Lee")
        #expect(PersonNames.upgrade(placeholder, to: "SYNERGY") == nil)
        #expect(PersonNames.upgrade(placeholder, to: "") == nil)
        #expect(PersonNames.upgrade(Person(id: "q", displayName: "Sam Lee", emails: ["synergy@example.com"]), to: "Someone") == nil)
        // The address being assigned counts even before the person carries it.
        #expect(PersonNames.upgrade(Person(id: "r", displayName: "Kai", emails: []), to: "Kai Moss", email: "kai@example.com") == "Kai Moss")
    }
}
