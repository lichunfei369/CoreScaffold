//
//  NetworkService.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/8.
//

import Foundation
import Moya
import Combine

/// 网络错误类型
enum NetworkError: Error {
    case invalidURL
    case invalidResponse
    case statusCode(Int)
    case decodingError(Error)
    case moyaError(MoyaError)
    case unknown(Error)
}

/// 网络服务协议
protocol NetworkServiceProtocol {
    func request<T: Decodable>(_ target: APIRouter) -> AnyPublisher<T, NetworkError>
    func get<T: Decodable>(path: String, parameters: [String: Any]?) -> AnyPublisher<T, NetworkError>
    func post<T: Decodable>(path: String, body: [String: Any]?) -> AnyPublisher<T, NetworkError>
    func put<T: Decodable>(path: String, body: [String: Any]?) -> AnyPublisher<T, NetworkError>
    func delete<T: Decodable>(path: String, parameters: [String: Any]?) -> AnyPublisher<T, NetworkError>
}

/// 网络服务实现
final class NetworkService: NetworkServiceProtocol {
    
    static let shared = NetworkService()
    
    private let provider: MoyaProvider<APIRouter>
    
    private init() {
        // 创建插件数组
        let plugins: [PluginType] = [
            TokenPlugin { 
                // 这里可以返回实际的令牌，暂时返回空
                nil
            },
            NetworkActivityPlugin(),
            LoggingPlugin(isDebug: true)
        ]
        
        provider = MoyaProvider<APIRouter>(plugins: plugins)
    }
    
    /// 通用请求方法
    func request<T: Decodable>(_ target: APIRouter) -> AnyPublisher<T, NetworkError> {
        return Future<T, NetworkError> { promise in
            self.provider.request(target) { result in
                switch result {
                case .success(let response):
                    do {
                        // 检查状态码
                        guard (200...299).contains(response.statusCode) else {
                            promise(.failure(.statusCode(response.statusCode)))
                            return
                        }
                        
                        // 解码响应数据
                        let decodedData = try JSONDecoder().decode(T.self, from: response.data)
                        promise(.success(decodedData))
                    } catch {
                        promise(.failure(.decodingError(error)))
                    }
                case .failure(let error):
                    promise(.failure(.moyaError(error)))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    /// GET 请求
    func get<T: Decodable>(path: String, parameters: [String: Any]?) -> AnyPublisher<T, NetworkError> {
        let target = APIRouter.get(path: path, parameters: parameters)
        return request(target)
    }
    
    /// POST 请求
    func post<T: Decodable>(path: String, body: [String: Any]?) -> AnyPublisher<T, NetworkError> {
        let target = APIRouter.post(path: path, body: body)
        return request(target)
    }
    
    /// PUT 请求
    func put<T: Decodable>(path: String, body: [String: Any]?) -> AnyPublisher<T, NetworkError> {
        let target = APIRouter.put(path: path, body: body)
        return request(target)
    }
    
    /// DELETE 请求
    func delete<T: Decodable>(path: String, parameters: [String: Any]?) -> AnyPublisher<T, NetworkError> {
        let target = APIRouter.delete(path: path, parameters: parameters)
        return request(target)
    }
}