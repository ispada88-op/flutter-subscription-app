# خطوات إكمال النشر عبر Codemagic و TestFlight

## ما تم
- ✅ الإصدار: **1.0.0+2** في `pubspec.yaml`
- ✅ المستودع: **https://github.com/ispada88-op/flutter-subscription-app**
- ✅ **codemagic.yaml**: بناء Android AAB + بناء iOS **IPA** ورفع تلقائي إلى **TestFlight**

---

## إعداد TestFlight (مرة واحدة)

### 1. App Store Connect
1. **https://appstoreconnect.apple.com** → **My Apps** → **+** → **New App**
2. **Platform:** iOS | **Name:** Flutter Subscription App (أو الاسم الذي تريده)
3. **Bundle ID:** اختر أو أنشئ **com.khaled.app.flutterSubscriptionApp** من [Apple Developer → Identifiers](https://developer.apple.com/account/resources/identifiers).
4. **SKU:** مثلاً `flutter-subscription-001` → **Create**

### 2. مفتاح API لـ Codemagic
1. في App Store Connect: **Users and Access** → **Integrations** → **App Store Connect API**
2. انسخ **Issuer ID** ثم **+** → إنشاء مفتاح جديد → **Name:** Codemagic | **Access:** App Manager → **Generate**
3. انسخ **Key ID** واحمّل ملف **.p8** (مرة واحدة فقط — احفظه)

### 3. في Codemagic
1. **Team/Account** → **Integrations** → **App Store Connect** → **Connect**
2. **Integration name:** **codemagic** (بالضبط)
3. أدخل **Issuer ID** و **Key ID** وارفع ملف **.p8** → **Save**
4. **Environment variables** → أنشئ مجموعة **appstore_signing** وأضف متغيراً سرياً:
   - **Name:** `CERTIFICATE_PRIVATE_KEY`
   - **Value:** محتوى مفتاح RSA الخاص (من `-----BEGIN RSA PRIVATE KEY-----` إلى `-----END RSA PRIVATE KEY-----`)
   - لإنشاء المفتاح (مرة واحدة):  
     `ssh-keygen -t rsa -b 2048 -m PEM -f ios_dist_key -q -N ""`  
     ثم انسخ محتوى الملف `ios_dist_key`

### 4. ربط المستودع وبناء iOS
1. **Applications** → **Add application** → **GitHub** → **ispada88-op/flutter-subscription-app**
2. اختر الـ workflow **iOS Subscription App (TestFlight)** → **Start new build**
3. بعد النجاح يُرفع الـ IPA تلقائياً إلى **TestFlight**؛ انتظر بضع دقائق ثم تحقق من **TestFlight** في App Store Connect.

---

## بناء Android (AAB)
- الـ workflow **Android Subscription App** ينتج **.aab** في **Artifacts** لرفعه إلى Google Play Console.

---
**معرّفات التطبيق:**  
- Android: `com.khaled.app.flutter_subscription_app`  
- iOS: `com.khaled.app.flutterSubscriptionApp`
