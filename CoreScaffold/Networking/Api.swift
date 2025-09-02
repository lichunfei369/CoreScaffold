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
    // 通用请求方法
    case get(path: String, parameters: [String: Any]?, headers: [String: String]?)
    case post(path: String, body: [String: Any]?, headers: [String: String]?)
    case put(path: String, body: [String: Any]?, headers: [String: String]?)
    
    // 具体业务接口
    case getAllFood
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
             .put(let path, _, _):
            return path
        case .getAllFood:
            return "/all"
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .get, .getAllFood:
            return .get
        case .post:
            return .post
        case .put:
            return .put
        }
    }
    
    var task: Task {
        switch self {
        case .get(_, let parameters, _):
            return .requestParameters(parameters: parameters ?? [:], encoding: URLEncoding.default)
        case .getAllFood:
            return .requestPlain
        case .post(_, let body, _),
             .put(_, let body, _):
            if let body = body {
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
             .put(_, _, let headers):
            var defaultHeaders = ["Content-Type": "application/json", "Accept": "application/json"]
            headers?.forEach { defaultHeaders[$0] = $1 }
            return defaultHeaders
        case .getAllFood:
            return ["Accept": "application/json"]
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

