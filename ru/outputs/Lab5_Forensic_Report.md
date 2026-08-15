# Lab 5 - Digital Forensics Investigation Report

## 1. Executive Summary

This investigation used a clearly labeled benign substitute disk image because the instructor-provided `evidence.dd` and `memory.img` were unavailable. The disk image was analyzed with The Sleuth Kit and correlated with the existing Windows registry, ProcMon, checkpoint, console, and network evidence from the teaching sample.

The evidence confirms simulated Run-key persistence, creation of `calc.exe`, and an HTTP beacon to `c2.example-test.local`. A deleted ext4 inode was identified, but its contents were not recoverable because the inode data pointers had been cleared. A ZIP archive was successfully recovered by signature carving. No data exfiltration or real malware execution was observed.

## 2. Evidence and Chain of Custody

| Evidence | Purpose | SHA-256 |
|---|---|---|
| `evidence.dd` | Benign substitute disk image | `4e09d83f7bef8533f3775a886a043c14d91341fd7b0db9afd97f32dddcc361a1` |
| `network_lab.pcap` | Isolated DNS/HTTP capture | `da65dd5df78d990861b16d0139c43fe07ed01d4712884c3b3d532ff50b515d02` |
| `baseline.pml` | ProcMon activity capture | `1d3f115e6691e69caef2d59bc676b784bda14488594fd694b406f4686a8d75eb` |
| `registry.txt` | Direct persistence query | `2e3f29b7652a327b2f7da12648ddd84f35910abb99faed1e76b08a6defe50a92` |
| `sim_sample.py` | Benign teaching sample | `a3765d53baf3e3f5ae2de14c0610751e6e1ea88f0a9d8b25002d3ddcee92c449` |

- Analyst: Student
- Analysis date: 2026-08-11
- Isolation: Hyper-V host-only switch `MalwareLab-HostOnly`
- Integrity result: Kali-generated evidence hashes match the host manifests.

## 3. Methodology

1. Calculated SHA-256 hashes before analysis.
2. Examined the partition table with `mmls`.
3. Listed filesystem and deleted entries with `fls`.
4. Generated a bodyfile and CSV timeline with `fls` and `mactime`.
5. Attempted deleted-file extraction with `icat`.
6. Carved an embedded ZIP using its file signatures because `foremost` was unavailable.
7. Correlated disk artifacts with registry, ProcMon, console, checkpoint, YARA, and PCAP evidence.

## 4. Key Findings

### 4.1 Disk and Filesystem

- DOS partition table detected.
- Linux partition type `0x83` begins at sector `2048` and contains `65,536` sectors.
- Relevant files include `incident_notes.txt`, `network_summary.tsv`, `registry_export.txt`, and `evidence_bundle.zip`.
- Deleted inode `22` appears as `$OrphanFiles/OrphanFile-22` with zero length.
- `icat` could not recover the deleted contents because ext4 cleared the inode data pointers.
- One valid ZIP was carved at byte `9,969,664`, size `231` bytes.

### 4.2 Process Activity

- Interpreter: `python.exe` executing `sim_sample.py`.
- Child process: `calc.exe`.
- No evidence of a hidden or injected process was established.

### 4.3 Persistence

```text
HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run
SystemHelper = C:\Windows\Temp\svchost.exe
```

The value resembles a Windows system binary path but was written only as a simulated persistence marker; no executable was placed there.

### 4.4 Network Activity

- Source: `192.168.56.20`
- Isolated destination: `192.168.56.10`
- DNS: `c2.example-test.local`
- HTTP: `GET /beacon?id=42`
- Response: HTTP `200` from the isolated simulator
- No Internet destination or data-exfiltration behavior was observed.

### 4.5 Memory Evidence

WinPmem loaded its signed driver but could not query memory geometry in this Hyper-V guest. The raw images required for Volatility were therefore unavailable. Hyper-V standard checkpoints named `Lab4 - Memory Before Execution` and `Lab4 - Memory After Execution` preserve the before/after VM memory state, but they are not claimed to be Volatility-compatible raw images.

## 5. Reconstructed Timeline

| Order | Event |
|---|---|
| 1 | `sim_sample.py` started in the isolated Windows VM. |
| 2 | `SystemHelper` Run-key persistence value was written. |
| 3 | `calc.exe` was launched as a child process. |
| 4 | At guest-recorded time `2026-08-11 08:14:57`, DNS queried `c2.example-test.local`. |
| 5 | The sample sent `GET /beacon?id=42` and received HTTP 200 locally. |
| 6 | The sample exited; no exfiltration followed. |

## 6. Indicators of Compromise

- SHA-256: `a3765d53baf3e3f5ae2de14c0610751e6e1ea88f0a9d8b25002d3ddcee92c449`
- Domain: `c2.example-test.local`
- URL: `http://c2.example-test.local/beacon?id=42`
- Registry value: `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run\SystemHelper`
- Registry data: `C:\Windows\Temp\svchost.exe`
- Child process: `calc.exe`

## 7. Conclusion and Recommendations

Static and dynamic evidence agree on the sample's three simulated behaviors: persistence, child-process creation, and an HTTP beacon. Monitor machine-wide Run-key writes, correlate script interpreters with unusual child processes, alert on the listed domain and path, retain validated hashes, and perform all future executions only in a reverted host-only VM.

## 8. Limitations

- `evidence.dd` is a benign substitute, not instructor evidence.
- No raw `memory.img` was available, so Volatility process, injection, network, and hive plugins were not run.
- No instructor `wannacry.pcap` was available; no WannaCry infection is claimed.
