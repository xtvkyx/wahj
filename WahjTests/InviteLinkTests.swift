//
//  InviteLinkTests.swift
//  WahjTests
//
//  Invite links: the shared https link (Universal Link), the wahj:// links already sent,
//  and the older web links all lead to the same invite code; anything else is ignored.
//

import Foundation
import LinkPresentation
import Testing
import UIKit
@testable import Wahj

@MainActor
struct InviteLinkTests {
    private let code = "ABCDE12345FGHJK67890"

    @Test func sharedLinkIsHTTPSOnTheInviteSite() {
        let link = InviteCode.webLink(for: code)
        #expect(link.absoluteString == "https://\(InviteCode.webHost)/i/\(code)")
        #expect(link.scheme == "https")
    }

    @Test func sharedLinkOpensTheInvite() {
        #expect(InviteCode.from(url: InviteCode.webLink(for: code)) == code)
    }

    // New invites are shared on wahj.link (the Ghhaidaa/wahj-site repository).
    @Test func sharedLinkIsOnWahjLink() {
        #expect(InviteCode.webLink(for: code).absoluteString == "https://wahj.link/i/\(code)")
    }

    // Invites sent before this change keep working.
    @Test func existingAppLinksStillWork() {
        #expect(InviteCode.from(url: InviteCode.appLink(for: code)) == code)
        #expect(InviteCode.from(url: URL(string: "https://wahj-app.netlify.app/i/\(code)")!) == code)
        #expect(InviteCode.from(url: URL(string: "https://xtvkyx.github.io/i/\(code)")!) == code)
        #expect(InviteCode.from(url: URL(string: "https://wahj-ad44b.web.app/i/\(code)")!) == code)
    }

    @Test func otherLinksAreIgnored() {
        #expect(InviteCode.from(url: URL(string: "https://example.com/i/\(code)")!) == nil)
        #expect(InviteCode.from(url: URL(string: "http://\(InviteCode.webHost)/i/\(code)")!) == nil)
        #expect(InviteCode.from(url: URL(string: "https://\(InviteCode.webHost)/x/\(code)")!) == nil)
        #expect(InviteCode.from(url: URL(string: "https://\(InviteCode.webHost)/i/SHORT")!) == nil)
    }

    // What's really sent (Copy, WhatsApp, Messages…) and the share sheet's preview both use
    // the https link, never wahj://; the preview has a title and Wahj's icon.
    @Test func sharedContentAndPreviewUseHTTPS() {
        let invite = InviteSummary(code: code, journeyId: "J", inviterUid: "U", inviterName: "Lamis",
                                   habitTitle: "Water", habitIcon: "drop", habitDays: Array(0...6),
                                   constellationIndex: 0, expiresAt: .now.addingTimeInterval(3600), revoked: false)
        let item = InviteItem(invite: invite)
        let sheet = UIActivityViewController(activityItems: [item], applicationActivities: nil)
        for activity: UIActivity.ActivityType? in [.copyToPasteboard, .message, nil] {
            let sent = item.activityViewController(sheet, itemForActivityType: activity) as? String
            #expect(sent?.contains(InviteCode.webLink(for: code).absoluteString) == true)
            #expect(sent?.contains("wahj://") == false)
        }
        let preview = item.activityViewControllerLinkMetadata(sheet)
        #expect(preview?.originalURL?.scheme == "https")
        #expect(preview?.title?.isEmpty == false)
        #expect(preview?.iconProvider != nil)
        // Full size: the share sheet draws a small icon at its own size on a white tile (Build 5).
        let icon = UIImage(named: "InviteIcon")
        #expect(icon != nil)
        #expect((icon?.size.width ?? 0) * (icon?.scale ?? 0) >= 512)
    }

    // The message has the code and the instructions, then the https link.
    @Test func messageHasCodeInstructionsAndLink() {
        let invite = InviteSummary(code: code, journeyId: "J", inviterUid: "U", inviterName: "Lamis",
                                   habitTitle: "Water", habitIcon: "drop", habitDays: Array(0...6),
                                   constellationIndex: 0, expiresAt: .now.addingTimeInterval(3600), revoked: false)
        let item = InviteItem(invite: invite)
        #expect(item.url == InviteCode.webLink(for: code))
        #expect(item.text.contains(InviteCode.formatted(code)))
        #expect(item.text.contains("Water"))
    }
}
