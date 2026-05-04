//
//  MemoryPDFExporter.swift
//  143MemoryLane
//

import UIKit

enum MemoryPDFExporter {
    private static let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792)
    private static let margin: CGFloat = 48
    private static let titleFont = UIFont.systemFont(ofSize: 22, weight: .bold)
    private static let headingFont = UIFont.systemFont(ofSize: 15, weight: .semibold)
    private static let bodyFont = UIFont.systemFont(ofSize: 12, weight: .regular)
    private static let metaFont = UIFont.systemFont(ofSize: 11, weight: .regular)

    static func pdfData(for memories: [Memory], year: Int) -> Data? {
        let sorted = memories.sorted { $0.date < $1.date }
        guard !sorted.isEmpty else { return nil }

        let format = UIGraphicsPDFRendererFormat()
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

        return renderer.pdfData { context in
            var y: CGFloat = margin
            let textWidth = pageRect.width - margin * 2

            func newPageIfNeeded(estimatedHeight: CGFloat) {
                if y + estimatedHeight > pageRect.height - margin {
                    context.beginPage()
                    y = margin
                }
            }

            func draw(_ string: String, font: UIFont, color: UIColor = .black) {
                let paragraph = NSMutableParagraphStyle()
                paragraph.lineBreakMode = .byWordWrapping
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: font,
                    .foregroundColor: color,
                    .paragraphStyle: paragraph
                ]
                let attributed = NSAttributedString(string: string, attributes: attrs)
                let bounds = attributed.boundingRect(
                    with: CGSize(width: textWidth, height: .greatestFiniteMagnitude),
                    options: [.usesLineFragmentOrigin, .usesFontLeading],
                    context: nil
                )
                newPageIfNeeded(estimatedHeight: ceil(bounds.height) + 8)
                attributed.draw(in: CGRect(x: margin, y: y, width: textWidth, height: ceil(bounds.height)))
                y += ceil(bounds.height) + 10
            }

            context.beginPage()
            draw("Memory journal — \(year)", font: titleFont, color: UIColor(red: 0, green: 0.137, blue: 0.373, alpha: 1))
            draw("Exported on \(formattedExportDate(Date()))", font: metaFont, color: .darkGray)
            y += 8

            for memory in sorted {
                newPageIfNeeded(estimatedHeight: 120)
                draw(memory.title, font: headingFont, color: UIColor(red: 0, green: 0.137, blue: 0.373, alpha: 1))
                draw("\(memory.formattedDate) · \(memory.category.rawValue) · \(memory.mood.rawValue)", font: metaFont, color: .gray)
                if let place = memory.location, !place.isEmpty {
                    draw("Place: \(place)", font: metaFont, color: .gray)
                }
                draw(memory.description, font: bodyFont)
                y += 14
            }
        }
    }

    private static func formattedExportDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.string(from: date)
    }
}
