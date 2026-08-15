# Day 3 Distributed Systems and Middleware Lab

Corrected, Windows CMD-compatible implementations of the Java RMI and Python gRPC calculator exercises.

## Prerequisites

- Git 2.20+
- Microsoft OpenJDK 17+
- Python 3.6+
- `grpcio` and `grpcio-tools`

## gRPC

```cmd
python -m venv .venv
.venv\Scripts\python -m pip install grpcio grpcio-tools
grpc\run-grpc.cmd
```

## Java RMI

```cmd
java-rmi\run-rmi.cmd
```

The RMI client tests all four calculator operations and the expected division-by-zero exception. The gRPC integration test verifies the same behavior and the `INVALID_ARGUMENT` status response.
