# High-Performance MEMS Ambisonic Microphone

This repository contains the full engineering stack for a digital Ambisonic microphone array. The system leverages a **Tang Nano 9K FPGA** for synchronous data acquisition and a **Teensy 4.1** for high-speed USB-ASIO streaming.



## 🏗 System Architecture

The project is divided into four main domains:

* **Electronics**: Custom PCB design for the MEMS array (PDM digital microphones) and power management.
* **Mechanics**: 3D-printed housing and acoustic baffles designed for optimal spatial sampling.
* **FPGA (Tang Nano 9K)**: 
    * Synchronous capture of 4+ PDM bitstreams.
    * Real-time CIC decimation and FIR compensation.
    * High-speed bridge to the MCU.
* **Firmware (Teensy 4.1)**:
    * A-Format to B-Format (WXYZ) spatial transformation.
    * USB Audio Class 2.0 implementation with custom ASIO support for ultra-low latency.

## 📁 Repository Structure

```text
├── Electronics/     # Schematic and PCB layouts
├── Mechanics/       # STL/STEP files for the microphone body
├── FPGA/            # Verilog source code and Gowin EDA project
└── Firmware/        # C++/Teensy code (PlatformIO/Arduino)
