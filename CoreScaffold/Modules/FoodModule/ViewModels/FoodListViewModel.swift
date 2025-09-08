//
//  FoodListViewModel.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/8.
//

import Foundation
import Combine

// MARK: - Combine 扩展

extension Publisher {
    func asResult() -> AnyPublisher<Result<Output, Failure>, Never> {
        self
            .map(Result.success)
            .catch { Just(.failure($0)) }
            .eraseToAnyPublisher()
    }
}

/// 食物列表视图模型
final class FoodListViewModel {
    
    // MARK: - Input
    struct Input {
        let viewDidLoad: AnyPublisher<Void, Never>
        let refresh: AnyPublisher<Void, Never>
        let search: AnyPublisher<String, Never>
        let selectItem: AnyPublisher<IndexPath, Never>
    }
    
    // MARK: - Output
    struct Output {
        let foodItems: AnyPublisher<[FoodItem], Never>
        let isLoading: AnyPublisher<Bool, Never>
        let error: AnyPublisher<String, Never>
        let selectedFoodItem: AnyPublisher<FoodItem, Never>
    }
    
    // MARK: - Properties
    private let foodService: FoodServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - State
    @Published private var foodItems: [FoodItem] = []
    @Published private var isLoading = false
    @Published private var errorMessage: String? = nil
    
    init(foodService: FoodServiceProtocol) {
        self.foodService = foodService
    }
    
    // MARK: - Transform
    func transform(input: Input) -> Output {
        
        // 处理视图加载
        input.viewDidLoad
            .flatMap { [weak self] _ -> AnyPublisher<[FoodItem], Never> in
                guard let self = self else { return Empty().eraseToAnyPublisher() }
                self.isLoading = true
                return self.foodService.getAllFood()
                    .catch { error -> AnyPublisher<[FoodItem], Never> in
                        self.errorMessage = error.localizedDescription
                        return Just([]).eraseToAnyPublisher()
                    }
                    .handleEvents(receiveOutput: { [weak self] items in
                        self?.foodItems = items
                        self?.isLoading = false
                    })
                    .eraseToAnyPublisher()
            }
            .assign(to: \.foodItems, on: self)
            .store(in: &cancellables)
        
        // 处理刷新
        input.refresh
            .flatMap { [weak self] _ -> AnyPublisher<[FoodItem], Never> in
                guard let self = self else { return Empty().eraseToAnyPublisher() }
                self.isLoading = true
                return self.foodService.getAllFood()
                    .catch { error -> AnyPublisher<[FoodItem], Never> in
                        self.errorMessage = error.localizedDescription
                        return Just([]).eraseToAnyPublisher()
                    }
                    .handleEvents(receiveOutput: { [weak self] items in
                        self?.foodItems = items
                        self?.isLoading = false
                    })
                    .eraseToAnyPublisher()
            }
            .assign(to: \.foodItems, on: self)
            .store(in: &cancellables)
        
        // 处理搜索
        input.search
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .flatMap { [weak self] query -> AnyPublisher<[FoodItem], Never> in
                guard let self = self, !query.isEmpty else {
                    return self?.foodService.getAllFood()
                        .catch { _ in Just([]).eraseToAnyPublisher() }
                        .eraseToAnyPublisher() ?? Empty().eraseToAnyPublisher()
                }
                return self.foodService.searchFood(query: query)
                    .catch { _ in Just([]).eraseToAnyPublisher() }
                    .eraseToAnyPublisher()
            }
            .assign(to: \.foodItems, on: self)
            .store(in: &cancellables)
        
        // 处理选中项
        let selectedFoodItem = input.selectItem
            .map { [weak self] indexPath -> FoodItem? in
                guard let self = self, self.foodItems.indices.contains(indexPath.row) else {
                    return nil
                }
                return self.foodItems[indexPath.row]
            }
            .compactMap { $0 }
            .eraseToAnyPublisher()
        
        return Output(
            foodItems: $foodItems.eraseToAnyPublisher(),
            isLoading: $isLoading.eraseToAnyPublisher(),
            error: $errorMessage.compactMap { $0 }.eraseToAnyPublisher(),
            selectedFoodItem: selectedFoodItem
        )
    }
    
    // MARK: - Helper Methods
    func foodItem(at indexPath: IndexPath) -> FoodItem? {
        guard foodItems.indices.contains(indexPath.row) else { return nil }
        return foodItems[indexPath.row]
    }
    
    func numberOfItems() -> Int {
        return foodItems.count
    }
}