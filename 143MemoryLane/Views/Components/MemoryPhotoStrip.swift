//
//  MemoryPhotoStrip.swift
//  143MemoryLane
//

import SwiftUI
import UIKit

struct MemoryPhotoStrip: View {
    let memory: Memory
    var maxHeight: CGFloat = 200
    var cornerRadius: CGFloat = 12

    var body: some View {
        Group {
            if let name = memory.localPhotoFileName,
               let uiImage = MediaStorage.loadUIImage(storedFileName: name) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(maxHeight: maxHeight)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .cornerRadius(cornerRadius)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.35), Color.memoryMuted.opacity(0.25)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .shadow(color: Color.black.opacity(0.55), radius: 14, x: 0, y: 8)
                    .shadow(color: Color.memoryImportant.opacity(0.15), radius: 6, x: 0, y: 0)
            }
        }
    }
}
