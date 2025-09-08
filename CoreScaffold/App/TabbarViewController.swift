//
//  TabbarViewController.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/1.


import UIKit

class TabbarViewController: AnimatedTabBarController {

    // 未选中颜色 #000000 90%
    private let unselectedColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.9)
    // 选中颜色 #07C160 100%
    private let selectedColor = UIColor(red: 0.03, green: 0.76, blue: 0.38, alpha: 1.0)
    // 背景颜色 #F7F7F7 80%
    private let backgroundColor = UIColor(red: 0.97, green: 0.97, blue: 0.97, alpha: 0.8)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 先设置TabBar的外观
        setupTabBarAppearance()
        
        // 然后设置布局
        setupLayout()

    }
    
    private func setupTabBarAppearance() {
        // 配置TabBar外观 - iOS 16及以上版本
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = backgroundColor
        
        // 保留底部线条
        appearance.shadowColor = UIColor.lightGray.withAlphaComponent(0.3)
        appearance.shadowImage = nil
        
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        
        // 设置TabBar不透明
        tabBar.isTranslucent = false
        
        // 设置颜色
        tabBar.tintColor = selectedColor
        tabBar.unselectedItemTintColor = unselectedColor
    }
    

    private func setupLayout() {
                
        // // 添加视图控制器
        // let home =  HomeVC()
        // addChildController(home, title: "调阅",
        //                   imageName: "home")
        // 添加视图控制器
        let food = FoodListViewController()
        addChildController(food, title: "Food",
                          imageName: "tab_home")
        
        
    }

    private func addChildController(_ childController: UIViewController, title: String?, imageName: String) {
        childController.title = title
        
        // 为图像设置颜色 - iOS 16推荐使用.alwaysTemplate
        let normalImage = UIImage(named: imageName)?.withRenderingMode(.alwaysTemplate)
        let selectedImage = UIImage(named: imageName)?.withRenderingMode(.alwaysTemplate)
        
        childController.tabBarItem = UITabBarItem(
            title: title,
            image: normalImage,
            selectedImage: selectedImage
        )
        
        // 设置文字属性
        let normalAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10),
            .foregroundColor: unselectedColor
        ]
        
        let selectedAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10),
            .foregroundColor: selectedColor
        ]

        childController.tabBarItem.setTitleTextAttributes(normalAttributes, for: .normal)
        childController.tabBarItem.setTitleTextAttributes(selectedAttributes, for: .selected)
       
        addChild(NavigationController(rootViewController: childController))
    }

}

class AnimatedTabBarController: UITabBarController {

    private var bounceAnimation: CAKeyframeAnimation = {
        let bounceAnimation = CAKeyframeAnimation(keyPath: "transform.scale")
        bounceAnimation.values = [1.0, 1.4, 0.9, 1.02, 1.0]
        bounceAnimation.duration = TimeInterval(0.3)
        bounceAnimation.calculationMode = CAAnimationCalculationMode.cubic
        return bounceAnimation
    }()

    override func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
        guard let items = tabBar.items, let idx = items.firstIndex(of: item) else {
            return
        }

        if tabBar.subviews.count > idx + 1 {
            let tabBarButton = tabBar.subviews[idx + 1]
            if let imageView = findImageView(in: tabBarButton) {
                imageView.layer.add(bounceAnimation, forKey: nil)
            } else {
                print("No imageView found for the selected tab")
            }
        }
    }

    private func findImageView(in view: UIView) -> UIImageView? {
        if let imageView = view as? UIImageView {
            return imageView
        }

        for subview in view.subviews {
            if let imageView = findImageView(in: subview) {
                return imageView
            }
        }

        return nil
    }
}


