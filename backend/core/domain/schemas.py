"""
Zero-Trust Domain Schemas Module
================================
Provides strict Pydantic v2 domain schemas for contract management, metadata,
and command messaging with extra='forbid', explicit validation rules, UUIDs,
and vector clocks.
"""

from datetime import datetime
from decimal import Decimal
from enum import Enum
from typing import Any, Dict, List, Optional
from uuid import UUID, uuid4
from pydantic import BaseModel, ConfigDict, Field, model_validator


class ContractStatus(str, Enum):
    """Enumeration of valid contract lifecycle states."""
    DRAFT = "DRAFT"
    PENDING_SIGNATURE = "PENDING_SIGNATURE"
    ACTIVE = "ACTIVE"
    SUSPENDED = "SUSPENDED"
    TERMINATED = "TERMINATED"
    EXPIRED = "EXPIRED"


class ContractMetadata(BaseModel):
    """
    Contract Metadata Schema (Zero-Trust)
    Tracks immutable contract identity, versioning, vector clocks, and cryptographic integrity hashes.
    """
    model_config = ConfigDict(
        extra="forbid",
        frozen=True,
        validate_assignment=True,
        str_strip_whitespace=True
    )

    contract_id: UUID = Field(
        ...,
        description="Unique global identifier (UUID v4) for the contract."
    )
    title: str = Field(
        ...,
        min_length=1,
        max_length=255,
        description="Official title of the legal contract."
    )
    client_id: UUID = Field(
        ...,
        description="Identifier of the client associated with the contract."
    )
    status: ContractStatus = Field(
        default=ContractStatus.DRAFT,
        description="Current lifecycle status of the contract."
    )
    version: int = Field(
        default=1,
        ge=1,
        description="Monotonically increasing version number for optimistic locking."
    )
    vector_clock: Dict[str, int] = Field(
        default_factory=dict,
        description="Vector clock mapping node identifiers to event sequence counters."
    )
    created_at: datetime = Field(
        default_factory=datetime.utcnow,
        description="Timestamp when the contract metadata was created (UTC)."
    )
    updated_at: datetime = Field(
        default_factory=datetime.utcnow,
        description="Timestamp when the contract metadata was last updated (UTC)."
    )
    created_by: UUID = Field(
        ...,
        description="Identifier of the user who created the contract."
    )
    metadata_signature: Optional[str] = Field(
        default=None,
        description="HMAC or digital signature ensuring tamper-proof zero-trust integrity."
    )


class CreateContractPayload(BaseModel):
    """
    Payload for creating a new legal contract with strict validation rules.
    """
    model_config = ConfigDict(
        extra="forbid",
        validate_assignment=True,
        str_strip_whitespace=True
    )

    contract_id: UUID = Field(
        default_factory=uuid4,
        description="Unique identifier for the contract. Generated automatically if omitted."
    )
    title: str = Field(
        ...,
        min_length=1,
        max_length=255,
        description="Contract title."
    )
    client_id: UUID = Field(
        ...,
        description="Associated client UUID."
    )
    parties: List[str] = Field(
        ...,
        min_length=1,
        description="List of legal parties involved in the contract."
    )
    terms_and_conditions: str = Field(
        ...,
        min_length=10,
        description="Full legal terms and conditions text."
    )
    value: Optional[Decimal] = Field(
        default=None,
        ge=Decimal("0.00"),
        description="Monetary value of the contract."
    )
    currency: str = Field(
        default="YER",
        min_length=3,
        max_length=3,
        description="ISO 4217 currency code (default: Yemeni Rial 'YER')."
    )
    effective_date: datetime = Field(
        ...,
        description="Date and time when the contract becomes effective."
    )
    expiration_date: Optional[datetime] = Field(
        default=None,
        description="Optional date and time when the contract expires."
    )
    custom_attributes: Dict[str, Any] = Field(
        default_factory=dict,
        description="Extensible metadata key-value pairs for domain-specific attributes."
    )
    vector_clock: Dict[str, int] = Field(
        default_factory=dict,
        description="Initial vector clock state from the originating device."
    )

    @model_validator(mode="after")
    def validate_dates(self) -> "CreateContractPayload":
        """Ensures that expiration_date occurs strictly after effective_date if provided."""
        if self.expiration_date and self.effective_date:
            if self.expiration_date <= self.effective_date:
                raise ValueError("expiration_date must be strictly greater than effective_date.")
        return self


class CommandMessage(BaseModel):
    """
    Command Message Schema for CQRS Command Bus execution.
    Represents an intent to change system state with zero-trust payload validation.
    """
    model_config = ConfigDict(
        extra="forbid",
        frozen=True,
        str_strip_whitespace=True
    )

    command_id: UUID = Field(
        default_factory=uuid4,
        description="Unique identifier for the command message."
    )
    command_type: str = Field(
        ...,
        min_length=1,
        max_length=100,
        description="String identifier specifying the command type (e.g., 'CreateContract')."
    )
    aggregate_id: UUID = Field(
        ...,
        description="Target aggregate root UUID."
    )
    payload: Dict[str, Any] = Field(
        ...,
        description="Command payload dictionary containing input parameters."
    )
    timestamp: datetime = Field(
        default_factory=datetime.utcnow,
        description="Timestamp when the command was issued."
    )
    client_node_id: str = Field(
        ...,
        min_length=1,
        description="Identifier of the client node initiating the command."
    )
    vector_clock: Dict[str, int] = Field(
        default_factory=dict,
        description="Vector clock snapshot at the time of command issuance."
    )
    signature: Optional[str] = Field(
        default=None,
        description="Cryptographic signature verifying command authenticity."
    )
