//
//  CardDisplay.swift
//  HiGrow
//
//  Created by Walker Valentinus Simanjuntak on 12/06/26.
//

import Foundation

protocol CardDisplayItem {
    var desc: String { get }
    var isChecked: Bool { get set }
}

struct checklistTodo: CardDisplayItem, Identifiable {
    let id = UUID()
    let imageName: String?
    let title: String?
    let desc: String
    var isChecked: Bool = false

    init(imageName: String? = nil, title: String? = nil, desc: String, isChecked: Bool = false) {
        self.imageName = imageName
        self.title = title
        self.desc = desc
        self.isChecked = isChecked
    }
}
