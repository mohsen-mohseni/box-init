# 🖥️ Ubuntu Desktop & Dual-Monitor Setup

ابزارهای کاربردی برای محیط گرافیکی GNOME و مدیریت پنجره‌ها در حالت دو مانیتوره بدون نیاز به `sudo`.

## ✨ خروجی و ویژگی‌های محیط
* **مدیریت هوشمند `Alt + Tab`:** نصب و فعال‌سازی خودکار افزونه **Advanced Alt-Tab Window Switcher (AATWS)** از API رسمی GNOME در مسیر کاربر (`~/.local/share/gnome-shell/extensions`) برای جداسازی پنجره‌های هر مانیتور هنگام سوییچ کردن.
* **انیمیشن‌های اختیاری ترمینال:** در صورت نصب بسته‌های `pipes-sh` و `cava` (ذکر شده در پیش‌نیازهای ریشه)، دستورات `/usr/games/pipes` (یا `pipe`) و `cava` قابل اجرا خواهند بود.

## ⚙️ نحوه نصب
```bash
./setup.sh
```
