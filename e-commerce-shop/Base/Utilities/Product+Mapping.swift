//
//  Product+Mapping.swift
//  e-commerce-shop
//
//  Created by Hiranmayee Mishra on 27/01/25.
//

import Foundation

extension Product {
    func toProductModel() -> ProductModel {
        return ProductModel(
            id: Int(self.id),
            title: self.title ?? "",
            price: self.price,
            productDescription: self.productDescription ?? "",
            category: self.category ?? "",
            image: self.image ?? "",
            rating: Rating(rate: self.rate, count: Int(self.count)),
            isWishlist: self.isWishlist,
            isInCart: self.isInCart,
            quantity: Int(self.quantity)
        )
    }
}
