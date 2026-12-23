# Accident Emergency Response Coordinator

## Run the desktop GUI

Open this folder in VS Code and press **Ctrl+Shift+B** to run **Run AERC GUI**.
You can also double-click `Launch_GUI.bat`.

The GUI requires Python 3 with Tkinter (Tcl/Tk) installed. Accident records are
saved in `gui_data.json` beside the application, and generated reports are
written to `AERC_Daily_Report.txt`.

## Assembly program

`main.asm` is the separate MASM/Irvine32 console application. Building it
requires a MASM-compatible assembler and the Irvine32 include/library files.
Those tools are not bundled with this project. The Python GUI does not call or
share saved records with the assembly executable.
