# MxDI

A Dependency Injection Container for PHP, written in [Zephir](https://zephir-lang.com/). Compiles down to a native PHP extension (C-level), so it runs faster and uses less memory than a pure-PHP container.

Inspired by Laravel's container, but kept lightweight — suited for microservices, CLI daemons, and long-running workers.

## Features

- Auto-resolve dependencies via reflection (constructor injection)
- Regular and singleton bindings
- Scoped lifecycle — services can define `onStart()` and `onStop()` hooks, called automatically per scope
- Circular dependency detection with a clear trace
- Module registration (similar to Laravel's service providers)
- Debug info: view binding count, instances, lifecycles, and resolution stack

## Requirements

- PHP >= 8.0
- Zephir (`composer global require phalcon/zephir`)
- GCC or Clang
- PHP dev headers (`php-dev` / `php-devel`)

If you haven't installed Zephir yet, see [install_zephire.md](install_zephire.md) for a full guide on WSL/Ubuntu.

## Build & Install

```bash
# build the extension
make build

# copy .so to PHP extension dir and create the .ini file
make install
```

If you're using PHP-FPM or Apache, also copy the `.ini` file to:
- `/etc/php/X.Y/fpm/conf.d/`
- `/etc/php/X.Y/apache2/conf.d/`

Verify:

```bash
php -m | grep mxdi
```

## Uninstall

```bash
make uninstall
```

## Usage

```php
$container = new \Mxdi\MxContainer();

// regular binding
$container->bind("App\Services\Mailer", function ($c) {
    return new Mailer("smtp.example.com");
});

// singleton
$container->singleton("App\Config", function () {
    return new Config(["debug" => true]);
});

// resolve — dependencies are injected automatically
$mailer = $container->make("App\Services\Mailer");
```

### Scope & Lifecycle

If a class defines `onStart()` and `onStop()` methods, MxDI will call them automatically when a scope starts or ends:

```php
$container->startScope("RequestScope");
// ... services with onStart() get called
$container->stopScope("RequestScope");
// ... onStop() is called, resources are cleaned up
```

### Module Registration

```php
class MyModule {
    public function register($container) {
        $container->singleton("config", function () {
            return new ConfigLoader();
        });
    }
}

$container->registerModule(new MyModule());
```

### Debug

```php
print_r($container->debug());
// [
//     "bindings_count" => 5,
//     "instances_count" => 3,
//     "lifecycles_count" => 2,
//     "resolving_count" => 0,
//     "resolving_keys" => [],
//     "resolution_stack" => []
// ]
```

## Makefile

| Command          | Description                     |
|------------------|---------------------------------|
| `make build`     | Build the extension             |
| `make clean`     | Clean Zephir cache              |
| `make install`   | Copy `.so` to PHP extension dir |
| `make uninstall` | Remove extension from PHP       |

## Notes

- Use typed constructor parameters so auto-resolve works properly. For untyped params, make sure there's a default value or it's nullable.
- Scopes are useful for isolating services per HTTP request or CLI task.
- Well suited for CLI daemons and workers that need lifecycle management.

## License

[MIT](LICENSE)
