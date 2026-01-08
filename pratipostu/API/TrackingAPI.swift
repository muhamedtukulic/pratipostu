//
//  TrackingAPI.swift
//  pratipostu
//
//  Created by Muhamed Tukulic on 16.12.25.
//

import Foundation

// MARK: - API
struct TrackingAPI {

    static let aftershipKey = "asat_9a0f931cd91a4d80a268b0d5a020a6b3"

    static func createTracking(trackingNumber: String, slug: String? = nil) async throws -> String {
        guard let url = URL(string: "https://api.aftership.com/tracking/2025-07/trackings") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(aftershipKey, forHTTPHeaderField: "as-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        var body: [String: Any] = [
            "tracking_number": trackingNumber
        ]
        if let slug = slug {
            body["slug"] = slug
        }
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        if let httpResponse = response as? HTTPURLResponse {
            print("Create tracking status code: \(httpResponse.statusCode)")


            if httpResponse.statusCode == 400 {
                if let errorString = String(data: data, encoding: .utf8) {
                    print("Error response: \(errorString)")
                }

                
                let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
                let meta = json?["meta"] as? [String: Any]
                let code = meta?["code"] as? Int

                
                if code == 4003, let dataDict = json?["data"] as? [String: Any],
                   let trackingId = dataDict["id"] as? String {
                    print("Tracking already exists, using existing ID: \(trackingId)")
                    return trackingId
                }

                throw NSError(domain: "TrackingAPI", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "API Error: \(httpResponse.statusCode)"])
            }

            
            if httpResponse.statusCode != 200 && httpResponse.statusCode != 201 {
                if let errorString = String(data: data, encoding: .utf8) {
                    print("Error response: \(errorString)")
                }
                throw NSError(domain: "TrackingAPI", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "API Error: \(httpResponse.statusCode)"])
            }
        }

        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let dataDict = json?["data"] as? [String: Any]
        guard let trackingId = dataDict?["id"] as? String else {
            throw URLError(.badServerResponse)
        }

        return trackingId
    }

    static func getTracking(trackingNumber: String, trackingId: String? = nil, slug: String? = nil) async throws -> (response: TrackingResponse, trackingId: String) {
        
        let finalTrackingId: String
        if let existingId = trackingId {
            finalTrackingId = existingId
        } else {
            finalTrackingId = try await createTracking(trackingNumber: trackingNumber, slug: "bh-posta")
        }

       
        guard let url = URL(string: "https://api.aftership.com/tracking/2025-07/trackings/\(finalTrackingId)") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(aftershipKey, forHTTPHeaderField: "as-api-key")

        let (data, response) = try await URLSession.shared.data(for: request)

        if let httpResponse = response as? HTTPURLResponse {
            print("Get tracking status code: \(httpResponse.statusCode)")
        }

        
        if let jsonString = String(data: data, encoding: .utf8) {
            print("Get tracking response: \(jsonString)")
        }

        let decoder = JSONDecoder()
        let result = try decoder.decode(TrackingResponse.self, from: data)

        print("Decoded result - courierCode: \(result.data.courierCode)")
        print("Decoded result - deliveryStatus: \(result.data.deliveryStatus)")
        print("Decoded result - checkpoints count: \(result.data.checkpoints.count)")

        return (response: result, trackingId: finalTrackingId)
    }
}
