#!/usr/bin/env python3
import socket, struct, threading
from datetime import datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

IP = "192.168.56.10"

def stamp(message):
    print(f"{datetime.now().isoformat(timespec='seconds')} {message}", flush=True)

def dns():
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.bind(("0.0.0.0", 53))
    stamp("DNS listening on UDP/53")
    while True:
        data, addr = s.recvfrom(4096)
        try:
            p, labels = 12, []
            while data[p]:
                n = data[p]; p += 1
                labels.append(data[p:p+n].decode(errors="replace")); p += n
            p += 1
            qtype = struct.unpack("!H", data[p:p+2])[0]
            question = data[12:p+4]
            name = ".".join(labels)
            answer = b""
            if qtype == 1:
                answer = b"\xc0\x0c" + struct.pack("!HHIH", 1, 1, 60, 4) + socket.inet_aton(IP)
            header = data[:2] + b"\x81\x80" + struct.pack("!HHHH", 1, bool(answer), 0, 0)
            s.sendto(header + question + answer, addr)
            stamp(f"DNS {name} type={qtype} from={addr[0]}")
        except Exception as e:
            stamp(f"DNS error {e}")

class HTTP(BaseHTTPRequestHandler):
    def do_GET(self):
        stamp(f"HTTP GET host={self.headers.get('Host')} path={self.path} from={self.client_address[0]}")
        body = b'{"status":"ok","lab":"isolated"}\n'
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)
    def log_message(self, *_):
        pass

threading.Thread(target=dns, daemon=True).start()
stamp("HTTP listening on TCP/80")
ThreadingHTTPServer(("0.0.0.0", 80), HTTP).serve_forever()
