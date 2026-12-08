"""Entry point for WOM-Pi."""

from wom_pi.core.application import Application


def main() -> None:
    """Launch WOM-Pi."""
    application = Application()
    application.run()


if __name__ == "__main__":
    main()
