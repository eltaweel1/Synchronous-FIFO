# Synchronous FIFO Design & Verification

A robust Synchronous FIFO (First-In-First-Out) buffer designed in Verilog HDL, featuring an advanced SystemVerilog testbench for rigorous verification and bug hunting.

---

## 📌 Project Overview
This project focuses on the design and verification of a high-reliability **Synchronous FIFO**. The primary goal was to implement an optimized memory buffer for data rate matching while ensuring 100% data integrity through comprehensive **Assertion-Based Verification (ABV)** and **Constrained-Random Stimulus**.

---

## 🛠️ Design Features

### 1. RTL Implementation
* [cite_start]**Optimized Control Logic:** Efficient handling of write/read pointers with wraparound logic.
* [cite_start]**Dynamic Status Flags:** Accurate implementation of critical status signals: `Full`, `Empty`, `Almost Full`, and `Almost Empty`.
* **Synchronous Operation:** Single-clock domain design ensuring predictable timing and data flow.

### 2. Advanced Verification Environment
[cite_start]The project includes a class-based **SystemVerilog testbench** built on Object-Oriented Programming (OOP) principles:
* [cite_start]**Generator:** Uses constrained-randomization to stress-test corner cases (e.g., simultaneous read/write when full/empty)[cite: 38, 39].
* [cite_start]**Self-Checking Scoreboard:** Automatically validates data integrity by comparing pushed and popped data.
* [cite_start]**SystemVerilog Assertions (SVA):** Real-time monitoring of protocol rules and flag timing.
* [cite_start]**Functional Coverage:** Ensures all possible FIFO states and transitions were exercised during simulation.

---

## 🐞 Bug Hunting (The Verification Mindset)
[cite_start]One of the key outcomes of this project was the successful identification and resolution of **4 critical RTL bugs** during the verification process:
1.  [cite_start]**Pointer Logic:** Fixed a wraparound issue where pointers didn't reset correctly after a full cycle.
2.  [cite_start]**Flag Timing:** Resolved a one-clock-cycle delay in the `Full` flag assertion.
3.  [cite_start]**Read/Write Collision:** Corrected logic behavior for simultaneous operations at the memory boundaries.
4.  [cite_start]**Almost Full/Empty Thresholds:** Adjusted the parameterized logic for accurate threshold reporting.

---

## 🏗️ Project Structure
```text
├── RTL/
│   └── sync_fifo.v        # Synchronous FIFO Design
├── Verification/
│   ├── tb_top.sv          # Testbench Top
│   ├── generator.sv       # Constrained-Random Stimulus
│   ├── scoreboard.sv      # Data Integrity Checker
│   └── assertions.sv      # SVA Protocol Checks
└── Scripts/
    └── run.do             # Questa Sim Automation Script