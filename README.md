# Muslim Prayer Times (Flutter - Sunni & Shia)

Complete **Flutter + Android Kotlin** app ready for **GitHub Actions APK builds**.

## Key Features
- **Sunni & Shia (Jafari / Ithna Ashari)** prayer times (AlAdhan API with Method `0` Jafari, `7` Tehran, `1` Karachi, `2` ISNA, `3` MWL, `4` Makkah, `5` Egypt).
- **6 Exact Background Alarms** (Fajr, optional Sunrise, Dhuhr, Asr, Maghrib, Isha) using custom `custom_azan.mp3` audio, with boot rescheduling.
- **Per-Prayer Offset**: `-90 min` to `+90 min` in Settings.
- **All-in-One Permissions & Battery Optimization Hub** (Samsung, Xiaomi, Oppo, Vivo, Realme, OnePlus, Huawei, Tecno/Infinix).
- **23 Languages** with RTL support + **auto location-based default language** (PK→Urdu, IN→Hindi, BD→Bengali, IR→Persian, Arab→Arabic, TR→Turkish, ID→Indonesian, etc.).
- **Dedicated Wazu & Namaz Guides** with **Sunni & Shia (Jafari)** switch toggle.
- **10,000+ Hadith Collection** (Gading Hadith API + bundled fallback, Arabic mandatory + localized labels/search/bookmarks) + **Top Daily Hadith Banner** + **Daily Hadith Reminder Notification**.
- **Namaz Streak**: 5-part daily ring, live camera capture ONLY (camera permission requested only on Streak screen), image compression (~512px JPEG), lenient Gemini Vision AI verification (max 10s timeout, accepts janamaz/mosque inside or outside), SHA-256 anti-duplicate check, privacy note, and history calendar.
- **Strictly 2 Google AdMob Ads**:
  - Bottom non-intrusive Banner: `ca-app-pub-1252489152446938/5659766497`
  - Streak Revive Rewarded Ad: `ca-app-pub-1252489152446938/9650360277`
  - Automatically uses Google Test IDs in debug mode.

## How to Build Your APK on GitHub (Easy Steps)
1. Create a new repository on GitHub and upload all files from this folder.
2. **Replace your Custom Azan Audio**:
   - Rename your MP3 file to `custom_azan.mp3`.
   - Upload & replace it inside BOTH:
     - `assets/audio/custom_azan.mp3`
     - `android/app/src/main/res/raw/custom_azan.mp3`
3. **Add GitHub Secrets**:
   Go to **Repo Settings → Secrets and variables → Actions → New repository secret**:
   - `ADMOB_APP_ID` → Your AdMob App ID (format `ca-app-pub-1252489152446938~XXXXXXXXXX`)
   - `VISION_API_KEY` → Your Gemini Flash API Key (for AI prayer photo verification)
4. **Build APK**:
   - Open the **Actions** tab → select **Build Android APK & AAB** → click **Run workflow**.
   - After ~3-5 minutes, download `muslim-prayer-times-apk` from the workflow run artifacts!
