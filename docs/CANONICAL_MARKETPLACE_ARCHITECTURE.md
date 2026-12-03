# Canonical Marketplace Architecture

## Source of truth

`MarketplaceStore` owns the demo requirement record under `marketplace_demo_v1:<buyerId>`. A record contains typed input, eligible provider queue, current index, deadline, matched provider, state and append-only history.

## Adapters

- Customer reads and commands its buyer partition.
- `DemoTechnicianMarketplaceRepository` projects offers and jobs for `technician-2`.
- `CompanyMarketplaceRepository` projects offers and jobs for `company-1`.
- `CorporateEnterpriseRepository` submits requirements using the organization ID as buyer owner.
- `WorkforceRepository` receives one idempotent job when a Company offer is accepted.

Adapters do not maintain a second quote, booking, payment or review state machine.

## State sequence

`finding -> awaiting -> quotation -> confirmed -> scheduled -> working -> completed`

Quote acceptance, booking confirmation, slot agreement, work report, completion acknowledgement, payment start/failure/settlement and review are separate history events. A receipt is derived only after settlement. A review is published only after verified completion and remains immutable.

## Security boundary

The demo applies client-side checks for type, coverage, specialty, radius, consent, deadlines, snapshots and owner identity. Production must move every authorization and concurrency decision to authenticated server commands with resource versions and idempotency keys.
