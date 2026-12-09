import sys

import pytest

from lashon.ide.language_workshop import language_command


def test_launch_commands(monkeypatch):
    monkeypatch.setattr("importlib.util.find_spec", lambda name: object())
    assert language_command("gulfofmexico.ide.app") == [
        sys.executable, "-c", "from gulfofmexico.ide.app import run; run()"
    ]
    assert language_command("lake_ontario_ide.gui") == [
        sys.executable, "-c", "from lake_ontario_ide.gui import main; main()"
    ]


def test_missing_dependency(monkeypatch):
    monkeypatch.setattr("importlib.util.find_spec", lambda name: None)
    with pytest.raises(ImportError, match="pip install"):
        language_command("gulfofmexico.ide.app")


def test_unknown_language():
    with pytest.raises(ValueError):
        language_command("unexpected")
