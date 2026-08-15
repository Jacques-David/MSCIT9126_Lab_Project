# WannaCry Case Study - Extended Exercise

## Evidence Status

The instructor `wannacry.pcap` was not supplied. The available `network_lab.pcap` contains only the benign teaching sample's DNS and HTTP beacon and is not relabeled as WannaCry evidence. Therefore, infected hosts and EternalBlue transactions cannot be identified from a real WannaCry capture in this submission.

## Expected Analysis Approach

- Filter for `smb || smb2` and TCP port `445`.
- Review SMB transaction behavior for exploitation attempts and repeated connection patterns.
- Identify hosts rapidly scanning or connecting to multiple systems on port 445.
- Correlate network events with `@WanaDecryptor@.exe`, `.WNCRY` files, ransom-note artifacts, relevant process execution, and registry/service changes.
- Confirm findings across PCAP, disk, memory, and host logs before declaring infection.

## Discussion Questions

### 1. How did worm-like propagation increase the impact?

Worm behavior allowed infected systems to discover and compromise other reachable SMBv1 hosts automatically. This removed the need for repeated user interaction, accelerated lateral movement, and caused simultaneous disruption across poorly segmented networks.

### 2. Why was the kill switch effective?

The malware checked a specific domain before continuing. Once the domain was registered and resolved, many executions terminated. Attackers could have made this control less effective by removing the check, validating a particular server response, or using changing domains, but those changes would also remove a mechanism that may have helped the authors limit or debug execution.

### 3. What artifacts would confirm infection?

Strong confirmation would combine WannaCry executables or ransom components, `.WNCRY` encrypted files, ransom notes, process and service execution, SMB port-445 exploitation or lateral movement, matching hashes, and memory-resident indicators. A single open port or filename alone is insufficient.

### 4. Why were many systems still vulnerable after MS17-010?

Common causes include incomplete asset inventories, legacy or unsupported systems, delayed testing and maintenance windows, fear of operational disruption, SMBv1 application dependencies, weak patch governance, and poor network segmentation.

## Conclusion

The conceptual analysis explains the required WannaCry workflow and artifacts, but no capture-specific result is asserted without the instructor PCAP.
