//
//  Extensions.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/1.
//

import Foundation
import UIKit

// MARK: - UIView Extensions
extension UIView {
    
    /// 添加圆角
    func addCornerRadius(_ radius: CGFloat, maskedCorners: CACornerMask? = nil) {
        layer.cornerRadius = radius
        layer.masksToBounds = true
        
        if let maskedCorners = maskedCorners {
            layer.maskedCorners = maskedCorners
        }
    }
    
    /// 添加阴影
    func addShadow(
        color: UIColor = .black,
        opacity: Float = 0.1,
        offset: CGSize = CGSize(width: 0, height: 2),
        radius: CGFloat = 4
    ) {
        layer.shadowColor = color.cgColor
        layer.shadowOpacity = opacity
        layer.shadowOffset = offset
        layer.shadowRadius = radius
        layer.masksToBounds = false
    }
    
    /// 移除所有子视图
    func removeAllSubviews() {
        subviews.forEach { $0.removeFromSuperview() }
    }
    
    /// 添加边框
    func addBorder(width: CGFloat, color: UIColor) {
        layer.borderWidth = width
        layer.borderColor = color.cgColor
    }
}

// MARK: - UIColor Extensions
extension UIColor {
    
    /// 通过十六进制字符串创建颜色
    convenience init(hex: String, alpha: CGFloat = 1.0) {
        var hexFormatted = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        
        if hexFormatted.hasPrefix("#") {
            hexFormatted = String(hexFormatted.dropFirst())
        }
        
        var rgbValue: UInt64 = 0
        Scanner(string: hexFormatted).scanHexInt64(&rgbValue)
        
        let red = CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0
        let blue = CGFloat(rgbValue & 0x0000FF) / 255.0
        
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
    
    /// 随机颜色
    static var random: UIColor {
        return UIColor(
            red: .random(in: 0...1),
            green: .random(in: 0...1),
            blue: .random(in: 0...1),
            alpha: 1.0
        )
    }
}

// MARK: - String Extensions
extension String {
    
    /// 本地化字符串
    var localized: String {
        return NSLocalizedString(self, comment: "")
    }
    
    /// 去除首尾空格和换行符
    var trimmed: String {
        return trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: - Date Extensions
extension Date {
    
    /// 格式化日期字符串
    func formatted(format: String = "yyyy-MM-dd HH:mm:ss") -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.locale = Locale.current
        return formatter.string(from: self)
    }
    
    /// 相对时间描述（如：刚刚、2分钟前）
    var relativeTime: String {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.second, .minute, .hour, .day], from: self, to: now)
        
        if let day = components.day, day > 0 {
            return "\(day)天前"
        } else if let hour = components.hour, hour > 0 {
            return "\(hour)小时前"
        } else if let minute = components.minute, minute > 0 {
            return "\(minute)分钟前"
        } else if let second = components.second, second > 30 {
            return "\(second)秒前"
        } else {
            return "刚刚"
        }
    }
    
    /// 判断是否为今天
    var isToday: Bool {
        return Calendar.current.isDateInToday(self)
    }
}

// MARK: - Array Extensions
extension Array {
    
    /// 安全获取数组元素，避免越界
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
    
    /// 去重（保持顺序）
    func unique<T: Hashable>(by keyPath: KeyPath<Element, T>) -> [Element] {
        var seen = Set<T>()
        return filter { seen.insert($0[keyPath: keyPath]).inserted }
    }
}

// MARK: - Dictionary Extensions
extension Dictionary {
    
    /// 合并两个字典
    mutating func merge(_ other: [Key: Value]) {
        for (key, value) in other {
            self[key] = value
        }
    }
    
    /// 转换为查询参数字符串
    var queryString: String {
        return map { "\($0.key)=\($0.value)" }
            .joined(separator: "&")
            .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
    }
}

// MARK: - UIViewController Extensions
extension UIViewController {
    
    /// 显示简单提示框
    func showAlert(title: String?, message: String?, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default) { _ in
            completion?()
        })
        present(alert, animated: true)
    }
    
    /// 显示错误提示
    func showError(_ message: String, completion: (() -> Void)? = nil) {
        showAlert(title: "错误", message: message, completion: completion)
    }
    
    /// 隐藏键盘
    func hideKeyboard() {
        view.endEditing(true)
    }
}

