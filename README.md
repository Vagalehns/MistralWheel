# Wheel of Fortune

A beautiful, animated Wheel of Fortune app for macOS built with Tauri and Vue.js.

## Features

- **Add Items**: Enter text in the textarea (one per line) and click "Add to Wheel"
- **Automatic Filtering**: Empty lines, emojis, and lines starting with `_` are automatically removed
- **Spin Animation**: Click the wheel to spin with smooth animation
- **Random Selection**: A random item is selected when the wheel stops
- **Actions**: Copy selected item to clipboard, remove it, or spin again
- **Item Management**: View all items on the wheel, remove individual items, or clear all
- **Persistent Storage**: Items are saved between sessions
- **Responsive Design**: Works on different screen sizes

## Screenshot

The app features a colorful animated wheel with:
- A gradient purple background
- Smooth spinning animation (4 seconds)
- Visual feedback when items are added/removed
- Toast notifications for actions
- Clean, modern macOS-style UI

## Building for macOS

### Prerequisites

1. **Node.js** (v18 or later) - [Download Node.js](https://nodejs.org/)
2. **Rust** (for Tauri) - Install via: `curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh`
3. **Xcode Command Line Tools** - Run: `xcode-select --install`
4. **macOS** (for building the native app)

### Installation

```bash
# Navigate to the project
cd WheelOfFortune

# Install dependencies
npm install
```

### Development

```bash
# Run in development mode (hot reload)
npm run tauri:dev
```

This will open the app window with hot-reloading enabled.

### Building the Standalone App

```bash
# Build the app for macOS
npm run tauri:build
```

The built app will be available in:
```
WheelOfFortune/src-tauri/target/release/bundle/macos/WheelOfFortune.app
```

You can also find the `.dmg` installer in the same directory.

### Building for Distribution

To create a distributable `.dmg` file:

```bash
npm run tauri:build -- --bundle dmg
```

## Project Structure

```
WheelOfFortune/
├── src/                    # Vue.js frontend
│   ├── App.vue            # Main application component
│   ├── main.js            # Vue entry point
│   └── styles.css         # Global styles
├── icons/                 # App icons
│   ├── icon.svg           # SVG source icon
│   └── icon.png           # PNG icon (generate from SVG)
├── src-tauri/             # Tauri backend
│   ├── Cargo.toml         # Rust dependencies
│   ├── tauri.json         # Tauri configuration
│   └── src/
│       └── main.rs        # Rust entry point
├── package.json           # Node.js dependencies
├── vite.config.js         # Vite configuration
├── index.html             # HTML entry point
├── README.md              # This file
└── generate_icon.sh       # Script to generate icon.png
```

## Setting Up the App Icon

Before building, you should generate a proper icon from the SVG:

```bash
# Option 1: Use ImageMagick (recommended)
brew install imagemagick
./generate_icon.sh

# Option 2: Manually create a 1024x1024 PNG and save as icons/icon.png
```

Or you can use any image editor to create a 1024x1024 PNG icon.

## Customization

### Changing Colors

Edit the `colors` array in `src/App.vue` to change the wheel segment colors:

```javascript
const colors = [
  '#FF6B6B', '#4ECDC4', '#45B7D1', '#96CEB4',
  '#FFEAA7', '#DDA0DD', '#98D8C8', '#F7DC6F',
  '#BB8FCE', '#85C1E9', '#F8C471', '#82E0AA'
];
```

### Changing Animation Duration

Modify the spin duration in the `spinWheel` method in `src/App.vue`:

```javascript
// Current: 4 seconds
setTimeout(() => { ... }, 4000);
```

### Changing Wheel Size

Update the `.wheel-container` CSS in `src/App.vue`:

```css
.wheel-container {
  width: 400px;
  height: 400px;
}
```

### Changing App Window Size

Edit the window dimensions in `src-tauri/tauri.json`:

```json
"windows": [
  {
    "title": "Wheel of Fortune",
    "width": 800,
    "height": 700,
    "minWidth": 600,
    "minHeight": 500
  }
]
```

## How It Works

### Filtering Rules

When you add text, the app automatically:
1. **Removes empty lines** - Lines with only whitespace are ignored
2. **Removes emojis** - All Unicode emoji characters are stripped from the text
3. **Removes lines starting with `_`** - Lines like `_comment` or `_note` are filtered out
4. **Trims whitespace** - Leading and trailing spaces are removed
5. **Prevents duplicates** - The same item won't be added twice

### Spin Mechanics

- Click anywhere on the wheel to spin
- The wheel spins for 4 seconds with easing animation
- A random segment is selected based on where the wheel stops
- The selected item is displayed with action buttons

### Actions

- **Copy** - Copies the selected item to your clipboard
- **Remove** - Removes the selected item from the wheel
- **Spin Again** - Clears the selection and spins again

## Troubleshooting

### "Tauri not found" error

Make sure you have Rust installed and the Tauri CLI:

```bash
# Install Rust
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

# Source the environment
source $HOME/.cargo/env

# Install Tauri CLI
cargo install tauri-cli
```

### Build fails on macOS

Ensure you have Xcode command line tools installed:

```bash
xcode-select --install
```

### "No valid items to add" message

This means your input didn't contain any valid lines after filtering. Check that:
- You have non-empty lines
- Lines don't start with `_`
- You're not only entering emojis

### App doesn't open after build

Try running it from the command line:

```bash
open src-tauri/target/release/bundle/macos/WheelOfFortune.app
```

## License

MIT
