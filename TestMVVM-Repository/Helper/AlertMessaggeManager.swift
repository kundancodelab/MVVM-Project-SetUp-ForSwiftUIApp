//
//  AlertMessaggeManager.swift
//  TestMVVM-Repository
//
//  Created by IBArts on 09/12/25.
//

import Foundation


class AlertMessageManager {
    // MARK: - Password
    static let LocalPasswordAlertMessage = "Password must contain:\n• 6+ characters\n• 1 uppercase letter\n• 1 lowercase letter\n• 1 number\n• 1 special characters: @$!%*?&"
    static let LocalPasswordCountAlertMessage = "Password must contain at least 6 characters."
    // MARK: - Email
    static let LocalEmailAlertMessage = "Please enter a valid email address."
    
    // MARK: - Phone
    static let LocalPhoneNumberAlertMessage = "Phone number must contain:\n• 10 digits only\n• No spaces or special characters"
    static let LocalPhoneCodeAlertMessage = "Please select a valid country code"
    
    // MARK: - Name
    static let LocalFirstNameAlertMessage = "First name must contain:\n• At least 2 characters\n• Only letters"
    static let LocalLastNameAlertMessage = "Last name must contain:\n• At least 2 characters\n• Only letters"
    static let LocalUserNameAlertMessage = "Username must contain:\n• At least 3 characters\n• Letters, numbers, and underscores only"
    
    // MARK: - Date of Birth
    static let LocalDateOfBirthAlertMessage = "Date of birth must:\n• Be a valid date\n• Meet minimum age requirement (13+ years)"
    static let LocalDateOfBirthAgeAlertMessage = "You must be at least 13 years old to sign up"
    static let LocalDateOfBirthFutureAlertMessage = "Date of birth cannot be in the future"
    
    // MARK: - Terms & Conditions
    static let LocalTermsAndConditionsAlertMessage = "Please accept the Terms and Conditions to continue"
    static let LocalPrivacyPolicyAlertMessage = "Please accept the Privacy Policy to continue"
    
    // MARK: - General/Common
    static let LocalRequiredFieldAlertMessage = "This field is required"
    static let LocalInvalidCharacterAlertMessage = "Contains invalid characters"
    static let LocalNetworkErrorAlertMessage = "Network error. Please check your connection"
    static let LocalSignupSuccessMessage = "Account created successfully!"
    
    // MARK: - Combined Validation
    static let LocalFormIncompleteMessage = "Please complete all required fields."
    static let LocalAllCheckboxesMessage = "Please accept all required agreements"
    
    // MARK: - Password Confirmation
    static let LocalPasswordMismatchMessage = "Passwords do not match"
    static let LocalPasswordWeakMessage = "Password is too weak. Please follow the requirements"
    
    // MARK: - Phone Format
    static let LocalPhoneFormatMessage = "Please enter phone number in format: 1234567890"
    
    // MARK: - Email Verification
    static let LocalEmailVerificationMessage = "Please verify your email address to continue"
    static let LocalEmailInUseMessage = "This email is already registered"
    
    // MARK: - Username Validation
    static let LocalUsernameTakenMessage = "Username is already taken"
    static let LocalUsernameInvalidMessage = "Username can only contain:\n• Letters A-Z, a-z\n• Numbers 0-9\n• Underscores _"
}
