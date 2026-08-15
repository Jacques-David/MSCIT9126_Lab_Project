import math
import threading
import time
import uuid
from collections import deque
from concurrent import futures

import grpc
import matching_pb2
import matching_pb2_grpc


class MatchingServicer(matching_pb2_grpc.MatchingServiceServicer):
    """Thread-safe in-memory teaching implementation of ride matching."""

    VALID_DRIVER_STATUSES = {"AVAILABLE", "BUSY", "OFFLINE"}

    def __init__(self, stream_delay=0.05):
        self.drivers = {}
        self.active_rides = {}
        self.pending_requests = deque()
        self._lock = threading.RLock()
        self._stream_delay = stream_delay

    def UpdateDriverLocation(self, request, context):
        if not request.driver_id:
            context.abort(grpc.StatusCode.INVALID_ARGUMENT, "Missing driver ID")
        if request.status not in self.VALID_DRIVER_STATUSES:
            context.abort(grpc.StatusCode.INVALID_ARGUMENT, "Invalid driver status")
        self._validate_location(request.current_location, context)

        with self._lock:
            driver = self.drivers.get(request.driver_id)
            if driver and driver.get("current_ride_id") and request.status != "BUSY":
                context.abort(
                    grpc.StatusCode.FAILED_PRECONDITION,
                    "A matched driver remains BUSY until the ride completes",
                )
            if driver is None:
                driver = {"driver_id": request.driver_id}
                self.drivers[request.driver_id] = driver
            driver.update(
                latitude=request.current_location.latitude,
                longitude=request.current_location.longitude,
                status=request.status,
            )
        return matching_pb2.Empty()

    def RequestRide(self, request, context):
        if not request.rider_id:
            context.abort(grpc.StatusCode.INVALID_ARGUMENT, "Missing rider ID")
        if request.passenger_count < 1:
            context.abort(grpc.StatusCode.INVALID_ARGUMENT, "Passenger count must be positive")
        self._validate_location(request.pickup, context)
        self._validate_location(request.dropoff, context)

        ride_id = f"ride_{uuid.uuid4().hex[:12]}"
        with self._lock:
            driver = self._find_nearest_available_driver(request.pickup)
            ride = {
                "rider_id": request.rider_id,
                "status": "PENDING",
                "pickup": (request.pickup.latitude, request.pickup.longitude),
                "dropoff": (request.dropoff.latitude, request.dropoff.longitude),
            }

            if driver is None:
                self.pending_requests.append(ride_id)
                self.active_rides[ride_id] = ride
                return matching_pb2.RideResponse(ride_id=ride_id, status="PENDING")

            # Finding and reserving happen under one lock, preventing double booking.
            driver["status"] = "BUSY"
            driver["current_ride_id"] = ride_id
            ride.update(driver_id=driver["driver_id"], status="MATCHED")
            self.active_rides[ride_id] = ride
            return matching_pb2.RideResponse(
                ride_id=ride_id,
                status="MATCHED",
                driver_id=driver["driver_id"],
                estimated_arrival_time=60,
            )

    def StreamRideStatus(self, request, context):
        with self._lock:
            ride = self.active_rides.get(request.ride_id)
            if ride is None:
                context.abort(grpc.StatusCode.NOT_FOUND, "Ride not found")
            if ride["rider_id"] != request.rider_id:
                context.abort(grpc.StatusCode.PERMISSION_DENIED, "Ride belongs to another rider")
            initial_status = ride["status"]

        yield self._status_message(request.ride_id, initial_status, 120)
        if initial_status == "PENDING":
            return

        statuses = ["EN_ROUTE_TO_PICKUP", "PICKED_UP", "IN_TRANSIT", "COMPLETED"]
        for index, status in enumerate(statuses):
            if not context.is_active():
                return
            with self._lock:
                self.active_rides[request.ride_id]["status"] = status
                if status == "COMPLETED":
                    self._release_driver_and_match_next(request.ride_id)
            yield self._status_message(request.ride_id, status, max(0, 90 - index * 30))
            time.sleep(self._stream_delay)

    def _release_driver_and_match_next(self, completed_ride_id):
        completed_ride = self.active_rides[completed_ride_id]
        driver = self.drivers.get(completed_ride.get("driver_id"))
        if driver is None or driver.get("current_ride_id") != completed_ride_id:
            return

        driver["status"] = "AVAILABLE"
        driver.pop("current_ride_id", None)
        while self.pending_requests:
            pending_ride_id = self.pending_requests.popleft()
            pending_ride = self.active_rides.get(pending_ride_id)
            if pending_ride is None or pending_ride["status"] != "PENDING":
                continue
            pending_ride.update(driver_id=driver["driver_id"], status="MATCHED")
            driver["status"] = "BUSY"
            driver["current_ride_id"] = pending_ride_id
            break

    def _status_message(self, ride_id, status, remaining):
        with self._lock:
            ride = self.active_rides[ride_id]
            driver = self.drivers.get(ride.get("driver_id"), {})
            location = matching_pb2.Location(
                latitude=driver.get("latitude", 0.0),
                longitude=driver.get("longitude", 0.0),
            )
        return matching_pb2.RideStatus(
            ride_id=ride_id,
            status=status,
            driver_location=location,
            estimated_time_remaining=remaining,
        )

    def _find_nearest_available_driver(self, pickup):
        available = [driver for driver in self.drivers.values() if driver["status"] == "AVAILABLE"]
        if not available:
            return None
        return min(
            available,
            key=lambda driver: self._haversine_distance(
                pickup.latitude,
                pickup.longitude,
                driver["latitude"],
                driver["longitude"],
            ),
        )

    @staticmethod
    def _validate_location(location, context):
        if not (-90 <= location.latitude <= 90 and -180 <= location.longitude <= 180):
            context.abort(grpc.StatusCode.INVALID_ARGUMENT, "Invalid latitude or longitude")

    @staticmethod
    def _haversine_distance(lat1, lon1, lat2, lon2):
        radius_km = 6371.0
        lat1, lon1, lat2, lon2 = map(math.radians, (lat1, lon1, lat2, lon2))
        delta_lat = lat2 - lat1
        delta_lon = lon2 - lon1
        value = (
            math.sin(delta_lat / 2) ** 2
            + math.cos(lat1) * math.cos(lat2) * math.sin(delta_lon / 2) ** 2
        )
        return radius_km * 2 * math.atan2(math.sqrt(value), math.sqrt(1 - value))


def serve():
    server = grpc.server(futures.ThreadPoolExecutor(max_workers=10))
    matching_pb2_grpc.add_MatchingServiceServicer_to_server(MatchingServicer(), server)
    server.add_insecure_port("[::]:50052")
    server.start()
    print("Matching service started on port 50052")
    server.wait_for_termination()


if __name__ == "__main__":
    serve()
