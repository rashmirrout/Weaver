# Contributing to Weaver

Thank you for your interest in contributing to Weaver! We welcome contributions from the community.

## Getting Started

1. **Fork the repository** on GitHub
2. **Clone your fork** locally:
   ```bash
   git clone https://github.com/YOUR_USERNAME/weaver.git
   cd weaver
   ```
3. **Add upstream remote**:
   ```bash
   git remote add upstream https://github.com/dashfabric/weaver.git
   ```
4. **Create a feature branch**:
   ```bash
   git checkout -b feature/your-feature-name
   ```

## Development Setup

### Prerequisites
- Go 1.21 or later
- Docker & Docker Compose (for testing)
- Kubernetes 1.20+ (for K8s deployment testing)

### Building

```bash
# Build the gateway binary
make build

# Run tests
make test

# Run with race detector
make test-race

# Generate coverage report
make coverage

# Run benchmarks
make bench

# Run chaos engineering tests
make test-chaos
```

## Code Guidelines

### Style
- Follow Go conventions (use `gofmt`, `go vet`)
- Use meaningful variable and function names
- Keep functions small and focused
- Add comments for exported functions and packages

### Testing
- Write tests for all new code
- Aim for >90% code coverage
- Use table-driven tests for multiple scenarios
- Use property-based tests for algorithms
- Include integration tests for components

### Commits
- Write clear, descriptive commit messages
- Reference issues when applicable (e.g., "Fixes #123")
- Keep commits focused and atomic
- Sign commits if possible (GPG)

### Pull Requests
1. **Update from main**:
   ```bash
   git fetch upstream
   git rebase upstream/main
   ```

2. **Push to your fork**:
   ```bash
   git push origin feature/your-feature-name
   ```

3. **Create PR on GitHub** with:
   - Clear title and description
   - Reference to related issues
   - Summary of changes
   - Test plan

4. **Address review feedback** and update PR

## Testing Requirements

Before submitting a PR, ensure:

- [ ] All tests pass: `make test`
- [ ] No race conditions: `make test-race`
- [ ] Coverage >90%: `make coverage`
- [ ] Code style: `make fmt lint`
- [ ] Benchmarks stable: `make bench`

## Documentation

- Update README.md if adding features
- Add examples for new functionality
- Update CHANGELOG.md with your changes
- Include inline code comments for complex logic

## Reporting Bugs

Found a bug? Please create an issue with:
- Clear title and description
- Steps to reproduce
- Expected vs actual behavior
- Environment details (OS, Go version, etc.)
- Relevant logs or error messages

## Feature Requests

Proposing a new feature? Create an issue with:
- Clear use case and motivation
- Proposed solution (if any)
- Alternative approaches considered
- Impact on existing features

## Community

- **Discussions**: Use GitHub Discussions for questions
- **Issues**: Bug reports and feature requests
- **Code of Conduct**: See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)

## License

By contributing to Weaver, you agree that your contributions will be licensed under the MIT License.

Thank you for contributing! 🎉
