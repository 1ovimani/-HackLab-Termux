# HackLab-Termux

**A customizable, colorful startup dashboard for Termux.**  
**Termux-er jonno nijer nam diye sajano colorful startup dashboard.**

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

## Debian Desktop Setup

A single interactive Termux script to install and manage a Debian XFCE desktop with audio support, fonts, Firefox ESR and common utilities.

### Quick start

```bash
pkg update -y
pkg install -y curl
curl -fsSL https://raw.githubusercontent.com/1ovimani/-HackLab-Termux/main/debian-desktop-setup.sh -o debian-desktop-setup.sh
bash debian-desktop-setup.sh
```

Choose **1** for the guided full setup. After installation, choose **2** to start XFCE Desktop and audio.

**Important:** Install the Android **Termux:X11 app** separately from its official project/release source. The script can install the Termux-side package, but cannot silently install the Android APK. Keep Termux and Termux:X11 from compatible sources. Audio uses the default local PulseAudio TCP endpoint `127.0.0.1:4713`.

The script detects the Termux CPU architecture and selects the matching Debian architecture (for example, ARM64/arm64 or 32-bit ARM/armhf). It then verifies the installed Debian architecture before installing packages. Optional apps are installed individually, so packages unavailable on a particular architecture can be skipped without stopping the core desktop setup. It targets Termux with `proot-distro` and Debian (normally Debian 12), and does not require root.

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
