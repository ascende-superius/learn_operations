import Foundation
import CoreData

class LoadDataModelOperation : SSOperation, @unchecked Sendable {
    let loadHandler: (NSManagedObjectContext) -> Void
    var context: NSManagedObjectContext?
    
    init(loadHandler: @escaping (NSManagedObjectContext) -> Void) {
        self.loadHandler = loadHandler
        super.init()
    }
    
    var cachesFolder: URL {
        return FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
    }
    
    var storeURL: URL {
        return cachesFolder.appendingPathComponent("episodes.sqlite")
    }
    
    lazy var model: NSManagedObjectModel = {
        return NSManagedObjectModel.mergedModel(from: nil)!
    }()
    
    lazy var persistentStoreCoordinator: NSPersistentStoreCoordinator = {
        return NSPersistentStoreCoordinator(managedObjectModel: self.model)
    }()
    
    override func execute() {
        do {
            try persistentStoreCoordinator.addPersistentStore(ofType: NSSQLiteStoreType, configurationName: nil, at: storeURL, options: nil)
            
        } catch {
            print("Couldn't create store", error)
            abort()
        }
        
        DispatchQueue.main.async {
            self.context = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
            self.context!.persistentStoreCoordinator = self.persistentStoreCoordinator
            
            self.loadHandler(self.context!)
            self.finish()
        }
    }
}
