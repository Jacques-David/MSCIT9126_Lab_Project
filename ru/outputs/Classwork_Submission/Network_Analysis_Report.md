# Isolated Network Analysis Report

## Sample

- Filename: `sim_sample.py`
- SHA-256: `a3765d53baf3e3f5ae2de14c0610751e6e1ea88f0a9d8b25002d3ddcee92c449`
- Source VM: `Win-Sandbox` (`192.168.56.20`)
- Simulator VM: `Kali-Analyst` (`192.168.56.10`)
- Network: Hyper-V host-only switch `MalwareLab-HostOnly`

## Confirmed Network Activity

At `2026-08-11T08:14:57-04:00`, the Windows analysis VM queried DNS for `c2.example-test.local`. The isolated DNS simulator returned `192.168.56.10`. The sample then sent this request:

```text
GET /beacon?id=42 HTTP/1.1
Host: c2.example-test.local
```

The isolated HTTP simulator returned status `200` with a local JSON response. No Internet destination was contacted.

## Network Indicators

| Type | Value |
|---|---|
| Domain | `c2.example-test.local` |
| Protocol | DNS over UDP/53 |
| Protocol | HTTP over TCP/80 |
| Method | `GET` |
| Path | `/beacon` |
| Query | `id=42` |
| Full URL | `http://c2.example-test.local/beacon?id=42` |
| Source | `192.168.56.20` |
| Isolated destination | `192.168.56.10` |

## Evidence

| File | Purpose | SHA-256 |
|---|---|---|
| `network_lab.pcap` | Full packet capture | `da65dd5df78d990861b16d0139c43fe07ed01d4712884c3b3d532ff50b515d02` |
| `network-simulator.log` | DNS and HTTP application log | `315f9b83306c251fc05574d368d8fb287ebce2e21457fe955f6ada6d583b9c5b` |
| `network_summary.tsv` | TShark DNS/HTTP extraction | `938cc34b9334a85191c67e22d2560255e01ffde9fd78bcc6f97246f035711a03` |

The guest-generated hashes match the host evidence manifest.

## Method and Limitation

FakeNet-NG could not start because its Kali virtual environment was incomplete after an interrupted package installation. A standard-library Python DNS/HTTP simulator was used instead. It provided only the services required by this benign teaching sample, while `tcpdump` and TShark independently captured and extracted the traffic. This substitution does not alter the confirmed DNS name, HTTP host, method, path, query, source, or destination recorded in the PCAP.

## Conclusion

The network behavior is consistent with a simulated command-and-control beacon. It is attributable to the teaching sample because the unique domain, path, and query match the reviewed source code and occur together at the execution time.
