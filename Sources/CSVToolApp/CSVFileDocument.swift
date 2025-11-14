import SwiftUI
import UniformTypeIdentifiers

/// Uniform type for CSV files.
extension UTType {
    static var csv: UTType { .commaSeparatedText }
}

/// FileDocument wrapper around CSVDocumentModel so we get native open/save.
struct CSVFileDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.csv] }
    static var writableContentTypes: [UTType] { [.csv] }

    var model: CSVDocumentModel

    init(model: CSVDocumentModel = CSVDocumentModel(rows: [])) {
        self.model = model
    }

    // MARK: - FileDocument

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            self.model = CSVDocumentModel(rows: [])
            return
        }
        guard let string = String(data: data, encoding: .utf8) else {
            throw CSVError.invalidData
        }
        self.model = try CSVCodec.parse(csvString: string)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let csvString = CSVCodec.serialize(model: model)
        let data = Data(csvString.utf8)
        return .init(regularFileWithContents: data)
    }
}

/// View that displays a CSVFileDocument using the terminal-style grid.
struct CSVDocumentView: View {
    @Binding var document: CSVFileDocument
    
    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "unknown"
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            CSVGridView(model: $document.model)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black)

            // Debug overlay: shows row/column counts and version
            VStack(alignment: .leading, spacing: 2) {
                Text("v\(appVersion) | rows: \(document.model.rowCount), cols: \(document.model.columnCount)")
                    .font(.system(size: 10, weight: .regular, design: .monospaced))
                    .foregroundColor(.gray)
            }
            .padding(4)
            .background(Color.black.opacity(0.8))
        }
    }
}
