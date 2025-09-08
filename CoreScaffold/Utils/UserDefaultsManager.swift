//
//  UserDefaultsManager.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/8.
//

import Foundation

/// UserDefaults 管理工具类 - 用于简单的用户配置存储
final class UserDefaultsManager {
    
    static let shared = UserDefaultsManager()
    
    private let userDefaults: UserDefaults
    
    private init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }
    
    // MARK: - 通用方法
    
    /// 设置值
    func set(_ value: Any?, forKey key: String) {
        userDefaults.set(value, forKey: key)
    }
    
    /// 获取值
    func get<T>(forKey key: String) -> T? {
        return userDefaults.object(forKey: key) as? T
    }
    
    /// 获取值（带默认值）
    func get<T>(forKey key: String, defaultValue: T) -> T {
        return userDefaults.object(forKey: key) as? T ?? defaultValue
    }
    
    /// 删除值
    func remove(forKey key: String) {
        userDefaults.removeObject(forKey: key)
    }
    
    /// 检查键是否存在
    func hasKey(_ key: String) -> Bool {
        return userDefaults.object(forKey: key) != nil
    }
    
    // MARK: - 类型安全方法
    
    func setString(_ value: String, forKey key: String) {
        userDefaults.set(value, forKey: key)
    }
    
    func getString(forKey key: String) -> String? {
        return userDefaults.string(forKey: key)
    }
    
    func setInt(_ value: Int, forKey key: String) {
        userDefaults.set(value, forKey: key)
    }
    
    func getInt(forKey key: String) -> Int {
        return userDefaults.integer(forKey: key)
    }
    
    func setBool(_ value: Bool, forKey key: String) {
        userDefaults.set(value, forKey: key)
    }
    
    func getBool(forKey key: String) -> Bool {
        return userDefaults.bool(forKey: key)
    }
    
    func setDouble(_ value: Double, forKey key: String) {
        userDefaults.set(value, forKey: key)
    }
    
    func getDouble(forKey key: String) -> Double {
        return userDefaults.double(forKey: key)
    }
    
    func setDate(_ value: Date, forKey key: String) {
        userDefaults.set(value, forKey: key)
    }
    
    func getDate(forKey key: String) -> Date? {
        return userDefaults.object(forKey: key) as? Date
    }
    
    // MARK: - 应用特定配置
    
    /// 用户首选项
    var isFirstLaunch: Bool {
        get {
            let hasLaunched = getBool(forKey: Keys.hasLaunchedBefore)
            if !hasLaunched {
                setBool(true, forKey: Keys.hasLaunchedBefore)
                return true
            }
            return false
        }
    }
    
    var themePreference: String {
        get { getString(forKey: Keys.themePreference) ?? "system" }
        set { setString(newValue, forKey: Keys.themePreference) }
    }
    
    var languagePreference: String {
        get { getString(forKey: Keys.languagePreference) ?? "zh" }
        set { setString(newValue, forKey: Keys.languagePreference) }
    }
    
    var notificationEnabled: Bool {
        get { getBool(forKey: Keys.notificationEnabled) }
        set { setBool(newValue, forKey: Keys.notificationEnabled) }
    }
    
    var lastSyncDate: Date? {
        get { getDate(forKey: Keys.lastSyncDate) }
        set { setDate(newValue ?? Date(), forKey: Keys.lastSyncDate) }
    }
    
    // MARK: - 清空所有数据（谨慎使用）
    
    func clearAll() {
        let domain = Bundle.main.bundleIdentifier!
        userDefaults.removePersistentDomain(forName: domain)
        userDefaults.synchronize()
    }
    
    // MARK: - 键名常量
    
    private struct Keys {
        static let hasLaunchedBefore = "hasLaunchedBefore"
        static let themePreference = "themePreference"
        static let languagePreference = "languagePreference"
        static let notificationEnabled = "notificationEnabled"
        static let lastSyncDate = "lastSyncDate"
        static let userToken = "userToken"
        static let userId = "userId"
        static let userName = "userName"
        static let userEmail = "userEmail"
        static let appVersion = "appVersion"
        static let buildNumber = "buildNumber"
    }
}