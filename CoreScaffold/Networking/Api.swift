//
//  Api.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/1.
//

import Foundation
import Moya

/// API 环境配置
enum APIEnvironment {
    case development
    case testing
    case production
    
    var baseURL: String {
        switch self {
        case .development:
            return "http://localhost:3000"
        case .testing:
            return "http://localhost:3000"
        case .production:
            return "https://api.example.com"
        }
    }
}

/// 当前API环境
let currentEnvironment: APIEnvironment = .development

/// API 路由定义
enum APIRouter {
    // 通用请求方法 (headers 参数可选，适配 Plugin 自动设置)
    case get(path: String, parameters: [String: Any]?, headers: [String: String]? = nil)
    case post(path: String, body: [String: Any]?, headers: [String: String]? = nil)
    case put(path: String, body: [String: Any]?, headers: [String: String]? = nil)
    case delete(path: String, parameters: [String: Any]?, headers: [String: String]? = nil)
    
    // 具体业务接口
    case getAllFood
    case getFoodDetail(id: String)
    case searchFood(query: String)
    case getFoodByCategory(category: String)
}

// MARK: - TargetType 实现
extension APIRouter: TargetType {
    var baseURL: URL {
        switch self {
        case .getAllFood:
            return URL(string: "https://free-food-menus-api-two.vercel.app")!
        default:
            return URL(string: currentEnvironment.baseURL)!
        }
    }
    
    var path: String {
        switch self {
        case .get(let path, _, _),
             .post(let path, _, _),
             .put(let path, _, _),
             .delete(let path, _, _):
            return path
        case .getAllFood:
            return "/all"
        case .getFoodDetail(let id):
            return "/food/\(id)"
        case .searchFood(let query):
            return "/food/search"
        case .getFoodByCategory(let category):
            return "/food/category/\(category)"
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .get, .getAllFood, .getFoodDetail, .searchFood, .getFoodByCategory:
            return .get
        case .post:
            return .post
        case .put:
            return .put
        case .delete:
            return .delete
        }
    }
    
    var task: Task {
        switch self {
        case .get(_, let parameters, _),
             .delete(_, let parameters, _):
            if let parameters = parameters, !parameters.isEmpty {
                return .requestParameters(parameters: parameters, encoding: URLEncoding.default)
            } else {
                return .requestPlain
            }
        case .getAllFood, .getFoodDetail:
            return .requestPlain
        case .searchFood(let query):
            return .requestParameters(parameters: ["q": query], encoding: URLEncoding.default)
        case .getFoodByCategory(let category):
            return .requestParameters(parameters: ["category": category], encoding: URLEncoding.default)
        case .post(_, let body, _),
             .put(_, let body, _):
            if let body = body, !body.isEmpty {
                return .requestParameters(parameters: body, encoding: JSONEncoding.default)
            } else {
                return .requestPlain
            }
        }
    }
    
    var headers: [String: String]? {
        switch self {
        case .get(_, _, let headers),
             .post(_, _, let headers),
             .put(_, _, let headers),
             .delete(_, _, let headers):
            // 如果外部提供了 headers，则使用外部提供的
            // 否则返回 nil，让 Plugin 自动处理请求头
            if let headers = headers, !headers.isEmpty {
                var defaultHeaders = ["Content-Type": "application/json", "Accept": "application/json"]
                headers.forEach { defaultHeaders[$0] = $1 }
                return defaultHeaders
            } else {
                // 返回 nil，让 TokenPlugin 自动设置请求头
                return nil
            }
        case .getAllFood,
             .getFoodDetail,
             .searchFood,
             .getFoodByCategory:
            // 返回 nil，让 Plugin 自动设置通用请求头
            return nil
        }
    }
    
    var sampleData: Data {
        // 基础JSON结构，支持中文内容显示
        let json: [String: Any] = [
            "code": 200,
            "message": "",
            "data": [:] as [String: Any]
        ]
        
        do {
            return try JSONSerialization.data(withJSONObject: json, options: .fragmentsAllowed)
        } catch {
            return Data()
        }
    }
}

