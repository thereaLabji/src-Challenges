#!/usr/bin/env python3
"""Read-only Windows ADB companion for Secrip PHANTOM development."""
import json
import shutil
import subprocess
import tkinter as tk
from tkinter import filedialog, messagebox
from datetime import datetime
from pathlib import Path

ADB = shutil.which("adb")

def adb(*args, timeout=20):
    if not ADB:
        raise RuntimeError("adb.exe was not found. Install Android Platform Tools and add it to PATH.")
    p = subprocess.run([ADB, *args], capture_output=True, text=True, timeout=timeout)
    if p.returncode:
        raise RuntimeError((p.stderr or p.stdout).strip() or f"adb exited {p.returncode}")
    return p.stdout.strip()

def collect():
    serials = [x.split()[0] for x in adb("devices").splitlines()[1:] if x.strip() and not x.startswith("*") and "device" in x]
    if not serials:
        raise RuntimeError("No authorized ADB device found. Enable USB debugging and accept the RSA prompt.")
    serial = serials[0]
    commands = {
        "model": ["shell", "getprop", "ro.product.model"],
        "device": ["shell", "getprop", "ro.product.device"],
        "android_version": ["shell", "getprop", "ro.build.version.release"],
        "sdk": ["shell", "getprop", "ro.build.version.sdk"],
        "abi": ["shell", "getprop", "ro.product.cpu.abi"],
        "kernel": ["shell", "uname", "-a"],
        "partitions_read_only_inventory": ["shell", "cat", "/proc/partitions"],
        "mounts": ["shell", "cat", "/proc/mounts"],
        "selinux": ["shell", "getenforce"],
    }
    report = {"generated_at": datetime.now().astimezone().isoformat(), "adb_serial": serial, "checks": {}}
    for key, args in commands.items():
        try:
            report["checks"][key] = adb("-s", serial, *args)
        except Exception as exc:
            report["checks"][key] = f"ERROR: {exc}"
    return report

class App(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("Secrip PHANTOM Desktop • DEV")
        self.geometry("850x600")
        tk.Label(self, text="SECRIP PHANTOM DESKTOP", font=("Segoe UI", 18, "bold")).pack(pady=10)
        tk.Label(self, text="Read-only ADB diagnostics • No flashing or partition writes", fg="#8a5").pack()
        bar = tk.Frame(self); bar.pack(fill="x", padx=12, pady=8)
        tk.Button(bar, text="Detect + collect", command=self.run_collect).pack(side="left")
        tk.Button(bar, text="Save JSON report", command=self.save).pack(side="left", padx=8)
        self.text = tk.Text(self, wrap="word", font=("Consolas", 10))
        self.text.pack(fill="both", expand=True, padx=12, pady=12)
        self.report = None
        self.text.insert("end", "Connect an Android device with USB debugging enabled.\\n")

    def run_collect(self):
        try:
            self.report = collect()
            self.text.delete("1.0", "end")
            self.text.insert("end", json.dumps(self.report, indent=2))
        except Exception as exc:
            messagebox.showerror("PHANTOM Desktop", str(exc))

    def save(self):
        if not self.report:
            messagebox.showinfo("PHANTOM Desktop", "Collect a report first.")
            return
        path = filedialog.asksaveasfilename(defaultextension=".json", filetypes=[("JSON report", "*.json")])
        if path:
            Path(path).write_text(json.dumps(self.report, indent=2), encoding="utf-8")
            messagebox.showinfo("PHANTOM Desktop", f"Saved: {path}")

if __name__ == "__main__":
    App().mainloop()
