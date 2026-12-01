# Clakter

A small native macOS calculator with a paper tape. Every result prints to the tape, and you can click any line on it to reuse that number. You can type expressions directly or use the frosted-glass keypad, which sits over a Milky Way background.

## Get it running

Clakter isn't distributed as a download. You build it on your own Mac, which takes about a minute.

**You need:** a Mac with Apple silicon (M1 or later) running macOS 14 or later.

### 1. Install Apple's Command Line Tools

These give you the Swift compiler. Open Terminal and run:

```sh
xcode-select --install
```

A dialog will appear; click **Install**. If it says the tools are already installed, move on to the next step.

### 2. Download and build Clakter

```sh
git clone https://github.com/joecoxtech/Clakter.git
cd Clakter
./build.sh
```

When it finishes, it prints `Built …/Clakter.app`.

### 3. Open it

```sh
open Clakter.app
```

To keep it with your other apps, drag `Clakter.app` into your **Applications** folder. You built it yourself on this Mac, so macOS opens it without a security warning.

### Troubleshooting

`build.sh` builds against the **macOS 26 SDK** at `/Library/Developer/CommandLineTools/SDKs/MacOSX26.sdk`. That's because on the macOS 27 SDK, SwiftUI needs a compiler plugin that only ships with full Xcode. If the build fails because that SDK is missing, check which SDKs you have:

```sh
ls /Library/Developer/CommandLineTools/SDKs/
```

If you have full Xcode installed, you can build with plain `swift build -c release` instead, but you'll only get a bare binary. It runs without the app icon or background image.

## Features

- **Live result:** the answer updates as you type, before you press return.
- **Paper tape:** every result is kept on the tape. Click an entry to insert its result.
- **Continues from the last answer:** start a line with an operator and it picks up from the last answer, like a real calculator. After `25`, typing `+5` becomes `25+5`.
- **Operators:** `+ − × ÷ ^ %`, parentheses, unary minus, `π` (or `pi`), and `ans` for the last result. ASCII `* / -` also work, and commas are ignored.
- **Order of operations:** `^` is right-associative and binds tighter than unary minus, so `-2^2 = -4`. `%` divides by 100, so `50%` is `0.5`.

## Keyboard

| Key | Action |
|-----|--------|
| Return | Commit the expression to the tape |
| Esc | Clear the current input |
| ↑ | Insert the last answer |
| ⌘K | Clear the tape |

## Development

`build.sh` compiles a release binary and wraps it in an ad-hoc-signed `Clakter.app` with the icon and background included. Each run rebuilds the bundle from scratch. To regenerate the app icon from the background image:

```sh
swift Tools/MakeIcon.swift
```

## License

MIT, covering the code and the artwork (the background image and app icon in `Assets/`). See [LICENSE](LICENSE).
