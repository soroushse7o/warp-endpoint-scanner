# اسکنر Endpoint وارپ و نصب‌کننده wire-g

ابزاری تعاملی برای پیدا کردن Endpoint سالم Cloudflare WARP، ساخت کانفیگ رایگان WireGuard، نصب `wire-g` و کلون کردن لایسنس وارپ.

رابط کاربری **دوزبانه** است. هنگام اجرا زبان انگلیسی یا فارسی را انتخاب کنید؛ همچنین می‌توانید با تنظیم `WARP_LANG=fa` یا `WARP_LANG=en` از پرسش زبان بگذرید. تمام گزینه‌های منو، پیام‌ها و خطا‌ها ترجمه شده‌اند. واژه‌های فنی مانند `wgcf`، `wire-g`، `V2rayNG` و `Endpoint` به همان شکل نگه داشته می‌شوند.

## امکانات

- اسکن Endpoint‌های IPv4 و IPv6 به‌صورت دسته‌های و توقف به‌محض پیدا شدن تعداد موردنیاز.
- ساخت کانفیگ رایگان وارپ با `wgcf` و اضافه شدن خودکار بهترین Endpoint به کانفیگ.
- خروجی آماده برای `V2rayNG`، `NekoBox` و کلاینت رسمی WireGuard.
- نصب‌کننده `wire-g` (برای گرفتن کانفیگ `wire-g` و برای راهنما `wire-g -h` را وارد کنید).
- کلونر لایسنس وارپ با لایسنس‌های داخلی تصادفی یا لایسنس دلخواه شما؛ خروجی در فایل `output.txt` ذخیره می‌شود.
- رابط کامل انگلیسی و فارسی. با `WARP_LANG=fa` تمام پیام‌ها فارسی می‌شوند.

## شروع سریع

### لینوکس و اندروید / Termux

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/soroush-maximilian/Internet_and_network/main/warp-endpoint-scanner/endip/install.sh)
```

### آیفون / iSH

```bash
curl -sSL https://raw.githubusercontent.com/soroush-maximilian/Internet_and_network/main/warp-endpoint-scanner/endip/install.sh -o install.sh && chmod +x install.sh && bash install.sh
```

### اجرای مستقیم به زبان فارسی

```bash
WARP_LANG=fa bash <(curl -fsSL https://raw.githubusercontent.com/soroush-maximilian/Internet_and_network/main/warp-endpoint-scanner/endip/install.sh)
```

## منو

| گزینه | کار |
|-------|-----|
| `1` | اسکن Endpoint‌های IPv4؛ تعداد Endpoint سالم و تعداد IP‌های قابل تست پرسیده می‌شود (حداکثر ۳۵۸۴ آدرس IPv4 یکتا در محدوده‌های داخلی). |
| `2` | اسکن Endpoint‌های IPv6 با همان دو پارامتر. |
| `3` | ساخت کانفیگ رایگان وارپ با `wgcf` و اضافه کردن بهترین Endpoint اسکنشده. |
| `4` | نصب `wire-g`. سپس `wire-g` برای کانفیگ و `wire-g -h` برای راهنمای کامل. |
| `5` | کلون لایسنس وارپ؛ خروجی در `output.txt` ذخیره می‌شود. با زدن Enter از لایسنس تصادفی داخلی استفاده می‌شود. |
| `0` | خروج. |

## نکات

- اگر کانفیگ ساخته‌شده در برنامه وارد نشد، ابتدا آن را در یک ویرایشگر متن ساده بچسبانید و فاصله‌های اضافی را پاک کنید، سپس دوباره کپی کنید.
- برای IPv6 در `V2rayNG` آدرس را داخل `[ ]` قرار دهید، مانند `[2606:4700:d0::1836:b925:ebb2:5eb1]`. ممکن است IPv6 روی برخی اپراتور‌ها کار نکند و خطای timeout بدهد.
- در کانفیگ ساخته‌شده، `engage.cloudflareclient.com` را با یک Endpoint اسکنشده جایگزین کنید، چون این آدرس در برخی شبکه‌ها فیلتر است.
- درخواست زیاد برای کانفیگ رایگان در مدت کوتاه باعث خطای `Too Many Requests` می‌شود و باید صبر کنید.
- برای ارتقای لایسنس به warp-plus پس از گرفتن کانفیگ، دستور `WGCF_LICENSE_KEY="Your License" wgcf update` را اجرا کنید.
- نتایج اسکن در فایل `result.csv` با ستون‌های `IP:PORT, LOSS, DELAY` ذخیره می‌شود. سرستون CSV عمدتاً به انگلیسی میماند چون قالب داده است.

## ساختار پروژه

```
README.md              مستندات انگلیسی
README.fa.md           مستندات فارسی
endip/install.sh       نصب‌کننده و اسکنر دوزبانه
endip/wire-g.sh        ابزار wire-g (بسته شل رمزگذاریشده)
endip/result.csv       نمونه نتایج اسکن
endip/386              باینری warpendpoint، x86 ۳۲بیتی
endip/amd64            باینری warpendpoint، x86 ۶۴بیتی
endip/arm              باینری warpendpoint، ARMv7
endip/arm64            باینری warpendpoint، ARM64
endip/wgcf             باینری wgcf برای اندروید / Termux
endip/win_warp_ip.zip  اسکنر Endpoint ویندوز
```

## اعتبارات

نویسنده اصلی: [Peyman (Ptechgithub)](https://github.com/Ptechgithub)

بهروزرسانی: [soroushse7o](https://github.com/soroushse7o)

با سپاس از [P3TERX](https://github.com/P3TERX/warp.sh)، [yonggekkk](https://github.com/yonggekkk)، [Misaka-blog](https://github.com/Misaka-blog)، [ViRb3](https://github.com/ViRb3/wgcf) و [ProjectWARP](https://gitlab.com/ProjectWARP).

کانال تلگرام: [WireVpnGuard](https://t.me/WireVpnGuard)
