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
            
            func drawAnchor(_ point: AnchorPoint, color: Color, in context: inout GraphicsContext) {
                let x  = point.x * scale + offsetX
                let y  = point.y * scale + offsetY
                let rect = CGRect(x: x-2, y: y-2, width: 6, height: 6)
                context.fill(Path(ellipseIn: rect), with: .color(color))
            }
            
            for observation in observations {
                drawAnchor(observation.chin, color: .red, in: &context)
                drawAnchor(observation.mouth, color: .blue, in: &context)
                drawAnchor(observation.nose, color: .orange, in: &context)
                drawAnchor(observation.left_eye_top, color: .green, in: &context)
                drawAnchor(observation.left_eye_bottom, color: .green, in: &context)
                drawAnchor(observation.right_eye_top, color: .green, in: &context)
                drawAnchor(observation.right_eye_bottom, color: .green, in: &context)
                drawAnchor(observation.left_jaw, color: .blue, in: &context)
                drawAnchor(observation.right_jaw, color: .blue, in: &context)
                
//                let boundingBox = observation.boundingBox
//                let rect = CGRect (x: boundingBox.origin.x * displaySize.width + offsetX,
//                                   y: (1 - boundingBox.origin.y - boundingBox.height) * displaySize.height + offsetY,
//                                   width: boundingBox.width * displaySize.width,
//                                   height: boundingBox.height * displaySize.height)
//                
//                var boxPath = Path()
//                boxPath.addRect(rect)
//                context.stroke(boxPath, with: .color(.red), lineWidth: 2)
//                
//                if let landmarks = observation.landmarks {
//                    drawLandmarkRegion(landmarks.nose, in: rect, context: &context, color: .blue)
//                    drawLandmarkRegion(landmarks.faceContour, in: rect, context: &context, color: .blue)
//                    drawLandmarkRegion(landmarks.leftEye, in: rect, context: &context, color: .blue)
//                    drawLandmarkRegion(landmarks.rightEye, in: rect, context: &context, color: .blue)
//                    drawLandmarkRegion(landmarks.outerLips, in: rect, context: &context, color: .orange)
//                }
            }
            
        }
    }
    
//    private func drawLandmarkRegion(_ region: VNFaceLandmarkRegion2D?, in boundingBox: CGRect, context: inout GraphicsContext, color: Color) {
//        guard let region = region else {return}
//        
//        var path = Path()
//        let points = region.normalizedPoints
//        
//        for (index, point) in points.enumerated() {
//            let x = boundingBox.origin.x + point.x * boundingBox.width
//            let y = boundingBox.origin.y + (1.0 - point.y) * boundingBox.height
//            
//            let cgPoint = CGPoint(x: x, y: y)
//            
//            if index == 0 {
//                path.move(to: cgPoint)
//            }
//            else {
//                path.addLine(to: cgPoint)
//            }
//            
//            let pointRect = CGRect(x: x-1.5, y: y-1.5, width: 3, height: 3)
//            context.fill(Path(ellipseIn: pointRect), with: .color(color))
//        }
//        
//        context.stroke(path, with: .color(color), lineWidth: 1.5)
//    }
}

