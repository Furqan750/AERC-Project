import json
import tkinter as tk
from tkinter import messagebox, ttk
from pathlib import Path


BASE_DIR = Path(__file__).resolve().parent
DATA_FILE = BASE_DIR / "gui_data.json"
REPORT_FILE = BASE_DIR / "AERC_Daily_Report.txt"


class AccidentCoordinator:
    def __init__(self):
        self.accidents = []
        self.next_id = 1001
        self.ambulances = [
            {"id": 1, "status": 0, "accident_id": 0},
            {"id": 2, "status": 0, "accident_id": 0},
            {"id": 3, "status": 0, "accident_id": 0},
        ]
        self.load()

    def load(self):
        if not DATA_FILE.exists():
            return
        try:
            data = json.loads(DATA_FILE.read_text(encoding="utf-8"))
            self.accidents = data.get("accidents", [])
            self.next_id = data.get("next_id", 1001)
            self.ambulances = data.get("ambulances", self.ambulances)
        except (json.JSONDecodeError, OSError):
            messagebox.showwarning("Restore Error", "Saved GUI data could not be loaded.")

    def save(self):
        data = {
            "accidents": self.accidents,
            "next_id": self.next_id,
            "ambulances": self.ambulances,
        }
        DATA_FILE.write_text(json.dumps(data, indent=2), encoding="utf-8")

    def register(self, location, severity):
        if len(self.accidents) >= 50:
            raise ValueError("Accident storage is full.")
        location = location.strip()
        if not location:
            raise ValueError("Location is required.")
        if severity not in (1, 2, 3):
            raise ValueError("Severity must be 1, 2, or 3.")

        accident_id = self.next_id
        self.accidents.append(
            {"id": accident_id, "location": location, "severity": severity, "status": 0}
        )
        self.next_id += 1
        self.save()
        return accident_id

    def assign(self):
        available = next(
            (ambulance for ambulance in self.ambulances if ambulance["status"] == 0),
            None,
        )
        if available is None:
            raise ValueError("No ambulance is available.")

        waiting = [accident for accident in self.accidents if accident["status"] == 0]
        if not waiting:
            raise ValueError("No pending emergency found.")

        target = max(waiting, key=lambda accident: accident["severity"])
        target["status"] = 1
        available["status"] = 1
        available["accident_id"] = target["id"]
        self.save()
        return target["id"]

    def complete(self, accident_id):
        target = next(
            (
                accident
                for accident in self.accidents
                if accident["id"] == accident_id and accident["status"] == 1
            ),
            None,
        )
        if target is None:
            raise ValueError("Assigned accident not found.")

        target["status"] = 2
        for ambulance in self.ambulances:
            if ambulance["accident_id"] == accident_id:
                ambulance["status"] = 0
                ambulance["accident_id"] = 0
        self.save()

    def generate_report(self):
        pending = sum(accident["status"] == 0 for accident in self.accidents)
        assigned = sum(accident["status"] == 1 for accident in self.accidents)
        completed = sum(accident["status"] == 2 for accident in self.accidents)
        low = sum(accident["severity"] == 1 for accident in self.accidents)
        medium = sum(accident["severity"] == 2 for accident in self.accidents)
        critical = sum(accident["severity"] == 3 for accident in self.accidents)
        report = (
            "===== AERC DAILY REPORT =====\n"
            "Accident Emergency Response Coordinator\n\n"
            f"Total registered accidents: {len(self.accidents)}\n"
            f"Pending accidents: {pending}\n"
            f"Assigned accidents: {assigned}\n"
            f"Completed accidents: {completed}\n"
            f"Low severity: {low}\n"
            f"Medium severity: {medium}\n"
            f"Critical severity: {critical}\n"
        )
        REPORT_FILE.write_text(report, encoding="utf-8")
        return REPORT_FILE


