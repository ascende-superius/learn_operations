import Foundation
import CoreData

@objc(Episode)
class Episode: NSManagedObject {

    @NSManaged var serverId: Int
    @NSManaged var title: String
    @NSManaged var artworkUrl: String
    @NSManaged var episodeNumber: Int
    

}
