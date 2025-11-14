import Foundation

/// In-memory representation of a CSV document as a simple grid.
struct CSVDocumentModel {
    /// rows[rowIndex][columnIndex]
    var rows: [[String]]

    init(rows: [[String]] = []) {
        self.rows = rows
    }

    var rowCount: Int { rows.count }
    var columnCount: Int { rows.map { $0.count }.max() ?? 0 }

    subscript(row row: Int, column col: Int) -> String {
        get {
            guard row >= 0 && row < rows.count else { return "" }
            let rowArray = rows[row]
            guard col >= 0 && col < rowArray.count else { return "" }
            return rowArray[col]
        }
        set {
            guard row >= 0 else { return }
            // Ensure rows exist up to `row`
            while rows.count <= row {
                rows.append([])
            }
            // Ensure columns exist up to `col`
            while rows[row].count <= col {
                rows[row].append("")
            }
            rows[row][col] = newValue
        }
    }
}

// MARK: - Minimal CSV parser/serializer

enum CSVError: Error {
    case invalidData
}

/// Very small CSV utility: RFC-ish, handles quotes and commas.
struct CSVCodec {
    static func parse(csvString: String) throws -> CSVDocumentModel {
        // Debug: Log raw string info
        print("[CSV Parser] Input length: \(csvString.count) chars")
        let crlfCount = csvString.components(separatedBy: "\r\n").count - 1
        let lfCount = csvString.components(separatedBy: "\n").count - 1  
        let crCount = csvString.components(separatedBy: "\r").count - 1
        print("[CSV Parser] Line endings - CRLF: \(crlfCount), LF: \(lfCount), CR: \(crCount)")
        
        // Normalize line endings to \n for simpler parsing
        let normalizedString = csvString.replacingOccurrences(of: "\r\n", with: "\n")
                                         .replacingOccurrences(of: "\r", with: "\n")
        
        var rows: [[String]] = []
        var currentRow: [String] = []
        var currentField = ""
        var inQuotes = false
        var iterator = normalizedString.makeIterator()

        while let ch = iterator.next() {
            switch ch {
            case "\"":
                if inQuotes {
                    // Lookahead for escaped quote
                    if let next = iterator.next() {
                        if next == "\"" {
                            currentField.append("\"")
                        } else if next == "," || next == "\n" {
                            inQuotes = false
                            if next == "," {
                                currentRow.append(currentField)
                                currentField = ""
                            } else if next == "\n" {
                                currentRow.append(currentField)
                                rows.append(currentRow)
                                currentRow = []
                                currentField = ""
                            }
                        } else {
                            // End of quotes, then other character
                            inQuotes = false
                            currentField.append(next)
                        }
                    } else {
                        // Closing quote at end of file
                        inQuotes = false
                    }
                } else {
                    inQuotes = true
                }
            case ",":
                if inQuotes {
                    currentField.append(ch)
                } else {
                    currentRow.append(currentField)
                    currentField = ""
                }
            case "\n":
                if inQuotes {
                    currentField.append(ch)
                } else {
                    currentRow.append(currentField)
                    rows.append(currentRow)
                    currentRow = []
                    currentField = ""
                }
            default:
                currentField.append(ch)
            }
        }

        // Flush last field/row
        if !inQuotes {
            if !currentField.isEmpty || !currentRow.isEmpty {
                currentRow.append(currentField)
                rows.append(currentRow)
            }
        } else {
            // Unterminated quote, still try to append
            currentRow.append(currentField)
            rows.append(currentRow)
        }
        
        print("[CSV Parser] Parsed \(rows.count) rows, \(rows.first?.count ?? 0) columns")

        return CSVDocumentModel(rows: rows)
    }

    static func serialize(model: CSVDocumentModel) -> String {
        model.rows.map { row in
            row.map { escape(field: $0) }.joined(separator: ",")
        }.joined(separator: "\n")
    }

    private static func escape(field: String) -> String {
        if field.contains("\"") || field.contains(",") || field.contains("\n") || field.contains("\r") {
            let escaped = field.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"" + escaped + "\""
        } else {
            return field
        }
    }
}
