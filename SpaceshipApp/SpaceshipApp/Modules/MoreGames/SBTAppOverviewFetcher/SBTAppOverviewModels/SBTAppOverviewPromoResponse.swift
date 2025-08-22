//
//  SBTAppOverviewPromoResponse.swift
//  BPMApp
//
//  Created by Игорь Пенкин on 06.12.2021.
//

import Foundation

struct SBTAppOverviewPromoResponse: Codable {
    
    let status: String
    let data: [SBTAppOverviewPromoData]
    let error: String?
}

struct SBTAppOverviewPromoData: Codable {
    
    let title: String
    let description: String
    let appId: String
    let icon: String
    let cover: String
}
