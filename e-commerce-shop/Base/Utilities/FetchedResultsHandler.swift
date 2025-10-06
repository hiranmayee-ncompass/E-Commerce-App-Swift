//
//  FetchedResultsHandler.swift
//  e-commerce-shop
//
//  Created by Hiranmayee Mishra on 26/01/25.
//

import Foundation
import UIKit
import CoreData

// MARK: - FetchedResultsController Delegate for UICollectionView
public protocol FetchedResultsControllerCollectionHandler: AnyObject {
    var collectionView: UICollectionView! { get }
}

extension FetchedResultsControllerCollectionHandler {
    func handleCollectionChange(
        _ controller: NSFetchedResultsController<NSFetchRequestResult>,
        didChange anObject: Any,
        at indexPath: IndexPath?,
        for type: NSFetchedResultsChangeType,
        newIndexPath: IndexPath?
    ) {
        switch type {
        case .insert:
            if let newIndexPath = newIndexPath {
                collectionView.insertItems(at: [newIndexPath])
            }
        case .delete:
            if let indexPath = indexPath {
                collectionView.deleteItems(at: [indexPath])
            }
        case .update:
            if let indexPath = indexPath {
                collectionView.reloadItems(at: [indexPath])
            }
        case .move:
            if let indexPath = indexPath, let newIndexPath = newIndexPath {
                collectionView.moveItem(at: indexPath, to: newIndexPath)
            }
        @unknown default:
            fatalError("Unhandled NSFetchedResultsChangeType.")
        }
    }
}

// MARK: - FetchedResultsController Delegate for UITableView
public protocol FetchedResultsControllerTableHandler: AnyObject {
    var tableView: UITableView! { get }
}

extension FetchedResultsControllerTableHandler {
    func handleTableChange(
        _ controller: NSFetchedResultsController<NSFetchRequestResult>,
        didChange anObject: Any,
        at indexPath: IndexPath?,
        for type: NSFetchedResultsChangeType,
        newIndexPath: IndexPath?
    ) {
        switch type {
        case .insert:
            if let newIndexPath = newIndexPath {
                tableView.insertRows(at: [newIndexPath], with: .automatic)
            }
        case .delete:
            if let indexPath = indexPath {
                tableView.deleteRows(at: [indexPath], with: .automatic)
            }
        case .update:
            if let indexPath = indexPath {
                tableView.reloadRows(at: [indexPath], with: .automatic)
            }
        case .move:
            if let indexPath = indexPath, let newIndexPath = newIndexPath {
                tableView.moveRow(at: indexPath, to: newIndexPath)
            }
        @unknown default:
            fatalError("Unhandled NSFetchedResultsChangeType.")
        }
    }
}
