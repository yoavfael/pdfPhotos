//
//  AppDelegate.swift
//  PDF Photos Converter
//
//  Created by Hiren Tank on 19/02/26.
//

import UIKit
import GoogleMobileAds
@main
class AppDelegate: UIResponder, UIApplicationDelegate {



    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        MobileAds.shared.start(completionHandler: nil)
        
        AppOpenAdManager.shared.loadAd()
      //  MobileAds.shared.requestConfiguration.testDeviceIdentifiers = [ "cc146adca823a60bcdea115b61648bbd" ]
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
        
     
        
        
        
            let rootViewController = application.windows.first(
                where: { $0.isKeyWindow })?.rootViewController
            if let rootViewController = rootViewController {
                // Do not show app open ad if the current view controller is SplashViewController.
                //          if rootViewController is SplashViewController {
                //            return
                //          }
                AppOpenAdManager.shared.showAdIfAvailable(viewController: rootViewController)
            }
        
      
    }
    
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }


}

