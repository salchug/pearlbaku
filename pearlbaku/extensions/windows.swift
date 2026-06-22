//
//  windows.swift
//  pearlbaku
//
//  Created by salchug on 17.01.26.
//

import UIKit

extension UIWindow {
    static var key: UIWindow? {
        // Get all connected scenes
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            return nil
        }
        
        // Get the key window from the window scene
        return windowScene.windows.first { $0.isKeyWindow }
    }
}
