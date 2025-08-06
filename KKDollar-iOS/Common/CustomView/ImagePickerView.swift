//
//  ImagePickerView.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 7/9/23.
//

import SwiftUI

struct ImagePicker: UIViewControllerRepresentable {
    @Environment(\.presentationMode) private var presentationMode
    var sourceType: UIImagePickerController.SourceType = .photoLibrary
    @Binding var selectedImage: UIImage
    @Binding var fileName: String
    var onSelected: () -> Void

    func makeUIViewController(context: UIViewControllerRepresentableContext<ImagePicker>) -> UIImagePickerController {
        let imagePicker = UIImagePickerController()
        imagePicker.allowsEditing = false
        imagePicker.sourceType = sourceType
        imagePicker.delegate = context.coordinator
        return imagePicker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: UIViewControllerRepresentableContext<ImagePicker>) {

    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        
        var parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            defer {
                parent.presentationMode.wrappedValue.dismiss()
                parent.onSelected()
            }
            
            guard let originalImage = info[.originalImage] as? UIImage else { return }
            
            let maxWidth: CGFloat = 1024
            var processedImage = originalImage

            if originalImage.size.width > maxWidth || originalImage.size.height > maxWidth {
                if let resized = originalImage.resized(byLongestSide: maxWidth) {
                    processedImage = resized
                }
            }
            parent.selectedImage = processedImage
            
            // Get filename from URL if available, otherwise generate one
            if let imageURL = info[.imageURL] as? URL {
                parent.fileName = imageURL.lastPathComponent
            } else {
                parent.fileName = parent.getCurrentTimestamp() + ".jpeg"
            }
//            print("Image selected 01: \(originalImage) :parent.fileName: \(parent.fileName)")
//            print("Image selected processedImage: \(processedImage) :parent.fileName: \(parent.fileName)")
        }
    }
    func getCurrentTimestamp() -> String {
        let date = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd_HHmmss"
        return formatter.string(from: date)
    }
}

extension UIImage {
    func resized(byLongestSide maxLength: CGFloat) -> UIImage? {
        guard maxLength > 0 else { return nil }

        let aspectRatio = size.width / size.height

        var newSize: CGSize
        if size.width > size.height {
            // Width is longer
            let width = maxLength
            let height = width / aspectRatio
            newSize = CGSize(width: width, height: height)
        } else {
            // Height is longer or equal
            let height = maxLength
            let width = height * aspectRatio
            newSize = CGSize(width: width, height: height)
        }

        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        draw(in: CGRect(origin: .zero, size: newSize))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return resizedImage
    }
}
