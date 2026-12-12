//
//  FriendsErrorMessage.swift
//  Wahj
//
//  What the person reads when something in Friends fails: a short message in their
//  language (Arabic or English) instead of CloudKit's technical English text such as
//  "Error saving record <member> … Atomic failure". The technical details stay in the
//  Friends log (journeyTrace) for diagnosing.
//

import CloudKit
import Foundation

func friendsErrorMessage(_ error: Error) -> String {
    if let journey = error as? JourneyError {
        return journey.localizedDescription
    }
    guard let cloud = error as? CKError else {
        return String(localized: "صار خطأ، حاول مرة ثانية.")
    }
    // Several records in one request: explain the first real failure (not "atomic failure").
    if cloud.code == .partialFailure, let inner = cloud.partialErrorsByItemID?.values
        .first(where: { ($0 as? CKError)?.code != .batchRequestFailed }) {
        return friendsErrorMessage(inner)
    }
    switch cloud.code {
    case .networkUnavailable, .networkFailure:
        return byGender(male: String(localized: "ما فيه اتصال بالإنترنت. تأكد من الاتصال وحاول مرة ثانية."), female: String(localized: "ما فيه اتصال بالإنترنت. تأكدي من الاتصال وحاولي مرة ثانية."))
    case .notAuthenticated:
        return JourneyError.notSignedIn.localizedDescription
    case .quotaExceeded:
        return String(localized: "مساحة iCloud ممتلئة. فضّي مساحة من إعدادات الجوال وحاول مرة ثانية.")
    case .serviceUnavailable, .requestRateLimited, .zoneBusy:
        // iCloud says how long to wait (HTTP 429): tell the person, rounded up.
        if let wait = cloud.retryAfterSeconds, wait > 0 {
            let seconds = Int(wait.rounded(.up))
            return String(localized: "خدمة iCloud مشغولة الحين. حاول بعد \(arabicNumber(seconds)) ثانية.")
        }
        return String(localized: "خدمة iCloud مشغولة الحين. حاول بعد شوي.")
    case .unknownItem:
        return String(localized: "الدعوة أو الرحلة ما عادت موجودة.")
    case .permissionFailure:
        return String(localized: "ما عندك صلاحية لهذي الرحلة.")
    default:
        // Unexpected: a general message plus the CloudKit error number, to report it.
        return String(localized: "صار خطأ في iCloud (رمز \(cloud.code.rawValue)). حاول مرة ثانية.")
    }
}
