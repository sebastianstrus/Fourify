# Connect Four - Setup Instructions

## Required Configuration

### Landscape-Only Mode Setup

**IMPORTANT: You MUST configure the project to support only landscape orientation:**

1. Select the project in Xcode's Project Navigator (top of the file list)
2. Select the "Connect Four" target
3. Go to the "General" tab
4. Scroll down to "Deployment Info"
5. Under "iPhone Orientation", **UNCHECK** "Portrait" 
6. Make sure only "Landscape Left" and "Landscape Right" are checked

**Alternative method using Info.plist:**

If you prefer to edit the Info.plist directly:

```xml
<key>UISupportedInterfaceOrientations</key>
<array>
    <string>UIInterfaceOrientationLandscapeLeft</string>
    <string>UIInterfaceOrientationLandscapeRight</string>
</array>
```

The AppDelegate in `Connect_FourApp.swift` also enforces landscape orientation programmatically.

### Required Sound Files

Please add the following sound files to the project:

1. **drop.mp3** / **drop.wav** / **drop.m4a**
   - Sound played when a disc is dropped into a column
   - Suggested: Short "click" or "drop" sound effect

2. **win.mp3** / **win.wav** / **win.m4a**
   - Sound played when a player wins
   - Suggested: Celebratory fanfare or victory sound

3. **draw.mp3** / **draw.wav** / **draw.m4a**
   - Sound played when the game ends in a draw
   - Suggested: Neutral "game over" sound

4. **reset.mp3** / **reset.wav** / **reset.m4a**
   - Sound played when the game is reset
   - Suggested: Swoosh or refresh sound effect

### How to Add Sound Files

1. Drag and drop the sound files into the Xcode project navigator
2. Make sure "Copy items if needed" is checked
3. Ensure the files are added to the "Connect Four" target
4. The SoundManager will automatically detect and play these files

## Features

- **Two-player gameplay** on the same device
- **Professional UI** with smooth animations
- **Haptic feedback** for enhanced user experience
- **Sound effects** for all game actions
- **Onboarding tutorial** for first-time users
- **Splash screen** with animated logo
- **Landscape-only mode** for optimal gameplay
- **Win celebration** with animated effects
- **Quick restart** functionality

## Game Rules

- 7 columns × 6 rows board
- Players alternate dropping discs
- Connect 4 discs horizontally, vertically, or diagonally to win
- Game ends in a draw if the board fills without a winner
