# Lab 4 — RegShot Findings

## Acquisition

- Tool: RegShot 1.9.0 x64 Unicode
- Computer: `DESKTOP-RD3DA44`
- User: `Analyst`
- First snapshot: 2026-08-10 21:50:46
- Second snapshot: 2026-08-10 21:55:27
- Comment: `regshot_diff`

## Results

| Change category | Count |
|---|---:|
| Keys deleted | 6 |
| Keys added | 6 |
| Values deleted | 2 |
| Values added | 3 |
| Values modified | 33 |
| **Total** | **50** |

The comparison mainly records Windows background activity, including display device-container changes, multimedia state, update scheduling, notification data, delivery optimization, power policy, and UserAssist activity. It also records execution of `C:\Tools\RegShot\Regshot-x64-Unicode.exe`.

## Malware-simulation finding

The SHA-256 of `C:\sample\sim_sample.py` is:

`A3765D53BAF3E3F5AE2DE14C0610751E6E1EA88F0A9D8B25002D3DDCEE92C449`

This matches the original teaching sample supplied to the VM, confirming evidence integrity.

The RegShot report does **not** list the expected `SystemHelper` value under `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run`. Therefore, this report alone is not sufficient to prove the simulated persistence change. Persistence must be corroborated with:

1. `C:\sample\registry.txt`, produced by a direct `reg query` after execution.
2. `C:\baseline.pml`, filtered in Process Monitor for `SystemHelper` or `RegSetValue`.

The direct post-execution query confirmed:

```text
HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Run
    SystemHelper    REG_SZ    C:\Windows\Temp\svchost.exe
```

This is the expected simulated persistence IOC.

## Acquisition limitation

WinPmem could load its driver but failed to read the Hyper-V guest memory geometry, so `memory_before.raw` and `memory_after.raw` were not produced. Other evidence—ProcMon, RegShot, sample console output, SHA-256, and the direct registry query—remains usable.
