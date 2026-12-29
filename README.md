# VidWave

## 1) GitHub
ارفع محتويات هذا المجلد إلى المستودع. تأكد من وجود .github/workflows/build.yml (أنشئه يدوياً إن لم يُرفع).

## 2) Railway
- New Project ← Deploy from GitHub repo
- Settings ← Root Directory: server
- Variables: API_KEY = كلمة سر طويلة (حروف وأرقام إنجليزية)
- Settings ← Networking ← Generate Domain

## 3) التطبيق
نزّل APK من تبويب Actions، واكتب في خانة السيرفر:
https://YOUR-DOMAIN.up.railway.app/API_KEY

## ملاحظات
- لا تنشر المفتاح API_KEY.
- حمّل فقط ما تملكه أو لديك إذن بتحميله.
- إذا توقف موقع: pip install -U "yt-dlp[default]"
