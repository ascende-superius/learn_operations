import Foundation

class FetchRemoteEpisodesOperation : SSOperation, @unchecked Sendable {
    var path: String
    var error: Error?
    var task: URLSessionDownloadTask?
    
    lazy var session: URLSession = {
        return URLSession.shared
    }()
    
    var episodesApiURL: URL {
        return URL(string: "https://68cada46430c4476c34b317f.mockapi.io/api/episodes/episodes")!
    }
    
    init(path: String) {
        self.path = path
    }
    
    override func execute() {
        task = session.downloadTask(with: episodesApiURL) {
            (url, response, error) in
            
            if error == nil {
                let http = response as! HTTPURLResponse
                if http.statusCode != 200 {
                    print("Received HTTP \(http.statusCode)")
                    self.error = NSError(domain: "OperationErrorDomain", code: 0, userInfo: ["response": http])
                } else {
                    let destinationURL = NSURL(fileURLWithPath: self.path)
                    do {
                        try? FileManager.default.moveItem(at:url!, to: destinationURL as URL)
                        let attributes = try FileManager.default.attributesOfItem(atPath: self.path)
                        let bytes = (attributes[FileAttributeKey.size] as! NSNumber).int64Value
                        let formattedSize = ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
                        print("Downloaded \(formattedSize)")
                    } catch {
                        print("Error moving file: \(error)")
                        self.error = error
                    }
                }
            } else {
                self.error = error!
            }
            
            self.finish()
        }
        task!.resume()
    }
}
