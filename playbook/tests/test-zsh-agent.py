#!/usr/bin/env python3
"""Exercise zsh widgets in isolated terminal sessions with a fake provider."""
import os
import pty
import select
import signal
import time


def check(key, request, expected):
    os.environ['ZSH_CHECK_PROMPT'] = 'CHECK> '
    pid, fd = pty.fork()
    if pid == 0:
        os.chdir(os.environ['HOME'])
        os.execvp('zsh', ['zsh', '-dfi'])

    def read_until(needle, timeout=10):
        data = b''
        end = time.monotonic() + timeout
        while time.monotonic() < end:
            if select.select([fd], [], [], 0.2)[0]:
                try:
                    data += os.read(fd, 65536)
                except OSError:
                    break
                if needle in data:
                    return
        raise RuntimeError(f'missing {needle!r}; terminal output: {data[-2000:]!r}')

    try:
        os.write(fd, b'source "$HOME/.playbook/zsh/agent.zshrc.sh"; PROMPT="$ZSH_CHECK_PROMPT"\n')
        read_until(b'CHECK> ')
        os.write(fd, key)
        read_until(b'agent> ')
        os.write(fd, request + b'\r')
        read_until(expected)
    finally:
        try:
            os.kill(pid, signal.SIGTERM)
        except ProcessLookupError:
            pass
        os.close(fd)
        os.waitpid(pid, 0)


check(b'\x07', b'create a command', b'command ready')
check(b'\x0f', b'ask a question', b'fake codex response')
print('PASS: zsh command and ask widgets use the shared runner')
