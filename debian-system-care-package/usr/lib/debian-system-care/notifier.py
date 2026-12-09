"""Desktop notification helper. Notifications are optional."""

import shutil
import subprocess


def send_notification(title, message, icon="debian-system-care"):
    notify_send = shutil.which("notify-send")
    if not notify_send:
        return False
    try:
        return subprocess.run(
            [notify_send, "-i", icon, title, message],
            check=False,
            timeout=10,
        ).returncode == 0
    except (OSError, subprocess.TimeoutExpired):
        return False
