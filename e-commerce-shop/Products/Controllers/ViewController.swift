//
//  ViewController.swift
//  e-commerce-shop
//
//  Created by Hiranmayee Mishra on 21/01/25.
//
//
import UIKit
import CoreData

class ViewController: UIViewController {
    
// MARK: - Variables
    public var collectionView: UICollectionView!
    private var fetchedResultsController: NSFetchedResultsController<Product>!
    private var currentFilter: FilterType?
    private let productService = ProductService()
    private let productViewModel = ProductViewModel()
    private let segmentedControl = ViewController.createSegmentedControl()
    private let floatingButton = ViewController.createFloatingButton()
    private let dropdownMenuView = ViewController.createDropdownMenu()
    private let filterByRatingButton = ViewController.createDropdownButton(title: "Filter by Rating")
    private let filterByPriceButton = ViewController.createDropdownButton(title: "Filter by Price")
    
// MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
        setupBackground()
        setupSegmentedControl()
        setupCollectionView()
        setupFloatingButton()
        setupFetchedResultsController()
        fetchData()
    }
    
// MARK: - Actions
    @objc private func toggleDropdownMenu() {
        UIView.animate(withDuration: 0.3) {
            self.dropdownMenuView.isHidden.toggle()
        }
    }
    
    @objc private func filterByRating() {
        dropdownMenuView.isHidden = true
        applyFilter(using: .rating)
    }
    
    @objc private func filterByPrice() {
        dropdownMenuView.isHidden = true
        applyFilter(using: .price)
    }
    
    @objc private func cartButtonTapped() {
        let cartVC = CartViewController()
        cartVC.title = "Cart"
        navigationController?.pushViewController(cartVC, animated: true)
    }
    
    @objc private func wishlistButtonTapped() {
        let wishlistVC = WishlistViewController()
        wishlistVC.title = "Wishlist"
        navigationController?.pushViewController(wishlistVC, animated: true)
    }
    
    @objc private func segmentedControlValueChanged(_ sender: UISegmentedControl) {
        let category = sender.titleForSegment(at: sender.selectedSegmentIndex) ?? "All"
        fetchedResultsController.fetchRequest.predicate = ProductPredicateFactory.predicate(for: category)
        performFetchAndRefreshView()
    }
    
// MARK: - Setup Methods
    private func applyFilter(using filterType: FilterType) {
        guard currentFilter != filterType else {
            print("Already filtered by \(filterType). Skipping reload.")
            return
        }
        let sortDescriptor = FilterModel.sortDescriptor(for: filterType)
        fetchedResultsController.fetchRequest.sortDescriptors = [sortDescriptor]
        currentFilter = filterType
        performFetchAndRefreshView()
    }
    
    private func updateCollectionView(with filteredProducts: [ProductModel]) {
        fetchedResultsController.fetchRequest.predicate = nil // Clear the predicate to fetch all
        performFetchAndRefreshView()
        
        let sortedProducts = fetchedResultsController.fetchedObjects?.sorted { lhs, rhs in
            if filteredProducts.firstIndex(where: { $0.id == Int(lhs.id) }) ?? 0 <
                filteredProducts.firstIndex(where: { $0.id == Int(rhs.id) }) ?? 0 {
                return true
            }
            return false
        }
        guard let products = sortedProducts else { return }
        collectionView.reloadData()
    }
}


// MARK: - Data Fetchers
extension ViewController {
    
    private func fetchData() {
        if CoreDataManager.shared.isCoreDataEmpty(for: "Product") {
            fetchAPIData()
        } else {
            performFetchAndRefreshView()
        }
    }
    
    private func fetchAPIData() {
        productService.fetchProducts { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    self?.performFetchAndRefreshView()
                case .failure(let error):
                    print("Error fetching products: \(error)")
                }
            }
        }
    }
    
    private func performFetchAndRefreshView() {
        do {
            try fetchedResultsController.performFetch()
            collectionView.performBatchUpdates({
                collectionView.reloadSections(IndexSet(integer: 0))
            }, completion: nil)
        } catch {
            print("Failed to fetch products: \(error)")
        }
    }
    
// MARK: - Setup Methods
    
    private func setupFetchedResultsController() {
        fetchedResultsController = CoreDataManager.shared.configureFetchedResultsController(for: Product.self, sortKey: "title", delegate: self)
    }
}

// MARK: - NSFetchedResultsControllerDelegate

