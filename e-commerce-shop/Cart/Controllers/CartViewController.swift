//
//  CartViewController.swift
//  e-commerce-shop
//
//  Created by Hiranmayee Mishra on 22/01/25.
//
//
import UIKit
import CoreData

class CartViewController: UIViewController {
    
    // MARK: - Properties
    var tableView: UITableView!
    private var totalPriceLabel: UILabel!
    private var fetchedResultsController: NSFetchedResultsController<Product>!
    private var productService = ProductService()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupGradientBackground()
        setupTableView()
        setupTotalPriceLabel()
        setupBackButton()
        setupFetchedResultsController()
        performFetchAndRefreshView()
        updateTotalPrice()
    }
    // MARK: - Data Fetchers
    private func setupFetchedResultsController() {
        fetchedResultsController = CoreDataManager.shared.configureFetchedResultsController(
            for: Product.self,
            sortKey: "title",
            predicate: NSPredicate(format: "isInCart == true"),
            delegate: self
        )
    }
    
    private func performFetchAndRefreshView() {
        do {
            try fetchedResultsController.performFetch()
            tableView.reloadData()
        } catch {
            print("Failed to fetch cart products: \(error)")
        }
    }
    
    private func updateTotalPrice() {
        guard let products = fetchedResultsController.fetchedObjects else { return }
        let totalPrice = products.reduce(0) { $0 + ($1.price * Double($1.quantity)) }
        totalPriceLabel.text = String(format: "Total: $%.2f", totalPrice)
    }
    
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    // MARK: - Setup Methods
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
    
    private func setupTableView() {
        tableView = UITableView(frame: .zero, style: .plain)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UINib(nibName: "CartCell", bundle: nil), forCellReuseIdentifier: "CartCell")
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.sectionFooterHeight = 0
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50)
        ])
    }
    
    private func setupTotalPriceLabel() {
        totalPriceLabel = UILabel()
        totalPriceLabel.translatesAutoresizingMaskIntoConstraints = false
        totalPriceLabel.textAlignment = .center
        totalPriceLabel.font = UIFont.boldSystemFont(ofSize: 18)
        totalPriceLabel.textColor = .white
        totalPriceLabel.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.9)
        totalPriceLabel.text = "Total: $0.00"
        
        view.addSubview(totalPriceLabel)
        
        NSLayoutConstraint.activate([
            totalPriceLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            totalPriceLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            totalPriceLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            totalPriceLabel.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
   
    private func setupEmptyCartLabel() {
        let emptyCartLabel = UILabel()
        emptyCartLabel.tag = 999
        emptyCartLabel.text = "Your cart is empty."
        emptyCartLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        emptyCartLabel.textColor = .white
        emptyCartLabel.textAlignment = .center
        emptyCartLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(emptyCartLabel)
        
        NSLayoutConstraint.activate([
            emptyCartLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyCartLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func removeEmptyCartLabel() {
        view.viewWithTag(999)?.removeFromSuperview()
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate
extension CartViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let count = fetchedResultsController.fetchedObjects?.count ?? 0
        
        if count == 0 {
            setupEmptyCartLabel()
        } else {
            removeEmptyCartLabel()
        }
        return count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CartCell", for: indexPath) as! CartCell
        let product = fetchedResultsController.object(at: indexPath)
        let productModel = product.toProductModel()
        
        cell.configure(with: productModel, productService: productService)
        cell.onRemoveFromCart = { [weak self] removedProduct in
            guard let self = self else { return }
            guard let product = self.fetchedResultsController.fetchedObjects?.first(where: { $0.id == removedProduct.id }) else { return }
            product.isInCart = false
            product.quantity = 1
            CoreDataManager.shared.saveContext()
            self.updateTotalPrice()
        }
        cell.onQuantityChanged = { [weak self] updatedQuantity in
            guard let self = self else { return }
            guard let product = self.fetchedResultsController.fetchedObjects?.first(where: { $0.id == productModel.id }) else { return }
            product.quantity = Int64(updatedQuantity)
            CoreDataManager.shared.saveContext()
            self.updateTotalPrice()
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 130
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        
        cell.contentView.layer.cornerRadius = 8
        cell.contentView.layer.masksToBounds = true
        cell.contentView.layer.borderColor = UIColor.white.cgColor
        cell.contentView.layer.borderWidth = 1.0
        
        let padding: CGFloat = 8
        let shadowLayer = UIView(frame: CGRect(x: padding, y: padding, width: cell.contentView.frame.width - (padding * 2), height: cell.contentView.frame.height - (padding * 2)))
        shadowLayer.layer.cornerRadius = 8
        shadowLayer.backgroundColor = .white
        shadowLayer.layer.masksToBounds = false
        
        cell.backgroundColor = .clear
        cell.contentView.backgroundColor = .clear
        cell.insertSubview(shadowLayer, at: 0)
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 16
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        let spacerView = UIView()
        spacerView.backgroundColor = .clear
        return spacerView
    }
}

// MARK: - NSFetchedResultsControllerDelegate
extension CartViewController: NSFetchedResultsControllerDelegate, FetchedResultsControllerTableHandler {
    
    func controller(
        _ controller: NSFetchedResultsController<NSFetchRequestResult>,
        didChange anObject: Any,
        at indexPath: IndexPath?,
        for type: NSFetchedResultsChangeType,
        newIndexPath: IndexPath?
    ) {
        handleTableChange(controller, didChange: anObject, at: indexPath, for: type, newIndexPath: newIndexPath)
    }
}
