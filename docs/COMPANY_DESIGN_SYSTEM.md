# Company Design System

## Visual Direction

- Professional white and blue workspace with restrained green status accents.
- Compact cards, clear status labels and dense operational summaries rather than consumer marketing surfaces.
- `AppColors`, workspace panels, profile widgets and existing typography remain the source of truth.
- The approved Customer Home video hero is not changed by Company work.

## Interaction Rules

- Every list action must either persist a local state transition, open an existing workflow, or explain its backend boundary.
- Status changes are explicit and separate from payment, approval and review actions.
- Customer contact is shown only through the canonical consent-scoped marketplace lifecycle.
- Company data is keyed by the active Company account; branch and employee records must carry their parent identity.
- English labels are paired with concise Hindi meaning where new Company-only surfaces introduce copy.

## Component Patterns

- `WorkspacePanel` and `ListTile` for operational records.
- Summary strips for record counts, active counts and value totals.
- Tabbed workspace for CRM, catalogue, finance, AMC and reporting.
- Popup actions are labelled with the resulting state, not generic edit language.
