import Foundation

/// Names Minutes makes up for a person when it knows only an address.
///
/// A calendar invitee with no display name (Google sends none for the
/// calendar's own account) becomes a person named after the address's local
/// part: `synergy@example.com` -> "Synergy". That name is a placeholder, not
/// something anyone confirmed, so a real name for the same address — a speaker
/// named on the review screen or over the control socket, or an invitee that
/// arrives with a name — replaces it. A name someone typed or a calendar gave
/// is never replaced this way.
public enum PersonNames {
    /// "ana.lopez@stripe.com" -> "Ana Lopez", "john_doe2@apple.com" -> "John Doe".
    public static func fromEmail(_ rawEmail: String) -> String {
        var email = rawEmail.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if email.hasPrefix("mailto:") { email = String(email.dropFirst(7)) }
        guard !email.isEmpty, var localPart = email.components(separatedBy: "@").first, !localPart.isEmpty else {
            return "Unknown"
        }
        // Strip sub-addressing / plus-addressing tags (e.g. user+tag@domain.com -> user)
        if let base = localPart.components(separatedBy: "+").first, !base.isEmpty {
            localPart = base
        }
        let tokens = localPart.components(separatedBy: CharacterSet(charactersIn: "._-")).filter { !$0.isEmpty }
        if tokens.isEmpty { return localPart.capitalized }
        return tokens.map { token -> String in
            // Remove trailing numbers if any (e.g. "john2")
            let stripped = token.trimmingCharacters(in: .decimalDigits)
            if stripped.isEmpty { return token }
            return stripped.prefix(1).uppercased() + stripped.dropFirst().lowercased()
        }.joined(separator: " ")
    }

    /// Placeholder names given to an invitee nobody named.
    static let genericPlaceholders: Set<String> = ["", "unknown", "unknown invitee", "invitee"]

    /// True when `name` is only what Minutes would make up for these addresses:
    /// blank, a generic placeholder, one of the addresses itself, or the name
    /// derived from one of them.
    public static func isPlaceholder(_ name: String, emails: [String]) -> Bool {
        let key = normalized(name)
        if genericPlaceholders.contains(key) { return true }
        return emails.contains { email in
            let address = email.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !address.isEmpty else { return false }
            return key == normalized(address) || key == normalized(fromEmail(address))
        }
    }

    /// The name `person` should carry once `name` is known for it: `name` when
    /// the person's current name is a placeholder and `name` is not one
    /// (judged against the person's addresses and `email`), otherwise nil
    /// (keep the current name).
    public static func upgrade(_ person: Person, to name: String, email: String? = nil) -> String? {
        let candidate = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let emails = person.emails + (email.map { [$0] } ?? [])
        guard !candidate.isEmpty,
              normalized(candidate) != normalized(person.displayName),
              isPlaceholder(person.displayName, emails: emails),
              !isPlaceholder(candidate, emails: emails) else { return nil }
        return candidate
    }

    private static func normalized(_ s: String) -> String {
        s.split(whereSeparator: \.isWhitespace).joined(separator: " ").lowercased()
    }
}
