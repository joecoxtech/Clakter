import SwiftUI
import AppKit

struct TapeEntry: Identifiable, Equatable {
    let id = UUID()
    let expression: String
    let result: Double
}

struct ContentView: View {
    @State private var input = ""
    @State private var tape: [TapeEntry] = []
    @State private var shake = false
    @FocusState private var focused: Bool

    private var ans: Double { tape.last?.result ?? 0 }

    private var live: (text: String, ok: Bool) {
        do {
            return (Format.number(try Evaluator.evaluate(input, ans: ans)), true)
        } catch Evaluator.EvalError.divideByZero {
            return ("can't divide by zero", false)
        } catch Evaluator.EvalError.incomplete {
            // Empty input keeps showing the last answer instead of zeroing out.
            if input.isEmpty { return (tape.isEmpty ? "0" : Format.number(ans), !tape.isEmpty) }
            return ("…", false)
        } catch {
            return ("?", false)
        }
    }

    var body: some View {
        ZStack {
            starfield

            VStack(spacing: 0) {
                tapeView
                displayView
                keypad
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { focused = true }
        .onChange(of: input) { old, new in
            // Start a line with an operator and it continues from the last answer,
            // like a real calculator: after 25, typing "+5" becomes "25+5".
            if old.isEmpty, !tape.isEmpty, new.count == 1, "+-−*×/÷^%".contains(new) {
                input = Format.number(ans) + new
            }
        }
    }

    // MARK: - Background

    /// The Milky Way photo, bundled at Contents/Resources/background.jpg by build.sh.
    private static let backgroundImage: NSImage? =
        Bundle.main.url(forResource: "background", withExtension: "jpg").flatMap(NSImage.init(contentsOf:))

    private var starfield: some View {
        GeometryReader { geo in
            Group {
                if let img = Self.backgroundImage {
                    Image(nsImage: img)
                        .resizable()
                        .scaledToFill()
                } else {
                    Color(red: 0.05, green: 0.05, blue: 0.08)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
            // Dark overlay, heaviest behind the keypad, so the keys stand off the stars.
            .overlay(
                LinearGradient(colors: [Color.black.opacity(0.45), Color.black.opacity(0.65)],
                               startPoint: .top, endPoint: .bottom)
            )
        }
        .ignoresSafeArea()
    }

    // MARK: - Tape

    private var tapeView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .trailing, spacing: 0) {
                    if tape.isEmpty {
                        Text("Your results print here.\nClick one to reuse it.")
                            .font(.system(.callout, design: .monospaced))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.black.opacity(0.35))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 28)
                    }
                    ForEach(tape) { entry in
                        Button { insert(Format.number(entry.result)) } label: {
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(entry.expression)
                                    .foregroundStyle(.black.opacity(0.45))
                                Text("= " + Format.number(entry.result))
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.black.opacity(0.85))
                            }
                            .font(.system(.body, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .help("Insert this result")
                        .id(entry.id)
                        .transition(.move(edge: .bottom).combined(with: .opacity))

                        Rectangle()
                            .fill(.black.opacity(0.12))
                            .frame(height: 1)
                            .padding(.horizontal, 12)
                    }
                }
                .padding(.vertical, 6)
            }
            .background(Color(red: 0.97, green: 0.95, blue: 0.88))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(alignment: .topTrailing) {
                if !tape.isEmpty {
                    Button("Clear tape") { withAnimation { tape.removeAll() } }
                        .buttonStyle(.plain)
                        .keyboardShortcut("k", modifiers: .command)
                        .help("Clear tape (⌘K)")
                        .font(.caption)
                        .foregroundStyle(.black.opacity(0.4))
                        .padding(8)
                }
            }
            .padding([.horizontal, .top], 14)
            .padding(.top, 18)
            .onChange(of: tape) {
                if let last = tape.last {
                    withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                }
            }
        }
    }

    // MARK: - Display

    private var displayView: some View {
        VStack(alignment: .trailing, spacing: 6) {
            TextField("Type an expression", text: $input)
                .textFieldStyle(.plain)
                .font(.system(size: 20, design: .monospaced))
                .multilineTextAlignment(.trailing)
                .foregroundStyle(.white.opacity(0.75))
                .focused($focused)
                .onSubmit(commit)
                .onKeyPress(.escape) { input = ""; return .handled }
                // ↑ drops the last answer in wherever you are in the expression.
                .onKeyPress(.upArrow) {
                    guard !tape.isEmpty else { return .ignored }
                    insert(Format.number(ans))
                    return .handled
                }

            Text(live.text)
                .font(.system(size: 44, weight: .light, design: .rounded))
                .foregroundStyle(live.ok ? .white : .white.opacity(0.3))
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .contentTransition(.numericText())
                .animation(.snappy, value: live.text)
                .offset(x: shake ? -8 : 0)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }

    // MARK: - Keypad

    private let rows: [[String]] = [
        ["C", "(", ")", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "−"],
        ["1", "2", "3", "+"],
        ["ans", "0", ".", "="],
    ]

    private var keypad: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                ForEach(["^", "%", "π", "⌫"], id: \.self) { key($0, small: true) }
            }
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(row, id: \.self) { key($0) }
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 16)
    }

    private func key(_ label: String, small: Bool = false) -> some View {
        let isOp = "÷×−+^%".contains(label) && label.count == 1
        let isEquals = label == "="
        return Button { press(label) } label: {
            Text(label)
                .font(.system(size: small ? 16 : 22, weight: .medium, design: .rounded))
                .frame(maxWidth: .infinity, minHeight: small ? 32 : 46)
                .background {
                    // Frosted glass so the stars show through without fighting the labels.
                    let shape = RoundedRectangle(cornerRadius: 12)
                    if isEquals {
                        shape.fill(Color.orange)
                    } else {
                        shape.fill(.ultraThinMaterial)
                            .overlay(shape.fill(Color.white.opacity(isOp ? 0.10 : 0.02)))
                            .overlay(shape.strokeBorder(Color.white.opacity(0.12), lineWidth: 0.5))
                    }
                }
                .foregroundStyle(isEquals ? .black : (isOp ? .orange : .white))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Actions

    private func press(_ label: String) {
        switch label {
        case "C": input = ""
        case "⌫": if !input.isEmpty { input.removeLast() }
        case "=": commit()
        default: insert(label)
        }
        focused = true
    }

    private func insert(_ s: String) {
        input += s
        focused = true
    }

    private func commit() {
        guard let value = try? Evaluator.evaluate(input, ans: ans) else {
            if !input.isEmpty { nudge() }
            return
        }
        withAnimation(.snappy) {
            tape.append(TapeEntry(expression: input, result: value))
        }
        input = ""
    }

    private func nudge() {
        NSSound.beep()
        withAnimation(.interpolatingSpring(stiffness: 600, damping: 8)) { shake = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            withAnimation(.interpolatingSpring(stiffness: 600, damping: 8)) { shake = false }
        }
    }
}
