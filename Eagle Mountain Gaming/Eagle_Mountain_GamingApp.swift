//
//  Eagle_Mountain_GamingApp.swift
//  Eagle Mountain Gaming

import SwiftUI

@main
struct Eagle_Mountain_GamingApp: App {
    @UIApplicationDelegateAdaptor(EagleAppDelegate.self) private var appDelegate
    var body: some Scene {
        WindowGroup {
            EagleGameInitialView()
        }
    }
}
