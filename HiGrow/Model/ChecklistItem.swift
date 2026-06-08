//
//  ChecklistItem.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 07/06/26.
//

import Foundation

struct ChecklistTemplate: Identifiable {
    let id = UUID()
    let imageName: String?
    let title: String
    let description: String
}

struct ChecklistItem: Identifiable {
    let id = UUID()
    let imageName: String?
    let title: String
    let description: String
    var isChecked: Bool

    init(
        imageName: String? = nil,
        title: String,
        description: String,
        isChecked: Bool = false
    ) {
        self.imageName = imageName
        self.title = title
        self.description = description
        self.isChecked = isChecked
    }

    init(template: ChecklistTemplate, isChecked: Bool = false) {
        self.imageName = template.imageName
        self.title = template.title
        self.description = template.description
        self.isChecked = isChecked
    }
}
