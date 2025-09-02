//
//  FoodListViewController.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/2.
//

import UIKit
import SnapKit
import MJRefresh

class FoodListViewController: UIViewController {
    
    // MARK: - Properties
    
    private var foodItems: [FoodItem] = []
    
    private lazy var baseTableView: BaseTableView = {
        let tableView = BaseTableView()
        tableView.configure(with: self, delegate: self)
        tableView.registerCell(FoodItemTableViewCell.self)
        return tableView
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupRefresh()
        registerCells()
        loadFoodData()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        title = "美食列表"
        view.backgroundColor = .systemBackground
        
        view.addSubview(baseTableView)
        baseTableView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }
    }
    
    private func setupRefresh() {
        let header = MJRefreshNormalHeader { [weak self] in
            self?.loadFoodData()
        }
        header.setTitle("下拉刷新", for: .idle)
        header.setTitle("释放刷新", for: .pulling)
        header.setTitle("正在刷新", for: .refreshing)
        baseTableView.tableView.mj_header = header
    }
    
    private func registerCells() {
        baseTableView.registerCell(FoodItemTableViewCell.self)
    }
    
    // MARK: - Data Loading
    
    private func loadFoodData() {
        baseTableView.startLoading()
        
        NetworkManager.shared.getAllFood { [weak self] result in
            DispatchQueue.main.async {
                self?.baseTableView.stopLoading()
                self?.baseTableView.tableView.mj_header?.endRefreshing()
                
                switch result {
                case .success(let foodResponse):
                    self?.foodItems = foodResponse.allItems
                    self?.baseTableView.reloadData()
                    
                    if self?.foodItems.isEmpty == true {
                        self?.showEmptyState()
                    } else {
                        self?.baseTableView.setEmptyView(nil)
                    }
                    
                case .failure(let error):
                    print("加载美食数据失败: \(error)")
                    self?.showErrorState()
                }
            }
        }
    }
    
    // MARK: - Empty & Error States
    
    private func showEmptyState() {
        let emptyView = createEmptyStateView(title: "暂无美食数据", subtitle: "下拉刷新重新加载")
        baseTableView.setEmptyView(emptyView)
    }
    
    private func showErrorState() {
        let errorView = createEmptyStateView(title: "加载失败", subtitle: "请检查网络连接后重试")
        baseTableView.setEmptyView(errorView)
    }
    
    private func createEmptyStateView(title: String, subtitle: String) -> UIView {
        let containerView = UIView()
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        titleLabel.textColor = UIColor.secondaryLabel
        titleLabel.textAlignment = .center
        
        let subtitleLabel = UILabel()
        subtitleLabel.text = subtitle
        subtitleLabel.font = UIFont.systemFont(ofSize: 14)
        subtitleLabel.textColor = UIColor.tertiaryLabel
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0
        
        containerView.addSubview(titleLabel)
        containerView.addSubview(subtitleLabel)
        
        titleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(-20)
        }
        
        subtitleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
            make.left.right.equalToSuperview().inset(40)
        }
        
        return containerView
    }
}

// MARK: - BaseTableViewDataSource

extension FoodListViewController: BaseTableViewDataSource {
    
    func numberOfSections() -> Int {
        return 1
    }
    
    func numberOfRows(in section: Int) -> Int {
        return foodItems.count
    }
    
    func cellData(for indexPath: IndexPath) -> Any? {
        return foodItems[indexPath.row]
    }
    
    func cellType(for indexPath: IndexPath) -> BaseTableViewCell.Type {
        return FoodItemTableViewCell.self
    }
}

// MARK: - BaseTableViewDelegate

extension FoodListViewController: BaseTableViewDelegate {
    
    func didSelectRow(at indexPath: IndexPath) {
        let foodItem = foodItems[indexPath.row]
        print("选中美食: \(foodItem.name)")
        // 这里可以添加跳转到详情页的逻辑
    }
    
    func didDeselectRow(at indexPath: IndexPath) {
        // 可选实现
    }
    
    func willDisplayCell(at indexPath: IndexPath) {
        // 可选实现，比如预加载图片
    }
    
    func heightForRow(at indexPath: IndexPath) -> CGFloat {
        return FoodItemTableViewCell.cellHeight(for: foodItems[indexPath.row])
    }
    
    func viewForHeader(in section: Int) -> UIView? {
        return nil
    }
    
    func heightForHeader(in section: Int) -> CGFloat {
        return 0
    }
    
    func viewForFooter(in section: Int) -> UIView? {
        return nil
    }
    
    func heightForFooter(in section: Int) -> CGFloat {
        return 0
    }
}
