//
//  ProfileRealmObject.swift
//  TestMVVM-Repository
//
//  Created by IBArts on 09/12/25.
//

import Foundation
import RealmSwift

class ProfileRealmObject: Object {
    @Persisted(primaryKey: true) var id: Int
    @Persisted var email: String
    @Persisted var firstName: String?
    @Persisted var lastName: String?
    @Persisted var countryCode: String?
    @Persisted var phoneNumber: String?
    @Persisted var dob: String?
    @Persisted var role: String?
    @Persisted var avatar: String?
    @Persisted var isActive: Bool?
    @Persisted var createdAt: String?
    @Persisted var updatedAt: String?
    
    convenience init(profile: Profile) {
        self.init()
        self.id = profile.id
        self.email = profile.email
        self.firstName = profile.firstName
        self.lastName = profile.lastName
        self.countryCode = profile.countryCode
        self.phoneNumber = profile.phoneNumber
        self.dob = profile.dob
        self.role = profile.role
        self.avatar = profile.avatar
        self.isActive = profile.isActive
        self.createdAt = profile.createdAt
        self.updatedAt = profile.updatedAt
    }
    
    func toDomain() -> Profile {
        Profile(
            id: id,
            email: email,
            firstName: firstName,
            lastName: lastName,
            countryCode: countryCode,
            phoneNumber: phoneNumber,
            dob: dob,
            role: role,
            avatar: avatar,
            isActive: isActive,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}
