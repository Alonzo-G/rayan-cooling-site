# One-time bootstrap: install lead's pubkey on the server via password.
# SECURITY: the password is NOT stored here. Pass it via environment:
#   $env:RC_SSH_PASSWORD='...'; python scripts/ssh_bootstrap.py
import os
import paramiko

HOST = "45.119.97.53"
PORT = 37720
USER = "root"
pubkey = open(os.path.expanduser(r"~\.ssh\id_ed25519.pub"), encoding="utf-8").read().strip()

password = os.environ.get("RC_SSH_PASSWORD")
if not password:
    raise SystemExit("Set RC_SSH_PASSWORD environment variable first.")

c = paramiko.SSHClient()
c.set_missing_host_key_policy(paramiko.AutoAddPolicy())
c.connect(HOST, port=PORT, username=USER, password=password, timeout=20)
cmd = (
    "mkdir -p ~/.ssh && chmod 700 ~/.ssh && "
    f"grep -qF '{pubkey}' ~/.ssh/authorized_keys 2>/dev/null || "
    f"echo '{pubkey}' >> ~/.ssh/authorized_keys; "
    "chmod 600 ~/.ssh/authorized_keys"
)
c.exec_command(cmd)
c.close()
print("BOOTSTRAP-DONE")
