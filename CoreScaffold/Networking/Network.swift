//
//  Network.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/1.
//

import Foundation
import Moya
import Combine

/// 网络请求管理器
final class NetworkManager {
    
    static let shared = NetworkManager()
    
    // Moya Provider
    private var provider: MoyaProvider<APIRouter>
    
    
    private init() {
        // Replace with actual token closure
        let tokenPlugin = TokenPlugin { return "your_token_here" }
        let activityPlugin = NetworkActivityPlugin()
        let loggingPlugin = LoggingPlugin()
        provider = MoyaProvider<APIRouter>(plugins: [tokenPlugin, activityPlugin, loggingPlugin])
    }
}

// MARK: - 基础请求方法
extension NetworkManager {
    func request(_ target: APIRouter, completion: @escaping (Result<Moya.Response, MoyaError>) -> Void) {
        provider.request(target, completion: completion)
    }
    
    func get(path: String, parameters: [String: Any]? = nil, headers: [String: String]? = nil, completion: @escaping (Result<Moya.Response, MoyaError>) -> Void) {
        request(.get(path: path, parameters: parameters, headers: headers), completion: completion)
    }
    
    func post(path: String, body: [String: Any]? = nil, headers: [String: String]? = nil, completion: @escaping (Result<Moya.Response, MoyaError>) -> Void) {
        request(.post(path: path, body: body, headers: headers), completion: completion)
    }
    
    func put(path: String, body: [String: Any]? = nil, headers: [String: String]? = nil, completion: @escaping (Result<Moya.Response, MoyaError>) -> Void) {
        request(.put(path: path, body: body, headers: headers), completion: completion)
    }
}

// MARK: - 具体业务接口
extension NetworkManager {
    /// 获取所有食物数据
    func getAllFood(completion: @escaping (Result<AllFoodResponse, Error>) -> Void) {
        request(.getAllFood) { result in
            switch result {
            case .success(let response):
                do {
                    let foodResponse = try JSONDecoder().decode(AllFoodResponse.self, from: response.data)
                    completion(.success(foodResponse))
                } catch {
                    completion(.failure(error))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
