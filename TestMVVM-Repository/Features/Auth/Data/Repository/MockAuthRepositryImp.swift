//
//  MockAuthRepositryImp.swift
//  TestMVVM-Repository
//
//  Created by IBArts on 09/12/25.
//

import Foundation

import UIKit

class MockAuthRepositoryImp: AuthRepository {
    
    // MARK: - LOGIN
    func login(email: String, password: String) async throws -> UserDetailDM {
        return UserDetailDM(
            code: 200,
            success: true,
            message: "Login successful (mock)",
            data: UserData(
                id: 1,
                firstName: "John",
                lastName: "smith",
                email: email,
                countryCode: "+91",
                phoneNumber: "9876543210",
                dob: "1999-01-01",
                role: "user",
                token: "mock_token_12345"
            )
        )
    }

    // MARK: - SIGNUP
    func signup(parameters: [String : Any]) async throws -> UserDetailDM {
        return UserDetailDM(
            code: 201,
            success: true,
            message: "Signup successful (mock)",
            data: UserData(
                id: 2,
                firstName: parameters["firstName"] as? String ?? "New",
                lastName: parameters["lastName"] as? String ?? "User",
                email: parameters["email"] as? String ?? "mock@example.com",
                countryCode: "+91",
                phoneNumber: "9999999999",
                dob: nil,
                role: "user",
                token: "mock_signup_token_123"
            )
        )
    }
    
    // MARK: - UPDATE PASSWORD
    func updatePassword(email: String, newPassword: String) async throws -> UserDetailDM {
        return UserDetailDM(
            code: 200,
            success: true,
            message: "Password updated successfully (mock)",
            data: UserData(
                id: 1,
                firstName: "Mock",
                lastName: "User",
                email: email,
                countryCode: "+91",
                phoneNumber: "9999999999",
                dob: nil,
                role: "user",
                token: "mock_token_after_password_update"
            )
        )
    }
    
    // MARK: - SEND OTP
    func sendOTP(email: String) async throws -> CommonDM {
        return CommonDM(
            code: 200,
            success: true,
            message: "OTP sent (mock)"
        )
    }

    // MARK: - VERIFY OTP
    func verifyOTP(email: String, OTP: String) async throws -> CommonDM {
        return CommonDM(
            code: 200,
            success: true,
            message: "OTP verified (mock)"
        )
    }
    
    // MARK: - FETCH PROFILE
    func fetchProfile() async throws -> ProfileResponse {
        return ProfileResponse(
            code: 200,
            success: true,
            message: "Profile fetched (mock)",
            errors: nil,
            data: Profile(id: 123, email: "johnsmith@gmail.com", firstName: "john", lastName: "smith", countryCode: "33", phoneNumber: "234343434", dob: "12-12-12", role: "user", avatar: "asdfasdfasdf/asdfasdf", isActive: true, createdAt: "12-12-12", updatedAt: "12-12-12")
        )
    }
    
    // MARK: - UPDATE PROFILE
    func updateProfile(firstName: String, lastName: String, profileImage: UIImage?) async throws -> CommonDM {
        return CommonDM(
            code: 200,
            success: true,
            message: "Profile updated successfully (mock)"
        )
    }

    // MARK: - LOGOUT
    func logout() async {
        print("Mock logout executed")
    }

    // MARK: - DELETE ACCOUNT
    func deleteAccount() async throws -> CommonDM {
        return CommonDM(
            code: 200,
            success: true,
            message: "Account deleted successfully (mock)"
        )
    }
}
