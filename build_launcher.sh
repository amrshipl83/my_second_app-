#!/bin/bash
# ===============================
# Flutter APK Builder Launcher
# ===============================

# 📂 انتقل لمجلد المشروع
PROJECT_DIR="$HOME/my_second_app"
cd "$PROJECT_DIR" || { echo "❌ المجلد غير موجود: $PROJECT_DIR"; exit 1; }

# 📝 ملف تسجيل المخرجات
LOG_FILE="$PROJECT_DIR/build_log.txt"
echo "🚀 بدء بناء APK على الفولتير..."
echo "Log: $LOG_FILE"
echo "========== Build started at $(date) ==========" >> "$LOG_FILE"

# 🔧 شغّل البناء في الخلفية مع تسجيل الأخطاء
nohup flutter build apk --release >> "$LOG_FILE" 2>&1 &

# 💡 رقم العملية (PID)
PID=$!
echo "🛠️ عملية البناء تعمل في الخلفية. PID=$PID"

# ⏱️ تابع التقدم (اختياري)
echo "📄 استخدم الأمر التالي لمتابعة log مباشرة:"
echo "tail -f $LOG_FILE"

# ⚡ وظيفة تفحص اكتمال البناء كل 30 ثانية
(
while true; do
    sleep 30
    if grep -q "Built build/app/outputs/flutter-apk/app-release.apk" "$LOG_FILE"; then
        echo "✅ البناء اكتمل! APK جاهز في:"
        echo "$PROJECT_DIR/build/app/outputs/flutter-apk/app-release.apk"
        exit 0
    fi
    if grep -q "FAIL" "$LOG_FILE"; then
        echo "❌ حدث خطأ أثناء البناء. تحقق من $LOG_FILE"
        exit 1
    fi
done
) &
