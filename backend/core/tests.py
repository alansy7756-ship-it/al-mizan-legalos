"""
Unit Tests for Core Architecture: Pydantic Schemas, CQRS Bus, and Offline-First Sync Engine.
==========================================================================================
"""

import unittest
import asyncio
from datetime import datetime, timedelta
from uuid import uuid4
from pydantic import ValidationError

from core.domain.schemas import ContractMetadata, CreateContractPayload, ContractStatus, CommandMessage
from core.cqrs.bus import CommandBus, EventBus, BaseCommand, BaseEvent, CommandHandler, EventHandler
from core.sync.engine import SyncEngine, VectorClockUtils, ConflictResolutionStrategy


class TestDomainSchemas(unittest.TestCase):
    """Test suite for Zero-Trust Pydantic v2 Schemas."""

    def test_create_contract_payload_valid(self):
        payload = CreateContractPayload(
            title="عقد تمثيل قانوني",
            client_id=uuid4(),
            parties=["شركة الأمل", "مكتب المحاماة"],
            terms_and_conditions="شروط وأحكام العقد القانوني الكاملة للتجارة والتقاضي.",
            value=500000.00,
            currency="YER",
            effective_date=datetime.utcnow(),
            expiration_date=datetime.utcnow() + timedelta(days=365),
            vector_clock={"node_1": 1}
        )
        self.assertEqual(payload.title, "عقد تمثيل قانوني")
        self.assertEqual(payload.currency, "YER")

    def test_create_contract_payload_extra_forbid(self):
        """Ensures extra fields are forbidden (Zero-Trust Data Pollution Prevention)."""
        with self.assertRaises(ValidationError):
            CreateContractPayload(
                title="عقد باطل",
                client_id=uuid4(),
                parties=["أ"],
                terms_and_conditions="شروط قصيرة غير مقبولة",
                effective_date=datetime.utcnow(),
                vector_clock={},
                malicious_field="hack_attempt"
            )

    def test_date_validation_rule(self):
        """Ensures expiration_date must be strictly after effective_date."""
        now = datetime.utcnow()
        with self.assertRaises(ValidationError):
            CreateContractPayload(
                title="عقد متعاكس التواريخ",
                client_id=uuid4(),
                parties=["أ", "ب"],
                terms_and_conditions="شروط وأحكام صحيحة تماماً للتجارة.",
                effective_date=now,
                expiration_date=now - timedelta(days=1),
                vector_clock={}
            )


class DummyCommand(BaseCommand):
    pass


class DummyEvent(BaseEvent):
    pass


class DummyCommandHandler(CommandHandler):
    async def handle(self, command: BaseCommand):
        return f"Handled command {command.command_id}"


class DummyEventHandler(EventHandler):
    def __init__(self):
        self.handled_events = []

    async def handle(self, event: BaseEvent):
        self.handled_events.append(event)


class TestCQRSEngine(unittest.TestCase):
    """Test suite for CQRS CommandBus and EventBus."""

    def test_command_bus_dispatch(self):
        loop = asyncio.get_event_loop()
        bus = CommandBus()
        handler = DummyCommandHandler()
        bus.register(DummyCommand, handler)

        cmd = DummyCommand()
        result = loop.run_until_complete(bus.dispatch(cmd))
        self.assertIn("Handled command", result)

    def test_event_bus_publish(self):
        loop = asyncio.get_event_loop()
        event_bus = EventBus()
        handler = DummyEventHandler()
        event_bus.subscribe(DummyEvent, handler)

        event = DummyEvent(aggregate_id=uuid4())
        loop.run_until_complete(event_bus.publish(event))
        self.assertEqual(len(handler.handled_events), 1)
        self.assertEqual(handler.handled_events[0].event_id, event.event_id)


class TestSyncEngine(unittest.TestCase):
    """Test suite for Vector Clocks and Offline-First Sync Reconciliation."""

    def test_vector_clock_comparison(self):
        vc1 = {"a": 2, "b": 1}
        vc2 = {"a": 1, "b": 1}
        self.assertEqual(VectorClockUtils.compare(vc1, vc2), "AFTER")
        self.assertEqual(VectorClockUtils.compare(vc2, vc1), "BEFORE")
        self.assertEqual(VectorClockUtils.compare(vc1, vc1), "EQUAL")

        vc3 = {"a": 2, "b": 0}
        vc4 = {"a": 0, "b": 2}
        self.assertEqual(VectorClockUtils.compare(vc3, vc4), "CONCURRENT")

    def test_sync_engine_lww_conflict_resolution(self):
        engine = SyncEngine(node_id="server_test")
        entity_id = uuid4()
        now = datetime.utcnow()

        local = {
            "id": entity_id,
            "data": {"title": "Local Update"},
            "version": 2,
            "vector_clock": {"client_1": 2, "server_test": 1},
            "updated_at": now
        }
        remote = {
            "id": entity_id,
            "data": {"title": "Remote Update"},
            "version": 2,
            "vector_clock": {"client_1": 1, "server_test": 2},
            "updated_at": now - timedelta(seconds=10) # Local is newer
        }

        resolved, strategy, reason = engine.reconcile_entity(local, remote)
        self.assertEqual(strategy, ConflictResolutionStrategy.LAST_WRITE_WINS)
        self.assertEqual(resolved["data"]["title"], "Local Update")


if __name__ == "__main__":
    unittest.main()
