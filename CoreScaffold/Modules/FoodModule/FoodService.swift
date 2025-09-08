//
//  FoodService.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/8.
//

import Foundation
import Combine

/// 食物服务协议
protocol FoodServiceProtocol {
    func getAllFood() -> AnyPublisher<[FoodItem], NetworkError>
    func getFoodByCategory(_ category: String) -> AnyPublisher<[FoodItem], NetworkError>
    func searchFood(query: String) -> AnyPublisher<[FoodItem], NetworkError>
    func getFoodDetail(id: String) -> AnyPublisher<FoodItem, NetworkError>
}

/// 食物服务实现
final class FoodService: FoodServiceProtocol {
    
    private let networkManager: NetworkManager
    
    init(networkManager: NetworkManager = .shared) {
        self.networkManager = networkManager
    }
    
    func getAllFood() -> AnyPublisher<[FoodItem], NetworkError> {
        return networkManager.getAllFood()
    }
    
    func getFoodByCategory(_ category: String) -> AnyPublisher<[FoodItem], NetworkError> {
        return networkManager.getFoodByCategory(category)
    }
    
    func searchFood(query: String) -> AnyPublisher<[FoodItem], NetworkError> {
        return networkManager.searchFood(query: query)
    }
    
    func getFoodDetail(id: String) -> AnyPublisher<FoodItem, NetworkError> {
        return networkManager.getFoodDetail(id: id)
    }
}