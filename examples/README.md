# Example Deployments

## Docker Compose Stack

See [../deploy/docker/docker-compose.yaml](../deploy/docker/docker-compose.yaml) for a complete development stack with:
- Weaver gateway
- 3 mock backend services
- etcd (service discovery)
- Prometheus (metrics)
- Jaeger (distributed tracing)

**Start:**
```bash
docker-compose -f deploy/docker/docker-compose.yaml up
```

## Kubernetes Deployment

See [../deploy/kubernetes/weaver-deployment.yaml](../deploy/kubernetes/weaver-deployment.yaml) for production-grade Kubernetes deployment with:
- StatefulSet (3 replicas)
- Service (LoadBalancer)
- ConfigMap (configuration)
- HPA (Horizontal Pod Autoscaling)
- PDB (Pod Disruption Budget)

**Deploy:**
```bash
kubectl apply -f deploy/kubernetes/weaver-deployment.yaml
```

## Load Testing

### Using Apache Bench

```bash
# Health check endpoint
ab -n 10000 -c 100 http://localhost:5000/health

# GET request
ab -n 10000 -c 100 http://localhost:5000/api/users
```

### Using grpcurl

```bash
# Test gRPC endpoint
grpcurl -plaintext \
  -d '{"request_id":"test","method":"GET","path":"/api","client_ip":"127.0.0.1","timeout_ms":5000}' \
  localhost:5000 weaver.Weaver.Forward

# Check status
grpcurl -plaintext \
  -d '{"include_replicas":true,"include_metrics":true}' \
  localhost:5000 weaver.Weaver.GetStatus
```

### Using go-wrk

```bash
# Concurrent load test
go-wrk -c 100 -d 30s http://localhost:5000/health
```

## Monitoring

### Prometheus Queries

```promql
# Request rate
rate(requests_total[1m])

# Error rate
rate(errors_total[1m]) / rate(requests_total[1m])

# P99 latency
histogram_quantile(0.99, requests_duration_seconds)

# Healthy replicas
replicas_healthy / total_replicas

# Circuit breaker state
circuit_breaker_state
```

### Grafana Dashboard

Create a dashboard with panels for:
- Request rate (rps)
- Error rate (%)
- Latency (p50, p95, p99)
- Healthy replicas
- Circuit breaker state
- Rate limit violations

See [../deploy/docker/prometheus.yml](../deploy/docker/prometheus.yml) for Prometheus configuration.

## Performance Testing

### Baseline Benchmarks

```bash
# Run all benchmarks
make bench

# Specific benchmark
go test -bench=BenchmarkSelect ./pkg/loadbalancer

# With memory stats
go test -bench=. -benchmem ./pkg/loadbalancer
```

### Profiling

```bash
# CPU profile
go test -cpuprofile=cpu.prof -bench=BenchmarkSelect ./pkg/loadbalancer
go tool pprof cpu.prof

# Memory profile
go test -memprofile=mem.prof -bench=BenchmarkConcurrentSelect ./pkg/loadbalancer
go tool pprof mem.prof
```

## Chaos Engineering

### Running Chaos Tests

```bash
# All chaos tests
make test-chaos

# Specific test
go test -v -run TestReplicaKillChaos ./tests/chaos

# With custom timeout
go test -v -timeout=60s -run TestReplicaKill ./tests/chaos
```

### Scenarios

1. **Replica Kill** - Random replica failures/recovery
2. **Latency Injection** - Network delays (100-500ms)
3. **Network Partition** - Replica isolation
4. **Cascading Failure** - Multiple failures, recovery
5. **Concurrent Requests** - 500 concurrent under chaos

## Configuration Examples

See [../docs/CONFIGURATION.md](../docs/CONFIGURATION.md) for:
- Basic configuration
- Production configuration
- High-performance tuning
- Development setup
- Service discovery options

## Troubleshooting

### Check Gateway Status

```bash
# Health endpoint
curl http://localhost:5000/health

# Metrics
curl http://localhost:9090/metrics

# Pod status (K8s)
kubectl get pods -n weaver
kubectl describe pod weaver-gateway-0 -n weaver
kubectl logs -n weaver weaver-gateway-0
```

### Debug Requests

```bash
# Trace a single request
grpcurl -plaintext -d '...' localhost:5000 weaver.Weaver.Forward

# Check Jaeger traces
http://localhost:16686  # Jaeger UI
```

### Performance Issues

```bash
# Check latency distribution
curl http://localhost:9090/metrics | grep request_duration

# Check error rate
curl http://localhost:9090/metrics | grep errors_total

# Check circuit breaker
curl http://localhost:9090/metrics | grep circuit_breaker_state

# Profile CPU usage
go tool pprof http://localhost:6060/debug/pprof/profile
```

## Integration Examples

### With Kubernetes Service Discovery

```yaml
discovery:
  type: "kubernetes"
  namespace: "default"
  label_selector: "app=backend,tier=api"
```

### With Consul

```yaml
discovery:
  type: "consul"
  consul_endpoint: "consul:8500"
  service_name: "backend-api"
```

### With etcd

```yaml
discovery:
  type: "etcd"
  endpoints:
    - "etcd-1:2379"
    - "etcd-2:2379"
    - "etcd-3:2379"
```

### With DNS SRV

```yaml
discovery:
  type: "dns_srv"
  service: "_api._tcp.example.com"
  poll_interval_ms: 60000
```
