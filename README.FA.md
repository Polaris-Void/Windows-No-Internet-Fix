<div dir="rtl" align="center">

<div dir="ltr" align="center">

[English](README.md) | فارسی

</div>

# Windows-No-Internet-Fix — رفع «اینترنت نیست» دروغین

**گلوب «اینترنت نیست» دروغگو را درست کنید — کنترل کاوش NCSI و ری‌استارت سرویسش.**

ویندوز «متصل، بدون اینترنت» را با کاوش فعال یک نقطهٔ مایکروسافت (NCSI) تشخیص می‌دهد. وقتی آن کاوش مسدود شود، آیکن گلوب دروغ می‌گوید در حالی که همه‌چیز واقعاً کار می‌کند. این کیت کلیدش را می‌دهد: دو فایل `.reg` برای خاموش/روشن کردن کاوش فعال و یک فایل بچ که خودش دسترسی مدیر می‌گیرد و سرویس Network Location Awareness ‏(`NlaSvc`) را ری‌استارت می‌کند تا تغییر فوری اعمال شود.

[![آفلاین صددرصد](https://img.shields.io/badge/offline-100%25-0b7d72)](#safety-fa)
[![بدون وابستگی](https://img.shields.io/badge/dependencies-0-2ea44f)](#requirements-fa)
[![بدون داده‌برداری](https://img.shields.io/badge/telemetry-none-0b7d72)](#safety-fa)
[![فارسی و انگلیسی](https://img.shields.io/badge/i18n-fa%20%C2%B7%20en-d4a72c)](#features-fa)
[![مجوز آپاچی ۲](https://img.shields.io/badge/license-Apache--2.0-blue)](#license-fa)

</div>

---

<a name="features-fa"></a>
## ویژگی‌ها

- **Disable Internet Probing.reg** — مقدار `EnableActiveProbing = 0` در `HKLM\SYSTEM\CurrentControlSet\Services\NlaSvc\Parameters\Internet`
- **Enable Internet Probing.reg** — برگرداندن به `1`، پیش‌فرض ویندوز
- **Restart Network Service.bat** — خودش UAC می‌گیرد، `NlaSvc` را با وابسته‌هایش (`/y`) متوقف و دوباره شروع می‌کند
- بدون ری‌استارت سیستم؛ آیکن سینی ظرف چند ثانیه تازه می‌شود

<a name="requirements-fa"></a>
## نیازمندی‌ها

ویندوز ۱۰/۱۱. فایل‌های `.reg` در HKLM می‌نویسند، پس ویرایشگر رجیستری تأیید مدیر می‌خواهد؛ فایل `.bat` خودش UAC درخواست می‌کند.

## استفاده

1. پوشهٔ `Windows-No-Internet-Fix` را باز کنید.
2. روی **`Disable Internet Probing.reg`** دابل‌کلیک و پیام‌های ویرایشگر رجیستری را تأیید کنید. (برای برگشت به پیش‌فرض ویندوز فایل **Enable** را بزنید.)
3. روی **`Restart Network Service.bat`** دابل‌کلیک و UAC را تأیید کنید — `NlaSvc` ری‌استارت و آیکن شبکه دوباره ارزیابی می‌شود.
4. آیکن سینی را بررسی کنید؛ اگر اتصال واقعاً سالم بود، گلوب باید برود.

## چه چیزی تغییر می‌کند؟

<table dir="rtl" width="100%">
<thead><tr><th align="right">تغییر</th><th align="right">کجا</th><th align="right">بازگردانی</th></tr></thead>
<tbody>
<tr><td align="right">مقدار `EnableActiveProbing` صفر یا یک می‌شود</td><td align="right">HKLM در `...\NlaSvc\Parameters\Internet`</td><td align="right">اجرای فایل `.reg` مخالف</td></tr>
<tr><td align="right">توقف `NlaSvc` (با سرویس‌های وابسته) و شروع دوباره</td><td align="right">سرویس‌های ویندوز</td><td align="right">بازگردانی لازم ندارد — به حالت در حال اجرا برمی‌گردد</td></tr>
</tbody></table>


<a name="safety-fa"></a>
## ایمنی

- ⚠️ خاموش کردن کاوش قطعی واقعی را درست نمی‌کند — تست‌کردن ویندوز را متوقف می‌کند، پس آیکن ممکن است وقتی واقعاً قطع‌اید هم «متصل» بگوید. بعضی برنامه‌ها (آفیس، استور، کلاینت‌های VPN) از وضعیت NCSI استفاده می‌کنند و در هر دو حالت ممکن است عجیب رفتار کنند.
- ⚠️ ری‌استارت `NlaSvc` با `/y` سرویس‌های وابسته را هم لحظه‌ای متوقف می‌کند؛ یک مکث کوتاه شبکه طبیعی است و وسط انتقال حساس انجامش ندهید.
- این‌ها فایل‌های متنی سادهٔ `.reg` هستند — اگر می‌خواهید دقیقاً همان یک مقدار را ببینید اول در Notepad بازشان کنید.

## سوالات متداول

**واقعاً کدام فایل را لازم دارم؟**
اگر گلوب دروغ می‌گوید ولی مرور کار می‌کند: Disable + Restart. برای برگشت به رفتار استاندارد ویندوز: Enable + Restart.

**ری‌استارت سیستم لازم است؟**
نه — ری‌استارت `NlaSvc` دقیقاً کار همان فایل بچ است.

**ویندوز آپدیت این را برمی‌گرداند؟**
آپدیت‌های قابلیتی ممکن است مقدار را به پیش‌فرض `1` برگردانند؛ اگر گلوب برگشت فایل Disable را دوباره بزنید.

<a name="license-fa"></a>
## مجوز

تحت [مجوز آپاچی ۲٫۰](LICENSE) منتشر شده است. برای سیاست امنیتی و سلب مسئولیت [SECURITY.md](SECURITY.md) را ببینید.
