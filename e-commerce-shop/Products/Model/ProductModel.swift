//
//  ProductModel.swift
//  e-commerce-shop
//
//  Created by Hiranmayee Mishra on 21/01/25.
//
import Foundation

struct ProductModel: Codable {
    let id: Int
    let title: String
    let price: Double
    let productDescription: String
    let category: String
    let image: String
    let rating: Rating
    var isWishlist: Bool = false
    var isInCart: Bool = false
    var quantity: Int = 1
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case price
        case productDescription = "description" // Maps JSON `description` to `productDescription`
        case category
        case image
        case rating
    }
}
