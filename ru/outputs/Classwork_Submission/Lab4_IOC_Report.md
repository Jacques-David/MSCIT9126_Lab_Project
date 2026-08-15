# Lab 4 - Dynamic Malware Analysis Report

## Sample Information

- Filename: `sim_sample.py`
- File type: Python script
- SHA-256: `a3765d53baf3e3f5ae2de14c0610751e6e1ea88f0a9d8b25002d3ddcee92c449`
- Analysis date: 2026-08-10 to 2026-08-11
- Safety status: The sample was executed only in the isolated Hyper-V Windows VM. It was not executed on the physical host.

## Static Behavior Summary

Source review shows that the script attempts to:

1. Write a persistence value named `SystemHelper` to the machine-wide Windows Run key.
2. Launch `calc.exe` as a child process.
3. Request `http://c2.example-test.local/beacon?id=42`.

All three behaviors were confirmed during isolated dynamic runs. The initial run failed at DNS resolution because no simulator was active. A later host-only network capture successfully resolved the teaching domain and returned HTTP status `200` from the isolated Kali simulator.

## Indicators of Compromise

### Network Indicators

- Domain: `c2.example-test.local`
- Scheme: `http`
- URL path: `/beacon`
- Query parameter: `id=42`

### Host Indicators

- Registry key: `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run`
- Registry value name: `SystemHelper`
- Registry value data: `C:\Windows\Temp\svchost.exe`
- Child process: `calc.exe`

## YARA Rule

The rule was executed in Kali and matched all four intended marker strings in `sim_sample.py`.

```yara
rule Sim_Sample_Marker {
    meta:
        description = "Detects the teaching sample sim_sample.py"
        author = "Student"
        date = "2026-08-09"

    strings:
        $s1 = "beacon" wide ascii
        $s2 = "c2.example-test.local" wide ascii
        $s3 = "SystemHelper" wide ascii
        $s4 = "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run" wide ascii

    condition:
        any of ($s*)
}
```

## Recommendations

- Monitor and alert on unusual writes to machine-wide Run keys.
- Monitor DNS and HTTP requests for `c2.example-test.local`.
- Correlate suspicious script interpreters with child-process creation.
- Execute teaching samples only in a host-only VM and revert to a clean snapshot afterward.

## Dynamic Evidence

- ProcMon log: `Lab4_Evidence\baseline.pml` (620,209,874 bytes)
- Console log: confirms the Run-key write, `calc.exe` launch, and attempted C2 request
- Direct registry query: confirms `SystemHelper REG_SZ C:\Windows\Temp\svchost.exe`
- RegShot comparison: 50 total changes between 21:50:46 and 21:55:27; it records background system changes but omits `SystemHelper`, so the direct query and ProcMon are the authoritative persistence evidence
- Integrity: the VM sample SHA-256 exactly matches the original file
- Network capture: confirms DNS for `c2.example-test.local` and `GET /beacon?id=42` from `192.168.56.20` to isolated simulator `192.168.56.10`
- Memory states: Hyper-V standard checkpoints named `Lab4 - Memory Before Execution` and `Lab4 - Memory After Execution` preserve the VM memory, disk, and device states

## Tool Limitation

Both signed WinPmem variants loaded their drivers but failed to query memory geometry inside this Hyper-V guest. Raw `.raw` captures were therefore replaced with Hyper-V standard memory-state checkpoints. FakeNet-NG could not start because its Kali virtual environment was incomplete after an interrupted package installation, so a standard-library Python DNS/HTTP simulator was used with independent `tcpdump` and TShark evidence capture.
