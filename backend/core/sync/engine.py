"""
Offline-First Sync Engine Module
================================
Provides robust synchronization logic for offline-first clients and server nodes,
incorporating Vector Version Control (Vector Clocks) and Last-Write-Wins (LWW)
conflict resolution strategies.
"""

import logging
from datetime import datetime
from enum import Enum
from typing import Any, Dict, List, Optional, Tuple
from uuid import UUID

logger = logging.getLogger(__name__)


class ConflictResolutionStrategy(str, Enum):
    """Supported conflict resolution strategies during synchronization."""
    SERVER_WINS = "SERVER_WINS"
    CLIENT_WINS = "CLIENT_WINS"
    LAST_WRITE_WINS = "LAST_WRITE_WINS"
    VECTOR_CLOCK_CAUSAL = "VECTOR_CLOCK_CAUSAL"
    MANUAL_MERGE_REQUIRED = "MANUAL_MERGE_REQUIRED"


class VectorClockUtils:
    """Utility class for vector clock operations and causality comparisons."""

    @staticmethod
    def compare(vc1: Dict[str, int], vc2: Dict[str, int]) -> str:
        """
        Compares two vector clocks to determine causal relationship.
        
        Returns:
            - 'BEFORE': vc1 causally precedes vc2
            - 'AFTER': vc1 causally succeeds vc2
            - 'EQUAL': vc1 and vc2 represent identical causal states
            - 'CONCURRENT': vc1 and vc2 have concurrent/conflicting changes
        """
        keys = set(vc1.keys()).union(set(vc2.keys()))
        
        greater_or_equal = True
        less_or_equal = True

        for k in keys:
            v1 = vc1.get(k, 0)
            v2 = vc2.get(k, 0)
            if v1 > v2:
                less_or_equal = False
            if v1 < v2:
                greater_or_equal = False

        if greater_or_equal and less_or_equal:
            return "EQUAL"
        if greater_or_equal:
            return "AFTER"
        if less_or_equal:
            return "BEFORE"
        return "CONCURRENT"

    @staticmethod
    def merge(vc1: Dict[str, int], vc2: Dict[str, int]) -> Dict[str, int]:
        """Merges two vector clocks by taking the element-wise maximum."""
        keys = set(vc1.keys()).union(set(vc2.keys()))
        merged = {}
        for k in keys:
            merged[k] = max(vc1.get(k, 0), vc2.get(k, 0))
        return merged

    @staticmethod
    def increment(vc: Dict[str, int], node_id: str) -> Dict[str, int]:
        """Returns a new vector clock with the counter for node_id incremented by 1."""
        new_vc = dict(vc)
        new_vc[node_id] = new_vc.get(node_id, 0) + 1
        return new_vc


