//
//  Network.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/1.
//

import Foundation
import Moya
import Combine

/// 网络请求管理器 - 业务层封装
final class NetworkManager {
    
    static let shared = NetworkManager()
    
    private let networkService: NetworkServiceProtocol
    
    private init(networkService: NetworkServiceProtocol = NetworkService.shared) {
        self.networkService = networkService
    }
}

// MARK: - 具体业务接口
extension NetworkManager {
    
    /// 获取所有食物数据
    func getAllFood() -> AnyPublisher<[FoodItem], NetworkError> {
        return networkService.request(APIRouter.getAllFood)
            .map { (response: AllFoodResponse) in
                response.allItems
            }
            .eraseToAnyPublisher()
    }
    
    /// 按分类获取食物数据
    func getFoodByCategory(_ category: String) -> AnyPublisher<[FoodItem], NetworkError> {
        return networkService.get(path: "/food/category/\(category)", parameters: nil)
            .map { (response: AllFoodResponse) in
                response.allItems
            }
            .eraseToAnyPublisher()
    }
    
    /// 搜索食物
    func searchFood(query: String) -> AnyPublisher<[FoodItem], NetworkError> {
        let parameters = ["q": query]
        return networkService.get(path: "/food/search", parameters: parameters)
            .map { (response: AllFoodResponse) in
                response.allItems
            }
            .eraseToAnyPublisher()
    }
    
    /// 获取食物详情
    func getFoodDetail(id: String) -> AnyPublisher<FoodItem, NetworkError> {
        return networkService.get(path: "/food/\(id)", parameters: nil)
    }
    
    /// 创建新食物
    func createFood(_ food: FoodItem) -> AnyPublisher<FoodItem, NetworkError> {
        let body: [String: Any] = [
            "name": food.name,
            "price": food.price,
            "description": food.dsc
        ]
        return networkService.post(path: "/food", body: body)
    }
    
    /// 更新食物信息
    func updateFood(_ food: FoodItem) -> AnyPublisher<FoodItem, NetworkError> {
        let body: [String: Any] = [
            "name": food.name,
            "price": food.price,
            "description": food.dsc
        ]
        return networkService.put(path: "/food/\(food.id)", body: body)
    }
}
