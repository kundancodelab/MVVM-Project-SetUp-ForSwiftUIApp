//
//  AuthViewModel.swift
//  TestMVVM-Repository
//
//  Created by IBArts on 09/12/25.
//

import Foundation


import SwiftUI
import Foundation
import GoogleSignIn

// MARK: - Clean AuthViewModel (Following MVVM + Repository Pattern)
@MainActor
class AuthViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var currentUser: UserData?
    @Published var profile: Profile?
    private var cachedProfile: Profile?
    @Published var isError: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String = ""
    
    // Success states
    @Published var didLoginSuccess: Bool = false
    @Published var didSignUpSuccess: Bool = false
    @Published var didUpdatePasswordSuccess: Bool = false
    @Published var IS_USER_LOGGED_IN: Bool = false
    @Published var message: String = ""
    @Published var currentUserEmail: String = ""  // Track current logged-in user
    @Published var didOTPVerifiedSuccess: Bool = false
    @Published var didOTPSendSuccess: Bool = false
    @Published var didUpdateProfileSuccess : Bool = false
    @Published var didDeleteAccountSuccess : Bool = false
    @Published var didGoogleLoginSuccess : Bool = false
    @Published var didAppleLoginSuccess : Bool = false
    @Published var didMicrosoftLoginSuccess : Bool = false
    
    // Biometric authentication state (per-user)
    @Published var isBiometricEnabled: Bool = false  // For current user
    @Published var didBiometricAuthSuccess: Bool = false
    @Published var biometricErrorMessage: String = ""
    
  
    
    private var lastFetchTime: Date?
    private let cacheExpiryInterval: TimeInterval = 300
    

   
   
    
    // MARK: - Dependencies (Dependency Injection)
    private let authRepository: AuthRepository
    private let sessionManager: SessionManager
  
    
    // MARK: -  Dependencies Injector.
    init(
        authRepository: AuthRepository = MockAuthRepositoryImp(),
        sessionManager: SessionManager = DefaultSessionManager()
          
    ) {
        self.authRepository = authRepository
        self.sessionManager = sessionManager
        setupInitialState()
    }
    
    
    private func setupInitialState() {
        /** commented below code since it is being checked on Root on Appear.
        // Clear data on fresh install (your existing logic)
        let isFirstInstall = UserDefaults.standard.bool(forKey: Utils.IS_APP_INSTALLED_FIRST_TIME)
        if !isFirstInstall {
            sessionManager.clearUser()
        }
        */
        
        // Check if user is already logged in
        if sessionManager.isLoggedIn {
            self.currentUserEmail = KeychainHelper.shared.getSavedEmail()
            print("Current User Email: \(currentUserEmail)")
           // currentUser = sessionManager.getCurrentUser()
            IS_USER_LOGGED_IN = true
        }
        
       
    }
     
    
 
    
    func googleLogin() {
            guard !isLoading else { return }
            isLoading = true
     
            GoogleAuthService.shared.signIn { [weak self] result in
                guard let self = self else { return }
                Task { @MainActor in
                    switch result {
                    case .failure(let error):
                        print("Error signing in with Google: \(error.localizedDescription)")
                        self.isLoading = false
                        self.handleError(error)

                    case .success(let idToken):
                       // await self.finishGoogleLogin(idToken: idToken)
                        self.didGoogleLoginSuccess = true
                    }
                }
            }
        }
    
    func appleLogin() {
            guard !isLoading else { return }
            isLoading = true

            AppleAuthService.shared.startSignIn { [weak self] result in
                guard let self = self else { return }
                Task { @MainActor in
                    switch result {
                    case .failure(let error):
                        print("Error signing in with Apple: \(error.localizedDescription)")
                        self.isLoading = false
                        self.handleError(error)

                    case .success(let tokenID):
                       // await self.finishAppleLogin(tokenID: tokenID)
                        self.didAppleLoginSuccess = true
                    }
                }
            }
        }
    func microsoftLogin() async {
        
    }
    
    // MARK: - Biometric Authentication Methods
    
    /// Check if biometric authentication is available
    func checkBiometricAvailability() -> BiometricType {
        return BiometricAuthService.shared.biometricType()
    }
    
    /// Check if biometric is enabled for the current logged-in user
    func checkIfBiometricIsEnabled() {
        guard !currentUserEmail.isEmpty else {
            isBiometricEnabled = false
            return
        }
        
        isBiometricEnabled = BiometricAuthService.shared.isBiometricEnabled(for: currentUserEmail)
        print("📱 Biometric enabled for \(currentUserEmail): \(isBiometricEnabled)")
    }
    
    /// Enable biometric authentication for the current logged-in user
    func enableBiometric() {
       
        guard !currentUserEmail.isEmpty else {
            print("❌ No user email - cannot enable biometric")
            return
        }
        
        BiometricAuthService.shared.enableBiometric(for: currentUserEmail)
        isBiometricEnabled = true
        print("✅ Biometric enabled in ViewModel for \(currentUserEmail)")
    }
    
    /// Disable biometric authentication for the current logged-in user
    func disableBiometric() {
     
        guard !currentUserEmail.isEmpty else {
            print("❌ No user email - cannot disable biometric")
            return
        }
        
        BiometricAuthService.shared.disableBiometric(for: currentUserEmail)
        isBiometricEnabled = false
        print("❌ Biometric disabled in ViewModel for \(currentUserEmail)")
    }
    
    /// Authenticate with biometric (Face ID/Touch ID)
    func authenticateWithBiometric() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        
        let result = await BiometricAuthService.shared.authenticateWithBiometric()
        
        switch result {
        case .success:
            print("✅ Biometric authentication successful")
            didBiometricAuthSuccess = true
            IS_USER_LOGGED_IN = true
            clearError()
            
        case .failure(let error):
            print("❌ Biometric authentication failed: \(error.errorDescription) ?? Unknown error")
            biometricErrorMessage = error.errorDescription ?? "Authentication failed"
            isError = true
            errorMessage = biometricErrorMessage
            didBiometricAuthSuccess = false
        }
    }
    
    /// logout current user.
    func logout() {
        // Clear biometric state for current user
        if !currentUserEmail.isEmpty {
            BiometricAuthService.shared.clearBiometric(for: currentUserEmail)
            
            // Clear this user's biometric preference from UserDefaults
            let biometricKey = "biometric_\(currentUserEmail)"
            UserDefaults.standard.removeObject(forKey: biometricKey)
            print("🧹 Cleared biometric preference for: \(currentUserEmail)")
        }
        
        // Clear all keychain data using existing helper
        let success = KeychainHelper.shared.clearAllKeychainData()
        if success {
            print("🧹 All keychain credentials cleared successfully")
        } else {
            print("⚠️ Some keychain data may not have been cleared")
        }
        
        // Clear current user state
        currentUserEmail = ""
        isBiometricEnabled = false
        didBiometricAuthSuccess = false
        
        //        Task {
        //            await authRepository.logout()
        //            await MainActor.run {
        //                sessionManager.clearUser()
        //                currentUser = nil
        //                resetSuccessStates()
        //                IS_USER_LOGGED_IN = false
        //                //  Clear Realm cache
        //                clearRealmCache()
        //            }
        //        }
        
        /// for now we will  assign just false to  IS_USER_LOGGED_IN  when api   call will come above code will be used.
        withAnimation {
            self.IS_USER_LOGGED_IN = false
        }
        
        print("👋 User logged out completely")
    }
}
//   MARK: Google  + Apple , Microsoft   Auth
extension AuthViewModel {
    private func finishGoogleLogin(idToken: String) async {
        /*
            do {
                let response = try await authRepository.loginWithGoogle(idToken: idToken)
                // map to your model
                currentUser = response.data.user
                let sessionToken = response.data.sessionToken
                let userId = response.data.user.id

                UserDefaults.standard.set("GoogleLogin", forKey: Utils.USER_LOGIN_TYPE)
                _ = KeychainHelper.shared.saveBool(key: Utils.IS_USER_LOGGED_IN, value: true)
                KeychainHelper.shared.saveTokenInKeychain(sessionToken: sessionToken)
                KeychainHelper.shared.saveUserIDInKeychain(uid: userId)

                didLoginSuccess = true
                IS_USER_LOGGED_IN = true
                isLoading = false
                clearError()
            } catch {
                isLoading = false
                handleError(error)
            }
         */
        
        }
    
