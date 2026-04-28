//
//  FaceResponse.swift
//  VisionTesting
//
//  Created by Xaviero Yamin Loganta on 28/04/26.
//

import Foundation

struct LandmarkResponse: Decodable {
    let faces: [FaceData]
}

struct CleanFaceData: Decodable {
    let chin: AnchorPoint
    let nose: AnchorPoint
    let left_eye: AnchorPoint
    let right_eye: AnchorPoint
    let left_jaw: AnchorPoint
    let right_jaw: AnchorPoint
}

struct AnchorPoint: Decodable {
    let x: Double
    let y: Double
    let confidence: Double
}

struct FaceData: Decodable {
    let bbox: [Double]
    let keypoints: [[Double]]
}
