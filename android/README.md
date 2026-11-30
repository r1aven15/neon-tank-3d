# Android-обёртка (WebView)

Исходники нативной обёртки для сборки APK без Gradle.

```bash
cd android
export ANDROID_HOME=/opt/android-sdk
./build_apk.sh
```

**Важно:** `neontank.keystore` (ключ подписи) сюда не входит — он только локально.
Если ключа нет, `build_apk.sh` создаст новый → APK получит другую подпись, и установить
поверх старой версии не получится (нужно удалить приложение).
