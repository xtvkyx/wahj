//
//  StarSelectionPurpose.swift
//  Wahj
//
//  Why the star screen (Wahj/StarSelectionView.swift) is open, and what its main button does.
//  In onboarding the first habit is required, so the main button adds it. When the next star
//  is chosen later (from My Sky, after a constellation is completed), the choice is already
//  saved when a star is tapped: the main button just closes the screen, and adding a habit
//  is an optional second button.
//

import Foundation

enum StarSelectionPurpose {
    case onboarding
    case nextStar

    enum MainAction: Equatable {
        case addHabit   // opens Add Habit
        case done       // closes the screen; the chosen star is already saved
    }

    var mainAction: MainAction {
        switch self {
        case .onboarding: .addHabit
        case .nextStar: .done
        }
    }

    // A second, optional "add a habit" button (only when the main button doesn't add one).
    var offersOptionalHabit: Bool {
        mainAction != .addHabit
    }
}
