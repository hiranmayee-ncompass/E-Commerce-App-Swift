//
//  ProductCell.swift
//  e-commerce-shop
//
//  Created by Hiranmayee Mishra on 22/01/25.
//
//
import Foundation
import UIKit
import Alamofire

class ProductCell: UICollectionViewCell {
    
// MARK: - Outlets
    @IBOutlet weak var productImageView: UIImageView!
    @IBOutlet weak var wishlistButton: UIButton!
    @IBOutlet weak var productTitle: UILabel!
    @IBOutlet weak var productPrice: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var addToCartButton: UIButton!
    
    private var product: ProductModel?
    var onWishlistToggle: ((ProductModel) -> Void)? // Callback to notify wishlist toggle
    var onAddToCart: ((ProductModel) -> Void)?
    
    
// MARK: - Initialization
    override func awakeFromNib() {
        super.awakeFromNib()
        print("ProductCell initialized!")
        configureView()
    }
    
    func configureView() {
        addToCartButton.layer.cornerRadius = 3
        addToCartButton.backgroundColor = UIColor.systemBlue
        addToCartButton.setTitleColor(.white, for: .normal)
        wishlistButton.setImage(UIImage(systemName: "heart.circle.fill"), for: .normal)
        wishlistButton.tintColor = .systemBlue
        
        productImageView.contentMode = .scaleAspectFit
        productImageView.layer.cornerRadius = 10
        productImageView.clipsToBounds = true
        
        layer.cornerRadius = 10
        layer.borderWidth = 1
        layer.borderColor = UIColor.systemGray5.cgColor
        layer.masksToBounds = true
        self.backgroundColor = .white
        wishlistButton.addTarget(self, action: #selector(toggleWishlist), for: .touchUpInside)
        addToCartButton.addTarget(self, action: #selector(toggleCart), for: .touchUpInside)
    }
    
// MARK: - Configuration
    func configure(with product: ProductModel, productService: ProductService) {
        // Check for outlets
        self.product = product
        productTitle.text = product.title
        productPrice.text = "Price: $\(product.price)"
        ratingLabel.text = "Rating: \(product.rating.rate) (\(product.rating.count))"
        updateWishlistButton(isWishlist: product.isWishlist)
        updateCartButton(isInCart: product.isInCart)
        fetchAndSetProductImage(product: product, productService: productService)
    }
    
    private func fetchAndSetProductImage(product: ProductModel, productService: ProductService){
        if let imageUrl = URL(string: product.image) {
            productService.fetchProductImage(from: imageUrl) { [weak self] result in
                DispatchQueue.main.async {
                    switch result {
                    case .success(let image):
                        self?.productImageView.image = image
                    case .failure(let error):
                        print("Error fetching image: \(error)")
                    }
                }
            }
        }
    }
    
    private func updateWishlistButton(isWishlist: Bool) {
        let heartImage = isWishlist ? "heart.fill" : "heart"
        let heartColor = isWishlist ? UIColor.systemRed : UIColor.systemBlue
        wishlistButton.setImage(UIImage(systemName: heartImage), for: .normal)
        wishlistButton.tintColor = heartColor
    }
    
    @objc private func toggleWishlist() {
        guard var product = product else { return }
        product.isWishlist.toggle()
        updateWishlistButton(isWishlist: product.isWishlist)
        onWishlistToggle?(product) // Notify the ViewModel
    }
    
    private func updateCartButton(isInCart: Bool) {
        let buttonTitle = isInCart ? "Added" : "Add to Cart"
        let buttonBackgroundColor = isInCart ? UIColor.systemGreen : UIColor.systemBlue
        
        addToCartButton.setTitle(buttonTitle, for: .normal)
        addToCartButton.backgroundColor = buttonBackgroundColor
        addToCartButton.titleLabel?.textAlignment = .center
    }
    
    @objc private func toggleCart() {
        guard var product = product else { return }
        product.isInCart.toggle()
        updateCartButton(isInCart: product.isInCart) // Update the UI
        onAddToCart?(product)
    }
}
