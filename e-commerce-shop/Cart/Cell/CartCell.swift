//
//  CartCell.swift
//  e-commerce-shop
//
//  Created by Hiranmayee Mishra on 23/01/25.
//
import UIKit
import Alamofire

class CartCell: UITableViewCell {
    
    @IBOutlet weak var productImage: UIImageView!
    @IBOutlet weak var productPrice: UILabel!
    @IBOutlet weak var removeFromCart: UIButton!
    @IBOutlet weak var productQuantity: UILabel!
    @IBOutlet weak var increaseCount: UIButton!
    @IBOutlet weak var decreaseCount: UIButton!
    
    /// Callback for handling quantity changes and remove action
    var onRemoveFromCart: ((ProductModel) -> Void)?
    var onQuantityChanged: ((Int) -> Void)?
    private var productModel: ProductModel?
    
    // MARK: - Initialization
    override func awakeFromNib() {
        super.awakeFromNib()
        print("CartCell initialized!")
        setupView()
    }
    
    // MARK: - Setup View
    private func setupView() {
        removeFromCart.layer.cornerRadius = 5
        removeFromCart.layer.masksToBounds = true
        removeFromCart.addTarget(self, action: #selector(removeFromCartTapped), for: .touchUpInside)
        increaseCount.addTarget(self, action: #selector(increaseQuantity), for: .touchUpInside)
        decreaseCount.addTarget(self, action: #selector(decreaseQuantity), for: .touchUpInside)
    }

    // MARK: - Configure Cell
    func configure(with product: ProductModel, productService: ProductService) {
        self.productModel = product
        let quantity = max(1, product.quantity)
        productPrice.text = String(format: "Price: $%.2f", product.price)
        productQuantity.text = "Qty: \(quantity)"
        productModel?.quantity = quantity
        fetchAndSetProductImage(product: product, productService: productService)
    }
    
    private func fetchAndSetProductImage(product: ProductModel, productService: ProductService){
        if let imageUrl = URL(string: product.image) {
            productService.fetchProductImage(from: imageUrl) { [weak self] result in
                DispatchQueue.main.async {
                    switch result {
                    case .success(let image):
                        self?.productImage.image = image
                    case .failure(let error):
                        print("Error fetching image: \(error)")
                    }
                }
            }
        }
    }
    
    // MARK: - Actions
    @objc private func increaseQuantity() {
        guard var product = productModel else { return }
        product.quantity += 1 // Increment the quantity
        productQuantity.text = "Qty: \(product.quantity)"
        productModel?.quantity = product.quantity
        onQuantityChanged?(product.quantity)
    }
    
    @objc private func decreaseQuantity() {
        guard var product = productModel else { return }
        if product.quantity > 1 {
            product.quantity -= 1
            productQuantity.text = "Qty: \(product.quantity)"
            productModel?.quantity = product.quantity
            onQuantityChanged?(product.quantity)
        }
    }
    
    @objc private func removeFromCartTapped() {
        guard let productModel = productModel else { return }
        onRemoveFromCart?(productModel)
    }
}

extension UIView {
    func findParentViewController() -> UIViewController? {
        var parentResponder: UIResponder? = self
        while parentResponder != nil {
            parentResponder = parentResponder?.next
            if let viewController = parentResponder as? UIViewController {
                return viewController
            }
        }
        return nil
    }
}

