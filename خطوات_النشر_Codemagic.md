# خطوات إكمال النشر عبر Codemagic

## ما تم
- ✅ الإصدار في `pubspec.yaml`: **1.0.0+2**
- ✅ الدفع إلى GitHub: **https://github.com/ispada88-op/flutter-subscription-app**
- ✅ إضافة **codemagic.yaml** (بناء Android AAB و iOS بدون توقيع)

---

## الخطوات المتبقية

### 1. ربط المستودع في Codemagic
1. ادخل إلى **https://codemagic.io** وسجّل الدخول (مثلاً عبر GitHub).
2. **Add application** → اختر **GitHub** → المستودع **ispada88-op/flutter-subscription-app** → Finish.

### 2. بناء Android (AAB)
- من لوحة التطبيق اختر الـ workflow **Android Subscription App**.
- **Start new build**.
- بعد النجاح: حمّل ملف **.aab** من **Artifacts** لرفعه إلى Google Play Console.

### 3. بناء iOS
- الـ workflow **iOS Subscription App** ينتج **Runner.app** (بدون توقيع).
- للحصول على **IPA** للتسليم على App Store: أضف في Codemagic تكامل **App Store Connect** وشهادة التوقيع، ثم غيّر السكربت إلى `flutter build ipa` (راجع مشروع رقية التعطيل أو دليل Codemagic).

### 4. التوقيع (اختياري لاحقاً)
- **Android:** لإصدار Google Play أضف keystore في Codemagic (Code signing identities → Android).
- **iOS:** لإصدار TestFlight/App Store أضف تكامل App Store Connect ومفتاح API (.p8) ثم عدّل الـ workflow لاستخدام `flutter build ipa` مع التوقيع.

---
**معرّفات التطبيق:**  
- Android: `com.khaled.app.flutter_subscription_app`  
- iOS: `com.khaled.app.flutterSubscriptionApp`