class SyncEngine:
    """
    Core synchronization engine managing entity state reconciliation between
    offline clients and central backend storage.
    """

    def __init__(self, node_id: str = "server_primary") -> None:
        self.node_id = node_id
        logger.info(f"Initialized SyncEngine with node_id: {node_id}")

    def reconcile_entity(
        self,
        local_state: Dict[str, Any],
        remote_state: Dict[str, Any]
    ) -> Tuple[Dict[str, Any], ConflictResolutionStrategy, str]:
        """
        Reconciles local entity state (client) with remote entity state (server)
        using Vector Clocks and Last-Write-Wins (LWW) fallback.
        
        Expected entity dictionary structure:
            {
                "id": UUID or str,
                "data": Dict[str, Any],
                "version": int,
                "vector_clock": Dict[str, int],
                "updated_at": datetime
            }
            
        Returns:
            Tuple of (resolved_state, applied_strategy, resolution_description)
        """
        entity_id = local_state.get("id", remote_state.get("id", "unknown"))
        logger.info(f"Reconciling entity ID: {entity_id}")

        vc_local = local_state.get("vector_clock", {})
        vc_remote = remote_state.get("vector_clock", {})

        causality = VectorClockUtils.compare(vc_local, vc_remote)

        if causality == "EQUAL":
            logger.debug(f"Entity {entity_id}: States are identical (EQUAL). Keeping remote.")
            return remote_state, ConflictResolutionStrategy.VECTOR_CLOCK_CAUSAL, "States are equal; no action needed."

        elif causality == "BEFORE":
            # Local is older than remote -> Remote wins causally
            logger.debug(f"Entity {entity_id}: Local state precedes remote state (BEFORE). Remote wins.")
            return remote_state, ConflictResolutionStrategy.VECTOR_CLOCK_CAUSAL, "Remote state causally succeeds local."

        elif causality == "AFTER":
            # Local succeeds remote -> Local wins causally
            logger.debug(f"Entity {entity_id}: Local state succeeds remote state (AFTER). Local wins.")
            merged_vc = VectorClockUtils.merge(vc_local, vc_remote)
            resolved = dict(local_state)
            resolved["vector_clock"] = merged_vc
            return resolved, ConflictResolutionStrategy.VECTOR_CLOCK_CAUSAL, "Local state causally succeeds remote."

        else:
            # CONCURRENT conflict detected -> Fall back to Last-Write-Wins (LWW)
            logger.warning(f"Entity {entity_id}: Concurrent modifications detected! Applying Last-Write-Wins (LWW).")
            
            ts_local = local_state.get("updated_at")
            ts_remote = remote_state.get("updated_at")

            # Handle datetime parsing or comparison
            if isinstance(ts_local, str):
                ts_local = datetime.fromisoformat(ts_local)
            if isinstance(ts_remote, str):
                ts_remote = datetime.fromisoformat(ts_remote)

            # Fallback if timestamps are missing
            if not ts_local:
                ts_local = datetime.min
            if not ts_remote:
                ts_remote = datetime.min

            merged_vc = VectorClockUtils.merge(vc_local, vc_remote)

            if ts_local >= ts_remote:
                logger.info(f"Entity {entity_id}: LWW resolved to Local (timestamp {ts_local} >= {ts_remote}).")
                resolved = dict(local_state)
                resolved["vector_clock"] = merged_vc
                return resolved, ConflictResolutionStrategy.LAST_WRITE_WINS, "Concurrent conflict resolved via LWW: Local timestamp is newer or equal."
            else:
                logger.info(f"Entity {entity_id}: LWW resolved to Remote (timestamp {ts_remote} > {ts_local}).")
                resolved = dict(remote_state)
                resolved["vector_clock"] = merged_vc
                return resolved, ConflictResolutionStrategy.LAST_WRITE_WINS, "Concurrent conflict resolved via LWW: Remote timestamp is newer."

    def process_sync_batch(
        self,
        client_sync_payloads: List[Dict[str, Any]],
        server_state_registry: Dict[str, Dict[str, Any]]
    ) -> Dict[str, Any]:
        """
        Processes a batch of offline client synchronization payloads against the server state registry.
        
        Args:
            client_sync_payloads: List of entity states from the client.
            server_state_registry: Mapping of entity_id -> server state dictionary.
            
        Returns:
            Sync report containing accepted updates, conflict resolutions, and errors.
        """
        logger.info(f"Processing sync batch of {len(client_sync_payloads)} items.")
        
        results = {
            "synced": [],
            "conflicts_resolved": [],
            "errors": []
        }

        for client_item in client_sync_payloads:
            entity_id = client_item.get("id")
            if not entity_id:
                results["errors"]["unknown"] = "Missing entity ID in client sync payload."
                continue

            try:
                server_item = server_state_registry.get(str(entity_id))
                
                if not server_item:
                    # New entity created offline -> accept and assign server vector clock
                    new_vc = VectorClockUtils.increment(client_item.get("vector_clock", {}), self.node_id)
                    accepted_item = dict(client_item)
                    accepted_item["vector_clock"] = new_vc
                    results["synced"].append(accepted_item)
                    logger.info(f"Accepted new offline-created entity: {entity_id}")
                else:
                    # Reconcile existing entity
                    resolved_state, strategy, reason = self.reconcile_entity(client_item, server_item)
                    
                    # Increment server vector clock for the update
                    resolved_state["vector_clock"] = VectorClockUtils.increment(
                        resolved_state["vector_clock"], self.node_id
                    )
                    
                    if strategy != ConflictResolutionStrategy.VECTOR_CLOCK_CAUSAL or client_item != resolved_state:
                        results["conflicts_resolved"].append({
                            "entity_id": str(entity_id),
                            "strategy": strategy,
                            "reason": reason
                        })
                    
                    results["synced"].append(resolved_state)
            
            except Exception as e:
                logger.exception(f"Error syncing entity {entity_id}: {e}")
                results["errors"].append({
                    "entity_id": str(entity_id),
                    "error": str(e)
                })

        logger.info(f"Sync batch completed. Synced: {len(results['synced'])}, Conflicts: {len(results['conflicts_resolved'])}, Errors: {len(results['errors'])}")
        return results
