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
            
            func drawAnchor(_ point: CGPoint, color: Color, in context: inout GraphicsContext) {
                let rect = CGRect(x: point.x, y: point.y, width: 6, height: 6)
                context.fill(Path(ellipseIn: rect), with: .color(color))
            }
            
            for observation in observations {
                let chin = makeCGPoint(observation.chin)
                let nose = makeCGPoint(observation.nose)
                let mouth = makeCGPoint(observation.mouth)
                let left_eye_bottom = makeCGPoint(observation.left_eye_bottom)
                let left_eye_top = makeCGPoint(observation.left_eye_top)
                let right_eye_bottom = makeCGPoint(observation.right_eye_bottom)
                let right_eye_top = makeCGPoint(observation.right_eye_top)
                
                let left_side = makeCGPoint(observation.left_side)
                let right_side = makeCGPoint(observation.right_side)
                
                drawAnchor(chin, color: .green, in: &context)
                drawAnchor(mouth, color: .blue, in: &context)
                
                let leftEyeCenter = CGPoint(x: (left_eye_top.x + left_eye_bottom.x) / 2, y: (left_eye_top.y + left_eye_bottom.y) / 2)
                let rightEyeCenter = CGPoint(x: (right_eye_top.x + right_eye_bottom.x) / 2, y: (right_eye_top.y + right_eye_bottom.y) / 2)
                let eyeMidPoint = CGPoint(x: (leftEyeCenter.x + rightEyeCenter.x) / 2, y: (leftEyeCenter.y + rightEyeCenter.y) / 2)
                
                let leftDist = abs(left_side.x - eyeMidPoint.x)
                let rightDist = abs(right_side.x - eyeMidPoint.x)
                
                let rearSilhouette = leftDist > rightDist ? left_side : right_side
                let frontSilhouette = leftDist > rightDist ? right_side : left_side
                
                var lateralDX = rearSilhouette.x - frontSilhouette.x
                var lateralDY = rearSilhouette.y - frontSilhouette.y
                
                let lateralLen = hypot(lateralDX, lateralDY)
                if lateralLen > 0 {
                    lateralDX /= lateralLen
                    lateralDY /= lateralLen
                }
                
                // the larger it is, the more non-forward face it is. itisitisitisis
                let maxDist = max(leftDist, rightDist)
                let minDist = min(leftDist, rightDist)
                let yawIntensity = maxDist > 0 ? 1.0 - (minDist / maxDist) : 0
                
                let cfh = abs(chin.y - eyeMidPoint.y)
                let verticalRadius = cfh * 0.80
                let horizontalRadius = maxDist * 1.15
                let cranialRadius = (verticalRadius + horizontalRadius) / 2;
                
                let expectedNoseY = (eyeMidPoint.y + chin.y) / 2
                let pitchCorrection = (expectedNoseY - nose.y) * 0.25
                
                let verticalLift = cranialRadius * 0.45
                let lateralOffset = cranialRadius * yawIntensity * 0.9
                
                let cranialCenter = CGPoint(
                    x: eyeMidPoint.x + (lateralDX * lateralOffset),
                    y: eyeMidPoint.y - verticalLift + pitchCorrection + (lateralDY * lateralOffset)
                )
                var cranialPath = Path()
                cranialPath.addArc(center: cranialCenter, radius: cranialRadius, startAngle: .zero, endAngle: .degrees(360), clockwise: false)
                context.stroke(cranialPath, with: .color(.red), lineWidth: 2)
                
                var midLine = Path()
                midLine.move(to: eyeMidPoint)
                midLine.addLine(to: cranialCenter)
                context.stroke(midLine, with: .color(.yellow), lineWidth: 2)
                
                drawAnchor(left_side, color: .yellow, in: &context)
                drawAnchor(right_side, color: .yellow, in: &context)
                
            }
            
        }
    }
}

