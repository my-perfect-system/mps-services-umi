import os
import subprocess

PIPE = subprocess.PIPE
STDOUT = subprocess.STDOUT
DEVNULL = subprocess.DEVNULL
Popen = subprocess.Popen

CompletedProcess = subprocess.CompletedProcess
CalledProcessError = subprocess.CalledProcessError


# "sudo -A" needs an askpass program; without SUDO_ASKPASS/SSH_ASKPASS sudo
# falls back to the compiled-in /usr/bin/ssh-askpass, which neither Fedora
# (openssh-askpass) nor Debian (ssh-askpass) installs. First match wins.
ASKPASS_CANDIDATES = (
    "/usr/libexec/openssh/ssh-askpass",
    "/usr/libexec/ssh-askpass",
)


def _env() -> dict[str, str]:
    """Pass the environment on, replacing an askpass path that does not work.

    An explicit SUDO_ASKPASS wins when it is executable. SSH_ASKPASS is only
    consulted when SUDO_ASKPASS is unset (sudo itself treats it the same way).
    """
    env = os.environ.copy()
    askpass = env.get("SUDO_ASKPASS", "")
    if askpass and os.access(askpass, os.X_OK):
        return env
    fallbacks = (
        ASKPASS_CANDIDATES
        if askpass
        else (env.get("SSH_ASKPASS", ""), *ASKPASS_CANDIDATES)
    )
    for candidate in fallbacks:
        if candidate and os.access(candidate, os.X_OK):
            env["SUDO_ASKPASS"] = candidate
            break
    return env


def run(*args, **kwargs) -> CompletedProcess:
    if args[0][0] == "sudo":
        args[0].insert(1, "-A")
    env = _env()
    return subprocess.run(*args, **kwargs, env=env)


def check_call(args: list[str], **kwargs) -> int:
    return subprocess.call(args, **kwargs)


def run_background(*args, **kwargs) -> subprocess.Popen[str]:
    if args[0][0] == "sudo":
        args[0].insert(1, "-A")
    env = _env()
    return subprocess.Popen(*args, **kwargs, env=env)
