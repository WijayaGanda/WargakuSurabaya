# How to Add Your Logo

## Step-by-Step Instructions

### 1. Prepare Your Logo Files
You need to prepare your logo in the following formats:

- **logo.png** - Main logo (for light backgrounds)
- **logo_white.png** - White/light version (for dark backgrounds like splash screen)
- **logo_transparent.png** - Logo with transparent background

### 2. Logo Specifications
- **Format**: PNG (recommended for transparency)
- **Size**: Minimum 512x512px (for best quality on all devices)
- **Aspect Ratio**: 1:1 (square) preferred, but other ratios are supported
- **Background**: Transparent for best results

### 3. File Placement
Copy your logo files to the `assets/images/` folder:

```
assets/
├── images/
│   ├── logo.png          ← Your main logo here
│   ├── logo_white.png    ← White version for dark backgrounds
│   └── logo_transparent.png
└── icons/
    └── app_icon.png      ← App icon (1024x1024px)
```

### 4. Reload Assets
After adding the files, run:
```bash
flutter pub get
```

### 5. Test Your Logo
- The splash screen will automatically use `logo_white.png` if available
- If the file doesn't exist, it will fallback to the default icon
- Your logo will appear with smooth animations on the splash screen

## Logo Usage in Other Screens

You can use the `AppLogo` widget anywhere in your app:

```dart
import '../widgets/app_logo.dart';

// In splash screen (white version)
const SplashLogo()

// In app bar
const AppBarLogo(size: 40)

// Custom usage
AppLogo(
  size: 60,
  isWhiteVersion: false,
  showBackground: true,
)
```

## Troubleshooting

1. **Logo not showing?**
   - Check file names are exact: `logo_white.png`
   - Ensure files are in `assets/images/` folder
   - Run `flutter pub get` after adding files
   - Check file permissions

2. **Logo appears stretched?**
   - Use square aspect ratio (1:1)
   - Ensure your logo has proper padding within the image

3. **Logo too small/large?**
   - The widget automatically sizes the logo
   - For custom sizes, use the `AppLogo` widget with custom `size` parameter

## Example App Icon
For the app icon, place a 1024x1024px PNG file at `assets/icons/app_icon.png`
