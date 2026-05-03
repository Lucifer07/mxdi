namespace Mxdi;

class MxContainer
{
    protected bindings; 
    protected instances;
    protected lifecycles; 
    protected scopes;
    protected scopedLifecycles;
    protected resolving; 
    protected resolutionStack; 
    
    public function __construct()
    {
        let this->bindings = [],
            this->instances = [],
            this->lifecycles = [],
            this->scopes = [],
            this->scopedLifecycles = [],
            this->resolving = [],
            this->resolutionStack = [];
    }

    public function bind(string key, var creator, bool singleton = false)
    {
        let this->bindings[key] = [
            "creator": creator,
            "singleton": singleton
        ];
    }

    public function singleton(string key, var creator)
    {
        this->bind(key, creator, true);
    }

    public function make(string key) -> var
    {
        var instance, stackTrace, e;

        
        if fetch instance, this->instances[key] {
            return instance;
        }

      
        if isset this->resolving[key] {
            let stackTrace = implode(" -> ", array_merge(this->resolutionStack, [key]));
            throw new \Exception("Circular dependency detected in resolution chain: " . stackTrace);
        }

        
        let this->resolving[key] = true;
        let this->resolutionStack[] = key;

        try {
            let instance = this->resolveInstance(key);
            
            
            if typeof instance == "object" {
                let this->lifecycles[] = instance;
                this->addScopedLifecycle("AppScope", instance);
            }

            
            this->cleanupResolution(key);

            return instance;
            
        } catch \Exception, e {
           
            this->cleanupResolution(key);
            throw e;
        }
        
        
        throw new \Exception("Unexpected error in make method for key: " . key);
    }

    protected function cleanupResolution(string key)
    {
        unset this->resolving[key];
        array_pop(this->resolutionStack);
    }

    protected function resolveInstance(string key) -> var
    {
        var binding, instance;

       
        if fetch binding, this->bindings[key] {
            let instance = this->invokeCreator(binding["creator"]);
            
            if binding["singleton"] {
                let this->instances[key] = instance;
            }
            
            return instance;
        }

       
        return this->resolve(key);
    }

    protected function resolve(string key) -> var
    {
        var reflectionClass, constructor, parameters, dependencies = [],
            param, instance;

        if !class_exists(key) {
            throw new \Exception("Class '" . key . "' not found for auto-resolve.");
        }

        let reflectionClass = new \ReflectionClass(key);

        if reflectionClass->isInstantiable() === false {
            throw new \Exception("Class '" . key . "' is not instantiable.");
        }

        let constructor = reflectionClass->getConstructor();

        if typeof constructor == "object" {
            let parameters = constructor->getParameters();

            for param in parameters {
                let dependencies[] = this->resolveParameter(param, key);
            }

            let instance = reflectionClass->newInstanceArgs(dependencies);
        } else {
            let instance = reflectionClass->newInstance();
        }

        return instance;
    }

    protected function resolveParameter(var param, string context)
    {
        var paramType, paramClass, paramName, paramInstance, e;

        let paramType = param->getType();
        
        if paramType !== null && !paramType->isBuiltin() {
            let paramClass = paramType->getName();
            
            
            try {
                let paramInstance = this->make(paramClass);
                return paramInstance;
            } catch \Exception, e {
               
                if strpos(e->getMessage(), "Circular dependency") !== false {
                   
                    if param->isDefaultValueAvailable() {
                        return param->getDefaultValue();
                    }
                    
                   
                    if param->allowsNull() {
                        return null;
                    }
                    
                    
                    let paramName = param->getName();
                    throw new \Exception(
                        "Circular dependency in " . context . " for parameter " . paramName . ": " . e->getMessage()
                    );
                }
                
                throw e;
            }
        }

        
        if param->isDefaultValueAvailable() {
            return param->getDefaultValue();
        }

        if param->allowsNull() {
            return null;
        }

        let paramName = param->getName();
        throw new \Exception(
            "Cannot resolve untyped parameter: " . paramName . " in class: " . context
        );
    }

