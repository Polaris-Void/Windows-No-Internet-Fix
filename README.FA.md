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
[![مجوز آپاچی 2](https://img.shields.io/badge/license-Apache--2.0-blue)](#license-fa)

</div>

---

**دانلود (V6):** [صفحهٔ ریلیز](https://github.com/Polaris-Void/Windows-No-Internet-Fix/releases/tag/V6) · [Disable.Internet.Probing.reg](https://github.com/Polaris-Void/Windows-No-Internet-Fix/releases/download/V6/Disable.Internet.Probing.reg) · [Enable.Internet.Probing.reg](https://github.com/Polaris-Void/Windows-No-Internet-Fix/releases/download/V6/Enable.Internet.Probing.reg) · [Restart.Network.Service.bat](https://github.com/Polaris-Void/Windows-No-Internet-Fix/releases/download/V6/Restart.Network.Service.bat) · [Windows-No-Internet-Fix.zip](https://github.com/Polaris-Void/Windows-No-Internet-Fix/releases/download/V6/Windows-No-Internet-Fix.zip)

<a name="features-fa"></a>
## ویژگی‌ها

- **Disable Internet Probing.reg** — مقدار `EnableActiveProbing = 0` در `HKLM\SYSTEM\CurrentControlSet\Services\NlaSvc\Parameters\Internet`
- **Enable Internet Probing.reg** — برگرداندن به `1` — از نظر عملکرد همان پیش‌فرض ویندوز است، هرچند ویندوز خام اصلاً چنین مقداری ندارد
- **Restart Network Service.bat** — خودش UAC می‌گیرد (اگر از قبل مدیر باشید پرامپتی نیست؛ فرایند اول منتظر نسخهٔ ارتقایافته می‌ماند و با همان کد تمام می‌شود)، تأیید می‌خواهد، سرویس‌های وابستهٔ در حال اجرا یا متوقف‌موقت (Paused) را ثبت می‌کند (شامل وابسته‌های غیرمستقیم؛ وابستهٔ Paused به حالت در حال اجرا برگردانده می‌شود، چون توقف `NlaSvc` در هر حال متوقفش می‌کند)، `NlaSvc` را با وابسته‌هایش (`/y`) متوقف می‌کند، قبل از شروع دوباره راستی‌آزمایی می‌کند که واقعاً متوقف شده، و همان وابسته‌های ثبت‌شده را دوباره راه می‌اندازد؛ اگر `NlaSvc` از قبل متوقف باشد فقط شروع می‌شود و پیام پایانی همین را می‌گوید، و اگر شروعش شکست بخورد، راه‌اندازی وابسته‌های ثبت‌شده باز هم تلاش می‌شود و شکست‌خورده‌ها نام برده می‌شوند. هر مرحله بررسی می‌شود و شکست‌ها به‌جای پنهان‌شدن گزارش می‌شوند (لغو UAC یا تأیید یعنی هیچ چیز تغییر نمی‌کند)
- کد خروج: `0` ری‌استارت و راستی‌آزمایی شد، `1` خطا (شامل لغو/شکست UAC)، `2` لغو در تأیید؛ فرایند اول با کد نسخهٔ ارتقایافته تمام می‌شود. آزمون مدیر بودن به سرویس Server وابسته نیست
- بدون ری‌استارت سیستم؛ آیکن سینی معمولاً کمی بعد از ری‌استارت تازه می‌شود، هرچند تضمینی نیست

<a name="requirements-fa"></a>
## نیازمندی‌ها

ویندوز 10/11. فایل‌های `.reg` در HKLM می‌نویسند، پس ویرایشگر رجیستری ممکن است تأیید مدیر بخواهد یا برای کاربر استاندارد خطای دسترسی بدهد — در آن صورت ویرایشگر رجیستری را به‌عنوان مدیر اجرا و فایل را از آنجا وارد کنید؛ فایل `.bat` خودش UAC درخواست می‌کند.

## استفاده

1. پوشهٔ `Windows-No-Internet-Fix` را باز کنید.
2. روی **`Disable Internet Probing.reg`** دابل‌کلیک و پیام‌های ویرایشگر رجیستری را تأیید کنید. (برای برگشت به پیش‌فرض ویندوز فایل **Enable** را بزنید.)
3. روی **`Restart Network Service.bat`** دابل‌کلیک و UAC را تأیید کنید — `NlaSvc` ری‌استارت و آیکن شبکه دوباره ارزیابی می‌شود.
4. آیکن سینی را بررسی کنید؛ اگر اتصال واقعاً سالم بود، گلوب معمولاً می‌رود. اگر نرفت، خاموش‌کردن کاوش به‌تنهایی همهٔ حالت‌های آیکن را درست نمی‌کند (و قطعی واقعی را هرگز درست نمی‌کند).

## چه چیزی تغییر می‌کند؟

<table dir="rtl" width="100%">
<thead><tr><th align="right">تغییر</th><th align="right">کجا</th><th align="right">بازگردانی</th></tr></thead>
<tbody>
<tr><td align="right">مقدار `EnableActiveProbing` صفر یا یک می‌شود</td><td align="right">HKLM در `...\NlaSvc\Parameters\Internet`</td><td align="right">اجرای فایل `.reg` مخالف</td></tr>
<tr><td align="right">توقف `NlaSvc` (با سرویس‌های وابسته) و شروع دوباره؛ راه‌اندازی دوبارهٔ وابسته‌هایی که قبلاً در حال اجرا یا Paused بودند</td><td align="right">سرویس‌های ویندوز</td><td align="right">بازگردانی لازم ندارد — `NlaSvc` و وابسته‌هایی که در حال اجرا بودند به حالت در حال اجرا برمی‌گردند؛ هر کدام که دوباره راه نیفتد در خروجی اسکریپت نام برده می‌شود</td></tr>
</tbody></table>


<a name="safety-fa"></a>
## ایمنی

- ⚠️ خاموش کردن کاوش قطعی واقعی را درست نمی‌کند — تست‌کردن ویندوز را متوقف می‌کند، پس آیکن ممکن است وقتی واقعاً قطع‌اید هم «متصل» بگوید. بعضی برنامه‌ها (آفیس، استور، کلاینت‌های VPN) از وضعیت NCSI استفاده می‌کنند و در هر دو حالت ممکن است عجیب رفتار کنند.
- ⚠️ ری‌استارت `NlaSvc` با `/y` سرویس‌های وابسته را هم لحظه‌ای متوقف می‌کند؛ یک مکث کوتاه شبکه طبیعی است و وسط انتقال حساس انجامش ندهید. اسکریپت اول وابسته‌های در حال اجرا یا Paused را ثبت و بعد دوباره راهشان می‌اندازد؛ اگر یکی دوباره راه نیفتد، با نام گزارش می‌شود تا از `services.msc` راهش بیندازید.
- این‌ها فایل‌های متنی سادهٔ `.reg` هستند — اگر می‌خواهید دقیقاً همان یک مقدار را ببینید اول در Notepad بازشان کنید.

## سوالات متداول

**واقعاً کدام فایل را لازم دارم؟**
اگر گلوب دروغ می‌گوید ولی مرور کار می‌کند: Disable + Restart. برای برگشت به رفتار استاندارد ویندوز: Enable + Restart.

**ری‌استارت سیستم لازم است؟**
نه — ری‌استارت `NlaSvc` دقیقاً کار همان فایل بچ است.

**ویندوز آپدیت این را برمی‌گرداند؟**
آپدیت‌های قابلیتی ممکن است مقدار را بازنشانی یا حذف کنند (برگشت به پیش‌فرض خام)؛ اگر گلوب برگشت فایل Disable را دوباره بزنید.

<a name="license-fa"></a>
## مجوز

تحت [مجوز آپاچی 2.0](LICENSE) منتشر شده است. برای سیاست امنیتی و سلب مسئولیت [SECURITY.md](SECURITY.md) را ببینید.
