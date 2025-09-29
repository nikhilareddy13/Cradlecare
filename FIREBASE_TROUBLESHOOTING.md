# 🔧 Firebase Troubleshooting Guide

## Common Firebase Errors and Solutions

### 1. BILLING_NOT_ENABLED Error

**Error Message:**
```
FirebaseAuth: Invoking original failure callbacks after phone verification failure for +918904291356, error - An internal error has occurred. [ BILLING_NOT_ENABLED ]
```

**Solution:**
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project (`parentingapp-c29f4`)
3. Go to **Settings** → **Usage and billing**
4. Click **Details & settings** next to your current plan
5. Upgrade to **Blaze (Pay as you go)** plan
6. Add a payment method
7. Phone Authentication requires billing because it uses Google's SMS service

**Note:** The Blaze plan has a generous free tier, and you'll only pay for usage beyond the free limits.

### 2. App Check Provider Error

**Error Message:**
```
LocalRequestInterceptor: Error getting App Check token; using placeholder token instead. Error: com.google.firebase.FirebaseException: No AppCheckProvider installed.
```

**Solution:**
This has been fixed in the code by adding Firebase App Check initialization. The app now includes:
- Firebase App Check dependency in `pubspec.yaml`
- App Check initialization in `main.dart`
- Debug provider for development builds

### 3. SMS Verification Code Request Failed

**Error Message:**
```
[SmsRetrieverHelper] SMS verification code request failed: unknown status code: 17499 BILLING_NOT_ENABLED
```

**Solution:**
This is related to the billing issue above. Once billing is enabled, SMS verification will work.

## Step-by-Step Firebase Console Setup

### Enable Billing (Required for Phone Auth)

1. **Open Firebase Console**
   - Go to https://console.firebase.google.com/
   - Select your project: `parentingapp-c29f4`

2. **Navigate to Billing**
   - Click the gear icon (Settings) in the left sidebar
   - Select "Usage and billing"

3. **Upgrade Plan**
   - Click "Details & settings" next to your current plan
   - Select "Blaze (Pay as you go)"
   - Add your payment method
   - Confirm the upgrade

4. **Verify Phone Authentication**
   - Go to "Authentication" in the left sidebar
   - Click on "Sign-in method" tab
   - Ensure "Phone" is enabled
   - Add your test phone numbers if needed

### Configure App Check (Optional but Recommended)

1. **Enable App Check**
   - Go to "App Check" in the left sidebar
   - Click "Get started"

2. **Configure for Android**
   - Select your Android app
   - Choose "Play Integrity" for production
   - For development, the code uses debug provider

3. **Configure Services**
   - Enable App Check for:
     - Authentication
     - Firestore
     - Storage

## Testing Your Setup

### 1. Test Phone Authentication

```dart
// Test with a valid Indian phone number
await FirebaseAuth.instance.verifyPhoneNumber(
  phoneNumber: '+919876543210', // Replace with your number
  verificationCompleted: (credential) => print('Auto-verified'),
  verificationFailed: (e) => print('Failed: ${e.message}'),
  codeSent: (verificationId, resendToken) => print('Code sent'),
  codeAutoRetrievalTimeout: (verificationId) => print('Timeout'),
);
```

### 2. Check Firebase Status

Use the Firebase Status Widget in your app:
```dart
import 'lib/widgets/firebase_status_widget.dart';

// Add to your widget tree
FirebaseStatusWidget()
```

### 3. Monitor Firebase Console

- Check the "Authentication" → "Users" tab for successful sign-ins
- Monitor "Usage and billing" for API usage
- Check "App Check" for token verification status

## Development vs Production

### Development Setup
- Uses `AndroidProvider.debug` for App Check
- Test phone numbers can be added in Firebase Console
- Detailed error logging enabled

### Production Setup
- Switch to `AndroidProvider.playIntegrity` for App Check
- Remove test phone numbers
- Enable proper error handling
- Monitor usage and costs

## Cost Considerations

### Phone Authentication Pricing
- **Free tier**: 10,000 verifications per month
- **Paid tier**: $0.01 per verification after free tier
- SMS costs vary by country (India: ~$0.0065 per SMS)

### Firestore Pricing
- **Free tier**: 50,000 reads, 20,000 writes, 20,000 deletes per day
- **Paid tier**: $0.06 per 100,000 reads, $0.18 per 100,000 writes

## Monitoring and Alerts

### Set up Budget Alerts
1. Go to Google Cloud Console
2. Navigate to Billing
3. Set up budget alerts for your Firebase project
4. Configure notifications for 50%, 90%, and 100% of budget

### Monitor Usage
- Firebase Console → Usage and billing
- Check daily/monthly usage patterns
- Monitor authentication success rates

## Emergency Procedures

### If Billing Issues Occur
1. Check your payment method in Google Cloud Console
2. Verify billing account is active
3. Contact Firebase support if needed

### If Authentication Fails
1. Check Firebase Console for error logs
2. Verify phone number format (+91XXXXXXXXXX)
3. Check if test numbers are properly configured
4. Ensure App Check is not blocking requests

## Support Resources

- [Firebase Documentation](https://firebase.google.com/docs)
- [Firebase Support](https://firebase.google.com/support)
- [Stack Overflow - Firebase](https://stackoverflow.com/questions/tagged/firebase)
- [Firebase Community Slack](https://firebase.community/)

## Quick Fixes

### Clear Firebase Cache
```bash
flutter clean
flutter pub get
```

### Reset Firebase Configuration
```dart
// In your app
await FirebaseAuth.instance.signOut();
await Firebase.initializeApp();
```

### Test with Emulator (Development)
```dart
// Connect to Firebase Emulator
await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
```

Remember: The main issue is billing not being enabled. Once you enable billing in Firebase Console, phone authentication should work properly.