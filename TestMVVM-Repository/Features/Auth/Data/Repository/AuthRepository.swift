//
//  AuthRepository.swift
//  TestMVVM-Repository
//
//  Created by IBArts on 09/12/25.
//

import Foundation

import UIKit
protocol AuthRepository {
    func login(email: String, password: String) async throws -> UserDetailDM
    func signup(parameters: [String: Any]) async throws -> UserDetailDM
    func updatePassword(email: String, newPassword: String) async throws -> UserDetailDM
    func sendOTP(email: String) async throws -> CommonDM
    func verifyOTP(email:String, OTP: String) async throws -> CommonDM
    func fetchProfile() async throws -> ProfileResponse
    func updateProfile(firstName: String,lastName:String, profileImage: UIImage?) async throws -> CommonDM
    func logout() async
    func deleteAccount() async throws -> CommonDM
    
}
