//
//  SystemShare.swift
//  Wahj
//
//  Shows iOS's share sheet (UIActivityViewController) directly with UIKit, from the
//  top-most screen of the app, instead of inside a SwiftUI `.sheet`.
//
//  Why: inside a SwiftUI sheet it depended on SwiftUI state. When the Friends screen
//  underneath was rebuilt (e.g. the first journey appearing right after it's created),
//  or when the share sheet dismissed itself after Copy or WhatsApp, the two could get out of
//  step and the sheet would appear and disappear. Presented by UIKit, it stays until the
//  person finishes or cancels, and `completion` runs exactly once.
//

import UIKit

@MainActor
enum SystemShare {
    static func present(items: [Any], completion: @escaping (_ completed: Bool) -> Void = { _ in }) {
        guard let presenter = topViewController() else {
            completion(false)
            return
        }
        let sheet = UIActivityViewController(activityItems: items, applicationActivities: nil)
        sheet.completionWithItemsHandler = { _, completed, _, _ in
            completion(completed)
        }
        // iPad shows it as a popover: anchor it to the middle of the screen.
        if let popover = sheet.popoverPresentationController {
            popover.sourceView = presenter.view
            popover.sourceRect = CGRect(x: presenter.view.bounds.midX, y: presenter.view.bounds.midY,
                                        width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        presenter.present(sheet, animated: true)
    }

    // The screen currently on top (following presented screens) in the active window.
    private static func topViewController() -> UIViewController? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let window = scenes.first { $0.activationState == .foregroundActive }?.keyWindow
            ?? scenes.first?.keyWindow
        var top = window?.rootViewController
        while let presented = top?.presentedViewController, !presented.isBeingDismissed {
            top = presented
        }
        return top
    }
}
