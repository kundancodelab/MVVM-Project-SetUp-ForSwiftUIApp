//
//  GeomatryGlobal.swift
//  TestMVVM-Repository
//
//  Created by IBArts on 09/12/25.
//

import Foundation

import SwiftUI
import Combine

@MainActor
final class GeometryGlobal: ObservableObject {
    static let shared = GeometryGlobal()
    
    // MARK: - Published Properties
    @Published var width: CGFloat = UIScreen.main.bounds.width
    @Published var height: CGFloat = UIScreen.main.bounds.height
    @Published var fontSize: CGFloat = 16
    @Published var isIPad: Bool = UIDevice.current.userInterfaceIdiom == .pad
    @Published var isLandscape: Bool = false
    
    // MARK: - Computed Properties
    var screenSize: CGSize {
        CGSize(width: width, height: height)
    }
    
    var safeAreaInsets: EdgeInsets {
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first?.windows.first else {
            return EdgeInsets()
        }
        let insets = window.safeAreaInsets
        return EdgeInsets(
            top: insets.top,
            leading: insets.left,
            bottom: insets.bottom,
            trailing: insets.right
        )
    }
    
    // MARK: - Responsive Sizes
    var responsivePadding: CGFloat {
        isIPad ? 24 : 16
    }
    
    var responsiveCardPadding: CGFloat {
        isIPad ? 32 : 24
    }
    
    var responsiveCornerRadius: CGFloat {
        isIPad ? 20 : 16
    }
    
    // MARK: - Private Init
    init() {
        updateMetrics(width: width, height: height)
    }
    
    // MARK: - Update Method
    func updateMetrics(width: CGFloat, height: CGFloat) {
        self.width = width
        self.height = height
        self.isLandscape = width > height
        
        // Responsive font sizing
        if isIPad {
            fontSize = width > 1000 ? 20 : 18
        } else {
            fontSize = width > 600 ? 18 : 16
        }
    }
}

// MARK: - Static Convenience (for backward compatibility)
extension GeometryGlobal {
    static var width: CGFloat { shared.width }
    static var height: CGFloat { shared.height }
    static var fontSize: CGFloat { shared.fontSize }
    static var isIPad: Bool { shared.isIPad }
}

extension GeometryGlobal {
    var safeAreaTop: CGFloat { safeAreaInsets.top }
}
