//
//  BaseTableViewCell.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/2.
//

import UIKit
import SnapKit

/// 基础表格单元格协议
protocol BaseCellProtocol: AnyObject {
    static var reuseIdentifier: String { get }
    func configure(with data: Any?)
    static func cellHeight(for data: Any?) -> CGFloat
}

/// 基础表格单元格
class BaseTableViewCell: UITableViewCell, BaseCellProtocol {
    
    // MARK: - Properties
    
    /// 重用标识符
    class var reuseIdentifier: String {
        return String(describing: self)
    }
    
    /// 内容容器视图
    private(set) lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()
    
    /// 分隔线
    private(set) lazy var separatorLine: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        view.isHidden = true
        return view
    }()
    
    // MARK: - Initialization
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
        setupConstraints()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        selectionStyle = .default
        
        contentView.addSubview(containerView)
        containerView.addSubview(separatorLine)
    }
    
    private func setupConstraints() {
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        separatorLine.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
            make.height.equalTo(0.5)
        }
    }
    
    // MARK: - Configuration
    
    /// 配置单元格数据
    func configure(with data: Any?) {
        // 子类重写此方法实现具体配置
    }
    
    /// 计算单元格高度
    class func cellHeight(for data: Any?) -> CGFloat {
        // 子类重写此方法实现高度计算
        return 44.0
    }
    
    // MARK: - Public Methods
    
    /// 显示分隔线
    func showSeparator(inset: UIEdgeInsets = .zero, color: UIColor = .separator) {
        separatorLine.isHidden = false
        separatorLine.backgroundColor = color
        
        separatorLine.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(inset.left)
            make.right.equalToSuperview().offset(-inset.right)
            make.bottom.equalToSuperview()
            make.height.equalTo(0.5)
        }
    }
    
    /// 隐藏分隔线
    func hideSeparator() {
        separatorLine.isHidden = true
    }
    
    /// 设置选中背景色
    func setSelectionColor(_ color: UIColor) {
        let backgroundView = UIView()
        backgroundView.backgroundColor = color
        selectedBackgroundView = backgroundView
    }
    
    /// 清除选中背景色
    func clearSelectionColor() {
        selectedBackgroundView = nil
    }
    
    // MARK: - Reuse
    
    override func prepareForReuse() {
        super.prepareForReuse()
        // 重置单元格状态
        hideSeparator()
        clearSelectionColor()
    }
}

// MARK: - 便捷注册和重用扩展
extension UITableView {
    
    /// 注册基础单元格
    func register<T: BaseTableViewCell>(_ cellClass: T.Type) {
        register(cellClass, forCellReuseIdentifier: T.reuseIdentifier)
    }
    
    /// 重用基础单元格
    func dequeueReusableCell<T: BaseTableViewCell>(_ cellClass: T.Type, for indexPath: IndexPath) -> T {
        guard let cell = dequeueReusableCell(withIdentifier: T.reuseIdentifier, for: indexPath) as? T else {
            fatalError("无法重用单元格: \(T.reuseIdentifier)")
        }
        return cell
    }
}