    private func finishAppleLogin(tokenID: String) async {
        /*
         do {
         let response = try await authRepository.loginWithApple(tokenID: tokenID)
         currentUser = response.data.user
         let sessionToken = response.data.sessionToken
         
         UserDefaults.standard.set("AppleLogin", forKey: Utils.shared.USER_LOGIN_TYPE)
         _ = KeychainHelper.shared.saveBool(key: Utils.shared.IS_USER_SIGNED_IN, value: true)
         KeychainHelper.shared.saveTokenInKeychain(sessionToken: sessionToken)
         KeychainHelper.shared.saveUIDInKeychain(uid: response.data.user.id)
         
         didLoginSuccess = true
         IS_USER_LOGGED_IN = true
         isLoading = false
         clearError()
         } catch {
         isLoading = false
         handleError(error)
         }
         }
         */
    }
}

// MARK: - ViewModel Methods
extension AuthViewModel {
    func login(email: String, password: String) async {
        await executeOperation {
            let user = try await authRepository.login(email: email, password: password)
            await MainActor.run {
                if let user = user.data {
                    self.sessionManager.saveUser(user)
                    self.currentUser = user
                    self.didLoginSuccess = true
                }
              
            }
        }
    }
    
    func sendOTP(email:String)  async {
        await executeOperation {
            let otp = try await authRepository.sendOTP(email: email)
            await MainActor.run {
                self.didOTPSendSuccess = true
                
            }
        }
    }
    
