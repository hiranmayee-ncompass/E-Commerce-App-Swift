//
//  ProductService.swift
//  e-commerce-shop
//
//  Created by Hiranmayee Mishra on 21/01/25.
//
//
import Foundation
import CoreData
import Alamofire

class ProductService {
    
    func fetchProducts(completion: @escaping (Result<[Product], Error>) -> Void) {
        let urlString = "https://fakestoreapi.com/products"
        
        AF.request(urlString).validate().responseData { response in
            switch response.result {
            case .success(let data):
                do {
                    let productModels = try JSONDecoder().decode([ProductModel].self, from: data)
                    print("Fetched \(productModels.count) products from API")
                    self.saveProductsToCoreData(productModels: productModels)
                    
                    let products = self.fetchProductsFromCoreData()
                    print("Fetched \(products.count) products from Core Data after saving")
                    completion(.success(products))
                } catch {
                    print("Error decoding products: \(error)")
                    completion(.failure(error))
                }
                
            case .failure(let error):
                print("Error fetching products from API: \(error)")
                completion(.failure(error))
            }
        }
    }
    
    private func saveProductsToCoreData(productModels: [ProductModel]) {
        let context = CoreDataManager.shared.context
        
        // Remove existing products
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = NSFetchRequest(entityName: "Product")
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        do {
            try context.execute(deleteRequest)
            print("Cleared existing products from Core Data")
        } catch {
            print("Failed to clear existing products: \(error)")
        }
        
        for productModel in productModels {
            let product = Product(context: context)
            product.id = Int64(productModel.id)
            product.title = productModel.title
            product.price = productModel.price
            product.productDescription = productModel.productDescription
            product.category = productModel.category
            product.image = productModel.image
            product.rate = productModel.rating.rate
            product.count = Int64(productModel.rating.count)
            product.isWishlist = productModel.isWishlist
            product.isInCart = productModel.isInCart
            product.quantity = Int64(productModel.quantity)
        }
        
        do {
            try CoreDataManager.shared.context.save()
            print("Saved \(productModels.count) products to Core Data")
        } catch {
            print("Error saving products to Core Data: \(error)")
        }
    }
    
    func fetchProductsFromCoreData() -> [Product] {
        let context = CoreDataManager.shared.context
        let fetchRequest: NSFetchRequest<Product> = Product.fetchRequest()
        
        do {
            let products = try context.fetch(fetchRequest)
            print("Fetched \(products.count) products from Core Data")
            return products
        } catch {
            print("Failed to fetch products from Core Data: \(error)")
            return []
        }
    }
    
    func fetchProductImage(from url: URL, completion: @escaping (Result<UIImage, Error>) -> Void) {
        AF.request(url).responseData { response in
            switch response.result {
            case .success(let data):
                if let image = UIImage(data: data) {
                    completion(.success(image))
                } else {
                    completion(.failure(NSError(domain: "ImageConversionError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to convert data to UIImage"])))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
extension ProductService {
    func updateProductAttribute(id: Int, key: String, value: Bool) {
        let fetchRequest: NSFetchRequest<Product> = Product.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %d", id)

        do {
            let context = CoreDataManager.shared.context
            if let product = try context.fetch(fetchRequest).first {
                product.setValue(value, forKey: key)
                try context.save()
            }
        } catch {
            print("Failed to update \(key) in Core Data: \(error)")
        }
    }
}
