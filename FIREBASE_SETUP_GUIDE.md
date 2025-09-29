# Firebase Console Setup Guide for CradleCare App

## 1. Authentication Setup

### Enable Email/Password Authentication:
1. Go to Firebase Console → Your Project → **Authentication**
2. Click **Sign-in method** tab
3. Click **Email/Password** → **Enable** → **Save**

### Configure Email Templates:
1. Go to **Authentication** → **Templates**
2. Click **Email address verification**
3. Customize the email template:
   - **From name**: CradleCare
   - **Subject**: Verify your CradleCare account
   - **Body**: Customize with your app branding

## 2. Firestore Database Setup

### Create Database:
1. Go to **Firestore Database**
2. Click **Create database**
3. Choose **Start in test mode** (for development)
4. Select your preferred location

### Apply Security Rules:
1. Go to **Firestore Database** → **Rules**
2. Copy the content from `firestore_rules.txt` and paste it
3. Click **Publish**

### Create Initial Collections:
The app will automatically create these collections when first used:
- `users` - User profiles and settings
- `families` - Family groups and baby information
- `families/{familyId}/medical_records` - Medical records per family
- `families/{familyId}/feeding_logs` - Feeding tracking
- `families/{familyId}/sleep_logs` - Sleep tracking
- `families/{familyId}/photos` - Family photos

## 3. Firebase Storage Setup

### Enable Storage:
1. Go to **Storage**
2. Click **Get started**
3. Choose **Start in test mode**
4. Select the same location as your Firestore

### Apply Storage Rules:
1. Go to **Storage** → **Rules**
2. Copy the content from `storage_rules.txt` and paste it
3. Click **Publish**

## 4. App Check Setup (Recommended for Production)

### Enable App Check:
1. Go to **App Check**
2. Click **Get started**
3. Register your Android app
4. For development: Create debug tokens
5. For production: Configure Play Integrity API

### Debug Token Setup (Development):
1. In App Check, click **Apps** → Your app
2. Click **Debug tokens**
3. Add a debug token for development
4. Use this token in your app during development

## 5. Cloud Functions (Optional - for advanced features)

If you plan to use server-side logic:
1. Go to **Functions**
2. Click **Get started**
3. Follow the setup instructions

## 6. Performance Monitoring (Optional)

1. Go to **Performance**
2. Click **Get started**
3. Follow integration steps

## 7. Crashlytics (Optional but Recommended)

1. Go to **Crashlytics**
2. Click **Get started**
3. Follow integration steps

## 8. Project Settings

### General Settings:
1. Go to **Project Settings** (gear icon)
2. **General** tab:
   - Set **Project name**: CradleCare
   - Set **Public-facing name**: CradleCare
   - Add **Support email**

### Usage and Billing:
1. **Usage and billing** tab
2. Set up billing if you expect high usage
3. Set budget alerts

## 9. Security Checklist

### Before Going to Production:
- [ ] Change Firestore rules from test mode to production rules
- [ ] Change Storage rules from test mode to production rules
- [ ] Enable App Check with proper attestation
- [ ] Set up proper email templates
- [ ] Configure proper backup and recovery
- [ ] Set up monitoring and alerts

## 10. Environment Configuration

### Development Environment:
- Use debug tokens for App Check
- Use test mode for Firestore and Storage
- Enable debug logging

### Production Environment:
- Use proper App Check attestation
- Use production security rules
- Disable debug logging
- Enable monitoring and crashlytics

## Common Issues and Solutions

### Issue: "Permission denied" errors
**Solution**: Check your Firestore security rules and ensure users are properly authenticated

### Issue: Email verification not working
**Solution**: Check Authentication → Templates and ensure email verification is enabled

### Issue: Storage upload fails
**Solution**: Check Storage security rules and ensure proper permissions

### Issue: App Check failures
**Solution**: Ensure debug tokens are properly configured for development

## Testing Your Setup

Run the Firebase test file to verify everything is working:
```bash
flutter run test_firebase_setup.dart
```

This will test:
- Firebase initialization
- Authentication setup
- Firestore connectivity
- Storage access
- Basic CRUD operations

## Support

If you encounter issues:
1. Check Firebase Console logs
2. Review security rules
3. Verify authentication status
4. Check network connectivity
5. Review app permissions