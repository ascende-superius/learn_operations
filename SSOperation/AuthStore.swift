import Foundation
import SSKeychain

class AuthStore {
    static let instance = AuthStore()
    
    static let KeychainServiceName = "SSOperation"
    static let KeychainAccount = "currentUser"
    
    func login(authToken: String) {
        SSKeychain.setPassword(authToken, forService: AuthStore.KeychainServiceName, account: AuthStore.KeychainAccount)
    }
    
    func logout() {
        SSKeychain.deletePassword(forService: AuthStore.KeychainServiceName, account: AuthStore.KeychainAccount)
    }
    
    func savedAuthToken() -> String? {
        return SSKeychain.password(forService: AuthStore.KeychainServiceName, account: AuthStore.KeychainAccount)
    }
    
    func isLoggedIn() -> Bool {
        return savedAuthToken() != nil
    }
}
