from concurrent import futures

import grpc
import matching_pb2
import matching_pb2_grpc
from matching_server import MatchingServicer


def location(latitude, longitude):
    return matching_pb2.Location(latitude=latitude, longitude=longitude)


def main():
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=4))
    service = MatchingServicer(stream_delay=0)
    matching_pb2_grpc.add_MatchingServiceServicer_to_server(service, server)
    port = server.add_insecure_port("localhost:0")
    server.start()

    try:
        with grpc.insecure_channel(f"localhost:{port}") as channel:
            stub = matching_pb2_grpc.MatchingServiceStub(channel)
            stub.UpdateDriverLocation(
                matching_pb2.DriverLocation(
                    driver_id="driver-1",
                    current_location=location(-26.2041, 28.0473),
                    status="AVAILABLE",
                )
            )

            first = stub.RequestRide(
                matching_pb2.RideRequest(
                    rider_id="rider-1",
                    pickup=location(-26.2050, 28.0480),
                    dropoff=location(-26.1076, 28.0567),
                    passenger_count=1,
                )
            )
            assert first.status == "MATCHED"
            assert first.driver_id == "driver-1"

            second = stub.RequestRide(
                matching_pb2.RideRequest(
                    rider_id="rider-2",
                    pickup=location(-26.2050, 28.0480),
                    dropoff=location(-26.1076, 28.0567),
                    passenger_count=1,
                )
            )
            assert second.status == "PENDING", "a busy driver must not be double-booked"

            updates = list(
                stub.StreamRideStatus(
                    matching_pb2.RideStatusRequest(ride_id=first.ride_id, rider_id="rider-1")
                )
            )
            assert updates[0].status == "MATCHED"
            assert updates[-1].status == "COMPLETED"

            queued_updates = list(
                stub.StreamRideStatus(
                    matching_pb2.RideStatusRequest(
                        ride_id=second.ride_id, rider_id="rider-2"
                    )
                )
            )
            assert queued_updates[0].status == "MATCHED"
            assert queued_updates[-1].status == "COMPLETED"

            try:
                stub.RequestRide(
                    matching_pb2.RideRequest(
                        pickup=location(0, 0), dropoff=location(1, 1), passenger_count=1
                    )
                )
                raise AssertionError("missing rider ID should fail")
            except grpc.RpcError as error:
                assert error.code() == grpc.StatusCode.INVALID_ARGUMENT

        print(
            "Matching integration test passed: atomic claim, queue handoff, "
            "driver release, and streaming verified"
        )
    finally:
        server.stop(grace=None).wait()


if __name__ == "__main__":
    main()
