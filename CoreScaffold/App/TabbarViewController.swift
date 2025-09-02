//
//  TabbarViewController.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/1.
//

import Foundation
import UIKit

class TabbarViewController: UITabBarController {

    // MARK: - Properties
    // 根据设计稿的颜色配置
    private let unselectedColor = UIColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0) // #999999
    private let selectedColor = UIColor(red: 0.2, green: 0.7, blue: 0.9, alpha: 1.0)   // #33B5E5
    private let backgroundColor = UIColor.white
    
    // Tab配置数据
    private let tabConfigs: [(title: String, imageName: String, viewController: UIViewController.Type)] = [
        ("Home", "tab_home", FoodListViewController.self),
        ("Search", "tab_search", UIViewController.self), // 临时使用UIViewController
        ("Favs", "tab_heart", UIViewController.self),   // 临时使用UIViewController
        ("Profile", "tab_user", UIViewController.self)  // 临时使用UIViewController
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupTabBarAppearance()
        setupViewControllers()
        setupTabBarInteraction()
    }
    
    // MARK: - Setup Methods
    private func setupTabBarAppearance() {
        // 配置TabBar外观 - 根据设计稿样式
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        
        // 设置背景颜色
        appearance.backgroundColor = backgroundColor
        
        // 设置顶部分隔线
        appearance.shadowColor = UIColor(red: 0.9, green: 0.9, blue: 0.9, alpha: 1.0)
        appearance.shadowImage = createSeparatorImage()
        
        // 配置标签项外观
        let itemAppearance = UITabBarItemAppearance()
        
        // 正常状态 - 根据设计稿
        itemAppearance.normal.iconColor = unselectedColor
        itemAppearance.normal.titleTextAttributes = [
            .foregroundColor: unselectedColor,
            .font: UIFont.systemFont(ofSize: 12, weight: .medium)
        ]
        
        // 选中状态 - 根据设计稿
        itemAppearance.selected.iconColor = selectedColor
        itemAppearance.selected.titleTextAttributes = [
            .foregroundColor: selectedColor,
            .font: UIFont.systemFont(ofSize: 12, weight: .semibold)
        ]
        
        // 移除选中时的背景
        itemAppearance.selected.badgeBackgroundColor = .clear
        itemAppearance.normal.badgeBackgroundColor = .clear
        
        appearance.stackedLayoutAppearance = itemAppearance
        appearance.inlineLayoutAppearance = itemAppearance
        appearance.compactInlineLayoutAppearance = itemAppearance
        
        // 应用外观配置
        tabBar.standardAppearance = appearance
        
        // iOS 15+ 滚动边缘外观
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
        
        // 设置全局色调
        tabBar.tintColor = selectedColor
        tabBar.unselectedItemTintColor = unselectedColor
        tabBar.isTranslucent = false
    }
    
    private func setupViewControllers() {
        var controllers: [UIViewController] = []
        
        for (index, config) in tabConfigs.enumerated() {
            let viewController: UIViewController
            
            // 根据类型创建对应的视图控制器
            if config.viewController == FoodListViewController.self {
                viewController = FoodListViewController()
            } else {
                // 临时创建占位视图控制器
                viewController = createPlaceholderViewController(title: config.title)
            }
            
            // 配置TabBarItem
            setupTabBarItem(for: viewController, config: config, index: index)
            
            // 包装在导航控制器中
            let navigationController = NavigationController(rootViewController: viewController)
            controllers.append(navigationController)
        }
        
        setViewControllers(controllers, animated: false)
    }
    
    private func setupTabBarItem(for viewController: UIViewController, config: (title: String, imageName: String, viewController: UIViewController.Type), index: Int) {
        viewController.title = config.title
        
        // 使用Assets中的图标
        let normalImage = UIImage(named: config.imageName)?.withRenderingMode(.alwaysTemplate)
        let selectedImage = UIImage(named: config.imageName)?.withRenderingMode(.alwaysTemplate)
        
        viewController.tabBarItem = UITabBarItem(
            title: config.title,
            image: normalImage,
            selectedImage: selectedImage
        )
        
        // 设置tag用于识别
        viewController.tabBarItem.tag = index
    }
    
    private func setupTabBarInteraction() {
        // 添加选中动画效果
        delegate = self
    }
    
    // MARK: - Helper Methods
    private func createSeparatorImage() -> UIImage? {
        let size = CGSize(width: 1, height: 1)
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        UIColor(red: 0.9, green: 0.9, blue: 0.9, alpha: 1.0).setFill()
        UIRectFill(CGRect(origin: .zero, size: size))
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image
    }
    
    private func createPlaceholderViewController(title: String) -> UIViewController {
        let viewController = UIViewController()
        viewController.view.backgroundColor = UIColor.systemBackground
        
        // 添加占位标签
        let label = UILabel()
        label.text = "\(title) Page\n\nComing Soon..."
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.textColor = UIColor.secondaryLabel
        
        viewController.view.addSubview(label)
        label.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: viewController.view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: viewController.view.centerYAnchor)
        ])
        
        return viewController
    }
    
    private func animateTabSelection(at index: Int) {
        guard let tabBarItems = tabBar.items,
              index < tabBarItems.count,
              let view = tabBar.subviews.first(where: { $0.frame.origin.x > 0 && $0.subviews.count > 0 }) else {
            return
        }
        
        // 获取对应的tab view
        let tabViews = tabBar.subviews.filter { $0.frame.origin.x > 0 && $0.subviews.count > 0 }
        guard index < tabViews.count else { return }
        
        let selectedTabView = tabViews[index]
        
        // 添加弹跳动画效果
        UIView.animate(withDuration: 0.1, animations: {
            selectedTabView.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                selectedTabView.transform = CGAffineTransform.identity
            }
        }
    }
}

// MARK: - UITabBarControllerDelegate
extension TabbarViewController: UITabBarControllerDelegate {
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        // 添加选中动画
        if let index = tabBarController.viewControllers?.firstIndex(of: viewController) {
            animateTabSelection(at: index)
        }
    }
    
    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
        // 可以在这里添加选中前的逻辑，比如权限检查等
        return true
    }
}
