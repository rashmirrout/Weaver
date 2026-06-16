.PHONY: help build test test-race coverage bench test-chaos clean fmt lint docker-build docker-push install

help:
	@echo "Weaver Gateway - Available targets:"
	@echo ""
	@echo "  build           Build the weaver binary"
	@echo "  test            Run all tests"
	@echo "  test-race       Run tests with race detector"
	@echo "  coverage        Generate coverage report"
	@echo "  bench           Run benchmarks"
	@echo "  test-chaos      Run chaos engineering tests"
	@echo "  fmt             Format code"
	@echo "  lint            Run linter"
	@echo "  docker-build    Build Docker image"
	@echo "  docker-push     Push Docker image to registry"
	@echo "  clean           Remove build artifacts"
	@echo "  install         Install weaver binary"

build:
	@echo "Building weaver gateway..."
	CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o bin/weaver ./cmd/weaver
	@echo "✅ Build complete: bin/weaver"

test:
	@echo "Running tests..."
	go test -v -cover ./...

test-race:
	@echo "Running tests with race detector..."
	CGO_ENABLED=1 go test -race -v ./...

coverage:
	@echo "Generating coverage report..."
	go test -coverprofile=coverage.out ./...
	go tool cover -html=coverage.out -o coverage.html
	@echo "✅ Coverage report: coverage.html"

bench:
	@echo "Running benchmarks..."
	go test -bench=. -benchmem ./pkg/loadbalancer
	go test -bench=. -benchmem ./pkg/ratelimit
	go test -bench=. -benchmem ./pkg/reliability

test-chaos:
	@echo "Running chaos engineering tests..."
	go test -v -timeout=30s ./tests/chaos

fmt:
	@echo "Formatting code..."
	gofmt -s -w .
	goimports -w .

lint:
	@echo "Running linter..."
	golangci-lint run ./...

docker-build:
	@echo "Building Docker image..."
	docker build -t weaver-gateway:latest -f deploy/docker/Dockerfile .
	@echo "✅ Docker image built: weaver-gateway:latest"

docker-push:
	@echo "Pushing Docker image..."
	docker tag weaver-gateway:latest $(REGISTRY)/weaver-gateway:$(VERSION)
	docker push $(REGISTRY)/weaver-gateway:$(VERSION)

clean:
	@echo "Cleaning build artifacts..."
	rm -rf bin/ dist/ *.out *.html
	go clean ./...
	@echo "✅ Clean complete"

install: build
	@echo "Installing weaver..."
	cp bin/weaver $(GOPATH)/bin/
	@echo "✅ Installed to $(GOPATH)/bin/weaver"

.PHONY: k8s-deploy k8s-test k8s-clean

k8s-deploy:
	@echo "Deploying to Kubernetes..."
	kubectl apply -f deploy/kubernetes/weaver-deployment.yaml
	@echo "✅ Deployed to weaver namespace"

k8s-test:
	@echo "Testing Kubernetes deployment..."
	kubectl get pods -n weaver
	kubectl get svc -n weaver

k8s-clean:
	@echo "Removing Kubernetes deployment..."
	kubectl delete namespace weaver
	@echo "✅ Cleaned up"
