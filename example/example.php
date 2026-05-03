<?php

use mxdi\MxContainer;


// 1. Initialize Container
$container = new MxContainer();

// 2. Basic Bindings
$container->bind("App\Services\Mailer", function ($c) {
    return new Mailer("smtp.example.com");
});

// 3. Singleton Binding
$container->singleton("App\Config", function () {
    return new Config(["debug" => true]);
});

// 4. Auto-Resolving with Dependencies
class Logger {
    public function log($msg) {
        echo "[LOG] $msg\n";
    }
}

class Mailer {
    protected $host;
    protected $logger;

    public function __construct(string $host = "localhost", Logger $logger = null) {
        $this->host = $host;
        $this->logger = $logger ?: new Logger();
        $this->logger->log("Mailer created for host: {$this->host}");
    }
}

// 5. Scoped Lifecycle Example
class ScopedService {
    public function onStart() {
        echo "ScopedService started\n";
    }

    public function onStop() {
        echo "ScopedService stopped\n";
    }
}

$container->bind("ScopedService", function () {
    return new ScopedService();
});

// 6. Registering Module
class MyModule {
    public function register($c) {
        $c->singleton("App\Database", function () {
            return new stdClass(); // Dummy DB
        });
    }
}
$container->registerModule(new MyModule());

// 7. Using the Container
$mailer = $container->make("App\Services\Mailer"); // Auto-injected

// 8. Using Scoped Lifecycle
$container->startScope("RequestScope");
$scoped = $container->make("ScopedService");
$container->stopScope("RequestScope");

// 9. Circular Dependency Test (should throw error)
class A {
    public function __construct(B $b) {}
}
class B {
    public function __construct(A $a) {}
}

$container->bind("A", A::class);
$container->bind("B", B::class);
$container->make("A");

// 10. Debugging Output
print_r($container->debug());