APB Interfaced SPI Master IP Core
Project Overview
This project focuses on the RTL design of an APB Interfaced SPI Master IP Core using Verilog HDL.

The main purpose of this project is to connect an SPI master interface to an APB bus so that a processor or APB bus master can configure and control SPI communication with external peripherals.

The APB interface is used to write configuration and transmit data into the SPI controller and to read received data and status information. The SPI master generates the serial clock (SCLK), controls the slave-select signal (SS), transmits data through MOSI, and receives data through MISO.
Key Functions
- APB-based configuration and register access.
- SPI master data transmission and reception.
- Programmable SPI baud-rate generation.
- Support for clock polarity (CPOL) and clock phase (CPHA) configuration.
- Support for MSB-first and LSB-first data transfer.
- SPI slave-select control.
- Status flag and interrupt-request generation.
Design Modules
- APB Slave Interface: Handles APB read and write transactions and stores SPI configuration and data.
- SPI Baud Generator: Generates the SPI clock and timing signals required for data transfer.
- SPI Shift Register: Converts parallel transmit data into serial data and captures serial receive data.
- SPI Slave Control / Select: Controls the SPI slave-select signal and transfer completion.
- APB-SPI Controller: Top-level module that connects all the internal blocks.
Tools and Technologies
- Verilog HDL
- ModelSim for RTL simulation
- APB bus interface
- SPI communication protocol
Project Objective
The objective of this project is to understand and implement the integration of an APB bus interface with an SPI master controller, including register-based configuration, serial data transfer, clock generation, and control logic.
Author
Pallapu Giridhar
B.Tech – Electronics and Communication Engineering
