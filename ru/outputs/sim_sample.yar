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
