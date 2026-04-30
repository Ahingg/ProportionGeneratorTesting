//
//  FaceResponse.swift
//  VisionTesting
//
//  Created by Xaviero Yamin Loganta on 28/04/26.
//

import Foundation

struct LandmarkResponse: Decodable {
    let faces: [CleanFaceData]
}

struct CleanFaceData: Decodable {
    let chin: AnchorPoint
    let mouth: AnchorPoint
    let nose: AnchorPoint
    let left_side: AnchorPoint
    let right_side: AnchorPoint
    let left_eye_top: AnchorPoint
    let left_eye_bottom: AnchorPoint
    let right_eye_top: AnchorPoint
    let right_eye_bottom: AnchorPoint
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
