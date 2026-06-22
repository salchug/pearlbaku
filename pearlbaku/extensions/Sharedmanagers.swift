//
//  Sharedmanagers.swift
//  pearlbaku
//
//  Created by salchug on 26.05.26.
//

import Foundation

// MARK: - FoodItem (shared model - replace your existing struct with this)

struct FoodItem: Equatable {
    let id: String
    let name: String
    let subtitle: String
    let price: Double
    let rating: Double
    let imageName: String
    var isFavorite: Bool = false

    static func == (lhs: FoodItem, rhs: FoodItem) -> Bool {
        lhs.id == rhs.id
    }
}

struct CartItem {
    let food: FoodItem
    var quantity: Int
}

// MARK: - FavoritesManager

class FavoritesManager {
    static let shared = FavoritesManager()
    private init() {}

    private(set) var items: [FoodItem] = []

    func add(_ item: FoodItem) {
        if !items.contains(item) {
            items.append(item)
            notify()
        }
    }

    func remove(_ item: FoodItem) {
        items.removeAll { $0.id == item.id }
        notify()
    }

    func toggle(_ item: FoodItem) {
        if contains(item) { remove(item) } else { add(item) }
    }

    func contains(_ item: FoodItem) -> Bool {
        items.contains(item)
    }

    private func notify() {
        NotificationCenter.default.post(name: .favoritesDidChange, object: nil)
    }
}

// MARK: - CartManager

class CartManager {
    static let shared = CartManager()
    private init() {}

    private(set) var items: [CartItem] = []

    func add(_ food: FoodItem) {
        if let idx = items.firstIndex(where: { $0.food.id == food.id }) {
            items[idx].quantity += 1
        } else {
            items.append(CartItem(food: food, quantity: 1))
        }
        notify()
    }

    func remove(_ food: FoodItem) {
        items.removeAll { $0.food.id == food.id }
        notify()
    }

    func totalPrice() -> Double {
        items.reduce(0) { $0 + $1.food.price * Double($1.quantity) }
    }

    var isEmpty: Bool { items.isEmpty }

    private func notify() {
        NotificationCenter.default.post(name: .cartDidChange, object: nil)
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let favoritesDidChange = Notification.Name("favoritesDidChange")
    static let cartDidChange      = Notification.Name("cartDidChange")
}