class RegisterDialog(tk.Toplevel):
    def __init__(self, parent, on_submit):
        super().__init__(parent)
        self.on_submit = on_submit
        self.title("Register Accident")
        self.geometry("420x300")
        self.resizable(False, False)
        self.transient(parent)
        self.grab_set()

        frame = ttk.Frame(self, padding=24)
        frame.pack(fill="both", expand=True)
        ttk.Label(frame, text="Accident location", style="Field.TLabel").grid(
            row=0, column=0, sticky="w"
        )
        self.location = ttk.Entry(frame, width=42)
        self.location.grid(row=1, column=0, pady=(8, 18))
        ttk.Label(frame, text="Severity", style="Field.TLabel").grid(
            row=2, column=0, sticky="w"
        )
        self.severity = tk.IntVar(value=2)
        severity_frame = ttk.Frame(frame)
        severity_frame.grid(row=3, column=0, sticky="w", pady=(8, 24))
        ttk.Radiobutton(severity_frame, text="Low", value=1, variable=self.severity).pack(
            side="left", padx=(0, 16)
        )
        ttk.Radiobutton(severity_frame, text="Medium", value=2, variable=self.severity).pack(
            side="left", padx=(0, 16)
        )
        ttk.Radiobutton(severity_frame, text="Critical", value=3, variable=self.severity).pack(
            side="left"
        )
        buttons = ttk.Frame(frame)
        buttons.grid(row=4, column=0, sticky="e")
        ttk.Button(buttons, text="Cancel", command=self.destroy).pack(side="left", padx=(0, 8))
        ttk.Button(
            buttons, text="Register", style="Accent.TButton", command=self.submit
        ).pack(side="left")
        self.location.focus_set()
        self.bind("<Return>", lambda _event: self.submit())

    def submit(self):
        if self.on_submit(self.location.get(), self.severity.get()):
            self.destroy()


