//
//  MainTabBarController.swift
//  pearlbaku
//
//  Created by salchug on 17.01.26.
//

import UIKit

class MainTabBarController: UITabBarController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabBar()
        setupViewControllers()
        customizeTabBarAppearance()
    }
    
    private func setupTabBar() {
        tabBar.tintColor = UIColor(hex: "#E7AE21")
        tabBar.unselectedItemTintColor = UIColor(hex: "#8D8D8D")
        tabBar.backgroundColor = .white
        tabBar.layer.shadowColor = UIColor.black.cgColor
        tabBar.layer.shadowOpacity = 0.1
        tabBar.layer.shadowOffset = CGSize(width: 0, height: -1)
        tabBar.layer.shadowRadius = 3
    }
    
    private func customizeTabBarAppearance() {
        // Create a custom appearance
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        tabBarAppearance.backgroundColor = .white
        
        // Set the standard appearance
        tabBar.standardAppearance = tabBarAppearance
        
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = tabBarAppearance
        }
    }
    
    private func setupViewControllers() {
        // Create view controllers for each tab
        let homeVC = HomeViewController()
        let cartVC = CartViewController()
        let favoritesVC = FavoritesViewController()
        let profileVC = ProfileViewController()
        
        // Set up tab bar items
        homeVC.tabBarItem = createTabBarItem(title: "Home", imageName: "house", selectedImageName: "house.fill")
        cartVC.tabBarItem = createTabBarItem(title: "Cart", imageName: "cart", selectedImageName: "cart.fill")
        favoritesVC.tabBarItem = createTabBarItem(title: "Favorites", imageName: "heart", selectedImageName: "heart.fill")
        profileVC.tabBarItem = createTabBarItem(title: "Profile", imageName: "person", selectedImageName: "person.fill")
        
        // Embed in navigation controllers
        let homeNav = UINavigationController(rootViewController: homeVC)
        let cartNav = UINavigationController(rootViewController: cartVC)
        let favoritesNav = UINavigationController(rootViewController: favoritesVC)
        let profileNav = UINavigationController(rootViewController: profileVC)
        
        // Set view controllers
        viewControllers = [homeNav, cartNav, favoritesNav, profileNav]
        
        // Select home tab by default
        selectedIndex = 0
    }
    
    private func createTabBarItem(title: String, imageName: String, selectedImageName: String) -> UITabBarItem {
        let tabBarItem = UITabBarItem(
            title: title,
            image: UIImage(systemName: imageName),
            selectedImage: UIImage(systemName: selectedImageName)
        )
        
        // Customize text appearance
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10, weight: .medium)
        ]
        tabBarItem.setTitleTextAttributes(attributes, for: .normal)
        
        return tabBarItem
    }
}
