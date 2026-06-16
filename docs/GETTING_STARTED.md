# Getting Started Guide

## Installation

### From Source

1. **Clone the repository**:
```bash
git clone https://github.com/dashfabric/weaver.git
cd weaver
```

2. **Build the binary**:
```bash
make build
# Binary will be at: bin/weaver
```

3. **Install**:
```bash
make install
# Installs to $GOPATH/bin/weaver
```

### Using Docker

```bash
docker pull weaver-gateway:latest
docker run -p 5000:5000 -p 9090:9090 weaver-gateway:latest
```

### Using Kubernetes

```bash
kubectl apply -f deploy/kubernetes/weaver-deployment.yaml
kubectl get pods -n weaver
```

## Quick Start

### 1. Local Development (Docker Compose)

```bash
# Start the full stack
docker-compose -f deploy/docker/docker-compose.yaml up

# Access services
curl http://localhost:5000/health          # Gateway
curl http://localhost:9090/metrics         # Metrics
http://localhost:16686                     # Jaeger UI
```

### 2. Kubernetes Deployment

```bash
# Deploy
kubectl apply -f deploy/kubernetes/weaver-deployment.yaml

# Verify
kubectl get pods -n weaver
kubectl get svc -n weaver

# Check metrics
kubectl port-forward -n weaver svc/weaver-gateway 9090:9090
curl http://localhost:9090/metrics
```

### 3. Basic Configuration

Create a `config.yaml`:

```yaml
gateway:
  port: 5000
  max_connections: 2000

load_balancer:
  strategy: "round_robin"

discovery:
  type: "static"
  replicas:
    - name: "backend-1"
      address: "10.0.0.1:5000"
    - name: "backend-2"
      address: "10.0.0.2:5000"

health:
  type: "tcp"
  interval_ms: 5000
  timeout_ms: 5000

rate_limiting:
  per_client: 5000
  per_ip: 10000

circuit_breaker:
  failure_threshold: 5
  timeout_ms: 100

auth:
  type: "bearer"

observability:
  metrics_enabled: true
  logging_level: "info"
```

## Development

### Running Tests

```bash
# All tests
make test

# With race detector
make test-race

# Coverage report
make coverage

# Specific test
go test -v ./pkg/loadbalancer

# Benchmarks
make bench

# Chaos tests
make test-chaos
```

### Building

```bash
# Development build
make build

# Docker image
make docker-build

# Kubernetes deployment
make k8s-deploy
```

## Documentation

- **[README.md](README.md)** - Feature overview and architecture
- **[CONTRIBUTING.md](CONTRIBUTING.md)** - How to contribute
- **[PERFORMANCE_GUIDE.md](PERFORMANCE_GUIDE.md)** - Performance tuning and profiling
- **[IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md)** - Implementation details
- **[deploy/PRODUCTION_DEPLOYMENT_GUIDE.md](deploy/PRODUCTION_DEPLOYMENT_GUIDE.md)** - Production deployment

## Architecture

```
┌──────────────────────────────────────┐
│  Client Requests                     │
└──────────┬───────────────────────────┘
           │
           ▼
┌──────────────────────────────────────┐
│  Authentication & Authorization      │
└──────────┬───────────────────────────┘
           │
           ▼
┌──────────────────────────────────────┐
│  Rate Limiting (Multi-dimensional)   │
└──────────┬───────────────────────────┘
           │
           ▼
┌──────────────────────────────────────┐
│  Load Balancing (8 strategies)       │
└──────────┬───────────────────────────┘
           │
           ▼
┌──────────────────────────────────────┐
│  Circuit Breaker & Retry             │
└──────────┬───────────────────────────┘
           │
           ▼
┌──────────────────────────────────────┐
│  Backend Replicas                    │
└──────────────────────────────────────┘
```

## Features

### Load Balancing
- RoundRobin (O(1))
- LeastConnections (O(n))
- Weighted (O(n))
- Random (O(1))
- ResourceAware (O(n))
- Sticky (O(1) avg)
- Custom (plugin)
- ConsistentHash (O(log n))

### Service Discovery
- Static (YAML config)
- etcd (k-v watch)
- Consul (service catalog)
- Kubernetes (endpoints API)
- DNS SRV (DNS records)

### Health Checks
- HTTP (status code)
- TCP (connection)
- gRPC (RPC call)
- Custom (pluggable)

### Reliability
- Circuit Breaker (CLOSED/OPEN/HALF_OPEN)
- Exponential Backoff Retry
- Timeout Management

### Security
- Bearer Token
- JWT (OIDC)
- API Key
- mTLS

### Observability
- Prometheus metrics (20+)
- Jaeger distributed tracing
- Structured JSON logging

## Performance

| Component | Latency | Throughput |
|-----------|---------|-----------|
| LB Selection | <1.2µs | - |
| Rate Limiter | <0.5µs | - |
| Circuit Breaker | <0.5µs | - |
| Gateway | - | 80k-100k rps |
| P99 Latency | <100ms | - |

## Support

- **Issues**: [GitHub Issues](https://github.com/dashfabric/weaver/issues)
- **Discussions**: [GitHub Discussions](https://github.com/dashfabric/weaver/discussions)
- **Documentation**: See [docs/](docs/)

## License

Licensed under the MIT License. See [LICENSE](LICENSE) for details.

## Contributing

We welcome contributions! See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.
