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
            // Dark backgrounds for header
            let colors = [
                Color(hex: "AB4642"), // Red
                Color(hex: "A1B56C"), // Green
                Color(hex: "F7CABB"), // Yellow
                Color(hex: "7CAFC2"), // Blue
                Color(hex: "BA8BAF"), // Magenta
                Color(hex: "86C1B9"), // Cyan
            ]
            return colors[columnIndex % colors.count].opacity(0.2)
        } else {
            // Darker backgrounds for rows
            let colors = [
                Color(hex: "AB4642"), // Red
                Color(hex: "A1B56C"), // Green
                Color(hex: "F7CABB"), // Yellow
                Color(hex: "7CAFC2"), // Blue
                Color(hex: "BA8BAF"), // Magenta
                Color(hex: "86C1B9"), // Cyan
            ]
            return colors[rowIndex % colors.count].opacity(0.1)
        }
    }

    private var foregroundColor: Color {
        if isHeader {
            // Bright colors for header text
            let colors = [
                Color(hex: "AB4642"), // Bright Red
                Color(hex: "A1B56C"), // Bright Green
                Color(hex: "F7CABB"), // Bright Yellow
                Color(hex: "7CAFC2"), // Bright Blue
                Color(hex: "BA8BAF"), // Bright Magenta
                Color(hex: "86C1B9"), // Bright Cyan
            ]
            return colors[columnIndex % colors.count]
        } else {
            // Bright colors for row text
            let colors = [
                Color(hex: "AB4642"), // Bright Red
                Color(hex: "A1B56C"), // Bright Green
                Color(hex: "F7CABB"), // Bright Yellow
                Color(hex: "7CAFC2"), // Bright Blue
                Color(hex: "BA8BAF"), // Bright Magenta
                Color(hex: "86C1B9"), // Bright Cyan
            ]
            return colors[rowIndex % colors.count]
        }
    }
}

// Helper extension to create Color from hex
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 6: // RGB
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: 1
        )
    }
}
