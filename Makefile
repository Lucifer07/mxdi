.PHONY: all build clean install uninstall

all: build

build:
	zephir build

clean:
	zephir fullclean

install:
	sudo cp modules/MxDI.so $(shell php-config --extension-dir)
	echo "extension=MxDI.so" | sudo tee /etc/php/$(shell php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')/cli/conf.d/99-MxDI.ini

uninstall:
	sudo rm -f $(shell php-config --extension-dir)/MxDI.so
	sudo rm -f /etc/php/$(shell php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')/cli/conf.d/99-MxDI.ini
