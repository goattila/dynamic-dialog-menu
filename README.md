# Dynamic Dialog Menu Framework for Bash

A professional, memory-efficient, and highly adaptive 
dynamic menu system built for Unix-like environments 
using standard 'dialog' utilities. Optimized for 
Single Board Computers (SBCs) like Orange Pi 
and Raspberry Pi terminal interactions.

## Key Features

- **Dynamic Parsing Architecture:** Separates the 
  visual menu presentation layer from background 
  execution logic using a multi-dimensional-like 
  array pattern mapped by index numbers.

- **Zero Disk Waste (RAM-Backed):** All runtime 
  configurations and help bindings are temporarily 
  written to memory (/dev/shm), ensuring maximum 
  execution speed and zero disk wear.

- **Global Key Injection (The F10 Tricky Escape):** Resolves standard terminal input limitations by 
  instantly remapping the F10 functional key sequence 
  to execute an emergency ESC cancellation across 
  all spawned sub-dialog screens dynamically.

- **Automatic Auto-Sizing:** Adapts responsively 
  (0 0 7) to any SSH terminal grid viewport 
  (JuiceSSH, Termux, Putty).

## How It Works

Instead of hardcoding index buttons, the script handles 
dynamic strings split by custom delimiters (#@#):

Format: "Menu Title#@#Description String#@#Command"

The underlying script processes this array into two 
independent stacks at startup: one for the interactive 
dialog visual prompt components, and another background 
structure storing hidden execution handles.

## Requirements

- Bash 4.0 or higher
- 'dialog' package installed (sudo apt install dialog)

## Usage

Simply make the script executable and launch it:
chmod +x dynamic_dialog_menu.sh
./dynamic_dialog_menu.sh

## Author

Developed by Attila Puskás 
(Instrument Technician & Systems Automation Hobbyist).
