import grpc
import calc_pb2
import calc_pb2_grpc


def run():
    with grpc.insecure_channel("localhost:50051") as channel:
        grpc.channel_ready_future(channel).result(timeout=10)
        stub = calc_pb2_grpc.CalcStub(channel)
        a, b = 10, 5
        print("Connected to calculator service")
        print("-----------------------------------")
        print(f"{a} + {b} = {stub.Add(calc_pb2.AddRequest(a=a, b=b)).result}")
        print(f"{a} - {b} = {stub.Subtract(calc_pb2.SubtractRequest(a=a, b=b)).result}")
        print(f"{a} * {b} = {stub.Multiply(calc_pb2.MultiplyRequest(a=a, b=b)).result}")
        print(f"{a} / {b} = {stub.Divide(calc_pb2.DivideRequest(a=a, b=b)).result}")
        print("-----------------------------------")
        try:
            stub.Divide(calc_pb2.DivideRequest(a=10, b=0))
        except grpc.RpcError as error:
            print(f"Expected error caught: {error.details()}")


if __name__ == "__main__":
    run()
