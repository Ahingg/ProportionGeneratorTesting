//
//  FaceLandmarkOverlay.swift
//  VisionTesting
//
//  Created by Xaviero Yamin Loganta on 27/04/26.
//

import Foundation
import SwiftUI
import Vision

struct FaceLandmarkOverlay: View {
    let imageSize: CGSize
    let observations: [CleanFaceData]
    let viewSize: CGSize
    
    var body: some View {
        Canvas { context, size in
            let widthRatio = size.width / imageSize.width
            let heightRatio = size.height / imageSize.height
            let scale: CGFloat = min(widthRatio, heightRatio)
            
            let offsetX = (size.width - imageSize.width * scale) / 2
            let offsetY = (size.height - imageSize.height * scale) / 2
            
            let makeCGPoint = { (p: AnchorPoint) -> CGPoint in
                CGPoint(x: p.x * scale + offsetX, y: p.y * scale + offsetY)
            }
            
            let distance = { (p1: CGPoint, p2: CGPoint) -> CGFloat in
                hypot(p1.x - p2.x, p1.y - p2.y)
            }
            
            func drawAnchor(_ point: CGPoint, color: Color, in context: inout GraphicsContext) {
                let rect = CGRect(x: point.x, y: point.y, width: 6, height: 6)
                context.fill(Path(ellipseIn: rect), with: .color(color))
            }
            
            for observation in observations {
                let chin = makeCGPoint(observation.chin)
                let mouth = makeCGPoint(observation.mouth)
                let left_eye_bottom = makeCGPoint(observation.left_eye_bottom)
                let left_eye_top = makeCGPoint(observation.left_eye_top)
                let right_eye_bottom = makeCGPoint(observation.right_eye_bottom)
                let right_eye_top = makeCGPoint(observation.right_eye_top)
                let right_jaw = makeCGPoint(observation.right_jaw)
                let left_jaw = makeCGPoint(observation.left_jaw)
                
                drawAnchor(chin, color: .green, in: &context)
                drawAnchor(mouth, color: .blue, in: &context)
                
                let leftEyeCenter = CGPoint(x: (left_eye_top.x + left_eye_bottom.x) / 2,
                                            y: (left_eye_top.y + left_eye_bottom.y) / 2)
                drawAnchor(leftEyeCenter, color: .red, in: &context)
                let rightEyeCenter = CGPoint(x: (right_eye_top.x + right_eye_bottom.x) / 2,
                                             y: (right_eye_top.y + right_eye_bottom.y) / 2)
                drawAnchor(rightEyeCenter, color: .red, in: &context)
                let eyeMidPoint = CGPoint(x: (leftEyeCenter.x + rightEyeCenter.x) / 2, y: (leftEyeCenter.y + rightEyeCenter.y) / 2)
                drawAnchor(eyeMidPoint, color: .red, in: &context)
                
                drawAnchor(left_jaw, color: .blue, in: &context)
                drawAnchor(right_jaw, color: .blue, in: &context)
                
                let jawWidth = distance(left_jaw, right_jaw)
                let faceHeight = chin.y - eyeMidPoint.y
                let radius = (jawWidth * 1.40) / 2;
                
                // this part is to handle the angle of the head rotation, so the circle position can follow according to the distance ratio between the jaw and the eye point.
                
                let leftDist = leftEyeCenter.x - left_jaw.x
                print("leftDist: \(leftDist)")
                let rightDist = right_jaw.x - rightEyeCenter.x
                print("rightDist: \(rightDist)")
                let yawShift = ((rightDist - leftDist) / (rightDist + leftDist)) * (radius * 0.4)
                print("yawShift: \(yawShift)")
                let circleX  = eyeMidPoint.x + yawShift
                
                // this part is to handle the style characteristic where could affect the distance from the eye to the chin / jaw, vertically (for example eyes can be larger and closer to mouth in anime style)
                
                let styleRatio = faceHeight / jawWidth
                let yOffsetMul = max(0.15, 0.8 - (styleRatio * 0.4))
                let circleY = eyeMidPoint.y - (radius * yOffsetMul)
                
                let circlePivot = CGPoint(x: circleX, y: circleY)
                var circlePath = Path()
                circlePath.addArc(center: circlePivot, radius: radius, startAngle: .zero, endAngle: .degrees(360), clockwise: false)
                context.stroke(circlePath, with: .color(.red), lineWidth: 2)
                
            }
            
        }
    }
}

