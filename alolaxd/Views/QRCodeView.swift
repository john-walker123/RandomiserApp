//
//  QRCodeView.swift
//  Randomiser
//
//  Turn text or a link into a QR code you can save or share.
//

import SwiftUI; import AppKit
import CoreImage.CIFilterBuiltins
import UniformTypeIdentifiers

enum QRCode {
    /// PNG data for a QR code, or nil if the text is empty or too long to fit.
    static func png(for text: String) -> Data? {
        guard !text.isEmpty else { return nil }
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(text.utf8)
        filter.correctionLevel = "M"
        guard let code = filter.outputImage else { return nil }

        // Scale up in whole steps so the squares stay sharp, with a white margin for scanners.
        let scale = max(1, (1024 / code.extent.width).rounded(.down))
        let scaled = code.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        let margin = scale * 4
        let frame = scaled.extent.insetBy(dx: -margin, dy: -margin)
        let image = scaled.composited(over: CIImage(color: .white).cropped(to: frame))

        guard let cgImage = CIContext().createCGImage(image, from: frame) else { return nil }
        return NSBitmapImageRep(cgImage: cgImage).representation(using: .png, properties: [:])
    }
}

struct PNGFile: FileDocument, Transferable {
    static let readableContentTypes: [UTType] = [.png]
    let data: Data

    init(data: Data) { self.data = data }

    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { $0.data }
            .suggestedFileName("QR Code.png")
    }
}

struct QRCodeView: View {
    @State private var text = ""
    @State private var png: Data?
    @State private var isSaving = false
    @State private var saveError: String?

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        ToolScreen(title: "QR Code Generator",
                   subtitle: "Type some text or paste a link.",
                   symbol: Tool.qrCode.symbol,
                   tint: Tool.qrCode.tint) {
            LabeledInput(label: "Text or link") {
                TextField("Text or link", text: $text, prompt: Text(verbatim: "https://example.com"), axis: .vertical)
                    .lineLimit(1...5)
            }

            Card(padding: 24) {
                if let png, let image = NSImage(data: png) {
                    Image(nsImage: image)
                        .interpolation(.none)
                        .resizable()
                        .frame(width: 240, height: 240)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .accessibilityLabel("QR code for \(trimmed)")
                } else {
                    Text(trimmed.isEmpty ? "Your QR code will appear here" : "That's too much text for one QR code")
                        .font(.title3)
                        .foregroundStyle(trimmed.isEmpty ? .tertiary : .secondary)
                        .frame(height: 240)
                }
            }

            if let png {
                let file = PNGFile(data: png)
                HStack(spacing: 10) {
                    Button("Save", systemImage: "square.and.arrow.down") { isSaving = true }
                    Button("Copy", systemImage: "doc.on.doc") {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setData(png, forType: .png)
                    }
                    ShareLink(item: file, preview: SharePreview("QR Code"))
                }
                .buttonStyle(.secondaryAction)
                .focusEffectDisabled()
                .fileExporter(isPresented: $isSaving, document: file,
                              contentType: .png, defaultFilename: "QR Code") { result in
                    if case .failure(let error) = result {
                        saveError = error.localizedDescription
                    } else {
                        saveError = nil
                    }
                }
            }

            if let saveError { ErrorLabel(message: saveError) }
        }
        .onChange(of: trimmed) { png = QRCode.png(for: trimmed) }
    }
}

#Preview {
    QRCodeView()
}
