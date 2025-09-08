//
//  KeychainManager.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/8.
//

import Foundation
import Security

/// Keychain 错误类型
enum KeychainError: Error {
    case duplicateEntry
    case unknown(OSStatus)
    case itemNotFound
    case invalidData
    case encodingError
}

/// Keychain 管理工具类 - 用于敏感信息的安全存储
final class KeychainManager {
    
    static let shared = KeychainManager()
    
    private init() {}
    
    // MARK: - 通用方法
    
    /// 保存数据到 Keychain
    func save(_ data: Data, service: String, account: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data
        ]
        
        let status = SecItemAdd(query as CFDictionary, nil)
        
        if status == errSecDuplicateItem {
            try update(data, service: service, account: account)
        } else if status != errSecSuccess {
            throw KeychainError.unknown(status)
        }
    }
    
    /// 更新 Keychain 中的数据
    func update(_ data: Data, service: String, account: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        
        let attributes: [String: Any] = [
            kSecValueData as String: data
        ]
        
        let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        
        if status != errSecSuccess {
            throw KeychainError.unknown(status)
        }
    }
    
    /// 从 Keychain 读取数据
    func read(service: String, account: String) throws -> Data {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecItemNotFound {
            throw KeychainError.itemNotFound
        } else if status != errSecSuccess {
            throw KeychainError.unknown(status)
        }
        
        guard let data = result as? Data else {
            throw KeychainError.invalidData
        }
        
        return data
    }
    
    /// 从 Keychain 删除数据
    func delete(service: String, account: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        
        if status != errSecSuccess && status != errSecItemNotFound {
            throw KeychainError.unknown(status)
        }
    }
    
    /// 检查 Keychain 中是否存在某项
    func exists(service: String, account: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: false,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        let status = SecItemCopyMatching(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    // MARK: - 字符串操作
    
    /// 保存字符串到 Keychain
    func saveString(_ string: String, service: String, account: String) throws {
        guard let data = string.data(using: .utf8) else {
            throw KeychainError.encodingError
        }
        try save(data, service: service, account: account)
    }
    
    /// 从 Keychain 读取字符串
    func readString(service: String, account: String) throws -> String {
        let data = try read(service: service, account: account)
        guard let string = String(data: data, encoding: .utf8) else {
            throw KeychainError.encodingError
        }
        return string
    }
    
    // MARK: - 编码/解码对象
    
    /// 保存可编码对象到 Keychain
    func saveObject<T: Encodable>(_ object: T, service: String, account: String) throws {
        let encoder = JSONEncoder()
        let data = try encoder.encode(object)
        try save(data, service: service, account: account)
    }
    
    /// 从 Keychain 读取可解码对象
    func readObject<T: Decodable>(_ type: T.Type, service: String, account: String) throws -> T {
        let data = try read(service: service, account: account)
        let decoder = JSONDecoder()
        return try decoder.decode(type, from: data)
    }
    
    // MARK: - 应用特定方法
    
    /// 保存用户令牌
    func saveUserToken(_ token: String) throws {
        try saveString(token, service: Keys.service, account: Keys.accountToken)
    }
    
    /// 读取用户令牌
    func getUserToken() throws -> String {
        return try readString(service: Keys.service, account: Keys.accountToken)
    }
    
    /// 删除用户令牌
    func deleteUserToken() throws {
        try delete(service: Keys.service, account: Keys.accountToken)
    }
    
    /// 保存用户刷新令牌
    func saveRefreshToken(_ token: String) throws {
        try saveString(token, service: Keys.service, account: Keys.accountRefreshToken)
    }
    
    /// 读取用户刷新令牌
    func getRefreshToken() throws -> String {
        return try readString(service: Keys.service, account: Keys.accountRefreshToken)
    }
    
    /// 删除用户刷新令牌
    func deleteRefreshToken() throws {
        try delete(service: Keys.service, account: Keys.accountRefreshToken)
    }
    
    /// 保存用户密码
    func saveUserPassword(_ password: String, account: String) throws {
        try saveString(password, service: Keys.service, account: "\(Keys.accountPasswordPrefix)_\(account)")
    }
    
    /// 读取用户密码
    func getUserPassword(account: String) throws -> String {
        return try readString(service: Keys.service, account: "\(Keys.accountPasswordPrefix)_\(account)")
    }
    
    /// 删除用户密码
    func deleteUserPassword(account: String) throws {
        try delete(service: Keys.service, account: "\(Keys.accountPasswordPrefix)_\(account)")
    }
    
    /// 保存生物识别数据
    func saveBiometricData(_ data: Data) throws {
        try save(data, service: Keys.service, account: Keys.accountBiometric)
    }
    
    /// 读取生物识别数据
    func getBiometricData() throws -> Data {
        return try read(service: Keys.service, account: Keys.accountBiometric)
    }
    
    /// 删除生物识别数据
    func deleteBiometricData() throws {
        try delete(service: Keys.service, account: Keys.accountBiometric)
    }
    
    /// 保存加密密钥
    func saveEncryptionKey(_ key: Data) throws {
        try save(key, service: Keys.service, account: Keys.accountEncryptionKey)
    }
    
    /// 读取加密密钥
    func getEncryptionKey() throws -> Data {
        return try read(service: Keys.service, account: Keys.accountEncryptionKey)
    }
    
    /// 删除加密密钥
    func deleteEncryptionKey() throws {
        try delete(service: Keys.service, account: Keys.accountEncryptionKey)
    }
    
    // MARK: - 批量操作
    
    /// 获取所有保存的账户
    func getAllAccounts(service: String? = nil) -> [String] {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecReturnAttributes as String: true,
            kSecMatchLimit as String: kSecMatchLimitAll
        ]
        
        if let service = service {
            query[kSecAttrService as String] = service
        }
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status != errSecSuccess {
            return []
        }
        
        guard let items = result as? [[String: Any]] else {
            return []
        }
        
        return items.compactMap { $0[kSecAttrAccount as String] as? String }
    }
    
    /// 清空所有 Keychain 数据（谨慎使用）
    func clearAll() throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        
        if status != errSecSuccess && status != errSecItemNotFound {
            throw KeychainError.unknown(status)
        }
    }
    
    /// 清空特定服务的所有数据
    func clearService(_ service: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        
        if status != errSecSuccess && status != errSecItemNotFound {
            throw KeychainError.unknown(status)
        }
    }
    
    // MARK: - 键名常量
    
    private struct Keys {
        static let service = "com.corescaffold.app"
        static let accountToken = "user_access_token"
        static let accountRefreshToken = "user_refresh_token"
        static let accountPasswordPrefix = "user_password"
        static let accountBiometric = "biometric_data"
        static let accountEncryptionKey = "encryption_key"
        static let accountDeviceId = "device_identifier"
        static let accountPushToken = "push_notification_token"
    }
}