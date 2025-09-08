//
//  Plugin.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/1.
//  插件会在每次请求时自动调用设置请求头

import Foundation
import Moya
import UIKit

/// 令牌插件 - 自动添加认证令牌到请求头
final class TokenPlugin: PluginType {
    
    private let tokenClosure: () -> String?
    
    /// 初始化令牌插件
    /// - Parameter tokenClosure: 返回当前令牌的闭包
    init(tokenClosure: @escaping () -> String?) {
        self.tokenClosure = tokenClosure
    }
    
    /// 准备请求，添加认证头
    func prepare(_ request: URLRequest, target: TargetType) -> URLRequest {
        var request = request
        
        // 添加认证令牌
        if let token = tokenClosure() {
            request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        // 添加通用请求头
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.addValue("application/json", forHTTPHeaderField: "Accept")
        
        // 添加设备信息
        let deviceModel = UIDevice.current.model
        let systemVersion = UIDevice.current.systemVersion
        request.addValue("\(deviceModel); iOS \(systemVersion)", forHTTPHeaderField: "User-Agent")
        
        return request
    }
    
    /// 请求完成后的处理
    func didReceive(_ result: Result<Response, MoyaError>, target: TargetType) {
        switch result {
        case .success(let response):
            // 可以在这里处理成功的响应，比如记录日志
            print("请求成功: \(target.path), 状态码: \(response.statusCode)")
            
            // 检查是否需要刷新令牌（例如 401 状态码）
            if response.statusCode == 401 {
                handleTokenExpired()
            }
            
        case .failure(let error):
            // 处理请求失败
            print("请求失败: \(target.path), 错误: \(error.localizedDescription)")
        }
    }
    
    /// 处理令牌过期
    private func handleTokenExpired() {
        // 这里可以发送通知，让应用处理令牌刷新
        NotificationCenter.default.post(name: .init("TokenExpiredNotification"), object: nil)
    }
}

/// 网络活动插件 - 监控网络活动状态
final class NetworkActivityPlugin: PluginType {
    
    private var numberOfActiveRequests = 0
    
    func willSend(_ request: RequestType, target: TargetType) {
        numberOfActiveRequests += 1
        updateNetworkActivityStatus()
    }
    
    func didReceive(_ result: Result<Response, MoyaError>, target: TargetType) {
        numberOfActiveRequests -= 1
        updateNetworkActivityStatus()
    }
    
    private func updateNetworkActivityStatus() {
        DispatchQueue.main.async {
            // 如果需要显示网络活动状态，可以通过通知或代理模式实现自定义UI
            let isActive = self.numberOfActiveRequests > 0
            NotificationCenter.default.post(
                name: NSNotification.Name("NetworkActivityStatusChanged"),
                object: nil,
                userInfo: ["isActive": isActive]
            )
        }
    }
}

/// 日志插件 - 记录网络请求日志
final class LoggingPlugin: PluginType {
    
    private let isDebug: Bool
    
    init(isDebug: Bool = true) {
        self.isDebug = isDebug
    }
    
    func willSend(_ request: RequestType, target: TargetType) {
        guard isDebug else { return }
        
        let url = request.request?.url?.absoluteString ?? "未知URL"
        let method = request.request?.httpMethod ?? "未知方法"
        
        print("🌐 发送请求: \(method) \(url)")
        
        if let headers = request.request?.allHTTPHeaderFields {
            print("📋 请求头: \(headers)")
        }
        
        if let body = request.request?.httpBody {
            if let bodyString = String(data: body, encoding: .utf8) {
                print("📦 请求体: \(bodyString)")
            } else {
                print("📦 请求体: [二进制数据，长度: \(body.count) 字节]")
            }
        } else {
            print("📦 请求体: 无")
        }
    }
    
    func didReceive(_ result: Result<Response, MoyaError>, target: TargetType) {
        guard isDebug else { return }
        
        switch result {
        case .success(let response):
            let url = response.request?.url?.absoluteString ?? "未知URL"
            print("✅ 请求成功: \(url), 状态码: \(response.statusCode)")
            
            if let dataString = String(data: response.data, encoding: .utf8) {
                print("📥 响应数据: \(dataString)")
            }
            
        case .failure(let error):
            let url = error.response?.request?.url?.absoluteString ?? "未知URL"
            print("❌ 请求失败: \(url), 错误: \(error.localizedDescription)")
            
            if let response = error.response,
               let errorString = String(data: response.data, encoding: .utf8) {
                print("📥 错误响应: \(errorString)")
            }
        }
    }
}
