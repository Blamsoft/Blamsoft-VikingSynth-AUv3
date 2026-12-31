//
//  SceneDelegate.swift
//  Viking
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }

        if window == nil {
            window = windowScene.windows.first
        }
        if window == nil {
            let window = UIWindow(windowScene: windowScene)
            window.rootViewController = UIStoryboard(name: "Main", bundle: nil).instantiateInitialViewController()
            self.window = window
        }

        window?.makeKeyAndVisible()
        (UIApplication.shared.delegate as? AppDelegate)?.window = window
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        if (UIApplication.shared.delegate as? AppDelegate)?.window === window {
            (UIApplication.shared.delegate as? AppDelegate)?.window = nil
        }
        window = nil
    }
}
