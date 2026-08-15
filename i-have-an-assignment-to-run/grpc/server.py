import logging
from concurrent import futures

import grpc
import calc_pb2
import calc_pb2_grpc

logging.basicConfig(level=logging.INFO)


class CalcServicer(calc_pb2_grpc.CalcServicer):
    def Add(self, request, context):
        logging.info("Add called: %s + %s", request.a, request.b)
        return calc_pb2.AddReply(result=request.a + request.b)

    def Subtract(self, request, context):
        logging.info("Subtract called: %s - %s", request.a, request.b)
        return calc_pb2.SubtractReply(result=request.a - request.b)

    def Multiply(self, request, context):
        logging.info("Multiply called: %s * %s", request.a, request.b)
        return calc_pb2.MultiplyReply(result=request.a * request.b)

    def Divide(self, request, context):
        logging.info("Divide called: %s / %s", request.a, request.b)
        if request.b == 0:
            context.abort(grpc.StatusCode.INVALID_ARGUMENT, "Division by zero")
        return calc_pb2.DivideReply(result=request.a // request.b)


def serve():
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=10))
    calc_pb2_grpc.add_CalcServicer_to_server(CalcServicer(), server)
    server.add_insecure_port("[::]:50051")
    server.start()
    logging.info("Server started on port 50051")
    server.wait_for_termination()


if __name__ == "__main__":
    serve()