    public function registerModule(var module)
    {
        if typeof module == "object" && method_exists(module, "register") {
            module->register(this);
        }
    }

    protected function invokeCreator(var creator) -> var
    {
        if typeof creator == "string" {
            if class_exists(creator) {
                return this->make(creator);
            } else {
                throw new \Exception("Creator class '" . creator . "' does not exist");
            }
        }
        
        if is_callable(creator) {
            return {creator}(this);
        }
        
        throw new \Exception("Invalid creator type. Must be string class name or callable");
    }

    public function start()
    {
        var service, e;
        
        if count(this->lifecycles) > 0 {
            for service in this->lifecycles {
                if typeof service == "object" && method_exists(service, "onStart") {
                    try {
                        service->onStart();
                    } catch \Exception, e {
                        
                        error_log("Error starting service " . get_class(service) . ": " . e->getMessage());
                    }
                }
            }
        }
    }

    public function stop()
    {
        var service, e;
        
        if count(this->lifecycles) > 0 {
            for service in this->lifecycles {
                if typeof service == "object" && method_exists(service, "onStop") {
                    try {
                        service->onStop();
                    } catch \Exception, e {
                        
                        error_log("Error stopping service " . get_class(service) . ": " . e->getMessage());
                    }
                }
            }
        }
    }

    public function clear()
    {
        
        this->stop();
        
        let this->bindings = [],
            this->instances = [],
            this->lifecycles = [],
            this->scopes = [],
            this->scopedLifecycles = [],
            this->resolving = [],
            this->resolutionStack = [];
    }

    public function __destruct()
    {
        this->clear();
    }

    
    public function setScope(string scope, array data)
    {
        let this->scopes[scope] = data;
    }

    public function getScope(string scope) -> array
    {
        var data;
        if fetch data, this->scopes[scope] {
            return data;
        }
        return [];
    }

    public function clearScope(string scope)
    {
        
        this->stopScope(scope);
        
        if isset this->scopes[scope] {
            unset this->scopes[scope];
        }
    }

    public function addScopedLifecycle(string scope, var service)
    {
        if !isset this->scopedLifecycles[scope] {
            let this->scopedLifecycles[scope] = [];
        }

        let this->scopedLifecycles[scope][] = service;
    }

    public function startScope(string scope)
    {
        var services, service, e;

        if fetch services, this->scopedLifecycles[scope] {
            for service in services {
                if typeof service == "object" && method_exists(service, "onStart") {
                    try {
                        service->onStart();
                    } catch \Exception, e {
                        error_log("Error starting scoped service: " . e->getMessage());
                    }
                }
            }
        }
    }

    public function stopScope(string scope)
    {
        var services, service, e;

        if fetch services, this->scopedLifecycles[scope] {
            for service in services {
                if typeof service == "object" && method_exists(service, "onStop") {
                    try {
                        service->onStop();
                    } catch \Exception, e {
                        error_log("Error stopping scoped service: " . e->getMessage());
                    }
                }
            }
            unset this->scopedLifecycles[scope];
        }
    }

    
    public function debug() -> array
    {
        return [
            "bindings_count": count(this->bindings),
            "instances_count": count(this->instances),
            "lifecycles_count": count(this->lifecycles),
            "resolving_count": count(this->resolving),
            "resolving_keys": array_keys(this->resolving),
            "resolution_stack": this->resolutionStack
        ];
    }

    public function hasBinding(string key) -> bool
    {
        return isset this->bindings[key];
    }

    public function hasInstance(string key) -> bool
    {
        return isset this->instances[key];
    }

    public function isResolving(string key) -> bool
    {
        return isset this->resolving[key];
    }

    public function getResolutionStack() -> array
    {
        return this->resolutionStack;
    }

   
    public function canResolve(string key) -> bool
    {
        var reflectionClass;
        
        
        if this->hasBinding(key) || this->hasInstance(key) {
            return true;
        }

        
        if this->isResolving(key) {
            return false;
        }

        
        if !class_exists(key) {
            return false;
        }

        let reflectionClass = new \ReflectionClass(key);
        
        return reflectionClass->isInstantiable();
    }
}