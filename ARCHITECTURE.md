# Client HQ architecture

Client HQ is a single-operator, local-first macOS app built with SwiftUI and the
Observation framework. Its design is intentionally small and explicit.

## Canonical ownership

| Concern | Source of truth |
| --- | --- |
| Client and workspace schema | `Models/WorkspaceModels.swift` |
| Reads, writes, cascade rules, and activity | `Services/ClientStore.swift` |
| Navigation and presentation intents | `App/AppState.swift` |
| Visual tokens and shared controls | `DesignSystem/Theme.swift` |
| Release version | `Config/Version.xcconfig` |

Do not introduce a second store, parallel relationship model, feature-specific
copy of client data, or another route for saving records. Screens derive their
state from the injected `ClientStore`; editors return changes through its typed
mutation methods.

## Persistence

The full `WorkspaceData` value is encoded to one JSON file after each mutation.
Writes use Foundation's atomic file option. Deleting a client cascades through
contacts, work, meetings, email, notes, and activity in `ClientStore` so related
records cannot become orphaned.

The current schema version is recorded inside `WorkspaceData`. Future schema
changes should add an explicit migration before increasing that number.

## Product boundaries

Client HQ does not contain hosted services, user accounts, automation rules,
webhooks, AI features, credential storage, or vendor-specific integrations.
Email composition uses the system `mailto:` handler. Email history is local and
must not imply that Client HQ sent, received, or synchronized a message itself.

## Interface

Use the shared palette, typography, spacing, buttons, form fields, row dividers,
and status badges. Prefer clear rows and sections to grids of summary cards.
Every control must describe a real action and every empty state should lead to
the next useful step.
