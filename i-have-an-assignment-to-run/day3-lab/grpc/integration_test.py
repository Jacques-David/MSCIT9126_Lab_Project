from concurrent import futures

import grpc
import calc_pb2
import calc_pb2_grpc
from server import CalcServicer


def main():
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=2))
    calc_pb2_grpc.add_CalcServicer_to_server(CalcServicer(), server)
    port = server.add_insecure_port("localhost:0")
    server.start()
    try:
        with grpc.insecure_channel(f"localhost:{port}") as channel:
            stub = calc_pb2_grpc.CalcStub(channel)
            assert stub.Add(calc_pb2.AddRequest(a=10, b=5)).result == 15
            assert stub.Subtract(calc_pb2.SubtractRequest(a=10, b=5)).result == 5
            assert stub.Multiply(calc_pb2.MultiplyRequest(a=10, b=5)).result == 50
            assert stub.Divide(calc_pb2.DivideRequest(a=10, b=5)).result == 2
            try:
                stub.Divide(calc_pb2.DivideRequest(a=10, b=0))
                raise AssertionError("division by zero should fail")
            except grpc.RpcError as error:
                assert error.code() == grpc.StatusCode.INVALID_ARGUMENT
                assert error.details() == "Division by zero"
        print("gRPC integration test passed: all calculator RPCs verified")
    finally:
        server.stop(grace=None).wait()


if __name__ == "__main__":
    main()
