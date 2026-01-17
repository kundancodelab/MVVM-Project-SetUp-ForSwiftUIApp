//
//  AuthRepositryImp.swift
//  TestMVVM-Repository
//
//  Created by IBArts on 09/12/25.
//


import UIKit
import Foundation

class AuthRepositoryImp: AuthRepository {
    
    private let remoteDataSource: AuthRemoteDataSource
    private let localDataSource: AuthLocalDataSource
    
    init(remoteDataSource: AuthRemoteDataSource = AuthRemoteDataSourceImp(), localDataSource: AuthLocalDataSource = AuthLocalDataSourceImp()) {
        self.remoteDataSource = remoteDataSource
        self.localDataSource = localDataSource
    }
    
    func updateProfile(firstName: String,lastName:String, profileImage: UIImage?) async throws -> CommonDM {
        let response = try await remoteDataSource.updateProfile(firstName: firstName , lastName: lastName, profileImage: profileImage)
        if response.success ?? false {
               try? localDataSource.clearProfile()
               print("Profile updated now clear local stale data")
           }
        return response
    }
    
    func verifyOTP(email: String, OTP: String) async throws -> CommonDM {
        let response = try await remoteDataSource.verifyOTP(email: email, OTP: OTP)
        return response
    }
    
    func sendOTP(email: String) async throws -> CommonDM {
        let response = try await remoteDataSource.sendOTP(email: email)
        return response
    }
    
   

    func login(email: String, password: String) async throws -> UserDetailDM {
        let response = try await remoteDataSource.login(email: email, password: password)
        return response
    }
    
    func signup(parameters: [String: Any]) async throws -> UserDetailDM {
        let response = try await remoteDataSource.signup(parameters: parameters)
      
        return response
    }
    
    func fetchProfile() async throws -> ProfileResponse {
            
            // 1. Check cache first
            if localDataSource.hasProfile() {
                print("📦 Profile from cache")
                
                if let cachedProfile = try localDataSource.getProfile() {
                    //  Return cached profile in response wrapper
                    return ProfileResponse(
                        code: 200,
                        success: true,
                        message: "Cached",
                        errors: nil,
                        data: cachedProfile
                    )
                }
            }
            
            // 2. Fetch from API
            print(" Profile from API")
            let token = KeychainHelper.shared.getTokenFromKeychain()
            
            let response: ProfileResponse = try await APIManager.shared.get(
                APIConstant.shared.BASE_URL + APIConstant.shared.fetchProfile,
                token: token
            )
            
            // 3. Save to cache if successful
            if response.success, let profile = response.data {
                try? localDataSource.saveProfile(profile)
                
            }
            
            return response
        }
    
    func updatePassword(email: String, newPassword: String) async throws -> UserDetailDM {
        let response = try await remoteDataSource.updatePassword(email: email, newPassword: newPassword)
        return response
    }
    
    func logout() async {
        try? localDataSource.clearProfile()
        await remoteDataSource.logout()
    }
    
    func deleteAccount() async throws -> CommonDM {
        let response =  try await remoteDataSource.deleteAccount()
        /// if the account has been deleted successfully from the server delete it from local too.
        if response.success ?? false {
            if !KeychainHelper.shared.clearAllKeychainData(){ print("Failed to clear keychain")}
            try localDataSource.clearProfile()
        }
        return response
    }
}
