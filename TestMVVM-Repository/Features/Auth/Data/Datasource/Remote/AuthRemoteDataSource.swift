//
//  AuthRemoteDataSource.swift
//  TestMVVM-Repository
//
//  Created by IBArts on 09/12/25.
//

import Foundation

import UIKit
protocol AuthRemoteDataSource {
    func login(email: String, password: String) async throws -> UserDetailDM
    func signup(parameters: [String: Any]) async throws -> UserDetailDM
    func updatePassword(email: String, newPassword: String) async throws -> UserDetailDM
    func sendOTP(email: String) async throws -> CommonDM
    func verifyOTP(email:String, OTP: String) async throws -> CommonDM
    func updateProfile(firstName: String,lastName:String, profileImage: UIImage?) async throws -> CommonDM
    func logout() async
    func deleteAccount() async throws -> CommonDM
}

// MARK: - Implementation
class AuthRemoteDataSourceImp: AuthRemoteDataSource {
 
    func signup(parameters: [String: Any]) async throws -> UserDetailDM {
        print("Params: \(parameters)")
        return try await APIManager.shared.post(
            APIConstant.shared.BASE_URL + APIConstant.shared.signUp,
            parameters: parameters
        )
    }
    
    
   
    func login(email: String, password: String) async throws -> UserDetailDM {
        let params: [String: Any] = ["email": email, "password": password]
        print("Params: \(params)")
        return try await APIManager.shared.post(
            APIConstant.shared.BASE_URL + APIConstant.shared.login,
            parameters: params
        )
    }
    
  
    func sendOTP(email: String) async throws -> CommonDM {
        let params: [String: Any] = ["email": email]
        print("Params: \(params)")
        return try await APIManager.shared.post(
            APIConstant.shared.BASE_URL + APIConstant.shared.sendOTP,
            parameters: params
        )
    }
    
    func verifyOTP(email: String,OTP:String) async throws -> CommonDM {
        let params: [String: Any] = [
            "email": email ,
            "otp": OTP
        ]
        
        print("Params: \(params)")
        return try await APIManager.shared.post(
            APIConstant.shared.BASE_URL + APIConstant.shared.verifyOTP,
            parameters: params
        )
    }
   
    func fetchProfile() async throws -> ProfileResponse {
        // Get the authentication token from Keychain
        let token = KeychainHelper.shared.getTokenFromKeychain()
        
        return try await APIManager.shared.get(
            APIConstant.shared.BASE_URL + APIConstant.shared.fetchProfile,
            token: token
        )
    }
    
    func updateProfile(firstName: String, lastName: String, profileImage: UIImage?) async throws -> CommonDM {
            
            let params: [String: Any] = [
                "firstName": firstName,
                "lastName": lastName
            ]
            
            let token = KeychainHelper.shared.getTokenFromKeychain()
            
            // Use the new uploadMultipart method to update user profile data.
            return try await APIManager.shared.uploadMultipart(
                urlString: APIConstant.shared.BASE_URL + APIConstant.shared.updateUser,
                method: .PUT,
                parameters: params,
                image: profileImage,
                imageKey: "avatar",
                token: token
            )
        }
    
    func updatePassword(email: String, newPassword: String) async throws -> UserDetailDM {
        let params: [String: Any] = ["email": email, "newPassword": newPassword]
        print("Params: \(params)")
        return try await APIManager.shared.put(
            APIConstant.shared.BASE_URL + APIConstant.shared.updatePassword,
            parameters: params
        )
    }
    
    func logout() async {
        // Clear local storage
        if !KeychainHelper.shared.clearAllKeychainData() { print("Failed to clear keychain")}
    }
       
    func deleteAccount() async throws -> CommonDM {
        let urlString = APIConstant.shared.BASE_URL + APIConstant.shared.deleteAccount
        let token = KeychainHelper.shared.getTokenFromKeychain()
        return try await APIManager.shared.request(urlString: urlString,method: .DELETE,token: token)
    }
}


