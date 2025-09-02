//
//  Helpers.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/1.
//

import Foundation
import UIKit

// MARK: - 调试打印
struct Debug {
    
    /// 调试模式下的打印，Release 模式下不打印
    static func print(_ items: Any..., separator: String = " ", terminator: String = "\n") {
        #if DEBUG
        Swift.print(items, separator: separator, terminator: terminator)
        #endif
    }
    
    /// 打印对象内存地址
    static func printMemoryAddress(_ object: AnyObject) {
        #if DEBUG
        let address = Unmanaged.passUnretained(object).toOpaque()
        Swift.print("内存地址: \(address)")
        #endif
    }
    
    /// 打印当前线程信息
    static func printThreadInfo() {
        #if DEBUG
        let isMainThread = Thread.isMainThread
        let threadName = isMainThread ? "主线程" : "后台线程"
        Swift.print("当前线程: \(threadName)")
        #endif
    }
}

// MARK: - 日期时间工具
struct DateHelper {
    
    /// 格式化时间戳为字符串
    static func formatTimestamp(_ timestamp: TimeInterval, format: String = "yyyy-MM-dd HH:mm:ss") -> String {
        let date = Date(timeIntervalSince1970: timestamp)
        return formatDate(date, format: format)
    }
    
    /// 格式化日期为字符串
    static func formatDate(_ date: Date, format: String = "yyyy-MM-dd HH:mm:ss") -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.locale = Locale.current
        return formatter.string(from: date)
    }
    
    /// 获取当前时间戳（秒级）
    static var currentTimestamp: TimeInterval {
        return Date().timeIntervalSince1970
    }
    
    /// 获取当前时间戳（毫秒级）
    static var currentTimestampMilliseconds: Int64 {
        return Int64(Date().timeIntervalSince1970 * 1000)
    }
    
    /// 判断日期是否为今天
    static func isToday(_ date: Date) -> Bool {
        return Calendar.current.isDateInToday(date)
    }
    
    /// 计算两个日期之间的天数差
    static func daysBetween(_ from: Date, _ to: Date) -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: from, to: to)
        return components.day ?? 0
    }
}

// MARK: - 字符串工具
struct StringHelper {
    
    /// 判断字符串是否为空或仅包含空白字符
    static func isBlank(_ string: String?) -> Bool {
        guard let string = string else { return true }
        return string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    /// 安全截取字符串，避免越界
    static func safeSubstring(_ string: String, from index: Int, length: Int? = nil) -> String {
        guard index >= 0 && index < string.count else { return "" }
        
        let startIndex = string.index(string.startIndex, offsetBy: index)
        
        if let length = length {
            let endIndex = string.index(startIndex, offsetBy: min(length, string.count - index))
            return String(string[startIndex..<endIndex])
        } else {
            return String(string[startIndex...])
        }
    }
    
    /// 生成随机字符串
    static func randomString(length: Int, characters: String = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789") -> String {
        var result = ""
        for _ in 0..<length {
            let randomIndex = Int(arc4random_uniform(UInt32(characters.count)))
            let character = characters[characters.index(characters.startIndex, offsetBy: randomIndex)]
            result.append(character)
        }
        return result
    }
    
    /// 隐藏手机号中间四位
    static func maskPhoneNumber(_ phone: String) -> String {
        guard phone.count == 11 else { return phone }
        let start = phone.prefix(3)
        let end = phone.suffix(4)
        return "\(start)****\(end)"
    }
    
    /// 格式化文件大小
    static func formatFileSize(_ bytes: Int64) -> String {
        let units = ["B", "KB", "MB", "GB", "TB"]
        var size = Double(bytes)
        var unitIndex = 0
        
        while size >= 1024 && unitIndex < units.count - 1 {
            size /= 1024
            unitIndex += 1
        }
        
        return String(format: "%.2f %@", size, units[unitIndex])
    }
}

// MARK: - 数字工具
struct NumberHelper {
    
    /// 格式化数字为带千分位的字符串
    static func formatNumberWithCommas(_ number: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: number)) ?? "\(number)"
    }
    
    /// 安全转换字符串为整数
    static func safeInt(from string: String?) -> Int {
        guard let string = string, let value = Int(string) else { return 0 }
        return value
    }
    
    /// 安全转换字符串为浮点数
    static func safeDouble(from string: String?) -> Double {
        guard let string = string, let value = Double(string) else { return 0.0 }
        return value
    }
    
    /// 限制数字在指定范围内
    static func clamp(_ value: Int, min: Int, max: Int) -> Int {
        return Swift.max(min, Swift.min(max, value))
    }
    
    /// 限制浮点数在指定范围内
    static func clamp(_ value: Double, min: Double, max: Double) -> Double {
        return Swift.max(min, Swift.min(max, value))
    }
}

// MARK: - 设备信息
struct DeviceHelper {
    
    /// 设备型号
    static var model: String {
        return UIDevice.current.model
    }
    
    /// 系统版本
    static var systemVersion: String {
        return UIDevice.current.systemVersion
    }
    
    /// 应用版本号
    static var appVersion: String {
        return Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    }
    
    /// 应用构建版本号
    static var buildVersion: String {
        return Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""
    }
    
    /// 屏幕宽度
    static var screenWidth: CGFloat {
        return UIScreen.main.bounds.width
    }
    
