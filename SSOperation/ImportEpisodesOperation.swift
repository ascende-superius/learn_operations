import Foundation
import CoreData

struct ParsedEpisode : CustomStringConvertible {
    let serverId: Int
    let episodeNumber: Int
    let title: String
    let artworkUrl: String
    
    init(_ dict: [String: AnyObject]) {
        serverId = dict["serverId"] as? Int ?? -1
        episodeNumber = dict["episodeNumber"] as? Int ?? -1
        title = dict["title"] as? String ?? "<untitled>"
        artworkUrl = (dict["artworkUrl"] as? String ?? "") + String(dict["artworkNo"] as? Int ?? 100)
    }
    
    var description: String {
        return "\(episodeNumber) - \(title)"
    }
}

class ImportEpisodesOperation : SSOperation, @unchecked Sendable {
    var path: String
    var error: Error?
    
    private var importContext: NSManagedObjectContext
    
    init(path: String, context: NSManagedObjectContext) {
        self.path = path
        importContext = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
        importContext.mergePolicy = NSOverwriteMergePolicy
        importContext.parent = context
    }
    
    override func execute() {
        print("Executing import")
        if let episodes = parseEpisodes() {
            importEpisodes(episodes: episodes)
        } else {
            print("Couldn't parse episodes")
        }
        
        finish()
    }
    
    func parseEpisodes() -> [ParsedEpisode]? {
        guard let inputStream = InputStream(fileAtPath: path) else {
            print("download file did not exist, aborting")
            return nil
        }

        inputStream.open()
        defer { inputStream.close() }

        do {
            let jsonData = try JSONSerialization.jsonObject(with: inputStream, options: [])
            guard let episodeDictionaries = jsonData as? [[String: AnyObject]] else {
                print("JSON was not an array of dictionaries")
                return nil
            }
            
            let episodes = episodeDictionaries.map { ParsedEpisode($0) }
            print("Parsed \(episodes.count) episodes.")
            return episodes
            
        } catch {
            print("Error parsing JSON: \(error)")
            return nil
        }
    }
    
    func importEpisodes(episodes: [ParsedEpisode]) {
        importContext.perform {
            let existingEpisodes = self.existingEpisodes()
            for parsed in episodes {
                let episode: Episode
                if let existing = existingEpisodes.filter({
                        parsed.serverId == $0.serverId
                    }).first {
                    episode = existing
                } else {
                    episode = Episode(context: self.importContext)
                }
                
                episode.serverId = parsed.serverId
                episode.episodeNumber = parsed.episodeNumber
                episode.title = parsed.title
                episode.artworkUrl = parsed.artworkUrl
            }
            do {
                try self.saveContext()
            } catch {
                self.error = error
            }
        }
    }
    
    func existingEpisodes() -> Set<Episode> {
        let request: NSFetchRequest<Episode> = NSFetchRequest(entityName: "Episode")
        do {
            let episodes = try importContext.fetch(request)
            return Set(episodes)
        } catch {
            print("❌ Failed to fetch episodes: \(error)")
            return []
        }
    }
    
    func saveContext() throws {
        var context: NSManagedObjectContext? = importContext
        while context != nil {
            if context!.hasChanges {
                do{
                    try context!.save()
                    print("Saved context: \(context!)")
                } catch {
                    throw error
                }
            }
            context = context?.parent
        }
    }
}
