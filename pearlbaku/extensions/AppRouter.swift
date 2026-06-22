//
//  AppRouter.swift
//  pearlbaku
//
//  Created by salchug on 17.01.26.
//

import UIKit
import FirebaseAuth
import FirebaseDatabase

class AppRouter {
    
    // MARK: - Singleton Instance
    static let shared = AppRouter()
    private init() {}
    
    // MARK: - Window Management
    private var window: UIWindow? {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            print("⚠️ No window scene found")
            return nil
        }
        
        // Get the first key window
        let keyWindow = windowScene.windows.first { $0.isKeyWindow }
        
        // If no key window found, use the first window
        if keyWindow == nil {
            print("⚠️ No key window found, using first window")
            return windowScene.windows.first
        }
        
        return keyWindow
    }
    
    // MARK: - Root View Controller Transitions
    func switchToMainTabBar() {
        print("🔄 Switching to MainTabBarController")
        
        guard let window = window else {
            print("❌ Failed to get window")
            return
        }
        
        let mainTabBar = MainTabBarController()
        
        // Animated transition
        UIView.transition(with: window,
                         duration: 0.3,
                         options: .transitionCrossDissolve,
                         animations: {
                            window.rootViewController = mainTabBar
                         },
                         completion: { _ in
                            print("✅ Successfully switched to MainTabBarController")
                         })
    }
    
    func switchToLogin() {
        print("🔄 Switching to Login")
        
        guard let window = window else {
            print("❌ Failed to get window")
            return
        }
        
        let loginVC = LoginViewController()
        let navController = UINavigationController(rootViewController: loginVC)
        
        // Customize navigation bar
        navController.navigationBar.tintColor = UIColor(hex: "#E7AE21")
        navController.navigationBar.titleTextAttributes = [
            .foregroundColor: UIColor(hex: "#252525")
        ]
        
        // Animated transition
        UIView.transition(with: window,
                         duration: 0.3,
                         options: .transitionCrossDissolve,
                         animations: {
                            window.rootViewController = navController
                         },
                         completion: { _ in
                            print("✅ Successfully switched to Login screen")
                         })
    }
    
    // MARK: - Authentication State Management
    func checkAuthenticationState() {
        print("🔐 Checking authentication state...")
        
        if let currentUser = Auth.auth().currentUser {
            print("👤 User found in Auth: \(currentUser.uid)")
            print("📧 Email: \(currentUser.email ?? "No email")")
            
            // Verify user exists in database
            verifyUserInDatabase(currentUser.uid) { [weak self] isValid, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("❌ Database verification error: \(error.localizedDescription)")
                    self.switchToLogin()
                    return
                }
                
                if isValid {
                    print("✅ User verified in database, switching to main tab bar")
                    DispatchQueue.main.async {
                        self.switchToMainTabBar()
                    }
                } else {
                    print("❌ User not found in database, forcing logout")
                    self.forceLogoutAndShowLogin()
                }
            }
        } else {
            print("👤 No user found in Auth, switching to login")
            DispatchQueue.main.async {
                self.switchToLogin()
            }
        }
    }
    
    // MARK: - Database Verification
    private func verifyUserInDatabase(_ uid: String, completion: @escaping (Bool, Error?) -> Void) {
        print("🔍 Verifying user in database: \(uid)")
        
        let database = Database.database(
            url: "https://pearlbaku-21200-default-rtdb.europe-west1.firebasedatabase.app/"
        ).reference()
        
        database.child("users").child(uid).getData { error, snapshot in
            if let error = error {
                print("❌ Database error: \(error.localizedDescription)")
                completion(false, error)
                return
            }
            
            guard let snapshot = snapshot else {
                print("❌ No snapshot data")
                completion(false, nil)
                return
            }
            
            if !snapshot.exists() {
                print("❌ User does not exist in database")
                completion(false, nil)
                return
            }
            
            // Check if user has required fields
            if let userData = snapshot.value as? [String: Any] {
                let hasEmail = userData["email"] != nil
                let hasName = userData["name"] != nil
                
                print("📊 User data: \(userData)")
                print("📧 Has email: \(hasEmail)")
                print("👤 Has name: \(hasName)")
                
                if hasEmail && hasName {
                    completion(true, nil)
                } else {
                    print("❌ User data incomplete")
                    completion(false, nil)
                }
            } else {
                print("❌ User data format invalid")
                completion(false, nil)
            }
        }
    }
    
    // MARK: - Logout
    func logout() {
        print("🚪 Logging out...")
        
        do {
            try Auth.auth().signOut()
            print("✅ Successfully signed out")
            switchToLogin()
        } catch {
            print("❌ Error signing out: \(error.localizedDescription)")
            // Even if sign out fails, switch to login
            switchToLogin()
        }
    }
    
    private func forceLogoutAndShowLogin() {
        print("🔓 Force logging out...")
        
        do {
            try Auth.auth().signOut()
            print("✅ Force logout successful")
        } catch {
            print("❌ Force logout error: \(error.localizedDescription)")
        }
        
        // Always switch to login
        DispatchQueue.main.async {
            self.switchToLogin()
        }
    }
    
    // MARK: - Utility Methods
    static func getCurrentViewController() -> UIViewController? {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
            return nil
        }
        
        return getTopViewController(from: rootViewController)
    }
    
    private static func getTopViewController(from viewController: UIViewController) -> UIViewController {
        if let presentedVC = viewController.presentedViewController {
            return getTopViewController(from: presentedVC)
        }
        
        if let navigationVC = viewController as? UINavigationController,
           let visibleVC = navigationVC.visibleViewController {
            return getTopViewController(from: visibleVC)
        }
        
        if let tabBarVC = viewController as? UITabBarController,
           let selectedVC = tabBarVC.selectedViewController {
            return getTopViewController(from: selectedVC)
        }
        
        return viewController
    }
    
    // MARK: - Debug Helper
    func printCurrentAuthState() {
        if let user = Auth.auth().currentUser {
            print("🔐 Current Auth State:")
            print("   User ID: \(user.uid)")
            print("   Email: \(user.email ?? "No email")")
            print("   Display Name: \(user.displayName ?? "No display name")")
            print("   Is Email Verified: \(user.isEmailVerified)")
            print("   Provider: \(user.providerData.first?.providerID ?? "No provider")")
        } else {
            print("🔐 No authenticated user found")
        }
    }
}

// MARK: - Static Convenience Methods
extension AppRouter {
    static func switchToMainTabBar() {
        shared.switchToMainTabBar()
    }
    
    static func switchToLogin() {
        shared.switchToLogin()
    }
    
    static func checkAuthState() {
        shared.checkAuthenticationState()
    }
    
    static func logoutUser() {
        shared.logout()
    }
    
    static func debugPrintAuthState() {
        shared.printCurrentAuthState()
    }
}
