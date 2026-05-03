# Step 1: Find where zephir is installed
echo "=== Finding Zephir Installation ==="
which zephir
ls -la ~/.composer/vendor/bin/zephir

# Step 2: Check if compilation was successful
echo "=== Checking Compilation Status ==="
ls -la ext/
ls -la ext/modules/

# Step 3: Manual Installation Method (since sudo zephir install failed)
echo "=== Manual Extension Installation ==="

# Method A: Using the compiled extension directly
if [ -f "ext/modules/mxdi.so" ]; then
    echo "Extension compiled successfully!"
    
    # Find PHP extension directory
    PHP_EXT_DIR=$(php-config --extension-dir)
    echo "PHP Extension Directory: $PHP_EXT_DIR"
    
    # Copy extension to PHP extension directory
    sudo cp ext/modules/mxdi.so $PHP_EXT_DIR/
    
    # Set proper permissions
    sudo chmod 755 $PHP_EXT_DIR/mxdi.so
    
    echo "Extension copied to $PHP_EXT_DIR/mxdi.so"
else
    echo "Extension not found! Let's compile manually..."
    
    # Manual compilation
    cd ext
    phpize
    ./configure
    make
    
    if [ -f "modules/mxdi.so" ]; then
        sudo cp modules/mxdi.so $PHP_EXT_DIR/
        sudo chmod 755 $PHP_EXT_DIR/mxdi.so
        echo "Extension manually compiled and installed!"
    else
        echo "Compilation failed!"
        exit 1
    fi
    
    cd ..
fi

# Step 4: Enable the extension
echo "=== Enabling Extension ==="

# Find PHP configuration directory
PHP_INI_SCAN_DIR=$(php --ini | grep "Scan for additional" | cut -d: -f2 | tr -d ' ')
echo "PHP INI Scan Directory: $PHP_INI_SCAN_DIR"

# Create extension configuration
echo "extension=mxdi.so" | sudo tee $PHP_INI_SCAN_DIR/99-mxdi.ini

# Alternative method if scan directory doesn't work
if [ ! -d "$PHP_INI_SCAN_DIR" ]; then
    echo "Scan directory not found, adding to main php.ini"
    PHP_INI_FILE=$(php --ini | grep "Loaded Configuration File" | cut -d: -f2 | tr -d ' ')
    echo "extension=mxdi.so" | sudo tee -a $PHP_INI_FILE
fi

# Step 5: Restart PHP-FPM if running
echo "=== Restarting PHP Services ==="
sudo systemctl restart php*-fpm 2>/dev/null || true

# Step 6: Verify installation
echo "=== Verifying Installation ==="
php -m | grep mxdi

if php -r "exit(class_exists('Mxdi\\MxContainer') ? 0 : 1);"; then
    echo "✅ SUCCESS: MxContainer extension loaded successfully!"
    
    # Test basic functionality
    php -r "
    \$container = new Mxdi\\MxContainer();
    \$container->bind('test', 'stdClass');
    \$instance = \$container->make('test');
    echo 'Container test: ' . get_class(\$instance) . PHP_EOL;
    "
else
    echo "❌ ERROR: MxContainer extension not loaded"
    
    # Debug information
    echo "=== Debug Information ==="
    php --ini
    echo "---"
    php -r "phpinfo();" | grep -i extension
    echo "---"
    ls -la $PHP_EXT_DIR/mxdi.so
fi

# Step 7: Alternative installation using full path
echo "=== Alternative: Using full zephir path ==="
ZEPHIR_PATH=$(which zephir)
if [ ! -z "$ZEPHIR_PATH" ]; then
    echo "Zephir found at: $ZEPHIR_PATH"
    echo "You can also try: sudo $ZEPHIR_PATH install"
else
    echo "Zephir not found in PATH"
fi

# Step 8: Fix the AC_PROG_LIBTOOL warning (optional)
echo "=== Fixing autotools warnings ==="
if command -v autoupdate >/dev/null 2>&1; then
    cd ext
    autoupdate configure.ac 2>/dev/null || true
    cd ..
else
    echo "autoupdate not available, skipping autotools fix"
fi

echo "=== Installation Complete ==="
echo "If the extension is loaded, you can proceed with Laravel integration."
echo "If not, check the debug information above."
