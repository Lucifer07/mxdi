# 🚀 Installing Zephir on Windows Using WSL (Ubuntu)

Zephir is a high-level language that compiles to C and is used to build fast and native PHP extensions. This tutorial guides you to install Zephir on **Windows** using **WSL (Windows Subsystem for Linux)**.



## 1. 🛠️ Update and Install Required Packages

Launch the Ubuntu terminal and run:

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install git php php-dev php-pear re2c libpcre3-dev gcc make unzip curl -y
```

---

## 2. 📦 Install Missing PHP Extensions

Zephir requires `mbstring`, `xml`, and `zip` extensions:

```bash
sudo apt install php-mbstring php-xml php-zip -y
```

> If you're using a specific PHP version like 8.2, run:

```bash
sudo apt install php8.2-mbstring php8.2-xml php8.2-zip -y
```

---

## 3. 🎼 Install Composer (if not installed)

```bash
php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"
php composer-setup.php
sudo mv composer.phar /usr/local/bin/composer
```

---

## 4. 🔽 Install Zephir via Composer

```bash
composer global require phalcon/zephir
```

---

## 5. 🧭 Add Composer’s bin Directory to PATH

Append this to your `~/.bashrc` or `~/.zshrc`:

```bash
echo 'export PATH="$HOME/.config/composer/vendor/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

> If using Zsh:

```bash
echo 'export PATH="$HOME/.config/composer/vendor/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

---

## 6. ✅ Verify Zephir Installation

Run:

```bash
zephir help
```

You should see a list of Zephir CLI commands.

---

## 7. 🔬 Test Zephir by Creating a Sample Extension

```bash
zephir init testext
cd testext
zephir build
```

> The extension `.so` file will be created in the `ext/modules/` directory.

To enable it in PHP, add this line to your `php.ini`:

```ini
extension=/full/path/to/testext.so
```

Then restart your web server or PHP-FPM service.

---

## 🧯 Optional: Troubleshooting

- If you see `zephir: command not found`, ensure `$HOME/.config/composer/vendor/bin` is in your `PATH`.
- Run `php -m` to ensure required extensions (`mbstring`, `xml`, `zip`) are enabled.
- Run `php --ini` to verify the loaded configuration files.

---

## 🎉 Done!

You’re now ready to write and compile native PHP extensions using Zephir on Windows via WSL.

📚 **More Info:** [https://docs.zephir-lang.com/](https://docs.zephir-lang.com/)
