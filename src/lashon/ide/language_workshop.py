"""Launch independent language IDEs installed in the current environment."""

from __future__ import annotations

import importlib.util
import sys

_COMMANDS = {
    "gulfofmexico.ide.app": (
        "gulfofmexico",
        "PySide6",
        "from gulfofmexico.ide.app import run; run()",
        'python -m pip install -e "languages/gulf-of-mexico[ide]"',
    ),
    "lake_ontario_ide.gui": (
        "lake_ontario_ide",
        "tkinter",
        "from lake_ontario_ide.gui import main; main()",
        "python -m pip install -e languages/lake-ontario",
    ),
}


def language_command(module: str) -> list[str]:
    """Return a fixed command, checking optional requirements first."""
    if module not in _COMMANDS:
        raise ValueError("Unknown language IDE")
    package, dependency, code, install = _COMMANDS[module]
    if not all(importlib.util.find_spec(name) for name in (package, dependency)):
        raise ImportError(f"Install this language and its GUI dependency first: {install}")
    return [sys.executable, "-c", code]
