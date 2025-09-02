//
//  BaseTableView.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/2.
//

import UIKit
import Combine

/// 表格视图数据源协议
protocol BaseTableViewDataSource: AnyObject {
    func numberOfSections() -> Int
    func numberOfRows(in section: Int) -> Int
    func cellData(for indexPath: IndexPath) -> Any?
    func cellType(for indexPath: IndexPath) -> BaseTableViewCell.Type
}

/// 表格视图代理协议
protocol BaseTableViewDelegate: AnyObject {
    func didSelectRow(at indexPath: IndexPath)
    func didDeselectRow(at indexPath: IndexPath)
    func willDisplayCell(at indexPath: IndexPath)
    func heightForRow(at indexPath: IndexPath) -> CGFloat
    func viewForHeader(in section: Int) -> UIView?
    func heightForHeader(in section: Int) -> CGFloat
    func viewForFooter(in section: Int) -> UIView?
    func heightForFooter(in section: Int) -> CGFloat
}

/// 基础表格视图
class BaseTableView: UIView {
    
    // MARK: - Properties
    
    weak var dataSource: BaseTableViewDataSource?
    weak var delegate: BaseTableViewDelegate?
    
    private(set) lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.tableFooterView = UIView()
        tableView.showsVerticalScrollIndicator = false
        tableView.keyboardDismissMode = .onDrag
        return tableView
    }()
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    // MARK: - Public Methods
    
    /// 刷新表格数据
    func reloadData() {
        tableView.reloadData()
    }
    
    /// 注册单元格类型
    func registerCell<T: BaseTableViewCell>(_ cellClass: T.Type) {
        tableView.register(cellClass, forCellReuseIdentifier: T.reuseIdentifier)
    }
    
    /// 批量注册单元格类型
    func registerCells(_ cellClasses: [BaseTableViewCell.Type]) {
        cellClasses.forEach { registerCell($0) }
    }
    
    /// 滚动到指定位置
    func scrollToRow(at indexPath: IndexPath, at scrollPosition: UITableView.ScrollPosition, animated: Bool) {
        tableView.scrollToRow(at: indexPath, at: scrollPosition, animated: animated)
    }
    
    /// 开始加载动画
    func startLoading() {
        // 可以添加加载指示器
        tableView.isUserInteractionEnabled = false
    }
    
    /// 结束加载动画
    func stopLoading() {
        tableView.isUserInteractionEnabled = true
    }
    
    /// 设置空状态视图
    func setEmptyView(_ view: UIView?) {
        tableView.backgroundView = view
    }
    
    /// 设置表格样式
    func setTableStyle(separatorStyle: UITableViewCell.SeparatorStyle = .none,
                      separatorColor: UIColor = .separator,
                      separatorInset: UIEdgeInsets = .zero) {
        tableView.separatorStyle = separatorStyle
        tableView.separatorColor = separatorColor
        tableView.separatorInset = separatorInset
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate
extension BaseTableView: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return dataSource?.numberOfSections() ?? 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource?.numberOfRows(in: section) ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let dataSource = dataSource else {
            return UITableViewCell()
        }
        
        let cellType = dataSource.cellType(for: indexPath)
        let cellData = dataSource.cellData(for: indexPath)
        
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.reuseIdentifier, for: indexPath)
        
        if let baseCell = cell as? BaseTableViewCell {
            baseCell.configure(with: cellData)
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        delegate?.didSelectRow(at: indexPath)
    }
    
    func tableView(_ tableView: UITableView, didDeselectRowAt indexPath: IndexPath) {
        delegate?.didDeselectRow(at: indexPath)
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        delegate?.willDisplayCell(at: indexPath)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return delegate?.heightForRow(at: indexPath) ?? UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        return delegate?.viewForHeader(in: section)
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return delegate?.heightForHeader(in: section) ?? 0
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return delegate?.viewForFooter(in: section)
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return delegate?.heightForFooter(in: section) ?? 0
    }
}

// MARK: - 便捷扩展
extension BaseTableView {
    
    /// 快速配置表格
    func configure(with dataSource: BaseTableViewDataSource, delegate: BaseTableViewDelegate? = nil) {
        self.dataSource = dataSource
        self.delegate = delegate
        reloadData()
    }
    
}
