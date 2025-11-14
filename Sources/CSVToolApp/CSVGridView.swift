import SwiftUI

struct CSVGridView: View {
    @Binding var model: CSVDocumentModel

    var body: some View {
        ScrollView([.vertical, .horizontal]) {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(0..<model.rowCount, id: \.self) { rowIndex in
                    HStack(spacing: 0) {
                        ForEach(0..<model.columnCount, id: \.self) { colIndex in
                            CSVCellView(
                                text: bindingForCell(row: rowIndex, col: colIndex),
                                isHeader: rowIndex == 0,
                                rowIndex: rowIndex
                            )
                        }
                    }
                }
            }
            .padding(4)
        }
        .background(Color.black)
    }

    private func bindingForCell(row: Int, col: Int) -> Binding<String> {
        Binding<String>(
            get: { model[row: row, column: col] },
            set: { model[row: row, column: col] = $0 }
        )
    }
}

struct CSVCellView: View {
    @Binding var text: String
    let isHeader: Bool
    let rowIndex: Int

    private let cellWidth: CGFloat = 260

    var body: some View {
        TextField("", text: $text)
            .font(.system(.body, design: .monospaced))
            .textFieldStyle(.plain)
            .padding(.horizontal, 6)
            .padding(.vertical, 4)
            .frame(width: cellWidth, alignment: .leading)
            .background(backgroundColor)
            .foregroundColor(foregroundColor)
            .overlay(
                Rectangle()
                    .stroke(Color(.sRGBLinear, white: 0.2, opacity: 1.0), lineWidth: 0.5)
            )
    }

    private var backgroundColor: Color {
        if isHeader {
            return Color(.sRGB, red: 0.10, green: 0.10, blue: 0.10, opacity: 1.0)
        } else if rowIndex.isMultiple(of: 2) {
            return Color(.sRGB, red: 0.05, green: 0.05, blue: 0.05, opacity: 1.0)
        } else {
            return Color(.sRGB, red: 0.03, green: 0.03, blue: 0.03, opacity: 1.0)
        }
    }

    private var foregroundColor: Color {
        isHeader ? Color.green : Color(.sRGB, red: 0.8, green: 0.9, blue: 0.8, opacity: 1.0)
    }
}
