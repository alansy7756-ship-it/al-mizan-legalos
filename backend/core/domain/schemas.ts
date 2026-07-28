/**
 * Shared TypeScript Contracts & Interfaces
 * ========================================
 * Generated to match backend/core/domain/schemas.py Pydantic v2 domain schemas.
 * Provided for frontend integration and type-safe API communication.
 */

export type UUID = string;
export type DateTimeISO = string;

/** Enumeration of valid contract lifecycle states matching backend ContractStatus. */
export enum ContractStatus {
  DRAFT = "DRAFT",
  PENDING_SIGNATURE = "PENDING_SIGNATURE",
  ACTIVE = "ACTIVE",
  SUSPENDED = "SUSPENDED",
  TERMINATED = "TERMINATED",
  EXPIRED = "EXPIRED"
}

/** Vector clock mapping node identifiers to event sequence counters. */
export type VectorClock = Record<string, number>;

/**
 * Contract Metadata Interface (Zero-Trust)
 * Tracks immutable contract identity, versioning, vector clocks, and cryptographic integrity hashes.
 */
export interface ContractMetadata {
  contract_id: UUID;
  title: string;
  client_id: UUID;
  status: ContractStatus;
  version: number;
  vector_clock: VectorClock;
  created_at: DateTimeISO;
  updated_at: DateTimeISO;
  created_by: UUID;
  metadata_signature?: string | null;
}

/**
 * Payload interface for creating a new legal contract.
 */
export interface CreateContractPayload {
  contract_id?: UUID;
  title: string;
  client_id: UUID;
  parties: string[];
  terms_and_conditions: string;
  value?: number | null;
  currency: string; // ISO 4217, default "YER"
  effective_date: DateTimeISO;
  expiration_date?: DateTimeISO | null;
  custom_attributes: Record<string, unknown>;
  vector_clock: VectorClock;
}

/**
 * Command Message Interface for CQRS Command Bus execution.
 */
export interface CommandMessage {
  command_id: UUID;
  command_type: string;
  aggregate_id: UUID;
  payload: Record<string, unknown>;
  timestamp: DateTimeISO;
  client_node_id: string;
  vector_clock: VectorClock;
  signature?: string | null;
}

/**
 * Sync Result Payload for Offline-First synchronization.
 */
export interface SyncConflictResolution {
  entity_id: UUID;
  strategy: string;
  reason: string;
}

export interface SyncBatchResult {
  synced: Array<Record<string, unknown>>;
  conflicts_resolved: SyncConflictResolution[];
  errors: Array<{ entity_id: UUID; error: string }>;
}
