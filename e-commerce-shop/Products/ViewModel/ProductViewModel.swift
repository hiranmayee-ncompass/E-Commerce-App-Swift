//
//  ProductViewModel.swift
//  e-commerce-shop
//
//  Created by Hiranmayee Mishra on 21/01/25.
//
//
import Foundation
import CoreData

class ProductViewModel: NSObject {
    private let productService = ProductService()
    private var fetchedResultsController: NSFetchedResultsController<Product>!
    var filteredProducts: [ProductModel] = []
    var onProductsUpdated: (() -> Void)?
    
    override init() {
        super.init()
        setupFetchedResultsController()
    }
    
// MARK: - Setup Methods
    private func setupFetchedResultsController() {
        fetchedResultsController = CoreDataManager.shared.configureFetchedResultsController(for: Product.self, sortKey: "title", delegate: self)
        performFetch()
    }
    
    private func performFetch() {
        do {
            try fetchedResultsController.performFetch()
            updateFilteredProducts()
        } catch {
            print("Failed to perform fetch: \(error)")
        }
    }
    
// MARK: - Data Handling
    func fetchAllProducts() {
        if fetchedResultsController.fetchedObjects?.isEmpty ?? true {
            fetchProductsFromAPI()
        }
    }
    
    public func fetchProductsFromAPI() {
        productService.fetchProducts { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let products):
                    self?.onProductsUpdated?()
                case .failure(let error):
                    print("Error fetching products from API: \(error)")
                }
            }
        }
    }
    
    func filterProducts(by category: String) {
        let predicate = ProductPredicateFactory.predicate(for: category)
        fetchedResultsController.fetchRequest.predicate = predicate
        performFetch()
    }
    
    private func updateFilteredProducts() {
        guard let fetchedObjects = fetchedResultsController.fetchedObjects else { return }
        filteredProducts = fetchedObjects.map { $0.toProductModel() }
        onProductsUpdated?()
    }
    
    func updateWishlist(for updatedProduct: ProductModel) {
        updateProductAttribute(for: updatedProduct.id, key: "isWishlist", value: updatedProduct.isWishlist)
    }
    
    func updateCart(for updatedProduct: ProductModel) {
        updateProductAttribute(for: updatedProduct.id, key: "isInCart", value: updatedProduct.isInCart)
    }
    
    private func updateProductAttribute(for id: Int, key: String, value: Bool) {
        productService.updateProductAttribute(id: id, key: key, value: value)
    }
    
    public func isCoreDataEmpty() -> Bool {
        return CoreDataManager.shared.isCoreDataEmpty(for: "Product")
    }
}

// MARK: - NSFetchedResultsControllerDelegate
extension ProductViewModel : NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        updateFilteredProducts()
    }
}

// MARK: - ProductPredicateFactory
struct ProductPredicateFactory {
    static func predicate(for category: String) -> NSPredicate? {
        switch category.lowercased() {
        case "all": return nil
        case "clothing": return NSPredicate(format: "category ==[c] %@ OR category ==[c] %@", "men's clothing", "women's clothing")
        case "jewellery": return NSPredicate(format: "category ==[c] %@", "jewelery")
        default: return NSPredicate(format: "category ==[c] %@", category)
        }
    }
}
