//
//  CoreDataManager.swift
//  e-commerce-shop
//
//  Created by Hiranmayee Mishra on 22/01/25.
//
import Foundation
import CoreData

class CoreDataManager {
    static let shared = CoreDataManager()
    
    private init() { }
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "CoredataModel")
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Unresolved error \(error)")
            }
        }
        return container
    }()
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    func saveContext() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
    
    func configureFetchedResultsController<T: NSManagedObject>(
        for entity: T.Type,
        sortKey: String,
        ascending: Bool = true,
        predicate: NSPredicate? = nil,
        delegate: NSFetchedResultsControllerDelegate
    ) -> NSFetchedResultsController<T> {
        let fetchRequest = NSFetchRequest<T>(entityName: String(describing: entity))
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: sortKey, ascending: ascending)]
        fetchRequest.predicate = predicate
        
        let fetchedResultsController = NSFetchedResultsController(
            fetchRequest: fetchRequest,
            managedObjectContext: CoreDataManager.shared.context,
            sectionNameKeyPath: nil,
            cacheName: nil
        )
        fetchedResultsController.delegate = delegate
        return fetchedResultsController
    }
    
    func isCoreDataEmpty(for entityName: String) -> Bool {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
        do {
            let count = try context.count(for: fetchRequest)
            return count == 0
        } catch {
            print("Error checking Core Data for \(entityName): \(error)")
            return true
        }
    }
}
