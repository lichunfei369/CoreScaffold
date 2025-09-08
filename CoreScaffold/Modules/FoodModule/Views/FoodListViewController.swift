//
//  FoodListViewController.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/2.
//

import UIKit
import SnapKit
import MJRefresh
import Combine

class FoodListViewController: UIViewController {
    
    // MARK: - Properties
    
    private let viewModel: FoodListViewModel
    private var cancellables = Set<AnyCancellable>()
    private var foodItems: [FoodItem] = []
    
    private lazy var baseTableView: BaseTableView = {
        let tableView = BaseTableView()
        tableView.configure(with: self, delegate: self)
        tableView.registerCell(FoodItemTableViewCell.self)
        return tableView
    }()
    
    // MARK: - Initialization
    
    init() {
        let foodService = FoodService()
        self.viewModel = FoodListViewModel(foodService: foodService)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        let foodService = FoodService()
        self.viewModel = FoodListViewModel(foodService: foodService)
        super.init(coder: coder)
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupRefresh()
        registerCells()
        bindViewModel()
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
    
    // MARK: - Binding
    
    private func bindViewModel() {
        let input = FoodListViewModel.Input(
            viewDidLoad: Just(()).eraseToAnyPublisher(),
            refresh: PassthroughSubject<Void, Never>().eraseToAnyPublisher(),
            search: PassthroughSubject<String, Never>().eraseToAnyPublisher(),
            selectItem: PassthroughSubject<IndexPath, Never>().eraseToAnyPublisher()
        )
        
        let output = viewModel.transform(input: input)
        
        output.foodItems
            .receive(on: DispatchQueue.main)
            .sink { [weak self] items in
                self?.foodItems = items
                self?.baseTableView.reloadData()
                
                if items.isEmpty {
                    self?.showEmptyState()
                } else {
                    self?.baseTableView.setEmptyView(nil)
                }
            }
            .store(in: &cancellables)
        
        output.isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] loading in
                if loading {
                    self?.baseTableView.startLoading()
                } else {
                    self?.baseTableView.stopLoading()
                    self?.baseTableView.tableView.mj_header?.endRefreshing()
                }
            }
            .store(in: &cancellables)
        
        output.error
            .receive(on: DispatchQueue.main)
            .sink { [weak self] errorMessage in
                print("加载美食数据失败: \(errorMessage)")
                self?.showErrorState()
            }
            .store(in: &cancellables)
        
        output.selectedFoodItem
            .receive(on: DispatchQueue.main)
            .sink { [weak self] foodItem in
                self?.showFoodDetail(foodItem: foodItem)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Data Loading
    
    private func loadFoodData() {
        // 通过 ViewModel 处理数据加载
        let input = FoodListViewModel.Input(
            viewDidLoad: Just(()).eraseToAnyPublisher(),
            refresh: Just(()).eraseToAnyPublisher(),
            search: PassthroughSubject<String, Never>().eraseToAnyPublisher(),
            selectItem: PassthroughSubject<IndexPath, Never>().eraseToAnyPublisher()
        )
        
        _ = viewModel.transform(input: input)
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
        showFoodDetail(foodItem: foodItem)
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

// MARK: - Navigation
extension FoodListViewController {
    private func showFoodDetail(foodItem: FoodItem) {
        let alert = UIAlertController(
            title: foodItem.name,
            message: "\(foodItem.dsc)\n价格: $\(foodItem.price)\n评分: \(foodItem.rate)/5\n产地: \(foodItem.country)",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
}
