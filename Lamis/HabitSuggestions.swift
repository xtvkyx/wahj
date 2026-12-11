//
//  HabitSuggestions.swift
//  Wahj
//
//  First-habit suggestions in Add Habit (Phase 3, Stage B): a few common habits to start with.
//  Tapping one fills in the name and icon; everything stays editable. The icons are from
//  Add Habit's own icon list.
//

import Foundation

struct HabitSuggestion: Identifiable, Equatable {
    let title: String
    let icon: String
    var id: String { icon }
}

enum HabitSuggestions {
    static var all: [HabitSuggestion] {
        [
            HabitSuggestion(title: String(localized: "قراءة ١٠ صفحات"), icon: "book"),
            HabitSuggestion(title: String(localized: "مشي ٢٠ دقيقة"), icon: "figure.walk"),
            HabitSuggestion(title: String(localized: "شرب ٨ أكواب ماء"), icon: "waterbottle"),
            HabitSuggestion(title: String(localized: "نوم بدري"), icon: "bed.double"),
        ]
    }
}
