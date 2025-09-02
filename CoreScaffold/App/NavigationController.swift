//
//  NavigationController.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/1.
//

import Foundation
import UIKit

///隐藏导航栏
protocol HideNavigationBarProtocol where Self: UIViewController {}

class NavigationController: UINavigationController {
    override func viewDidLoad() {
        super.viewDidLoad()
    
        delegate = self
        setupNavigationBarStyle()
    }
    func setupNavigationBarStyle() {
        let appearance = UINavigationBarAppearance()
        // 使用系统背景颜色，支持深色模式
        appearance.configureWithDefaultBackground()
        appearance.backgroundColor = .systemBackground
        
        // 使用系统标签颜色，自动适配深色模式
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.label,
            .font: UIFont.systemFont(ofSize: 17, weight: .semibold)
        ]
        
        appearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor.label,
            .font: UIFont.systemFont(ofSize: 34, weight: .bold)
        ]
        
        // 使用系统分隔线颜色
        appearance.shadowColor = .separator
        appearance.shadowImage = nil
        
        navigationBar.standardAppearance = appearance
        
        // iOS 15+ 滚动边缘外观
        if #available(iOS 15.0, *) {
            navigationBar.scrollEdgeAppearance = appearance
        }
        
        navigationBar.compactAppearance = appearance
        navigationBar.tintColor = .systemBlue // 统一导航栏按钮颜色
    }

    override func pushViewController(_ viewController: UIViewController, animated: Bool) {
        if viewControllers.count > 0 {
            viewController.hidesBottomBarWhenPushed = true
            let backButton = UIBarButtonItem(
                image: UIImage(systemName: "chevron.left"),
                style: .plain,
                target: self,
                action: #selector(customPopViewController)
            )
            viewController.navigationItem.leftBarButtonItem = backButton
            // 使用系统色调，自动适配深色模式
            viewController.navigationItem.leftBarButtonItem?.tintColor = .systemBlue
        }
        super.pushViewController(viewController, animated: animated)
    }

    @objc func customPopViewController() {
        popViewController(animated: true)
    }
}

extension NavigationController: UINavigationControllerDelegate {
    func navigationController(_ navigationController: UINavigationController, willShow viewController: UIViewController, animated: Bool) {
           if viewController is HideNavigationBarProtocol {
               self.setNavigationBarHidden(true, animated: animated)
           } else {
               self.setNavigationBarHidden(false, animated: animated)
           }
       }
}




