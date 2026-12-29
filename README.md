# VidWave

## 1) السيرفر (على الكمبيوتر)
المطلوب: Python 3.10+ و ffmpeg، ولروابط يوتيوب ثبّت أيضاً Deno.

    cd server
    pip install -r requirements.txt
    uvicorn server:app --host 0.0.0.0 --port 8000

## 2) التطبيق (Flutter 3.27 أو أحدث)
داخل مجلد vidwave:

    flutter create --platforms=android --org com.example --project-name vidwave .
    flutter pub get
    flutter run

ملف APK:  flutter build apk --release

## 3) الربط
الهاتف والكمبيوتر على نفس الواي فاي. اعرف IP الكمبيوتر (ipconfig أو ifconfig)
واكتبه أسفل التطبيق، مثل: http://192.168.1.5:8000

## ملاحظات
- لا تفتح السيرفر على الإنترنت العام، فليس فيه حماية.
- حمّل فقط ما تملكه أو لديك إذن بتحميله.
- إذا توقف موقع: pip install -U "yt-dlp[default]"
