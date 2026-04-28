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
    let observations: [FaceData]
    let viewSize: CGSize
    
    var body: some View {
        Canvas { context, size in
            let widthRatio = size.width / imageSize.width
            let heightRatio = size.height / imageSize.height
            let scale: CGFloat = min(widthRatio, heightRatio)
            
            let displaySize = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)
            let offsetX = (size.width - imageSize.width * scale) / 2
            let offsetY = (size.height - imageSize.height * scale) / 2
            
            for observation in observations {
                for point in observation.keypoints {
                    let rawX = point[0]
                    let rawY = point[1]
                    
                    let x  = rawX * scale + offsetX
                    let y  = rawY * scale + offsetY
                    
                    let rect = CGRect(x: x-2, y: y-2, width: 4, height: 4)
                    context.fill(Path(ellipseIn: rect), with: .color(.green));
                    
                    
                }
                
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
    
    private func drawLandmarkRegion(_ region: VNFaceLandmarkRegion2D?, in boundingBox: CGRect, context: inout GraphicsContext, color: Color) {
        guard let region = region else {return}
        
        var path = Path()
        let points = region.normalizedPoints
        
        for (index, point) in points.enumerated() {
            let x = boundingBox.origin.x + point.x * boundingBox.width
            let y = boundingBox.origin.y + (1.0 - point.y) * boundingBox.height
            
            let cgPoint = CGPoint(x: x, y: y)
            
            if index == 0 {
                path.move(to: cgPoint)
            }
            else {
                path.addLine(to: cgPoint)
            }
            
            let pointRect = CGRect(x: x-1.5, y: y-1.5, width: 3, height: 3)
            context.fill(Path(ellipseIn: pointRect), with: .color(color))
        }
        
        context.stroke(path, with: .color(color), lineWidth: 1.5)
    }
}

