"""
CQRS Command Bus & Event Messaging Module
=========================================
Implements a decoupled Command Bus for state-mutating operations and an Event Bus
for publishing domain events in an offline-first CQRS architecture.
"""

import asyncio
import logging
from abc import ABC, abstractmethod
from dataclasses import dataclass, field
from datetime import datetime
from typing import Any, Callable, Dict, List, Optional, Type, Awaitable
from uuid import UUID, uuid4

logger = logging.getLogger(__name__)


@dataclass(frozen=True)
class BaseCommand(ABC):
    """Base abstract class for all write commands in the CQRS architecture."""
    command_id: UUID = field(default_factory=uuid4)
    timestamp: datetime = field(default_factory=datetime.utcnow)
    client_node_id: str = field(default="server")


@dataclass(frozen=True)
class BaseEvent(ABC):
    """Base abstract class for all domain events resulting from state changes."""
    event_id: UUID = field(default_factory=uuid4)
    aggregate_id: UUID = field(default=...)
    timestamp: datetime = field(default_factory=datetime.utcnow)
    version: int = field(default=1)
    vector_clock: Dict[str, int] = field(default_factory=dict)


class CommandHandler(ABC):
    """Abstract base class for command handlers."""

    @abstractmethod
    async def handle(self, command: BaseCommand) -> Any:
        """Execute the command business logic and return result or events."""
        pass


class EventHandler(ABC):
    """Abstract base class for event handlers / subscribers."""

    @abstractmethod
    async def handle(self, event: BaseEvent) -> None:
        """Handle the published domain event."""
        pass


class CommandBus:
    """
    Command Bus implementation for dispatching commands to their respective handlers.
    Provides middleware hooks, validation, and error management.
    """

    def __init__(self) -> None:
        self._handlers: Dict[Type[BaseCommand], CommandHandler] = {}
        logger.info("Initialized CommandBus.")

    def register(self, command_type: Type[BaseCommand], handler: CommandHandler) -> None:
        """Register a command handler for a specific command type."""
        if command_type in self._handlers:
            logger.warning(f"Overwriting existing handler for command type: {command_type.__name__}")
        self._handlers[command_type] = handler
        logger.debug(f"Registered handler {handler.__class__.__name__} for {command_type.__name__}")

    async def dispatch(self, command: BaseCommand) -> Any:
        """
        Dispatches a command to its registered handler.
        
        Raises:
            KeyError: If no handler is registered for the command type.
            Exception: If handler execution fails.
        """
        command_type = type(command)
        handler = self._handlers.get(command_type)

        if not handler:
            error_msg = f"No handler registered for command type: {command_type.__name__}"
            logger.error(error_msg)
            raise KeyError(error_msg)

        logger.info(f"Dispatching command {command_type.__name__} (ID: {command.command_id})")
        try:
            # Execute command handler
            result = await handler.handle(command)
            logger.info(f"Successfully processed command {command_type.__name__} (ID: {command.command_id})")
            return result
        except Exception as e:
            logger.exception(f"Failed to process command {command_type.__name__} (ID: {command.command_id}): {e}")
            raise


class EventBus:
    """
    Event Bus implementation (Pub/Sub) for broadcasting domain events
    to asynchronous subscribers.
    """

    def __init__(self) -> None:
        self._subscribers: Dict[Type[BaseEvent], List[EventHandler]] = {}
        logger.info("Initialized EventBus.")

    def subscribe(self, event_type: Type[BaseEvent], handler: EventHandler) -> None:
        """Subscribe an event handler to a specific event type."""
        if event_type not in self._subscribers:
            self._subscribers[event_type] = []
        if handler not in self._subscribers[event_type]:
            self._subscribers[event_type].append(handler)
            logger.debug(f"Subscribed handler {handler.__class__.__name__} to event {event_type.__name__}")

    def unsubscribe(self, event_type: Type[BaseEvent], handler: EventHandler) -> None:
        """Unsubscribe an event handler from a specific event type."""
        if event_type in self._subscribers:
            if handler in self._subscribers[event_type]:
                self._subscribers[event_type].remove(handler)
                logger.debug(f"Unsubscribed handler {handler.__class__.__name__} from event {event_type.__name__}")

    async def publish(self, event: BaseEvent) -> None:
        """
        Publishes a domain event to all subscribed handlers concurrently.
        """
        event_type = type(event)
        handlers = self._subscribers.get(event_type, [])

        if not handlers:
            logger.debug(f"No subscribers found for event type: {event_type.__name__}")
            return

        logger.info(f"Publishing event {event_type.__name__} (ID: {event.event_id}) to {len(handlers)} handlers.")
        
        # Dispatch to all subscribers concurrently
        tasks = [self._safely_handle(handler, event) for handler in handlers]
        await asyncio.gather(*tasks)

    async def _safely_handle(self, handler: EventHandler, event: BaseEvent) -> None:
        """Wraps handler execution with error isolation."""
        try:
            await handler.handle(event)
        except Exception as e:
            logger.exception(f"Error in event handler {handler.__class__.__name__} for event {type(event).__name__}: {e}")
