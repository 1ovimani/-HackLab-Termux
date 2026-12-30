# HackLab-Termux — Debian XFCE Desktop Setup for Android & Termux

**Install and manage a Debian Linux XFCE4 desktop on Android using Termux, proot-distro and Termux:X11.** Includes automatic Termux architecture detection, audio configuration, fonts, browser and Linux utilities, plus a customizable colorful Termux startup dashboard.

**Android-এ Termux দিয়ে Debian Linux XFCE4 Desktop সেটআপ করো।** এতে রয়েছে 32/64-bit architecture detection, Termux:X11, audio, fonts, browser ও Linux utilities-এর guided installer এবং নিজের নাম দিয়ে সাজানো colorful Termux startup dashboard.

[Debian Desktop Tutorial](#debian-desktop-setup--বাংলা-সম্পূর্ণ-টিউটোরিয়াল) | [Dashboard Installer](#install-recommended) | [বাংলা](#বাংলা)

[English](#english) | [বাংলা](#বাংলা)

---

## English

### Features
- Personalized welcome banner and Bash prompt.
- Shows Android model, Android version, CPU architecture, storage and date/time.
- Quick command hints.
- Change your display name any time with `hacklab-name`.
- Preserves existing Bash configuration and creates a one-time `.bashrc.hacklab-backup`.
- Includes an uninstaller.

### Requirements
- Android with the Termux app.
- Bash (Termux default shell).
- Internet access for the one-line installer.
- No root access required.

### Install (recommended)
Open Termux and paste:

```bash
pkg update -y
pkg install -y curl
curl -fsSL https://raw.githubusercontent.com/1ovimani/-HackLab-Termux/main/install.sh | bash
```

Enter your preferred display name when prompted. Close Termux completely and open it again.

### Change your name
```bash
hacklab-name
```

### Customize
- Name/config: `nano ~/.hacklab.conf`
- Dashboard text and colors: `nano ~/.hacklab-dashboard.sh`
- Startup integration: `nano ~/.bashrc`

To reload the dashboard in the current session:
```bash
source ~/.bashrc
```

### Uninstall
Download and run the uninstaller:
```bash
curl -fsSL https://raw.githubusercontent.com/1ovimani/-HackLab-Termux/main/uninstall.sh -o uninstall-hacklab.sh
bash uninstall-hacklab.sh
```
The uninstaller removes only HackLab-managed files and marked startup blocks. It does not delete your personal files or apps. It leaves `.bashrc.hacklab-backup` in place.

### Troubleshooting
If the dashboard does not appear:
```bash
echo "$SHELL"
ls -la ~/.bashrc ~/.bash_profile ~/.profile 2>/dev/null
source ~/.bashrc
```
Make sure you are using Bash. If you use another shell such as Zsh, this Bash startup integration will not run.

If the normal Termux greeting still appears, `~/.hushlogin` is created by the installer; behavior may vary by Termux version.

### Safety
Review the scripts before running them. The installer only writes its own config/dashboard files and adds clearly marked startup lines. It does not install packages automatically, request root, or access your private data.

---

## বাংলা

### কী কী সুবিধা আছে?
- নিজের নামসহ রঙিন Welcome Dashboard ও Terminal Prompt।
- ফোনের মডেল, Android Version, CPU Architecture, Storage এবং তারিখ-সময় দেখাবে।
- দরকারি Quick Command দেখাবে।
- যেকোনো সময় নিজের নাম পরিবর্তন করা যাবে।
- আগের Bash কনফিগারেশন সংরক্ষণ করে; `.bashrc.hacklab-backup` নামে ব্যাকআপ রাখে।
- সম্পূর্ণ আনইনস্টল করার জন্য আলাদা স্ক্রিপ্ট আছে।

### যা প্রয়োজন
- Android ফোনে Termux অ্যাপ।
- Bash Shell (Termux-এর ডিফল্ট)।
- ইনস্টল করার সময় ইন্টারনেট সংযোগ।
- Root প্রয়োজন নেই।

### ধাপে ধাপে ইনস্টল
**ধাপ ১:** Termux খুলে প্যাকেজ আপডেট করো:

```bash
pkg update -y
```

**ধাপ ২:** curl ইনস্টল করো:

```bash
pkg install -y curl
```

**ধাপ ৩:** নিচের সম্পূর্ণ কমান্ডটি কপি করে Termux-এ পেস্ট করো:

```bash
curl -fsSL https://raw.githubusercontent.com/1ovimani/-HackLab-Termux/main/install.sh | bash
```

**ধাপ ৪:** Installer তোমার নাম চাইবে। নিজের পছন্দের নাম লিখে Enter চাপো।

**ধাপ ৫:** Termux সম্পূর্ণ বন্ধ করে আবার চালু করো। এবার নিজের নামসহ HackLab Dashboard দেখতে পাবে।

### নিজের নাম পরিবর্তন
যেকোনো সময় চালাও:

```bash
hacklab-name
```

নতুন নাম লিখে Enter চাপলেই হবে।

### নিজের মতো ডিজাইন পরিবর্তন
নাম ও কনফিগারেশন দেখতে/পরিবর্তন করতে:

```bash
nano ~/.hacklab.conf
```

Dashboard-এর লেখা, ASCII Art ও রং পরিবর্তন করতে:

```bash
nano ~/.hacklab-dashboard.sh
```

বর্তমান সেশনে Dashboard আবার চালু করতে:

```bash
source ~/.bashrc
```

### আনইনস্টল
নিচের কমান্ডগুলো চালাও:

```bash
curl -fsSL https://raw.githubusercontent.com/1ovimani/-HackLab-Termux/main/uninstall.sh -o uninstall-hacklab.sh
bash uninstall-hacklab.sh
```

এতে HackLab-এর নিজস্ব ফাইল ও startup-এর চিহ্নিত অংশ সরানো হবে। ব্যক্তিগত ফাইল বা ইনস্টল করা অ্যাপ মুছে যাবে না। `.bashrc.hacklab-backup` ব্যাকআপটি রেখে দেওয়া হবে।

### সমস্যা হলে
Dashboard না এলে চালাও:

```bash
echo "$SHELL"
ls -la ~/.bashrc ~/.bash_profile ~/.profile 2>/dev/null
source ~/.bashrc
```

Termux-এ Bash ব্যবহার করছ কি না নিশ্চিত হও। Zsh-এর মতো অন্য Shell হলে এই Bash startup ব্যবস্থা কাজ করবে না।

### নিরাপত্তা
Installer Root Access চায় না, ব্যক্তিগত ফাইল বা অ্যাপের ডেটা পড়ে না এবং কোনো অপ্রয়োজনীয় প্যাকেজ ইনস্টল করে না। চালানোর আগে চাইলে GitHub থেকে স্ক্রিপ্টগুলো দেখে নিতে পারো।

---

## Debian Desktop Setup — বাংলা সম্পূর্ণ টিউটোরিয়াল

এই স্ক্রিপ্টটি Termux-এর architecture শনাক্ত করে উপযুক্ত Debian architecture যাচাই করে তারপর Desktop packages ইনস্টল করে। আগে থেকে Debian থাকলে সেটি নতুন করে ইনস্টল বা মুছে ফেলার চেষ্টা করে না। Architecture mismatch হলে package install বন্ধ করে দেয়।

### কী কী ইনস্টল হবে
- XFCE4 Desktop ও XFCE utilities
- PulseAudio client/server tools ও volume control
- বাংলা/ইংরেজি এবং Noto, emoji, CJK-সহ প্রয়োজনীয় font packages
- Locale generation ও font cache
- Firefox ESR (যদি architecture/repository-তে পাওয়া যায়)
- Thunar file manager, Mousepad editor, terminal, archive tools
- Git, Python, PHP, build tools এবং system utilities (যেগুলো Debian repository-তে পাওয়া যায়)

### ধাপ ১ — আগে প্রয়োজনীয় জিনিস প্রস্তুত করো
1. Termux আপডেটেড রাখো এবং ইন্টারনেট সংযোগ চালু রাখো।
2. কয়েক GB ফাঁকা storage রাখো; package download-এর জন্যও ডেটা লাগবে।
3. Termux:X11 Android APK ইনস্টল করো: [Termux:X11 Releases](https://github.com/termux/termux-x11/releases)।
4. Termux-এর ভিতরে script চালিয়ে Termux-side X11 package ইনস্টল করার সুযোগ আছে (Menu option 7)।
5. Termux ও Termux:X11 একই/সামঞ্জস্যপূর্ণ trusted source থেকে ইনস্টল করা ভালো।

### ধাপ ২ — স্ক্রিপ্ট ডাউনলোড ও চালাও
Termux-এ একে একে চালাও:

```bash
pkg update -y
pkg install -y curl
curl -fsSL https://raw.githubusercontent.com/1ovimani/-HackLab-Termux/main/debian-desktop-setup.sh -o debian-desktop-setup.sh
bash debian-desktop-setup.sh
```

### ধাপ ৩ — Architecture শনাক্তকরণ
Main Menu থেকে **1 — Full Auto Debian Desktop Setup** নির্বাচন করো। স্ক্রিপ্ট:
1. Termux-এর package architecture শনাক্ত করবে (যেমন arm বা aarch64)।
2. সেটির জন্য উপযুক্ত Debian architecture নির্ধারণ করবে (যেমন armhf বা arm64)।
3. Debian আগে থেকে থাকলে তার architecture পরীক্ষা করবে।
4. মিল থাকলেই setup চালাবে; mismatch হলে থামবে, existing Debian মুছবে না।

Architecture নিজে যাচাই করতে:

```bash
dpkg --print-architecture
proot-distro login debian -- dpkg --print-architecture
```

দুটি output আলাদা হলে নিজে থেকে Debian মুছে/reinstall করবে না; আগে সাহায্য নাও।

### ধাপ ৪ — Full setup চালাও
স্ক্রিপ্টের confirmation-এ `y` লিখে Enter চাপো। Termux packages, Debian package lists, XFCE, audio tools, fonts ও optional utilities ইনস্টল হবে। ইনস্টলেশনে সময় লাগতে পারে। ফোনের battery/thermal অবস্থা খেয়াল রাখো এবং মাঝপথে Termux force-stop কোরো না।

### ধাপ ৫ — Desktop চালু করো
1. Android-এ **Termux:X11** অ্যাপ খুলে রাখো।
2. Termux-এ setup script আবার চালাও:

```bash
bash ~/debian-desktop-setup.sh
```

3. Menu থেকে **2 — Start XFCE Desktop + Audio** নির্বাচন করো।
4. XFCE Desktop Termux:X11 window-তে দেখা উচিত।

### ধাপ ৬ — Audio পরীক্ষা
Menu থেকে **4 — Audio Connection Test** নির্বাচন করো। Audio server connect না হলে:
- Termux-এ PulseAudio package আছে কি না নিশ্চিত করো।
- Termux:X11 ও Termux session চালু আছে কি না দেখো।
- স্ক্রিপ্টের audio test আবার চালাও।

Audio endpoint বর্তমানে `tcp:127.0.0.1:4713`; এটি তোমার Termux-এর PulseAudio configuration-এর সঙ্গে মিলতে হবে।

### দ্রুত Desktop চালু ও বন্ধ করার কমান্ড

**স্বয়ংক্রিয় ইনস্টল:** HACKLAB A-to-Z Installer-এর System Only, Full Features, System + Choose Apps অথবা App Center—যেকোনো সফল installation flow-এর শেষ ধাপে `start-desktop` ও `stop-desktop` কমান্ড স্বয়ংক্রিয়ভাবে `~/bin`-এ ইনস্টল হবে। আলাদা করে shortcut setup command চালাতে হবে না। Installer শেষে Desktop Manager চালু হওয়ার আগেই এই কমান্ডগুলো প্রস্তুত হয়ে যাবে।


Desktop Manager একবার চালালে এটি প্রয়োজন হলে GitHub থেকে `desktop-start` ও `desktop-stop` স্ক্রিপ্ট ডাউনলোড করে `~/bin`-এ রাখে এবং নিচের শর্টকাট তৈরি করে:

- `start-desktop` — PulseAudio চালু করে, Termux:X11 server চালু করে এবং Debian XFCE session শুরু করে।
- `stop-desktop` — Debian-এর XFCE process বন্ধ করে Termux:X11 process বন্ধ করে। PulseAudio চালু রাখে।

প্রথমবার Desktop Manager চালাও:

```bash
curl -fL https://raw.githubusercontent.com/1ovimani/-HackLab-Termux/main/debian-desktop-setup.sh -o ~/debian-desktop-setup.sh
bash ~/debian-desktop-setup.sh
```

এরপর নতুন Termux session খুললে সরাসরি চালাতে পারবে:

```bash
start-desktop
stop-desktop
```

যদি বর্তমান Termux session-এ কমান্ড না পাওয়া যায়, PATH reload করো:

```bash
export PATH="$HOME/bin:$PATH"
source ~/.bashrc
```

**ব্যবহারের পূর্ণ ধাপ:**
1. প্রথমে Android-এ Termux:X11 APK ইনস্টল করো এবং একবার অ্যাপটি খুলে রাখো।
2. Termux-এ `start-desktop` চালাও। XFCE চালু হলে Termux:X11 window-তে Desktop দেখা যাবে।
3. Desktop ব্যবহার শেষে Termux-এর shell-এ ফিরে `stop-desktop` চালাও।
4. X11 app-এ কালো স্ক্রিন থাকলে process পরীক্ষা করো: `pgrep -a termux-x11`। বন্ধ থাকলে “X11 server process is stopped” দেখা যাবে।
5. আবার Desktop চালাতে `start-desktop` চালাও।

**নোট:** `start-desktop` চলাকালে XFCE session foreground-এ থাকে। Desktop বন্ধ করার আগে Termux-এর অন্য session/tab-এ গিয়ে `stop-desktop` চালানো সুবিধাজনক। Termux:X11 Android app window নিজে foreground-এ থাকলে Termux-এ ফেরার জন্য Android Recent Apps বা Termux notification ব্যবহার করো।

### Menu-র বাকি অপশন
- **3:** Desktop session বন্ধ করার চেষ্টা
- **5:** Debian package repair ও font cache refresh
- **6:** Termux এবং Debian package update
- **7:** Termux-side X11 package install/update
- **8:** Architecture ও setup তথ্য দেখা
- **0:** Exit

### সমস্যা সমাধান
- **X11 window আসে না:** Termux:X11 APK ইনস্টল আছে কি না, Termux-side package ইনস্টল হয়েছে কি না এবং Android app চালু আছে কি না দেখো।
- **Architecture mismatch:** কোনো Debian folder মুছবে না। দুই architecture output সংগ্রহ করে আগে যাচাই করো।
- **Package unavailable:** কিছু optional package architecture বা Debian mirror অনুযায়ী নাও থাকতে পারে; স্ক্রিপ্ট সেগুলো আলাদাভাবে skip করে।
- **Audio নেই:** Menu option 4 চালিয়ে output দেখো এবং PulseAudio endpoint যাচাই করো।
- **ইনস্টল মাঝপথে থেমে গেছে:** Menu option 5 দিয়ে repair চেষ্টা করো; তারপর option 6 দিয়ে update করো।

### গুরুত্বপূর্ণ সীমাবদ্ধতা ও নিরাপত্তা
- এটি proot-distro Debian desktop; পূর্ণ VM বা native Linux install নয়।
- Root access প্রয়োজন হয় না। Android APK ইনস্টল ও X11 permission-এর কাজ ব্যবহারকারীকে করতে হবে।
- Debian package install/update existing Debian system-এ পরিবর্তন আনে। আগে গুরুত্বপূর্ণ ফাইলের backup রাখো।
- Architecture detection Termux userland-এর package architecture ব্যবহার করে; শুধু ফোনের CPU capability নয়। 64-bit CPU-তে 32-bit Termux থাকলে স্ক্রিপ্ট Termux-এর 32-bit environment অনুযায়ী Debian বেছে নেবে।
- Script-এর প্রতিটি package সব architecture-এ পাওয়া যাবে—এমন নিশ্চয়তা নেই। Optional package না পাওয়া গেলে skip হতে পারে।
- স্ক্রিপ্টটি তোমার নির্দিষ্ট ফোনে end-to-end পরীক্ষা করা হয়নি; সমস্যা হলে error output সংরক্ষণ করে জানাও।


## Project
Maintainer: [@1ovimani](https://github.com/1ovimani)  
Repository: https://github.com/1ovimani/-HackLab-Termux


## Credits & Official Links

**Developer / Maintainer:** Md. Shariful Islam

- **GitHub:** https://github.com/1ovimani
- **YouTube:** https://youtube.com/@kheyatori-2151
- **Telegram:** https://t.me/msi_bg
- **Facebook:** https://www.facebook.com/ras.sharif
- **TikTok:** https://www.tiktok.com/@1ovimani
- **Project Repository:** https://github.com/1ovimani/-HackLab-Termux

### বাংলা — ডেভেলপার ও যোগাযোগ

**ডেভেলপার ও প্রজেক্ট মেইনটেইনার:** Md. Shariful Islam

- **GitHub:** https://github.com/1ovimani
- **YouTube চ্যানেল:** https://youtube.com/@kheyatori-2151
- **Telegram:** https://t.me/msi_bg
- **HackLab-Termux Project:** https://github.com/1ovimani/-HackLab-Termux

এই প্রজেক্টটি তৈরি ও রক্ষণাবেক্ষণ করেছেন Md. Shariful Islam। ব্যবহার, শেয়ার বা উন্নয়নে অবদান রাখার সময় ডেভেলপারের ক্রেডিট অক্ষুণ্ণ রাখুন।


## License
MIT License. See [LICENSE](LICENSE).
