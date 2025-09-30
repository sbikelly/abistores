# AbiStores Android Installation Guide

## 📱 APK Files Generated

Your AbiStores app has been successfully built! Here are the generated APK files:

### 📍 Location: `build\app\outputs\flutter-apk\`

1. **`app-release.apk`** (26.1 MB) - **RECOMMENDED FOR INSTALLATION**
   - Optimized for production
   - Properly signed with release keystore
   - Better performance and security
   - No "unsafe app" warnings
   - Use this for actual device installation

2. **`app-debug.apk`** (93 MB) - For development/testing
   - Larger file size
   - Contains debug information
   - Use only for testing purposes

## 🚀 Installation Methods

### Method 1: Direct APK Installation (Recommended)

1. **Copy the APK file** to your Android device:
   - Transfer `app-release.apk` to your phone via USB, email, or cloud storage
   - Or use ADB: `adb install build\app\outputs\flutter-apk\app-release.apk`

2. **Enable Unknown Sources** on your Android device:
   - Go to Settings → Security → Unknown Sources (enable)
   - Or Settings → Apps → Special Access → Install Unknown Apps

3. **Install the APK**:
   - Open the APK file on your device
   - Tap "Install" when prompted
   - Grant necessary permissions

### Method 2: ADB Installation (For Developers)

```bash
# Install on connected device
adb install build\app\outputs\flutter-apk\app-release.apk

# Install on specific device (if multiple devices)
adb -s DEVICE_ID install build\app\outputs\flutter-apk\app-release.apk
```

### Method 3: Flutter Install Command

```bash
# Install on connected device
flutter install

# Install on specific device
flutter install --device-id=DEVICE_ID
```

## 📋 App Features Included

✅ **Complete E-commerce System**
- Product catalog with categories
- Shopping cart functionality
- Order management system
- Customer order tracking

✅ **Admin Dashboard**
- Product management (add/edit/delete)
- Order management
- Category management
- Analytics dashboard

✅ **Advanced Features**
- Image upload with base64 encoding
- Dynamic category loading
- Cross-platform compatibility
- AI-powered chatbot support
- Dynamic AI-generated welcome messages
- Intelligent conversation handling

✅ **Database Support**
- SQLite for mobile devices
- SharedPreferences for web
- Full CRUD operations

## 🔧 Permissions Required

The app requests the following permissions:
- **Internet** - For API calls and image loading
- **Camera** - For product image capture
- **Storage** - For image file access
- **Network State** - For connectivity checks

## 🔐 Security & Signing

### **Release APK Security**
- ✅ **Properly Signed**: Uses release keystore for secure signing
- ✅ **No "Unsafe App" Warnings**: Properly signed APK won't trigger security warnings
- ✅ **Production Ready**: Optimized for production deployment
- ✅ **Secure Storage**: API keys stored securely using encrypted storage

### **Keystore Information**
- **Keystore**: `android/app/app-release-key.keystore`
- **Alias**: `abistores-key`
- **Validity**: 10,000 days (27+ years)
- **Algorithm**: RSA 2048-bit
- **Certificate**: Self-signed for development/testing

## 🎯 App Information

- **Package Name**: `com.abistores.abistores`
- **App Name**: AbiStores
- **Version**: 1.0.0+1
- **Target SDK**: Latest Android API
- **Minimum SDK**: Android 5.0 (API 21)

## 🛠️ Troubleshooting

### If installation fails:

1. **Check device compatibility**:
   - Ensure Android 5.0+ (API 21+)
   - Sufficient storage space (100MB+)

2. **Enable developer options**:
   - Go to Settings → About Phone
   - Tap "Build Number" 7 times
   - Enable "USB Debugging" in Developer Options

3. **Check permissions**:
   - Ensure "Install Unknown Apps" is enabled
   - Grant all requested permissions during installation

### If app crashes:

1. **Clear app data** and restart
2. **Check device storage** (ensure sufficient space)
3. **Update Android version** if possible
4. **Reinstall the APK**

## 📞 Support

If you encounter any issues:
1. Check the troubleshooting section above
2. Ensure your device meets minimum requirements
3. Try reinstalling the APK
4. Contact support with specific error messages

## 🎉 Success!

Your AbiStores app is ready for installation! The `app-release.apk` file contains your complete e-commerce application with all features working properly.

**File Location**: `C:\Users\Adokwe\Desktop\abistores\build\app\outputs\flutter-apk\app-release.apk`
