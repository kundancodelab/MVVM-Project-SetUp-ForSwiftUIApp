//
//  Router.swift
//  TestMVVM-Repository
//
//  Created by IBArts on 09/12/25.
//

import Foundation
import SwiftUI


protocol NavigationDestination {
    associatedtype Destination:View
    var title:String { get }
    
    @ViewBuilder
    var destinationView:Destination { get }
}

enum RootFLow {
    case auth
    case home
}





final class Router<Destination:NavigationDestination>: ObservableObject {
    @Published var navPaths:[Destination] = []
    
    func navigate(_ destination:Destination) {
        navPaths.append(destination)
    }
    
    func navigateBack() {
        guard !navPaths.isEmpty else { return }
        navPaths.removeLast()
    }
    
    func navigateToRoot() {
        navPaths.removeLast(navPaths.count)
    }
    
}