class AERCGui(tk.Tk):
    def __init__(self):
        super().__init__()
        self.coordinator = AccidentCoordinator()
        self.title("AERC - Emergency Response Coordinator")
        self.geometry("1180x720")
        self.minsize(980, 620)
        self.configure(bg="#eef3f8")
        self.setup_styles()
        self.setup_ui()
        self.refresh()

    def setup_styles(self):
        style = ttk.Style(self)
        style.theme_use("clam")
        style.configure("App.TFrame", background="#eef3f8")
        style.configure("Sidebar.TFrame", background="#14213d")
        style.configure("Content.TFrame", background="#eef3f8")
        style.configure("Brand.TLabel", background="#14213d", foreground="#ffffff", font=("Segoe UI", 16, "bold"))
        style.configure("Title.TLabel", background="#eef3f8", foreground="#14213d", font=("Segoe UI", 20, "bold"))
        style.configure("Subtitle.TLabel", background="#eef3f8", foreground="#65758b", font=("Segoe UI", 10))
        style.configure("Nav.TButton", background="#14213d", foreground="#b9c5d8", borderwidth=0, padding=(14, 11), font=("Segoe UI", 10))
        style.map("Nav.TButton", background=[("active", "#1f3157")], foreground=[("active", "#ffffff")])
        style.configure("Accent.TButton", background="#2563eb", foreground="#ffffff", borderwidth=0, padding=(12, 8), font=("Segoe UI", 10, "bold"))
        style.map("Accent.TButton", background=[("active", "#1d4ed8")])
        style.configure("Secondary.TButton", background="#ffffff", foreground="#334155", bordercolor="#d7e0ea", padding=(12, 8), font=("Segoe UI", 10))
        style.map("Secondary.TButton", background=[("active", "#f1f5f9")])
        style.configure("Field.TLabel", background="#ffffff", foreground="#334155", font=("Segoe UI", 10, "bold"))
        style.configure("Treeview", background="#ffffff", fieldbackground="#ffffff", foreground="#334155", rowheight=38, borderwidth=0, font=("Segoe UI", 10))
        style.configure("Treeview.Heading", background="#f3f6fa", foreground="#64748b", borderwidth=0, font=("Segoe UI", 9, "bold"))
        style.map("Treeview", background=[("selected", "#dbeafe")], foreground=[("selected", "#1e3a8a")])

    def setup_ui(self):
        sidebar = ttk.Frame(self, style="Sidebar.TFrame", width=220)
        sidebar.pack(side="left", fill="y")
        sidebar.pack_propagate(False)

        brand = ttk.Frame(sidebar, style="Sidebar.TFrame")
        brand.pack(fill="x", padx=20, pady=(24, 32))
        tk.Label(brand, text="AERC", bg="#14213d", fg="#60a5fa", font=("Segoe UI", 22, "bold")).pack(anchor="w")
        ttk.Label(brand, text="Emergency Response", style="Brand.TLabel").pack(anchor="w")

        ttk.Button(sidebar, text="Dashboard", style="Nav.TButton", command=self.refresh).pack(fill="x", padx=12, pady=3)
        ttk.Button(sidebar, text="Generate Report", style="Nav.TButton", command=self.generate_report).pack(fill="x", padx=12, pady=3)

        footer = ttk.Frame(sidebar, style="Sidebar.TFrame")
        footer.pack(side="bottom", fill="x", padx=20, pady=20)
        tk.Label(footer, text="SYSTEM STATUS", bg="#14213d", fg="#8293ad", font=("Segoe UI", 8, "bold")).pack(anchor="w")
        tk.Label(footer, text="●  Operational", bg="#14213d", fg="#86efac", font=("Segoe UI", 9)).pack(anchor="w", pady=(4, 0))

        content = ttk.Frame(self, style="Content.TFrame", padding=(28, 24, 28, 24))
        content.pack(side="left", fill="both", expand=True)
        header = ttk.Frame(content, style="Content.TFrame")
        header.pack(fill="x")
        ttk.Label(header, text="Emergency Dashboard", style="Title.TLabel").pack(anchor="w")
        ttk.Label(header, text="Accident and ambulance coordination", style="Subtitle.TLabel").pack(anchor="w", pady=(2, 0))

        cards = ttk.Frame(content, style="Content.TFrame")
        cards.pack(fill="x", pady=(20, 18))
        self.card_values = {}
        for index, (title, key) in enumerate(
            [
                ("Registered", "registered"),
                ("Pending", "pending"),
                ("Assigned", "assigned"),
                ("Completed", "completed"),
            ]
        ):
            card = tk.Frame(cards, bg="white", highlightthickness=1, highlightbackground="#dfe7f0")
            card.grid(row=0, column=index, sticky="ew", padx=(0, 12 if index < 3 else 0))
            cards.columnconfigure(index, weight=1)
            tk.Label(card, text=title.upper(), bg="white", fg="#7a8799", font=("Segoe UI", 8, "bold")).pack(
                anchor="w", padx=16, pady=(14, 2)
            )
            value = tk.Label(card, text="0", bg="white", fg="#14213d", font=("Segoe UI", 22, "bold"))
            value.pack(anchor="w", padx=16, pady=(0, 14))
            self.card_values[key] = value

        action_bar = ttk.Frame(content, style="Content.TFrame")
        action_bar.pack(fill="x", pady=(0, 12))
        ttk.Button(action_bar, text="+ Register Accident", style="Accent.TButton", command=self.open_register).pack(side="left")
        ttk.Button(action_bar, text="Assign Ambulance", style="Secondary.TButton", command=self.assign_ambulance).pack(side="left", padx=8)
        ttk.Button(action_bar, text="Complete Emergency", style="Secondary.TButton", command=self.complete_emergency).pack(side="left")

        table_card = tk.Frame(content, bg="white", highlightthickness=1, highlightbackground="#dfe7f0")
        table_card.pack(fill="both", expand=True)
        table_header = tk.Frame(table_card, bg="white")
        table_header.pack(fill="x", padx=16, pady=(14, 10))
        tk.Label(table_header, text="Accident Queue", bg="white", fg="#14213d", font=("Segoe UI", 12, "bold")).pack(side="left")

        columns = ("id", "location", "severity", "status")
        self.tree = ttk.Treeview(table_card, columns=columns, show="headings", height=12)
        for column, text in (
            ("id", "ACCIDENT ID"),
            ("location", "LOCATION"),
            ("severity", "SEVERITY"),
            ("status", "STATUS"),
        ):
            self.tree.heading(column, text=text)
        self.tree.column("id", width=110, anchor="center")
        self.tree.column("location", width=420)
        self.tree.column("severity", width=150, anchor="center")
        self.tree.column("status", width=150, anchor="center")
        self.tree.pack(fill="both", expand=True, padx=16, pady=(0, 16))

        ambulance_frame = tk.Frame(content, bg="#eef3f8")
        ambulance_frame.pack(fill="x", pady=(14, 0))
        self.ambulance_labels = []
        for index in range(3):
            label = tk.Label(
                ambulance_frame,
                text=f"Ambulance {index + 1}: Available",
                bg="white",
                fg="#64748b",
                font=("Segoe UI", 9),
                padx=12,
                pady=8,
                highlightthickness=1,
                highlightbackground="#dfe7f0",
            )
            label.pack(side="left", expand=True, fill="x", padx=(0, 8 if index < 2 else 0))
            self.ambulance_labels.append(label)

    def open_register(self):
        RegisterDialog(self, self.register_accident)

    def register_accident(self, location, severity):
        try:
            accident_id = self.coordinator.register(location, severity)
        except ValueError as error:
            messagebox.showwarning("Cannot Register", str(error), parent=self)
            return False
        self.refresh()
        messagebox.showinfo("Accident Registered", f"Accident #{accident_id} was registered.", parent=self)
        return True

    def assign_ambulance(self):
        try:
            accident_id = self.coordinator.assign()
        except ValueError as error:
            messagebox.showwarning("Assignment Failed", str(error), parent=self)
            return
        self.refresh()
        messagebox.showinfo("Ambulance Assigned", f"Ambulance assigned to accident #{accident_id}.", parent=self)

    def complete_emergency(self):
        dialog = tk.Toplevel(self)
        dialog.title("Complete Emergency")
        dialog.geometry("360x180")
        dialog.resizable(False, False)
        dialog.transient(self)
        dialog.grab_set()
        frame = ttk.Frame(dialog, padding=24)
        frame.pack(fill="both", expand=True)
        ttk.Label(frame, text="Assigned accident ID", style="Field.TLabel").pack(anchor="w")
        entry = ttk.Entry(frame, width=32)
        entry.pack(fill="x", pady=(8, 20))
        entry.focus_set()

        def submit():
            try:
                accident_id = int(entry.get().strip())
                self.coordinator.complete(accident_id)
            except ValueError as error:
                messagebox.showwarning("Cannot Complete", str(error), parent=dialog)
                return
            dialog.destroy()
            self.refresh()
            messagebox.showinfo("Emergency Completed", f"Accident #{accident_id} was completed.", parent=self)

        buttons = ttk.Frame(frame)
        buttons.pack(fill="x")
        ttk.Button(buttons, text="Cancel", command=dialog.destroy).pack(side="right", padx=(8, 0))
        ttk.Button(buttons, text="Complete", style="Accent.TButton", command=submit).pack(side="right")
        dialog.bind("<Return>", lambda _event: submit())

    def generate_report(self):
        report_path = self.coordinator.generate_report()
        messagebox.showinfo("Report Generated", f"Daily report saved to:\n{report_path}", parent=self)

    def refresh(self):
        for item in self.tree.get_children():
            self.tree.delete(item)
        for accident in self.coordinator.accidents:
            severity = {1: "Low", 2: "Medium", 3: "Critical"}[accident["severity"]]
            status = {0: "Pending", 1: "Assigned", 2: "Completed"}[accident["status"]]
            self.tree.insert("", "end", values=(accident["id"], accident["location"], severity, status))

        counts = {
            "registered": len(self.coordinator.accidents),
            "pending": sum(accident["status"] == 0 for accident in self.coordinator.accidents),
            "assigned": sum(accident["status"] == 1 for accident in self.coordinator.accidents),
            "completed": sum(accident["status"] == 2 for accident in self.coordinator.accidents),
        }
        for key, value in counts.items():
            self.card_values[key].configure(text=str(value))

        for index, ambulance in enumerate(self.coordinator.ambulances):
            if ambulance["status"] == 0:
                text = f"Ambulance {ambulance['id']}: Available"
                color = "#64748b"
            else:
                text = f"Ambulance {ambulance['id']}: Accident #{ambulance['accident_id']}"
                color = "#dc2626"
            self.ambulance_labels[index].configure(text=text, fg=color)


if __name__ == "__main__":
    app = AERCGui()
    app.mainloop()
