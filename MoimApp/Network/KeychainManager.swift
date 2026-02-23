import Foundation
import Security

final class KeychainManager {
    static let shared = KeychainManager()

    private let accessTokenKey = "com.moim.accessToken"
    private let userIdKey = "com.moim.userId"
    private let nicknameKey = "com.moim.nickname"

    private init() {}

    // MARK: - Access Token
    var accessToken: String? {
        get { read(key: accessTokenKey) }
        set {
            if let value = newValue {
                save(key: accessTokenKey, value: value)
            } else {
                delete(key: accessTokenKey)
            }
        }
    }

    // MARK: - User Info
    var userId: Int64? {
        get {
            guard let str = read(key: userIdKey) else { return nil }
            return Int64(str)
        }
        set {
            if let value = newValue {
                save(key: userIdKey, value: String(value))
            } else {
                delete(key: userIdKey)
            }
        }
    }

    var nickname: String? {
        get { read(key: nicknameKey) }
        set {
            if let value = newValue {
                save(key: nicknameKey, value: value)
            } else {
                delete(key: nicknameKey)
            }
        }
    }

    // MARK: - Clear All
    func clearAll() {
        accessToken = nil
        userId = nil
        nickname = nil
    }

    // MARK: - Keychain Operations
    private func save(key: String, value: String) {
        let data = Data(value.utf8)
        delete(key: key)

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]

        SecItemAdd(query as CFDictionary, nil)
    }

    private func read(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func delete(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
    }
}
