<h1 align="center"><img src="wordmark.png" width="640" alt="Reverse Mouse Scroll"></h1>

<p align="center">A Mac app to set a different scroll direction for mouse and trackpad. Reverse mouse scroll direction and turn off natural scrolling for the mouse only.</p>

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

Requires the Xcode Command Line Tools, which you can install with `xcode-select --install`.

1. Download the code.

   ```sh
   git clone https://github.com/iamzices/reverse-mouse-scroll.git
   cd reverse-mouse-scroll
   ```

2. Compile the app.

   ```sh
   mkdir -p App/Contents/MacOS
   swiftc -O Sources/*.swift -o App/Contents/MacOS/ReverseMouseScroll
   ```

3. Copy the app to your Applications folder and sign it so macOS can run it.

   ```sh
   ditto --norsrc App "/Applications/Reverse Mouse Scroll.app"
   codesign --force --sign - "/Applications/Reverse Mouse Scroll.app"
   ```

4. Open **Reverse Mouse Scroll**, then go to System Settings › Privacy & Security › Accessibility and turn it on.
