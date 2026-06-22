//
//  SceneDelegate.swift
//  pearlbaku
//
//  Created by salchug on 05.12.25.
//

import UIKit
import FirebaseAuth
import FirebaseDatabase

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    var window: UIWindow?
    var authListenerHandle: AuthStateDidChangeListenerHandle?

    
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        window = UIWindow(windowScene: windowScene)
        window?.overrideUserInterfaceStyle = .light
        window?.makeKeyAndVisible()
        
        authListenerHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self = self else { return }
            
            if let user = user {
                self.loadUserDataAndGoHome(user: user)
            } else {
                self.showGetStarted()
            }
        }
    }
    
    private func showGetStarted() {
        let getStartedVC = GetStartedViewController()
        let navigationController = UINavigationController(rootViewController: getStartedVC)
        
        navigationController.navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationController.navigationBar.shadowImage = UIImage()
        navigationController.navigationBar.isTranslucent = true
        
        window?.rootViewController = navigationController
    }

    private func loadUserDataAndGoHome(user: User) {
        let database = Database.database(
            url: "https://pearlbaku-21200-default-rtdb.europe-west1.firebasedatabase.app/"
        ).reference()
        
        database.child("users").child(user.uid).getData { error, snapshot in
            
            if let data = snapshot?.value as? [String: Any] {
                UserSession.shared.userName = data["name"] as? String ?? user.displayName ?? "User"
                UserSession.shared.userEmail = data["email"] as? String ?? user.email ?? ""
            } else {
                UserSession.shared.userName = user.displayName ?? "User"
                UserSession.shared.userEmail = user.email ?? ""
            }
            
            AppRouter.shared.switchToMainTabBar()
        }
    }
    
    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }
    
    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }
    
    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }
    
    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }
    
    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }
    
    
}

