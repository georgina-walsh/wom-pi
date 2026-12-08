"""Core WOM-Pi application."""

from dataclasses import dataclass


@dataclass
class Application:
    """Represent the WOM-Pi application."""

    name: str = "WOM-Pi"
    version: str = "0.1.0"

    def startup_message(self) -> str:
        """Return the application startup message."""
        return f"{self.name} v{self.version} ready."

    def run(self) -> None:
        """Start the application."""
        print(self.startup_message())
