//
//  PostData.swift
//  H4XOR news
//
//  Created by visith kumarapperuma on 2025-10-29.
//

import Foundation

nonisolated struct Post: Decodable, Identifiable {
    var id: Int
    let title: String
    let by: String?
    let url: String?
    let score: Int?
}
