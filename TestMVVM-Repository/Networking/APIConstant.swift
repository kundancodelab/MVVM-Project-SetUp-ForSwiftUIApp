//
//  APIConstant.swift
//  TestMVVM-Repository
//
//  Created by IBArts on 09/12/25.
//

import Foundation


class APIConstant {
    static let shared = APIConstant()
    
    
    //MARK: Live BASE URL
     let  BASE_URL = "https://api.siyaan.ibartstech.com"
    
    
    // MARK: Lcal BASE URL
    // let  BASE_URL = "https://api.apple.com"
    
    
    
    
    // MARK: End Ponts
    
    // MARK: AUTH
    let login = "/api/user/login"
    let signUp = "/api/user/signup"
    let forgotPassword = "/auth/forgotpassword"
    let updatePassword = "/api/user/update-password"
    let sendOTP = "/api/user/send-otp"
    let verifyOTP = "/api/user/verify-otp"
    let fetchProfile = "/api/user"
    let updateUser = "/api/user"
    let deleteAccount = "/api/user"
    
    
   
}
