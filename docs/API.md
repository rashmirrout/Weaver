# API Reference

## gRPC Service: Weaver

The Weaver gateway exposes a gRPC service for request forwarding.

### Service Definition

```protobuf
service Weaver {
  // Forward a request to an available backend replica
  rpc Forward(Request) returns (Response);
  
  // Get gateway status and health information
  rpc GetStatus(StatusRequest) returns (StatusResponse);
}
```

### Messages

#### Request

```protobuf
message Request {
  string request_id = 1;           // Unique request ID
  string method = 2;               // HTTP method (GET, POST, etc.)
  string path = 3;                 // Request path
  map<string, string> headers = 4; // HTTP headers
  bytes payload = 5;               // Request body
  string client_ip = 6;            // Client IP address
  int32 timeout_ms = 7;            // Request timeout in milliseconds
  string trace_id = 8;             // Trace ID for correlation
}
```

#### Response

```protobuf
message Response {
  int32 status_code = 1;            // HTTP status code
  map<string, string> headers = 2;  // Response headers
  bytes payload = 3;                // Response body
  int32 latency_ms = 4;             // Request latency
  string replica_name = 5;          // Replica that handled request
  string error_message = 6;         // Error message if failed
}
```

#### StatusRequest

```protobuf
message StatusRequest {
  bool include_replicas = 1;  // Include replica details
  bool include_metrics = 2;   // Include metrics
}
```

#### StatusResponse

```protobuf
message StatusResponse {
  string status = 1;                              // HEALTHY, DEGRADED, UNHEALTHY
  int32 total_replicas = 2;                       // Total replica count
  int32 healthy_replicas = 3;                     // Healthy replica count
  repeated ReplicaStatus replicas = 4;            // Per-replica status
  map<string, int64> metrics = 5;                 // Metrics
}

message ReplicaStatus {
  string name = 1;                  // Replica name
  string address = 2;               // Replica address
  bool healthy = 3;                 // Health status
  string circuit_breaker_state = 4; // CB state (CLOSED/OPEN/HALF_OPEN)
  int64 active_connections = 5;     // Active connections
  int64 request_count = 6;          // Total requests processed
}
```

### Error Handling

#### Standard Errors

- `UNAVAILABLE` (14): No healthy replicas available
- `RESOURCE_EXHAUSTED` (8): Rate limit exceeded
- `DEADLINE_EXCEEDED` (4): Request timeout
- `INTERNAL` (13): Circuit breaker open or internal error
- `INVALID_ARGUMENT` (3): Invalid request format

#### Error Details

Errors include details about the failure:

```
{
  "code": 14,
  "message": "Service Unavailable",
  "details": {
    "healthy_replicas": 0,
    "total_replicas": 5,
    "reason": "all_replicas_unhealthy"
  }
}
```

## HTTP REST API

### Health Check Endpoint

**GET** `/health`

Returns health status as JSON.

**Response:**
```json
{
  "status": "healthy",
  "healthy_replicas": 5,
  "total_replicas": 5,
  "uptime_seconds": 3600
}
```

**Status Codes:**
- `200`: Healthy
- `503`: Unhealthy or all replicas down

### Metrics Endpoint

**GET** `/metrics`

Returns Prometheus metrics in text format.

**Key Metrics:**
- `requests_total` - Total requests by status, method, replica
- `requests_duration_seconds` - Request latency histogram
- `errors_total` - Error count by type
- `replicas_healthy` - Number of healthy replicas
- `circuit_breaker_state` - CB state (0=CLOSED, 1=OPEN, 2=HALF_OPEN)
- `rate_limit_exceeded_total` - Rate limit violations

**Example:**
```
# HELP requests_total Total forwarded requests
# TYPE requests_total counter
requests_total{method="GET",status="200",replica="backend-1"} 1024
requests_total{method="POST",status="200",replica="backend-2"} 512
```

## Client Examples

### Go Client

```go
import (
  "context"
  "github.com/dashfabric/weaver/pkg/gateway"
  "google.golang.org/grpc"
)

func main() {
  conn, err := grpc.Dial("localhost:5000")
  defer conn.Close()
  
  client := gateway.NewWeaverClient(conn)
  
  resp, err := client.Forward(context.Background(), &gateway.Request{
    RequestId: "req-123",
    Method:    "GET",
    Path:      "/api/users",
    ClientIp:  "192.168.1.1",
    TimeoutMs: 5000,
  })
}
```

### Python Client

```python
import grpc
from weaver import weaver_pb2, weaver_pb2_grpc

channel = grpc.insecure_channel('localhost:5000')
stub = weaver_pb2_grpc.WeaverStub(channel)

response = stub.Forward(weaver_pb2.Request(
    request_id='req-123',
    method='GET',
    path='/api/users',
    client_ip='192.168.1.1',
    timeout_ms=5000,
))
```

### cURL (REST Health Check)

```bash
# Health check
curl http://localhost:5000/health

# Metrics
curl http://localhost:9090/metrics
```

## Circuit Breaker States

### CLOSED
- Normal operation
- All requests forwarded
- Failures tracked

### OPEN
- Too many failures detected
- Requests rejected immediately
- Waiting for timeout before recovery

### HALF_OPEN
- Testing recovery
- Limited requests allowed (probes)
- Transitions based on probe success/failure

## Rate Limiting

Rate limiting is enforced across 4 dimensions:

1. **Global**: Limit across all clients
2. **Per-Client**: Limit per authenticated client
3. **Per-IP**: Limit per source IP
4. **Per-Tenant**: Limit per tenant (if multi-tenant)

All dimensions are enforced independently.

## Authentication Methods

### Bearer Token

Pass in `Authorization` header:
```
Authorization: Bearer <token>
```

### JWT (OpenID Connect)

JWT tokens are validated using OIDC provider.

Header:
```
Authorization: Bearer <jwt-token>
```

### API Key

Pass as custom header:
```
X-API-Key: <api-key>
```

### mTLS

Client certificate is validated. No header required.

## Tracing

Trace context is propagated via:
- `X-Trace-ID` header
- `X-Span-ID` header
- `X-Parent-Span-ID` header

These are automatically added to outbound requests for distributed tracing.

## Configuration API

Configuration can be reloaded dynamically via:

**POST** `/config/reload`

Triggers configuration reload without downtime.

## Troubleshooting

### High Latency
Check `/metrics` for:
- `requests_duration_seconds_p99` - Should be <100ms
- `circuit_breaker_state{state="OPEN"}` - Check for open CBs

### High Error Rate
Check for:
- Rate limit violations: `rate_limit_exceeded_total`
- Unhealthy replicas: `replicas_healthy < total_replicas`
- Circuit breaker open: `circuit_breaker_state == 1`

### Connection Refused
- Check gateway is running: `curl http://localhost:5000/health`
- Verify port is correct (default: 5000)
- Check firewall rules