    /// 屏幕高度
    static var screenHeight: CGFloat {
        return UIScreen.main.bounds.height
    }
    
    /// 是否为全面屏设备
    static var isFullScreenDevice: Bool {
        guard let window = UIApplication.shared.windows.first else { return false }
        return window.safeAreaInsets.bottom > 0
    }
    
    /// 安全区域Insets
    static var safeAreaInsets: UIEdgeInsets {
        guard let window = UIApplication.shared.windows.first else { return .zero }
        return window.safeAreaInsets
    }
}

// MARK: - 颜色工具
struct ColorHelper {
    
    /// 通过十六进制字符串创建颜色
    static func colorFromHex(_ hex: String, alpha: CGFloat = 1.0) -> UIColor {
        var hexFormatted = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        
        if hexFormatted.hasPrefix("#") {
            hexFormatted = String(hexFormatted.dropFirst())
        }
        
        var rgbValue: UInt64 = 0
        Scanner(string: hexFormatted).scanHexInt64(&rgbValue)
        
        let red = CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0
        let blue = CGFloat(rgbValue & 0x0000FF) / 255.0
        
        return UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }
    
    /// 生成随机颜色
    static var randomColor: UIColor {
        return UIColor(
            red: .random(in: 0...1),
            green: .random(in: 0...1),
            blue: .random(in: 0...1),
            alpha: 1.0
        )
    }
    
    /// 调整颜色亮度
    static func adjustBrightness(_ color: UIColor, by percentage: CGFloat) -> UIColor {
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        color.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
        
        let newBrightness = max(0, min(1, brightness * (1 + percentage)))
        return UIColor(hue: hue, saturation: saturation, brightness: newBrightness, alpha: alpha)
    }
}

// MARK: - 文件路径工具
struct PathHelper {
    
    /// 文档目录路径
    static var documentsDirectory: URL {
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }
    
    /// 缓存目录路径
    static var cachesDirectory: URL {
        return FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
    }
    
    /// 临时目录路径
    static var temporaryDirectory: URL {
        return FileManager.default.temporaryDirectory
    }
    
    /// 检查文件是否存在
    static func fileExists(at path: String) -> Bool {
        return FileManager.default.fileExists(atPath: path)
    }
    
    /// 创建目录（如果不存在）
    static func createDirectoryIfNeeded(at url: URL) throws {
        if !FileManager.default.fileExists(atPath: url.path) {
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        }
    }
}

// MARK: - 验证工具
struct ValidationHelper {
    
    /// 验证邮箱格式
    static func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: email)
    }
    
    /// 验证手机号格式（中国）
    static func isValidChinesePhone(_ phone: String) -> Bool {
        let phoneRegEx = "^1[3-9]\\d{9}$"
        let phonePred = NSPredicate(format:"SELF MATCHES %@", phoneRegEx)
        return phonePred.evaluate(with: phone)
    }
    
    /// 验证身份证格式（中国）
    static func isValidChineseIDCard(_ idCard: String) -> Bool {
        let idCardRegEx = "^[1-9]\\d{5}(19|20)\\d{2}(0[1-9]|1[0-2])(0[1-9]|[12]\\d|3[01])\\d{3}[0-9Xx]$"
        let idCardPred = NSPredicate(format:"SELF MATCHES %@", idCardRegEx)
        return idCardPred.evaluate(with: idCard)
    }
    
    /// 验证密码强度（至少8位，包含字母和数字）
    static func isStrongPassword(_ password: String) -> Bool {
        let passwordRegEx = "^(?=.*[A-Za-z])(?=.*\\d)[A-Za-z\\d]{8,}$"
        let passwordPred = NSPredicate(format:"SELF MATCHES %@", passwordRegEx)
        return passwordPred.evaluate(with: password)
    }
}

// MARK: - 网络状态工具
struct NetworkHelper {
    
    /// 简单的网络可达性检查
    static var isReachable: Bool {
        // 这里使用简单的检查，实际项目中可以使用 SystemConfiguration 框架
        // 或者引入专门的网络状态监测库
        return true // 默认返回 true，实际项目需要实现真实检查
    }
    
    /// 获取网络连接类型
    static var connectionType: String {
        // 简化实现，实际项目需要获取真实网络类型
        return "WiFi"
    }
}

// MARK: - Token 工具方法
extension NetworkHelper {
    
    /// 获取存储的 token
    static func getStoredToken() -> String? {
        return UserDefaults.standard.string(forKey: "auth_token")
    }
    
    /// 设置存储的 token
    static func setStoredToken(_ token: String) {
        UserDefaults.standard.set(token, forKey: "auth_token")
    }
    
    /// 清除存储的 token
    static func clearStoredToken() {
        UserDefaults.standard.removeObject(forKey: "auth_token")
    }
}

// MARK: - 性能工具
struct PerformanceHelper {
    
    /// 测量代码执行时间
    static func measureExecutionTime(_ block: () -> Void) -> TimeInterval {
        let startTime = CFAbsoluteTimeGetCurrent()
        block()
        let endTime = CFAbsoluteTimeGetCurrent()
        return endTime - startTime
    }
    
    /// 在主线程执行代码
    static func runOnMainThread(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async {
                block()
            }
        }
    }
    
    /// 延迟执行
    static func delay(_ seconds: Double, closure: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: closure)
    }
}