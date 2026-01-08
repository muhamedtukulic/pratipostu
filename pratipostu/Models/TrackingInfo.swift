//
//  TrackingInfo.swift
//  pratipostu
//
//  Created by Muhamed Tukulic on 16.12.25.
//

import Foundation

// MARK: - History Item
struct TrackingHistoryItem: Codable, Identifiable {
    var id: String { trackingNumber }
    let trackingNumber: String
    var trackingId: String?
}

// MARK: - Response Structs
struct TrackingResponse: Codable {
    let meta: TrackingMeta
    let data: TrackingData
}

struct TrackingMeta: Codable {
    let code: Int
}

struct TrackingData: Codable {
    let courierCode: String
    let deliveryStatus: String
    let checkpoints: [TrackingCheckpoint]

    enum CodingKeys: String, CodingKey {
        case courierCode = "slug"
        case deliveryStatus = "tag"
        case checkpoints
    }
}

struct TrackingCheckpoint: Codable, Identifiable {
    var id: String { checkpointDate }
    let checkpointDate: String
    let trackingDetail: String
    let location: String?

    enum CodingKeys: String, CodingKey {
        case checkpointDate = "checkpoint_time"
        case trackingDetail = "message"
        case location
    }
}
