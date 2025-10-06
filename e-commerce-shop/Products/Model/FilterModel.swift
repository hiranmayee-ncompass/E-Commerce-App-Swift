//
//  FilterModel.swift
//  e-commerce-shop
//
//  Created by Hiranmayee Mishra on 24/01/25.
//
//
import Foundation
import CoreData

enum FilterType {
    case price
    case rating
}

struct FilterModel {
    static func sortDescriptor(for filterType: FilterType) -> NSSortDescriptor {
        switch filterType {
        case .price:
            return NSSortDescriptor(key: "price", ascending: true)
        case .rating:
            return NSSortDescriptor(key: "rate", ascending: true)
        }
    }
}
