//
//  Product+CoreDataProperties.swift
//  e-commerce-shop
//
//  Created by Hiranmayee Mishra on 22/01/25.
//
//

import Foundation
import CoreData


extension Product {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Product> {
        return NSFetchRequest<Product>(entityName: "Product")
    }

    @NSManaged public var id: Int64
    @NSManaged public var title: String?
    @NSManaged public var price: Double
    @NSManaged public var productDescription: String?
    @NSManaged public var category: String?
    @NSManaged public var image: String?
    @NSManaged public var rate: Double
    @NSManaged public var count: Int64
    @NSManaged public var isWishlist: Bool
    @NSManaged public var isInCart: Bool
    @NSManaged public var quantity: Int64

}

extension Product : Identifiable {

}