extension ViewController: NSFetchedResultsControllerDelegate, FetchedResultsControllerCollectionHandler {
    func controller(_ controller: NSFetchedResultsController<NSFetchRequestResult>,
                    didChange anObject: Any,
                    at indexPath: IndexPath?,
                    for type: NSFetchedResultsChangeType,
                    newIndexPath: IndexPath?) {
        handleCollectionChange(controller, didChange: anObject, at: indexPath, for: type, newIndexPath: newIndexPath)
    }
    
    func controllerWillChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        collectionView.performBatchUpdates(nil, completion: nil)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout and UICollectionViewDataSource

extension ViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return fetchedResultsController.fetchedObjects?.count ?? 0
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

// MARK: - Views Setup

extension ViewController {
    
    private func setupSegmentedControl() {
        view.addSubview(segmentedControl)
        segmentedControl.addTarget(self, action: #selector(segmentedControlValueChanged(_:)), for: .valueChanged)
        
        NSLayoutConstraint.activate([
            segmentedControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            segmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 14),
            segmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -14),
            segmentedControl.heightAnchor.constraint(equalToConstant: 32)
        ])
    }
    
    private func setupFloatingButton() {
        view.addSubview(floatingButton)
        view.addSubview(dropdownMenuView)
        
        dropdownMenuView.addSubview(filterByRatingButton)
        dropdownMenuView.addSubview(filterByPriceButton)
        
        floatingButton.addTarget(self, action: #selector(toggleDropdownMenu), for: .touchUpInside)
        filterByRatingButton.addTarget(self, action: #selector(filterByRating), for: .touchUpInside)
        filterByPriceButton.addTarget(self, action: #selector(filterByPrice), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            floatingButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            floatingButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            floatingButton.widthAnchor.constraint(equalToConstant: 120),
            floatingButton.heightAnchor.constraint(equalToConstant: 50),
            
            dropdownMenuView.trailingAnchor.constraint(equalTo: floatingButton.trailingAnchor),
            dropdownMenuView.bottomAnchor.constraint(equalTo: floatingButton.topAnchor, constant: -10),
            dropdownMenuView.widthAnchor.constraint(equalToConstant: 150),
            
            filterByRatingButton.topAnchor.constraint(equalTo: dropdownMenuView.topAnchor, constant: 10),
            filterByRatingButton.leadingAnchor.constraint(equalTo: dropdownMenuView.leadingAnchor, constant: 10),
            filterByRatingButton.trailingAnchor.constraint(equalTo: dropdownMenuView.trailingAnchor, constant: -10),
            filterByRatingButton.heightAnchor.constraint(equalToConstant: 40),
            
            filterByPriceButton.topAnchor.constraint(equalTo: filterByRatingButton.bottomAnchor, constant: 10),
            filterByPriceButton.leadingAnchor.constraint(equalTo: dropdownMenuView.leadingAnchor, constant: 10),
            filterByPriceButton.trailingAnchor.constraint(equalTo: dropdownMenuView.trailingAnchor, constant: -10),
            filterByPriceButton.heightAnchor.constraint(equalToConstant: 40),
            filterByPriceButton.bottomAnchor.constraint(equalTo: dropdownMenuView.bottomAnchor, constant: -10)
        ])
    }
    
    
    private func setupNavigationBar() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.systemBlue
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.boldSystemFont(ofSize: 20)
        ]
        
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        
        let logoImageView = UIImageView(image: UIImage(named: "logo"))
        logoImageView.contentMode = .scaleAspectFit
        logoImageView.translatesAutoresizingMaskIntoConstraints = false
        logoImageView.widthAnchor.constraint(equalToConstant: 30).isActive = true
        logoImageView.heightAnchor.constraint(equalToConstant: 30).isActive = true
        
        let titleLabel = UILabel()
        titleLabel.text = "SwiftShop"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView(arrangedSubviews: [logoImageView, titleLabel])
        stackView.axis = .horizontal
        stackView.spacing = 8
        stackView.alignment = .center
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: stackView)
        
        let cartButton = UIBarButtonItem(image: UIImage(systemName: "cart"), style: .plain, target: self, action: #selector(cartButtonTapped))
        cartButton.tintColor = .white
        
        let wishlistButton = UIBarButtonItem(image: UIImage(systemName: "heart"), style: .plain, target: self, action: #selector(wishlistButtonTapped))
        wishlistButton.tintColor = .white
        
        navigationItem.rightBarButtonItems = [cartButton, wishlistButton]
    }
    
    private func setupBackground() {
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
    
    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        let spacing: CGFloat = 16
        let totalSpacing = spacing * 3
        let itemWidth = (view.frame.width - totalSpacing) / 2
        
        layout.itemSize = CGSize(width: itemWidth, height: 220)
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
            collectionView.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 16),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}
