# Local engineering checklist, 25 December 2026

- [x] Both original FFT source hashes match the archive and the local Week 2 folder.
- [x] Python 3.14.10 and Git 2.54.0.windows.1 detected. Vivado 2025.2.1 build 6403652 granted the synthesis license. Vitis and HLS 2025.2.1 build 6397637 detected.
- [x] Three driver tests passed using mocks.
- [x] Native Windows C and C++ matched all 19 reference cases. The adapter matched all 19 global peaks. The host benchmark passed 100 comparisons, warm-up, timer wrap and six fault cases.
- [x] Vivado validated the processor block design with 128 KiB shared memory, GPIO at 0x40000000 and timer at 0x41C00000. Generated reset configuration shows active-low polarity.
- [ ] AMD C simulation stopped before execution. MSYS cat.exe reported NtCreateDirectoryObject access denied (0xC0000022). The three original Week 2 passes remain separate evidence.
- [ ] Diagnostic synthesis of each FFT top terminated abnormally after HW Transforms step 2. No latency, initiation interval, resource or timing estimates are available. The older 2025.2 installation reported the part unavailable.
- [ ] RTL co-simulation, IP export, accelerated implementation and paired board measurements remain pending.
- [ ] Board programming requires approval. Physical VGA, buttons, microphone timing, overrun and ten whistle trials remain untested.
- [ ] Confirm submission format, attribution and course AI disclosure before release. No remote changes or submission.

- [x] Five standalone bitstreams generated. See the Windows implementation section of the report for the timing table and I/O limitations.
- [x] The new glider predicate matched 1,048,576 offset pairs. XSim stopped at the bundled GCC DLL failure.
- [x] Prepared nine slides and nine viva questions.

- [x] Corrected VGA pipeline closed timing on both game and system. Integrated WNS +1.804 ns and WHS +0.106 ns.
- [x] Verified system XSA memory ranges, configuration packets and little-endian MicroBlaze ELF load spans. GNU standalone runtime, software FFT only.
- [ ] Vitis workspace creation failed after a successful write probe. No Vitis BSP build verified.
- [ ] Verify external delays, configuration bank properties, SmartConnect unused loads and physical operation. No programming authorized.
