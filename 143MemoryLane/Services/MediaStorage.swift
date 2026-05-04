//
//  MediaStorage.swift
//  143MemoryLane
//

import Foundation
import UIKit

enum MediaStorage {
    private static let folderName = "MemoryLaneMedia"

    static var directoryURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = base.appendingPathComponent(folderName, isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    static func fileURL(storedFileName: String) -> URL {
        directoryURL.appendingPathComponent(storedFileName)
    }

    /// Writes JPEG data; returns stored file name (`{uuid}.jpg`).
    static func savePhoto(data: Data, memoryId: UUID) throws -> String {
        let name = "\(memoryId.uuidString).jpg"
        let url = fileURL(storedFileName: name)
        try data.write(to: url, options: .atomic)
        return name
    }

    static func deletePhoto(storedFileName: String) {
        let url = fileURL(storedFileName: storedFileName)
        try? FileManager.default.removeItem(at: url)
    }

    static func loadUIImage(storedFileName: String) -> UIImage? {
        let url = fileURL(storedFileName: storedFileName)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }
}
