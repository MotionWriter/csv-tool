import SwiftUI
import AppKit

// Cursor modifier for resize handles
extension View {
    func cursor(_ cursor: NSCursor) -> some View {
        self.onContinuousHover { phase in
            switch phase {
            case .active:
                cursor.push()
            case .ended:
                NSCursor.pop()
            }
        }
    }
}

struct CSVGridView: View {
    @Binding var model: CSVDocumentModel
    @State private var columnWidths: [Int: CGFloat] = [:]
    
    private func columnWidth(for colIndex: Int) -> CGFloat {
        columnWidths[colIndex] ?? 260
    }

    var body: some View {
        ScrollView([.vertical, .horizontal]) {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(0..<model.rowCount, id: \.self) { rowIndex in
                    HStack(alignment: .top, spacing: 0) {
                        ForEach(0..<model.columnCount, id: \.self) { colIndex in
                            CSVCellView(
                                text: bindingForCell(row: rowIndex, col: colIndex),
                                isHeader: rowIndex == 0,
                                rowIndex: rowIndex,
                                columnIndex: colIndex,
                                width: columnWidth(for: colIndex),
                                onWidthChange: { newWidth in
                                    columnWidths[colIndex] = newWidth
                                }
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
    let columnIndex: Int
    let width: CGFloat
    let onWidthChange: (CGFloat) -> Void
    
    @State private var isResizing = false

    var body: some View {
        ZStack(alignment: .trailing) {
            VStack(spacing: 0) {
                TextEditor(text: $text)
                    .font(.system(.body, design: .monospaced))
                    .scrollContentBackground(.hidden)
                    .scrollDisabled(true)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 4)
                    .frame(width: width, alignment: .topLeading)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundColor(foregroundColor)
                Spacer(minLength: 0)
            }
            .frame(width: width)
            .frame(minHeight: 30)
            .background(backgroundColor)
            .overlay(
                Rectangle()
                    .stroke(Color(.sRGBLinear, white: 0.2, opacity: 1.0), lineWidth: 0.5)
            )
            
            // Resize handle
            Rectangle()
                .fill(isResizing ? Color.green.opacity(0.3) : Color.clear)
                .frame(width: 8)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            isResizing = true
                            let newWidth = max(100, width + value.translation.width)
                            onWidthChange(newWidth)
                        }
                        .onEnded { _ in
                            isResizing = false
                        }
                )
                .cursor(.resizeLeftRight)
        }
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
