# ⚡ Neovim IDE Setup (PyCharm Replacement for Python & Django)

پیکربندی کامل و پرتابل **Neovim** مبتنی بر **LazyVim** با تم **Monokai Pro**، مخصوص توسعه پروژه‌های بزرگ Python/Django و کار در محیط‌های لینوکسی و سرورهای ریموت **بدون نیاز به دسترسی `sudo`**.

---

## ✨ قابلیت‌های کلیدی
* **نصب کاملاً ایزوله (Rootless):** نصب باینری رسمی Neovim به همراه `ripgrep` و `fd` در مسیر `~/.local/bin`.
* **هوش کد Python و Django:** استفاده از **Pyright** برای ناوبری معنایی (`gd`, `gr`) و **Ruff** برای Linting و Formatting فوق‌سریع.
* **سلسله‌مراتب فراخوانی (Call Hierarchy):** بررسی توابع فراخوانی‌کننده (`<leader>ci`) و توابع فراخوانی‌شده (`<leader>co`) در معماری سرویس‌لایه.
* **ناوبری دوطرفه (مشابه PyCharm):** پشتیبانی از `Ctrl + Left Click` و بازگشت/پیشروی در تاریخچه با `Ctrl+o` و `Ctrl+i`.
* **مرور حرفه‌ای تغییرات Git:** مقایسه تمام‌صفحه Side-by-Side و تاریخچه کامیت‌ها با **Diffview.nvim** (`<leader>gd` و `<leader>gh`).
* **دیباگر یکپارچه Django:** پروفایل آماده اجرای `manage.py runserver --noreload` با **nvim-dap** و **debugpy**.

---

## 🚀 نصب و راه‌اندازی

```bash
chmod +x setup.sh
./setup.sh
```

> **نکته برای اولین اجرا:** پس از اجرای دستور `nvim`، پلاگین `Mason` به صورت خودکار ابزارهای `pyright`، `ruff` و `debugpy` را در مسیر `~/.local/share/nvim/mason` نصب می‌کند. (برای نصب ابزارهای پایتونی توسط Mason، وجود `python3` و `python3-venv` روی سیستم لازم است).

---

## ⌨️ راهنمای سریع کلیدهای ترکیبی (`<Space>` = Leader)

| عملیات | کلید ترکیبی | معادل در PyCharm |
| :--- | :--- | :--- |
| رفتن به تعریف تابع/کلاس | `gd` یا `Ctrl + Click` | `Ctrl + B` / `Ctrl + Click` |
| پیدا کردن استفاده‌ها (References) | `gr` | `Alt + F7` |
| فراخوانی‌های ورودی / خروجی | `<leader>ci` / `<leader>co` | `Ctrl + Alt + H` (Call Hierarchy) |
| بازگشت / پیشروی در ناوبری | `Ctrl + o` / `Ctrl + i` | `Ctrl + Alt + Left/Right` |
| جستجوی فایل / متن در پروژه | `<leader><space>` / `<leader>/` | `Shift + Shift` / `Ctrl + Shift + F` |
| جستجوی کلاس و متد در فایل / پروژه | `<leader>ss` / `<leader>sS` | `Ctrl + F12` / `Ctrl + Alt + Shift + N` |
| باز و بسته کردن درخت فایل‌ها | `<leader>e` | `Alt + 1` (Project View) |
| انتخاب محیط مجازی (Virtualenv) | `<leader>cv` | Python Interpreter Selector |
| باز کردن مقایسه Git Side-by-Side | `<leader>gd` | `Ctrl + D` (Git Diff) |
| تاریخچه تغییرات فایل جاری | `<leader>gh` | Git File History |
| گذاشتن Breakpoint / اجرای دیباگ | `F9` / `<leader>dc` | `Ctrl + F8` / `Shift + F9` |
| باز کردن ترمینال یکپارچه | `Ctrl + /` | `Alt + F12` (Terminal) |

---

## 🔄 به‌روزرسانی و حذف (Uninstall)

* **به‌روزرسانی پلاگین‌ها:** داخل Neovim دستور `:Lazy sync` را اجرا کنید.
* **به‌روزرسانی LSPها (Pyright/Ruff):** دستور `:Mason` را باز کرده و با زدن کلید `U` همه ابزارها را آپدیت کنید.
* **حذف کامل:**
  ```bash
  rm -rf ~/.local/nvim ~/.local/bin/nvim ~/.config/nvim ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim
  ```

---

## 🛠️ عیب‌یابی (Troubleshooting)

1. **آیکون‌ها به صورت مربع نمایش داده می‌شوند:** فونت **JetBrainsMono Nerd Font** را روی سیستم کلاینت (لپ‌تاپ خودتان) نصب کرده و در تنظیمات ترمینال انتخاب کنید.
2. **Pyright کتابخانه‌های Virtualenv را نمی‌شناسد:** در پروژه خود دستور `<leader>cv` را بزنید و مسیر `.venv` را انتخاب کنید، یا مطمئن شوید `nvim` را از داخل ترمینالی اجرا کرده‌اید که محیط مجازی در آن فعال است.
3. **خطای Mason هنگام نصب `debugpy` در سرور:** مطمئن شوید پکیج `python3-venv` روی اوبونتو نصب است (`sudo apt install -y python3-venv` در صورت داشتن دسترسی، یا استفاده از `uv` / `virtualenv` محلی).
