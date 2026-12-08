"""Unit tests for the WOM-Pi application."""

from wom_pi.core.application import Application


def test_application_name():
    application = Application()

    assert application.name == "WOM-Pi"


def test_application_version():
    application = Application()

    assert application.version == "0.1.0"


def test_startup_message():
    application = Application()

    assert application.startup_message() == "WOM-Pi v0.1.0 ready."


def test_application_run(capsys):
    application = Application()
    application.run()

    captured = capsys.readouterr()

    assert captured.out == "WOM-Pi v0.1.0 ready.\n"
