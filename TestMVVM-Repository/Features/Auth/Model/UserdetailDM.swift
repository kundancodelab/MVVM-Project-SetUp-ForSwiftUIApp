//
//  UserdetailDM.swift
//  TestMVVM-Repository
//
//  Created by IBArts on 09/12/25.
//

import Foundation
import Foundation

struct UserDetailDM: Decodable {
    let code: Int?
    let success: Bool?
    let message: String?
    let data: UserData?
}

struct UserData: Decodable {
    let id: Int?
    let firstName: String?
    let lastName: String?
    let email: String?
    let countryCode: String?
    let phoneNumber: String?
    let dob: String?
    let role: String?
    let token: String?
}
