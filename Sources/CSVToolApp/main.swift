import SwiftUI

@main
struct CSVToolAppMain: App {
    var body: some Scene {
        DocumentGroup(newDocument: CSVFileDocument()) { file in
            CSVDocumentView(document: file.$document)
        }
    }
}
