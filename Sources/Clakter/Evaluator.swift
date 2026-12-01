import Foundation

/// A small recursive-descent math parser. Supports + − × ÷ ^ %, parentheses,
/// unary minus, π, and `ans` (the last committed result).
struct Evaluator {
    enum EvalError: Error { case incomplete, invalid, divideByZero }

    private let chars: [Character]
    private var pos = 0
    private let ans: Double

    init(_ text: String, ans: Double) {
        self.chars = Array(text.replacingOccurrences(of: ",", with: ""))
        self.ans = ans
    }

    static func evaluate(_ text: String, ans: Double = 0) throws -> Double {
        var e = Evaluator(text, ans: ans)
        e.skipSpaces()
        if e.atEnd { throw EvalError.incomplete }
        let value = try e.expression()
        e.skipSpaces()
        if !e.atEnd { throw EvalError.invalid }
        if !value.isFinite { throw EvalError.divideByZero }
        return value
    }

    private var atEnd: Bool { pos >= chars.count }
    private var peek: Character? { atEnd ? nil : chars[pos] }
    private mutating func skipSpaces() { while let c = peek, c == " " { pos += 1 } }

    private mutating func match(_ options: Set<Character>) -> Character? {
        skipSpaces()
        if let c = peek, options.contains(c) { pos += 1; return c }
        return nil
    }

    // expression = term (("+" | "-") term)*
    private mutating func expression() throws -> Double {
        var value = try term()
        while let op = match(["+", "-", "−"]) {
            let rhs = try term()
            value = op == "+" ? value + rhs : value - rhs
        }
        return value
    }

    // term = unary (("*" | "/") unary)*
    private mutating func term() throws -> Double {
        var value = try unary()
        while let op = match(["*", "×", "x", "/", "÷"]) {
            let rhs = try unary()
            if op == "/" || op == "÷" {
                if rhs == 0 { throw EvalError.divideByZero }
                value /= rhs
            } else {
                value *= rhs
            }
        }
        return value
    }

    // unary = "-" unary | power   (so -2^2 = -4)
    private mutating func unary() throws -> Double {
        if match(["-", "−"]) != nil { return -(try unary()) }
        if match(["+"]) != nil { return try unary() }
        return try power()
    }

    // power = postfix ("^" unary)?   (right-associative)
    private mutating func power() throws -> Double {
        let base = try postfix()
        if match(["^"]) != nil { return pow(base, try unary()) }
        return base
    }

    // postfix = primary "%"*
    private mutating func postfix() throws -> Double {
        var value = try primary()
        while match(["%"]) != nil { value /= 100 }
        return value
    }

    private mutating func primary() throws -> Double {
        skipSpaces()
        guard let c = peek else { throw EvalError.incomplete }

        if c == "(" {
            pos += 1
            let value = try expression()
            if match([")"]) == nil {
                if atEnd { throw EvalError.incomplete }
                throw EvalError.invalid
            }
            return value
        }
        if c == "π" { pos += 1; return .pi }
        if c.isNumber || c == "." {
            var s = ""
            while let d = peek, d.isNumber || d == "." { s.append(d); pos += 1 }
            guard let v = Double(s) else { throw EvalError.invalid }
            return v
        }
        if c.isLetter {
            var s = ""
            while let d = peek, d.isLetter { s.append(d); pos += 1 }
            switch s.lowercased() {
            case "ans": return ans
            case "pi": return .pi
            default: throw EvalError.invalid
            }
        }
        throw EvalError.invalid
    }
}

enum Format {
    static func number(_ v: Double) -> String {
        if v == v.rounded(), abs(v) < 1e15 {
            let f = NumberFormatter()
            f.numberStyle = .decimal
            f.maximumFractionDigits = 0
            return f.string(from: NSNumber(value: v)) ?? String(v)
        }
        if abs(v) >= 1e15 || (abs(v) < 1e-6 && v != 0) {
            return String(format: "%.8g", v)
        }
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumSignificantDigits = 12
        f.usesSignificantDigits = true
        return f.string(from: NSNumber(value: v)) ?? String(v)
    }
}
