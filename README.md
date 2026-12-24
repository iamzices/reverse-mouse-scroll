<img src="icon.png" width="96" alt="">

# Reverse Mouse Scroll

A Mac app that makes your mouse and trackpad scroll in opposite directions. macOS only lets you pick one direction for both.

## Install

Requires macOS 13 or later and a mouse with a scroll wheel.

1. Download [ReverseMouseScroll.zip](https://github.com/iamzices/reverse-mouse-scroll/releases/latest/download/ReverseMouseScroll.zip) and unzip it.
2. Move **Reverse Mouse Scroll** to your Applications folder and open it.
3. If macOS blocks it, go to System Settings › Privacy & Security and click **Open Anyway**.
4. Go to System Settings › Privacy & Security › Accessibility and turn on **Reverse Mouse Scroll**.

## Usage

Click the mouse icon in the menu bar.

- **Reverse Mouse Scroll** turns the reversed mouse direction on or off.
- **Start at Login** opens the app when you log in.
- **Quit** closes the app and returns your mouse to its normal direction.

## Build from source

```sh
git clone https://github.com/iamzices/reverse-mouse-scroll.git
cd reverse-mouse-scroll
mkdir -p App/Contents/MacOS
swiftc -O Sources/*.swift -o App/Contents/MacOS/ReverseMouseScroll
ditto --norsrc App "/Applications/Reverse Mouse Scroll.app"
codesign --force --sign - "/Applications/Reverse Mouse Scroll.app"
```
