//
//  LandmarkAPI.swift
//  VisionTesting
//
//  Created by Xaviero Yamin Loganta on 28/04/26.
//

import Foundation
import SwiftUI

class LandmarkAPI {
    private let serverURL = URL(string: "http://100.99.144.114:8000/detect_faces")!
//    private let serverURL = URL(string: "http://192.168.1.102:8000/detect_faces")!
    
    func fetchLandmarks(from image: UIImage) async throws -> LandmarkResponse {
        guard let jpegData = image.jpegData(compressionQuality: 0.8) else {
            throw URLError(.badURL)
        }
        
        let base64String = jpegData.base64EncodedString()
        let payload = ["image_base64": base64String]
        let jsonData = try JSONSerialization.data(withJSONObject: payload)
        
        var request = URLRequest(url: serverURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        if httpResponse.statusCode == 422 {
            print("API Rejected, image too messy")
            throw URLError(.cannotDecodeContentData)
        }
        else if httpResponse.statusCode != 200 {
            print("Server Returned ErrorCode \(httpResponse.statusCode)")
            throw URLError(.badServerResponse)
        }
 
        return try JSONDecoder().decode(LandmarkResponse.self, from: data)
    }
}
