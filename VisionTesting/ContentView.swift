//
//  ContentView.swift
//  VisionTesting
//
//  Created by Xaviero Yamin Loganta on 27/04/26.
//

import SwiftUI
import PhotosUI
import Vision

struct ContentView: View {
    @State private var selectedItem: PhotosPickerItem? = nil;
    @State private var selectedImage: UIImage? = nil;
    @State private var detectedFaces: [CleanFaceData] = [];
//    @State private var faceObservation: [VNFaceObservation] = [];
    @State private var isLoading = false;
    
    let api = LandmarkAPI();
    
    var body: some View {
        VStack {
            if let image = selectedImage {
                GeometryReader { geometry in
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .overlay(
                            FaceLandmarkOverlay(imageSize: image.size, observations: detectedFaces, viewSize: geometry.size)
                        )
                }.padding()
            }
            else {
                Text("Select an image to analyze").foregroundStyle(.gray)
            }
            
            if isLoading {
                ProgressView("Loading...").padding();
            }
            
            Spacer()
            
            PhotosPicker(selection: $selectedItem, matching: .images) {
                Text("Select an Image")
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: .infinity)
            }
            .padding()
            .onChange(of: selectedItem) { _, newItem in
                processImage(newItem)
            }
        }
        .padding()
    }
    
    
    private func processImage(_ item: PhotosPickerItem?) {
        guard let item = item else {return}

        Task {
            isLoading = true;
            detectedFaces = []
            
            if let data = try? await item.loadTransferable(type: Data.self), let uiImage = UIImage(data: data) {
                self.selectedImage = uiImage
                do {
                    let response = try await api.fetchLandmarks(from: uiImage)
                    self.detectedFaces = response.faces;
                } catch {
                    print("Error: \(error.localizedDescription)")
                }
            }
            
            isLoading = false;
        }
    }
    
    
//    private func analyzeImage(image: UIImage) {
//        guard let cgImage = image.cgImage else { return }
//        
//        let request = VNDetectFaceLandmarksRequest { request, error in
//            if let results = request.results as? [VNFaceObservation]  {
//                DispatchQueue.main.async {
//                    self.faceObservation = results
//                    if results.isEmpty {
//                        print("No face in the image")
//                    }
//                    else {
//                        print("Found \(results.count) faces")
//                    }
//                }
//            }
//        }
//        
//        let handler = VNImageRequestHandler(cgImage: cgImage, orientation: .up,options: [:])
//        DispatchQueue.global(qos: .userInitiated).async {
//            do {
//                try handler.perform([request])
//            } catch {
//                print("Failed to perform face detection: \(error.localizedDescription)")
//            }
//        }
//    
//    }
}
