# 🎓 Exam Chatbot - Setup Guide

## ترتيب التشغيل

### 1️⃣ Backend (Node.js)
```bash
cd backend
npm install
node server.js
```
✅ لو شغال هتشوف: `🚀 Server running on port 3000`

---

### 2️⃣ Flutter App
```bash
cd flutter_app
flutter pub get
flutter run
```

---

### 3️⃣ Admin Panel
افتح ملف `admin_panel/index.html` في المتصفح مباشرة

---

## ⚠️ مهم - عمل Admin

لازم تعمل حساب الأدمن يدوياً في Firestore:

1. افتح Firebase Console
2. روح Firestore Database
3. افتح collection `users`
4. ابحث عن حسابك
5. أضف field: `isAdmin` = `true`

---

## الملفات المهمة

| الملف | الوظيفة |
|-------|---------|
| `backend/.env` | كل المفاتيح السرية |
| `backend/config/serviceAccountKey.json` | Firebase Admin |
| `flutter_app/lib/constants.dart` | URL السيرفر |

---

## لو في خطأ

ابعت نص الخطأ كاملاً وهيتصلح فوراً 🚀
