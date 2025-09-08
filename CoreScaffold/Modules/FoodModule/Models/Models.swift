//
//  Models.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/2.
//

import Foundation

// MARK: - 通用食物数据模型
struct FoodItem: Codable, Identifiable {
    let id: String
    let img: String
    let name: String
    let dsc: String
    let price: Double
    let rate: Int
    let country: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case img
        case name
        case dsc
        case price
        case rate
        case country
    }
}

// MARK: - 所有食物数据响应模型
struct AllFoodResponse: Codable {
    let bbqs: [FoodItem]
    let burgers: [FoodItem]?
    let breads: [FoodItem]?
    let chocolates: [FoodItem]?
    let desserts: [FoodItem]?
    let drinks: [FoodItem]?
    let fried_chicken: [FoodItem]?
    let ice_cream: [FoodItem]?
    let pizzas: [FoodItem]?
    let porks: [FoodItem]?
    let sandwiches: [FoodItem]?
    let sausages: [FoodItem]?
    let steaks: [FoodItem]?
    
    enum CodingKeys: String, CodingKey {
        case bbqs
        case burgers
        case breads
        case chocolates
        case desserts
        case drinks
        case fried_chicken = "fried-chicken"
        case ice_cream = "ice-cream"
        case pizzas
        case porks
        case sandwiches
        case sausages
        case steaks
    }
    
    // 获取所有食物项目的扁平化数组
    var allItems: [FoodItem] {
        var items: [FoodItem] = []
        items.append(contentsOf: bbqs)
        if let burgers = burgers { items.append(contentsOf: burgers) }
        if let breads = breads { items.append(contentsOf: breads) }
        if let chocolates = chocolates { items.append(contentsOf: chocolates) }
        if let desserts = desserts { items.append(contentsOf: desserts) }
        if let drinks = drinks { items.append(contentsOf: drinks) }
        if let fried_chicken = fried_chicken { items.append(contentsOf: fried_chicken) }
        if let ice_cream = ice_cream { items.append(contentsOf: ice_cream) }
        if let pizzas = pizzas { items.append(contentsOf: pizzas) }
        if let porks = porks { items.append(contentsOf: porks) }
        if let sandwiches = sandwiches { items.append(contentsOf: sandwiches) }
        if let sausages = sausages { items.append(contentsOf: sausages) }
        if let steaks = steaks { items.append(contentsOf: steaks) }
        return items
    }
}
