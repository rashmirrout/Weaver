# Example Configurations

## Basic Configuration

```yaml
# config-basic.yaml - Minimal setup

gateway:
  port: 5000
  max_connections: 1000
  request_timeout_ms: 5000

load_balancer:
  strategy: "round_robin"

discovery:
  type: "static"
  replicas:
    - name: "backend-1"
      address: "localhost:8001"
    - name: "backend-2"
      address: "localhost:8002"

health:
  type: "tcp"
  interval_ms: 10000
  timeout_ms: 5000

rate_limiting:
  per_client: 1000
  per_ip: 5000
  global: 50000

circuit_breaker:
  failure_threshold: 5
  success_threshold: 2
  timeout_ms: 100

auth:
  type: "bearer"

observability:
  metrics_enabled: true
  logging_level: "info"
  tracing_enabled: false
```

## Production Configuration (Kubernetes)

```yaml
# config-production.yaml - Production-grade setup

gateway:
  port: 5000
  max_connections: 5000
  request_timeout_ms: 10000
  listen_backlog: 256

load_balancer:
  strategy: "least_connections"  # Resource-aware balancing
  rebalance_interval_ms: 30000

discovery:
  type: "kubernetes"
  namespace: "default"
  label_selector: "app=backend,tier=api"
  poll_interval_ms: 30000

health:
  type: "http"
  path: "/health"
  interval_ms: 5000
  timeout_ms: 3000
  failure_threshold: 3
  success_threshold: 2

rate_limiting:
  enabled: true
  per_client: 10000 req/s
  per_ip: 50000 req/s
  per_tenant: 100000 req/s
  global: 500000 req/s

circuit_breaker:
  failure_threshold: 10
  success_threshold: 5
  timeout_ms: 500

retry:
  max_attempts: 3
  initial_backoff_ms: 100
  max_backoff_ms: 5000

auth:
  type: "jwt"
  oidc_provider: "https://auth.example.com"
  jwks_uri: "https://auth.example.com/.well-known/jwks.json"
  scopes:
    - "read:api"
    - "write:api"

tls:
  enabled: true
  cert_file: "/etc/weaver/tls/server.crt"
  key_file: "/etc/weaver/tls/server.key"
  client_auth: "require"
  client_ca_file: "/etc/weaver/tls/ca.crt"

observability:
  metrics_enabled: true
  metrics_port: 9090
  logging_level: "info"
  logging_format: "json"
  tracing_enabled: true
  jaeger_endpoint: "http://jaeger:14268/api/traces"
  tracing_sample_rate: 0.1
```

## High-Performance Configuration

```yaml
# config-performance.yaml - Optimized for throughput

gateway:
  port: 5000
  max_connections: 10000
  request_timeout_ms: 5000

load_balancer:
  strategy: "random"  # O(1), minimal lock contention
  rebalance_interval_ms: 60000

discovery:
  type: "etcd"
  endpoints:
    - "etcd-1:2379"
    - "etcd-2:2379"
    - "etcd-3:2379"
  watch_interval_ms: 60000

health:
  type: "tcp"
  interval_ms: 30000  # Less frequent checks
  timeout_ms: 2000

rate_limiting:
  per_client: 50000
  per_ip: 100000
  global: 1000000

circuit_breaker:
  failure_threshold: 20
  success_threshold: 10
  timeout_ms: 1000

retry:
  max_attempts: 2
  initial_backoff_ms: 10
  max_backoff_ms: 100

observability:
  metrics_enabled: true
  logging_level: "warn"  # Reduce logging overhead
  tracing_enabled: false  # Disable tracing for throughput
```

## Development Configuration

```yaml
# config-dev.yaml - Development setup with debugging

gateway:
  port: 5000
  max_connections: 100
  request_timeout_ms: 30000

load_balancer:
  strategy: "round_robin"

discovery:
  type: "static"
  replicas:
    - name: "backend-1"
      address: "localhost:8001"
    - name: "backend-2"
      address: "localhost:8002"

health:
  type: "http"
  path: "/health"
  interval_ms: 5000
  timeout_ms: 5000

rate_limiting:
  per_client: 10000
  per_ip: 10000
  global: 100000

circuit_breaker:
  failure_threshold: 3
  success_threshold: 1
  timeout_ms: 100

auth:
  type: "bearer"
  default_token: "dev-token"

observability:
  metrics_enabled: true
  metrics_port: 9090
  logging_level: "debug"
  logging_format: "json"
  tracing_enabled: true
  jaeger_endpoint: "http://localhost:14268/api/traces"
  tracing_sample_rate: 1.0  # Log all traces
```

## Consul Configuration

```yaml
# config-consul.yaml - Using Consul for service discovery

discovery:
  type: "consul"
  consul_endpoint: "consul.service.consul:8500"
  datacenter: "dc1"
  service_name: "backend-api"
  health_check_type: "http"
  health_check_interval: "10s"
  poll_interval_ms: 15000
```

## Kubernetes Environment

```yaml
# Kubernetes ConfigMap example
apiVersion: v1
kind: ConfigMap
metadata:
  name: weaver-config
  namespace: weaver
data:
  config.yaml: |
    gateway:
      port: 5000
      max_connections: 2000
    
    discovery:
      type: "kubernetes"
      namespace: "default"
      label_selector: "app=api"
    
    health:
      type: "http"
      path: "/health"
      interval_ms: 5000
    
    observability:
      metrics_enabled: true
      tracing_enabled: true
      jaeger_endpoint: "http://jaeger.monitoring:14268/api/traces"
```

## Load Testing Configuration

```yaml
# config-load-test.yaml - For benchmarking

gateway:
  port: 5000
  max_connections: 50000

load_balancer:
  strategy: "random"

discovery:
  type: "static"
  replicas:
    - name: "backend-1"
      address: "localhost:8001"
    - name: "backend-2"
      address: "localhost:8002"
    - name: "backend-3"
      address: "localhost:8003"
    - name: "backend-4"
      address: "localhost:8004"
    - name: "backend-5"
      address: "localhost:8005"

health:
  type: "tcp"
  interval_ms: 60000
  timeout_ms: 1000

rate_limiting:
  per_client: 100000
  per_ip: 100000
  global: 1000000

circuit_breaker:
  failure_threshold: 50
  success_threshold: 10
  timeout_ms: 500

observability:
  metrics_enabled: true
  logging_level: "warn"
  tracing_enabled: false
```