// MARK: - UIButton Extensions
extension UIButton {
    
    /// 设置按钮点击效果（高亮状态）
    func setHighlightedEffect(alpha: CGFloat = 0.7) {
        addTarget(self, action: #selector(buttonTouchDown), for: .touchDown)
        addTarget(self, action: #selector(buttonTouchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }
    
    @objc private func buttonTouchDown() {
        alpha = 0.7
    }
    
    @objc private func buttonTouchUp() {
        alpha = 1.0
    }
}

// MARK: - UI Component Factory Methods
extension UIView {
    
    /// 创建基础标签
    static func createLabel(
        text: String? = nil,
        font: UIFont = .systemFont(ofSize: 16),
        textColor: UIColor = .label,
        textAlignment: NSTextAlignment = .left,
        numberOfLines: Int = 1
    ) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = font
        label.textColor = textColor
        label.textAlignment = textAlignment
        label.numberOfLines = numberOfLines
        return label
    }
    
    /// 创建基础按钮
    static func createButton(
        title: String? = nil,
        titleColor: UIColor = .white,
        backgroundColor: UIColor = .systemBlue,
        font: UIFont = .systemFont(ofSize: 16, weight: .semibold),
        cornerRadius: CGFloat = 8
    ) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(titleColor, for: .normal)
        button.backgroundColor = backgroundColor
        button.titleLabel?.font = font
        button.layer.cornerRadius = cornerRadius
        return button
    }
    
    /// 创建基础文本输入框
    static func createTextField(
        placeholder: String? = nil,
        text: String? = nil,
        font: UIFont = .systemFont(ofSize: 16),
        textColor: UIColor = .label,
        borderStyle: UITextField.BorderStyle = .none,
        keyboardType: UIKeyboardType = .default
    ) -> UITextField {
        let textField = UITextField()
        textField.placeholder = placeholder
        textField.text = text
        textField.font = font
        textField.textColor = textColor
        textField.borderStyle = borderStyle
        textField.keyboardType = keyboardType
        return textField
    }
    
    /// 创建基础图片视图
    static func createImageView(
        image: UIImage? = nil,
        contentMode: UIView.ContentMode = .scaleAspectFill,
        cornerRadius: CGFloat = 0
    ) -> UIImageView {
        let imageView = UIImageView()
        imageView.image = image
        imageView.contentMode = contentMode
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = cornerRadius
        return imageView
    }
    
    /// 创建基础视图容器
    static func createView(
        backgroundColor: UIColor = .clear,
        cornerRadius: CGFloat = 0
    ) -> UIView {
        let view = UIView()
        view.backgroundColor = backgroundColor
        view.layer.cornerRadius = cornerRadius
        return view
    }
    
    /// 创建基础活动指示器
    static func createActivityIndicator(
        style: UIActivityIndicatorView.Style = .medium,
        color: UIColor = .systemGray
    ) -> UIActivityIndicatorView {
        let indicator = UIActivityIndicatorView(style: style)
        indicator.color = color
        indicator.hidesWhenStopped = true
        return indicator
    }
}

// MARK: - UserDefaults Extensions
extension UserDefaults {
    
    /// 安全存储 Codable 对象
    func set<T: Codable>(_ value: T, forKey key: String) {
        if let encoded = try? JSONEncoder().encode(value) {
            set(encoded, forKey: key)
        }
    }
    
    /// 安全获取 Codable 对象
    func get<T: Codable>(forKey key: String) -> T? {
        guard let data = data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}

// MARK: - URL Extensions
extension URL {
    
    /// 获取URL参数
    var queryParameters: [String: String] {
        guard let components = URLComponents(url: self, resolvingAgainstBaseURL: false),
              let queryItems = components.queryItems else {
            return [:]
        }
        
        var parameters: [String: String] = [:]
        for item in queryItems {
            parameters[item.name] = item.value
        }
        return parameters
    }
}

// MARK: - Bundle Extensions
extension Bundle {
    
    /// 应用版本号
    var appVersion: String {
        return infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    }
    
    /// 应用构建版本号
    var buildVersion: String {
        return infoDictionary?["CFBundleVersion"] as? String ?? ""
    }
    
    /// 应用显示名称
    var displayName: String {
        return infoDictionary?["CFBundleDisplayName"] as? String ?? ""
    }
}
