//
//  AuthLocalDataSource.swift
//  TestMVVM-Repository
//
//  Created by IBArts on 09/12/25.
//

import Foundation

protocol AuthLocalDataSource {
    func getProfile() throws -> Profile?
    func saveProfile(_ profile: Profile) throws
    func clearProfile() throws
    func hasProfile() -> Bool
}

final class AuthLocalDataSourceImp: AuthLocalDataSource {
    
    private let realmManager: LocalRealmManager
    
    init(realmManager: LocalRealmManager = LocalRealmManager.shared) {
        self.realmManager = realmManager
    }
    
    func getProfile() throws -> Profile? {
        let realmObjects = try realmManager.fetch(ProfileRealmObject.self)
        return realmObjects.first?.toDomain()
    }
    
    func saveProfile(_ profile: Profile) throws {
        let realmObject = ProfileRealmObject(profile: profile)
        try realmManager.save([realmObject])
    }
    
    func clearProfile() throws {
        try realmManager.delete(ProfileRealmObject.self)
    }
    
    func hasProfile() -> Bool {
        return realmManager.hasData(ProfileRealmObject.self)
    }
}
