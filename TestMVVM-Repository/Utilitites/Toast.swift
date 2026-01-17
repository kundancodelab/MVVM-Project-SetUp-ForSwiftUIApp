//
//  Toast.swift
//  SiyanReflect
//
//  Created by IBArts on 01/01/26.
//

import Foundation
import SwiftUI

enum ToastType {
    case success(String)
    case failure(String,Double)
    case info(String)
    
    var backgroundColor: Color {
        switch self {
        case .success: return .green
        case .failure: return .red
        case .info: return .blue
        }
    }
    
    var icon: Image {
        switch self {
        case .success: return Image(systemName: "checkmark.circle")
        case .failure: return Image(systemName: "xmark.octagon")
        case .info: return Image(systemName: "info.circle")
        }
    }
    
    var message: String {
        switch self {
        case .success(let message), .info(let message):
            return message
        case .failure(let message, _):
            return message
        }
    }
    
    var duration: Double {
        switch self {
        case .failure(_, let seconds): return seconds // Return the custom value
        default: return 3.0 // Everything else stays at 3 seconds
        }
    }
}



struct ShowToastAction {
    typealias Action = (ToastType) -> Void
    let action: Action
    
    func callAsFunction( _ type : ToastType) {
        action(type)
    }
}
  
// let's create environment object here .
extension  EnvironmentValues {
    @Entry  var showToast = ShowToastAction(action: {_ in })
        
}

struct ToastModifier: ViewModifier {
    @State  private var type : ToastType?
    @State private var dismissTask : DispatchWorkItem?
    func body(content: Content) -> some View {
        content
            .environment(\.showToast, ShowToastAction(action: { type  in
                withAnimation(.easeInOut) {
                    self.type = type
                }
                // cancel the previous dimissal task if any
                dismissTask?.cancel()
                // Shedule a new dismissal
                
                let task = DispatchWorkItem {
                    withAnimation(.easeInOut) {
                        self.type = nil
                    }
                    
                }
                self.dismissTask = task
                DispatchQueue.main.asyncAfter(deadline: .now() + type.duration, execute: task)
            }))
            .overlay(alignment: .top) {
                if let type {
                    ToastsView(toastType: type)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .padding(.top,50)
                }
            }
    }
}

extension View {
    func withToast() -> some View {
      modifier(ToastModifier())
    }
}
// Toast View

struct ToastView : View {
    let toastType: ToastType
    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            toastType.icon
                .foregroundStyle(.white)
            Text(toastType.message)
                .foregroundStyle(.white)
                .font(.subheadline)
                .multilineTextAlignment(.leading)
        }.padding()
            .background(toastType.backgroundColor)
            .cornerRadius(12)
            .shadow(radius: 4)
            .padding(.horizontal,16)
    }
}

// Preview
#Preview {
    ToastView(toastType: .success("Profile updated Successfully!"))
}