    func verifyOTP(email:String, OTP:String)  async {
        await executeOperation {
            let otp = try await authRepository.verifyOTP(email: email, OTP: OTP)
            await MainActor.run {
                self.didOTPVerifiedSuccess = true
                
            }
        }
    }
    
    func signup(
        fullName: String, email: String, password: String,
        dob: String, countryCode: String, phoneNumber: String
    ) async {
        let parameters: [String: Any] = [
            "firstName": fullName, "email": email,
            "password": password, "dob": dob, "countryCode": countryCode,
            "phoneNumber": phoneNumber
        ]
        
        await executeOperation {
            let signupResponse = try await authRepository.signup(parameters: parameters)
            if let user = signupResponse.data {
                await MainActor.run {
                    self.sessionManager.saveUser(user)
                    self.currentUser = user
                    self.didSignUpSuccess = true
                    // Optionally auto-login after signup
                   
                }
            }
         
        }
    }
    
    func updatePassword(email: String, newPassword: String) async {
        await executeOperation {
            let response = try await authRepository.updatePassword(email: email, newPassword: newPassword)
            await MainActor.run {
                if response.success ?? false {
                    self.didUpdatePasswordSuccess = true
                }
              
            }
        }
    }
    
 
    func fetchProfile() async {
            await executeOperation {
                let response = try await authRepository.fetchProfile()
                await MainActor.run {
                    if response.success {
                        profile = response.data
                        // Cache the data
                        cachedProfile = response.data
                        lastFetchTime = Date()
                       // didDFetchProfileSuccess?()
                    }
                  
                }
            }
        
        
    }
    
    func updateProfile(firstName:String , lastName:String , image:UIImage?) async {
        
        await executeOperation {
          let response =  try await authRepository.updateProfile(
                firstName: firstName,
                lastName: lastName, profileImage: image
            )
            await MainActor.run {
                if response.success ?? false {
                    /// if the   profile data has been changed then notifiy the view to puroform further action.
                 didUpdateProfileSuccess = true
                    
                }
              
            }
        }
        
    }
    
   
    
    func deleteAccount() async {
        await executeOperation {
            let response = try await authRepository.deleteAccount()
            await MainActor.run {
              
                if response.success ?? false {
                    didDeleteAccountSuccess = true
            
                }
             
            }
        }
      
    }
}
// MARK: - Operation Handler (DRY Principle)
extension AuthViewModel {
    private func executeOperation(operation: () async throws -> Void) async {
        guard !isLoading else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await operation()
            clearError()
        } catch {
            handleError(error)
        }
    }
    
    private func handleError(_ error: Error) {
        if let responseError = error as? ResponseError {
            errorMessage = responseError.localizedDescription
        } else {
            errorMessage = error.localizedDescription
        }
        
        isError = true
        resetSuccessStates()
    }
    
     func clearError() {
        isError = false
        errorMessage = ""
    }
    
    private func resetSuccessStates() {
        didLoginSuccess = false
        didSignUpSuccess = false
        didUpdatePasswordSuccess = false
        didOTPSendSuccess = false
        didDeleteAccountSuccess = false
        didUpdateProfileSuccess = false
      
    }
    
    private func clearRealmCache() {
        do {
            try LocalRealmManager.shared.clearAll()
            print(" Realm cache cleared on logout")
        } catch {
            print(" Failed to clear Realm: \(error)")
        }
    }
    
    //  Separate method for clearing after toast
    func completeAccountDeletion() {
        sessionManager.clearUser()
        currentUser = nil
        resetSuccessStates()
        IS_USER_LOGGED_IN = false
        clearRealmCache()
    }
    

}





