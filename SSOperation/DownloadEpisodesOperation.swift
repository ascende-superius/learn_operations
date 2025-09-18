import Foundation
import CoreData

class DownloadEpisodesOperation : SSOperation, @unchecked Sendable {
    var path: String
    var error: Error?
    let context: NSManagedObjectContext
    
    private var internalQueue = OperationQueue()
    
    init(path: String, context: NSManagedObjectContext) {
        self.path = path
        self.context = context
    }
    
    override func execute() {
        if FileManager.default.fileExists(atPath: path) {
            do {
                try FileManager.default.removeItem(atPath:path)
            } catch {
                self.error = error
            }
        }
        
        internalQueue.isSuspended = true
        
        let fetchOperation = FetchRemoteEpisodesOperation(path: path)
        let importOperation = ImportEpisodesOperation(path: path, context: context)
        importOperation.addDependency(fetchOperation)
        
        internalQueue.addOperation(fetchOperation)
        internalQueue.addOperation(importOperation)
        
        let finalOperation = BlockOperation(block: {
            self.finish()
        })
        
        finalOperation.addDependency(importOperation)
        internalQueue.addOperation(finalOperation)
        
        internalQueue.isSuspended = false
    }
}
