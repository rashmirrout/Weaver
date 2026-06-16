# Architecture Overview

## System Design

Weaver is a production-grade application gateway with:
- **Advanced load balancing** (8 strategies)
- **Service discovery** (5 methods)
- **Reliability patterns** (circuit breaker, retry, timeout)
- **Security** (authentication, authorization, TLS/mTLS)
- **Observability** (metrics, logging, tracing)

## Request Flow

```
┌─────────────────────────────────────────────────────┐
│                 Client Request                      │
└────────┬────────────────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────────────────┐
│  Auth Filter                                        │
│  - Validate credentials (Bearer/JWT/API Key/mTLS)  │
│  - Extract user/scope information                  │
└────────┬────────────────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────────────────┐
│  Rate Limiter                                       │
│  - Multi-dimensional (Global, Client, IP, Tenant)  │
│  - Token bucket algorithm                          │
│  - Reject if limit exceeded                        │
└────────┬────────────────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────────────────┐
│  Load Balancer                                      │
│  - Select replica based on strategy                │
│  - 8 strategies: RR, LC, Weighted, etc.            │
│  - Update active connection count                  │
└────────┬────────────────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────────────────┐
│  Circuit Breaker Check                              │
│  - Check if replica is available                   │
│  - CLOSED: allow request                           │
│  - OPEN: fail fast, wait for timeout               │
│  - HALF_OPEN: allow probe request                  │
└────────┬────────────────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────────────────┐
│  Retry Loop                                         │
│  - Send request to replica                         │
│  - Exponential backoff on failure                  │
│  - Respect global timeout                          │
│  - Record success/failure to circuit breaker       │
└────────┬────────────────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────────────────┐
│  Health Monitor                                     │
│  - Background health checks                        │
│  - TCP, HTTP, gRPC, or custom                      │
│  - State machine: HEALTHY ↔ UNHEALTHY              │
│  - Panic mode: accept any when all unhealthy       │
└────────┬────────────────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────────────────┐
│  Service Discovery                                  │
│  - Watch for topology changes                      │
│  - Support: Static, etcd, Consul, K8s, DNS SRV     │
│  - Update replica list in real-time                │
└────────┬────────────────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────────────────┐
│  Observability                                      │
│  - Record metrics (Prometheus)                     │
│  - Emit logs (JSON structured)                     │
│  - Create traces (Jaeger)                          │
│  - Propagate context (TraceID, SpanID)             │
└─────────────────────────────────────────────────────┘
```

## Component Architecture

### Gateway (pkg/gateway)
- Core request routing logic
- Replica management
- Request context tracking
- Load distribution tracking

### Load Balancer (pkg/loadbalancer)
- 8 selection strategies
- Active connection tracking
- O(1) to O(n) complexity options

### Service Discovery (pkg/discovery)
- 5 discovery methods
- Watch-based updates
- Replica health filtering

### Health Monitoring (pkg/health)
- Parallel health checks
- State machine (HEALTHY/UNHEALTHY)
- Panic mode fallback

### Reliability (pkg/reliability)
- Circuit breaker (3 states)
- Exponential backoff retry
- Timeout management

### Rate Limiting (pkg/ratelimit)
- Token bucket implementation
- Multi-dimensional enforcement
- Per-dimension tracking

### Authentication (pkg/auth)
- 4 auth methods
- RBAC authorization
- Token validation

### Observability (pkg/observability)
- Prometheus metrics (20+)
- Jaeger tracing
- Structured JSON logging

### Plugins (pkg/plugins)
- Dynamic plugin loading
- Component registry
- Extension points

## Performance Characteristics

| Component | Latency | Concurrency |
|-----------|---------|-------------|
| LB Selection | 0.5-1.2µs | Lock-free/RWMutex |
| Rate Limiting | <0.5µs | Atomic operations |
| Circuit Breaker | <0.5µs | RWMutex |
| Auth | <0.5µs | RWMutex |
| Health Check | ~5ms | Background goroutines |
| Discovery | Variable | Watch-based |

## Deployment Models

### Kubernetes
- StatefulSet with 3+ replicas
- Horizontal Pod Autoscaling (HPA)
- Pod Disruption Budget (PDB)
- ConfigMap for configuration

### Docker
- Multi-stage Dockerfile
- Alpine-based runtime
- Non-root execution
- Health checks

### Standalone
- Single binary deployment
- Static configuration
- Manual management

## State Management

### Service State
- Replica health status (HEALTHY/UNHEALTHY)
- Active connection count
- Error rate tracking
- Metrics (latency, throughput)

### Circuit Breaker State
- Per-replica state (CLOSED/OPEN/HALF_OPEN)
- Failure counter
- Success counter
- Last failure timestamp

### Discovery State
- Replica topology
- Watch status
- Cache consistency
- Update frequency

## Thread Safety

All components are protected by appropriate synchronization:
- **Atomic operations**: High-frequency, lock-free (load counters)
- **RWMutex**: Medium-frequency access (configuration, auth)
- **Channels**: Message passing (discovery watch)
- **Goroutines**: Background work (health checks)

## Fault Tolerance

### Replica Failure
- Circuit breaker opens
- Traffic redirected to healthy replicas
- Automatic recovery on success

### Network Partition
- Timeout triggers circuit breaker
- Half-open state allows probes
- Graceful degradation

### All Replicas Down
- Panic mode: send to any replica
- Error response to client
- Automatic recovery when replica comes back

### Configuration Changes
- Dynamic reload (discovery)
- No dropped requests
- Seamless rebalancing

## Extension Points

### Custom Load Balancer
- Implement `LoadBalancer` interface
- Register via plugin system
- Use at runtime

### Custom Discovery
- Implement `Discovery` interface
- Watch for topology changes
- Support any service catalog

### Custom Health Checker
- Implement `HealthChecker` interface
- Return health status and latency
- Support any health protocol

### Custom Authentication
- Implement `Authenticator` interface
- Validate credentials
- Extract user information

## Scalability

### Horizontal Scaling
- Stateless design
- Independent replicas
- Shared backend topology
- Automatic load balancing

### Vertical Scaling
- Efficient memory usage (~500MB for 10k connections)
- CPU-friendly algorithms
- Lock-free where possible
- Minimal allocations in hot paths

### Network Scaling
- Supports 100k+ rps per instance
- Connection pooling
- Batch processing
- Adaptive timeouts
