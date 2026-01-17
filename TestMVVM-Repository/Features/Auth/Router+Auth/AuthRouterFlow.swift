//
//  AuthRouterFlow.swift
//  TestMVVM-Repository
//
//  Created by IBArts on 09/12/25.
//

import Foundation
import SwiftUI

enum AuthFlow:NavigationDestination , Hashable {
    case login
    case signUp
    case ResetPassword
   // case termsandprivacy
//    case createNewPassword(String)
   // case veryOneTimePassword(String, Bool)
  //  case successPasswordUpdate
    
    var title: String {
        
        switch self {
        case .login:
            return "Login"
        case .signUp:
            return "Sign Up"
        case .ResetPassword:
            return "Reset Password"
    //    case .termsandprivacy:
   //         return "Terms And Privacy"
//        case .createNewPassword:
//            return "Update Password"
    //    case .veryOneTimePassword:
      //      return "Verify OTP"
   //     case .successPasswordUpdate:
  //          return "Successfully Updated Password"
        }
        
        
    }
    

    var destinationView: some View {
    
        switch self {
        case .login:
             LoginView()
        case .signUp:
            SignupView()
        case .ResetPassword:
            ResetPasswordView()
//        case .termsandprivacy:
//            TermsOfServiceView()
////        case .createNewPassword(let email):
////            CreateNewPasswordView(email:email)
//        case .veryOneTimePassword(let email, let isVerifyOTPNavigatedFromSignUp):
//            VerifyOTPView(isVerifyOTPNavigatedFromSignUp:isVerifyOTPNavigatedFromSignUp, email:email)
//        case .successPasswordUpdate:
//            SuccessPasswordView()
        }
    }
}


typealias AuthRouterFlow = Router<AuthFlow>
