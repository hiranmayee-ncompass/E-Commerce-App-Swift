//
//  WishlistViewController.swift
//  e-commerce-shop
//
//  Created by Hiranmayee Mishra on 22/01/25.
//
//
import UIKit
import CoreData

class WishlistViewController: UIViewController {
    
    var collectionView: UICollectionView!
    private var fetchedResultsController: NSFetchedResultsController<Product>!
    private var productService = ProductService()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupGradientBackground()
        setupCollectionView()
        setupBackButton()
        setupFetchedResultsController()
        performFetchAndRefreshView()
    }
    
    //MARK: - Setup Methods
    private func setupGradientBackground() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [UIColor.systemBlue.cgColor, UIColor.white.cgColor]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        gradientLayer.frame = view.bounds
        
        let backgroundView = UIView(frame: view.bounds)
        backgroundView.layer.insertSublayer(gradientLayer, at: 0)
        view.addSubview(backgroundView)
        view.sendSubviewToBack(backgroundView)
    }
    
    private func setupBackButton() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "arrow.left"),
            style: .plain,
            target: self,
            action: #selector(backButtonTapped)
        )
        navigationItem.leftBarButtonItem?.tintColor = .white
    }
    
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        let spacing: CGFloat = 16
        let totalSpacing = spacing * 3
        let itemWidth = (view.frame.width - totalSpacing) / 2
        
        layout.itemSize = CGSize(width: itemWidth, height: itemWidth + 50)
        layout.sectionInset = UIEdgeInsets(top: spacing, left: spacing, bottom: spacing, right: spacing)
        layout.minimumLineSpacing = spacing
        layout.minimumInteritemSpacing = spacing
        
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(UINib(nibName: "ProductCell", bundle: nil), forCellWithReuseIdentifier: "ProductCell")
        view.addSubview(collectionView)
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupEmptyWishlistLabel() {
        let emptyWishlistLabel = UILabel()
        emptyWishlistLabel.tag = 999
        emptyWishlistLabel.text = "Your wishlist is empty."
        emptyWishlistLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        emptyWishlistLabel.textColor = .white
        emptyWishlistLabel.textAlignment = .center
        emptyWishlistLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(emptyWishlistLabel)
        
        NSLayoutConstraint.activate([
            emptyWishlistLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyWishlistLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func removeEmptyWishlistLabel() {
        view.viewWithTag(999)?.removeFromSuperview()
    }
    
    //MARK: - Data Fetchers
    private func setupFetchedResultsController() {
        fetchedResultsController = CoreDataManager.shared.configureFetchedResultsController(
            for: Product.self,
            sortKey: "title",
            predicate: NSPredicate(format: "isWishlist == true"),
            delegate: self
        )
    }
    
    private func performFetchAndRefreshView() {
        do {
            try fetchedResultsController.performFetch()
            collectionView.reloadData()
        } catch {
            print("Failed to fetch wishlist products: \(error)")
        }
    }
}

// MARK: - UICollectionViewDataSource
extension WishlistViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        let count = fetchedResultsController.fetchedObjects?.count ?? 0
        
        if count == 0 {
            setupEmptyWishlistLabel()
        } else {
            removeEmptyWishlistLabel()
        }
        return count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ProductCell", for: indexPath) as! ProductCell
        let product = fetchedResultsController.object(at: indexPath)
        let productModel = product.toProductModel()
        
        cell.configure(with: productModel, productService: productService)
        cell.onWishlistToggle = { [weak self] updatedProductModel in
            guard let self = self else { return }
            product.isWishlist = updatedProductModel.isWishlist
            CoreDataManager.shared.saveContext()
        }
        cell.onAddToCart = { [weak self] updatedProductModel in
            guard let self = self else { return }
            product.isInCart = updatedProductModel.isInCart
            CoreDataManager.shared.saveContext()
        }
        return cell
    }
}

// MARK: - NSFetchedResultsControllerDelegate
extension WishlistViewController : NSFetchedResultsControllerDelegate, FetchedResultsControllerCollectionHandler {
    
    func controller(
        _ controller: NSFetchedResultsController<NSFetchRequestResult>,
        didChange anObject: Any,
        at indexPath: IndexPath?,
        for type: NSFetchedResultsChangeType,
        newIndexPath: IndexPath?
    ) {
        handleCollectionChange(controller, didChange: anObject, at: indexPath, for: type, newIndexPath: newIndexPath)
    }
    
    func controllerWillChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
    }
    
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
    }
}
