import Foundation
import Security

/// Hardware-isolated Apple Keychain master key storage.
/// Uses kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly so keys never sync to iCloud or export in backups.
final class IOSSecurityKeychain {
  private let service = "com.hooshaban.ava.keychain.v2"
  private let account = "ava_local_master_key"

  func ensureMasterKeyExists() -> Bool {
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
      kSecReturnData as String: false,
    ]
    if SecItemCopyMatching(query as CFDictionary, nil) == errSecSuccess {
      return true
    }

    var keyBytes = [UInt8](repeating: 0, count: 32)
    guard SecRandomCopyBytes(kSecRandomDefault, keyBytes.count, &keyBytes) == errSecSuccess else {
      return false
    }

    let addQuery: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: account,
      kSecValueData as String: Data(keyBytes),
      kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
    ]
    return SecItemAdd(addQuery as CFDictionary, nil) == errSecSuccess
  }
}
