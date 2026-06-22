//
//  UserSession.swift
//  pearlbaku
//
//  Created by salchug on 18.05.26.
//

import Foundation

final class UserSession {
    static let shared = UserSession()

    private init() {}

    var userName: String = "User"
    var userEmail: String = ""
}
