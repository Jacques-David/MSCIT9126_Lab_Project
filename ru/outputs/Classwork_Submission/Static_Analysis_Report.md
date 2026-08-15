# Static Malware Analysis Report

## Sample Identification

- Filename: `sim_sample.py`
- Type: Python script, ASCII text executable
- SHA-256: `a3765d53baf3e3f5ae2de14c0610751e6e1ea88f0a9d8b25002d3ddcee92c449`
- Safety: benign teaching sample; static analysis performed in `Kali-Analyst`

## Extracted Indicators and Behaviors

| Category | Indicator |
|---|---|
| Persistence key | `SOFTWARE\Microsoft\Windows\CurrentVersion\Run` |
| Persistence value | `SystemHelper` |
| Child process | `calc.exe` |
| Domain | `c2.example-test.local` |
| URL | `http://c2.example-test.local/beacon?id=42` |
| HTTP path | `/beacon` |
| Query | `id=42` |

Source review identifies three intended behaviors: write a machine-wide Run value, launch Calculator, and issue an HTTP beacon. These findings agree with the separate ProcMon, registry, console, DNS, and PCAP evidence.

## YARA Result

Rule `Sim_Sample_Marker` matched `sim_sample.py`. All four rule strings were detected:

```text
0x473:$s1: beacon
0x45d:$s2: c2.example-test.local
0x1e0:$s3: SystemHelper
0x12f:$s4: SOFTWARE\Microsoft\Windows\CurrentVersion\Run
```

The rule is suitable for identifying this teaching sample but is intentionally broad. For operational use, require multiple strings and add file-type or contextual conditions to reduce false positives.

## Evidence Integrity

| File | SHA-256 |
|---|---|
| `sim_sample.py` | `a3765d53baf3e3f5ae2de14c0610751e6e1ea88f0a9d8b25002d3ddcee92c449` |
| `sim_sample.yar` | `07ed219aa837c917aac7fa36213d50971c787bfe185e88acf576409b1185237a` |
| `static-analysis.txt` | `1bb01932a3baf4c6540be58a04f7356631a022104e46105de909db497ddc5626` |
| `yara-results.txt` | `ecdf2ed23a36b96c930b7a6cfb6a91a11f779e2acee5d7a743c10689bdc58f54` |

The Kali-generated hashes match the host evidence manifest.

## Conclusion

Static analysis correctly predicted every behavior later observed dynamically. The sample creates simulated persistence, spawns a benign helper process, and performs a single identifiable HTTP beacon within the isolated lab.
