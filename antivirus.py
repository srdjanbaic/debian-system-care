"""Asynchronous ClamAV scanning with file-count based progress reporting."""

import os
import shutil
import subprocess
import threading
from pathlib import Path

from gi.repository import GLib

_active_process = None
_process_lock = threading.Lock()
_stop_requested = threading.Event()


def _count_files(directory):
    """Count regular files without following symlinks."""
    total = 0

    def ignore_walk_error(_error):
        return None

    for root, directories, filenames in os.walk(
        directory, followlinks=False, onerror=ignore_walk_error
    ):
        directories[:] = [
            name for name in directories
            if not os.path.islink(os.path.join(root, name))
        ]
        for filename in filenames:
            path = os.path.join(root, filename)
            try:
                if not os.path.islink(path) and os.path.isfile(path):
                    total += 1
            except OSError:
                continue
    return total


def scan_directory(directory, on_output, on_progress, on_finished):
    """Run ClamAV in a worker thread.

    on_progress(processed, total, current_path, infected_count)
    on_finished(return_code, infected_count)

    ClamAV exit codes: 0 clean, 1 infected files, 2 scan error.
    A negative code means the scan was stopped.
    """
    global _active_process
    _stop_requested.clear()

    def worker():
        global _active_process
        process = None
        infected = 0
        processed = 0
        return_code = 2
        try:
            scan_path = Path(directory).expanduser().resolve()
            if not scan_path.is_dir():
                raise ValueError("Selected location is not a directory.")

            total = _count_files(str(scan_path))
            GLib.idle_add(on_progress, 0, total, str(scan_path), infected)
            if _stop_requested.is_set():
                return_code = -15
                return

            clamscan = shutil.which("clamscan")
            if not clamscan:
                raise FileNotFoundError(
                    "ClamAV scanner (clamscan) is not installed."
                )

            process = subprocess.Popen(
                [clamscan, "--recursive", "--verbose", "--no-summary", str(scan_path)],
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                errors="replace",
                bufsize=1,
            )
            with _process_lock:
                _active_process = process

            for raw_line in process.stdout:
                line = raw_line.rstrip()
                if not line:
                    continue

                if line.endswith(": OK"):
                    processed += 1
                    GLib.idle_add(
                        on_progress, processed, total, line[:-4], infected
                    )
                elif line.endswith(" FOUND"):
                    processed += 1
                    infected += 1
                    GLib.idle_add(
                        on_progress, processed, total,
                        line.rsplit(": ", 1)[0], infected
                    )
                    GLib.idle_add(on_output, line)
                elif "ERROR" in line.upper() or "WARNING" in line.upper():
                    GLib.idle_add(on_output, line)

                if _stop_requested.is_set() and process.poll() is None:
                    process.terminate()

            return_code = process.wait()
            if _stop_requested.is_set() and return_code != 0:
                return_code = -15

        except Exception as error:
            GLib.idle_add(on_output, str(error))
            return_code = 2
        finally:
            with _process_lock:
                _active_process = None
            if process and process.stdout:
                process.stdout.close()
            GLib.idle_add(on_finished, return_code, infected)

    threading.Thread(target=worker, daemon=True).start()


def stop_scan():
    """Request cancellation; safe both while counting and while scanning."""
    _stop_requested.set()
    with _process_lock:
        process = _active_process
    if process and process.poll() is None:
        process.terminate()
    return True
