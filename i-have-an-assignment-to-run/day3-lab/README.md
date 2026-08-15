# Day 3 Distributed Systems and Middleware Lab

Corrected, Windows CMD-compatible implementations of the Git workflow, Java RMI,
Python gRPC calculator, and ride-matching exercises.

## Prerequisites

- Git 2.28+
- Microsoft OpenJDK 17+
- Python 3.10+
- `grpcio` and `grpcio-tools`

The tutorial uses `git init -b main`, which requires Git 2.28 or newer. On older Git versions, use `git init` followed by `git branch -M main`.

## Setup

```cmd
setup.cmd
```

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

## Ride-matching service

```cmd
matching-service\run-matching-demo.cmd
```

This corrected implementation makes driver selection and reservation atomic, validates inputs,
prevents double-booking, releases drivers after completed rides, hands the driver to the next
queued request, and tests status streaming.

## Git workflow demonstration

```cmd
git-workflow-demo\run-git-workflow-demo.cmd
```

The demo creates a disposable repository under `work\` and verifies branching, fast-forward and conflict merges, a real rebase, local hooks, and an automated `git bisect` regression search.

## Verify all executable labs

```cmd
verify-all.cmd
```

## Presentation command launcher

```cmd
presentation-demo.cmd check
presentation-demo.cmd git
presentation-demo.cmd rmi
presentation-demo.cmd grpc
presentation-demo.cmd matching
presentation-demo.cmd all
```
