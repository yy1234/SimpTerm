# SimpTerm Quick Connect + Terminal Design

**Date:** 2026-02-05

## Goals
- Provide a Termius‑like, polished mobile UI for Hosts and Quick Connect.
- Enable password‑based SSH connection to a user’s computer from the app.
- Keep UX mobile‑first with a fast “connect now” flow and a clear visual hierarchy.

## Information Architecture
- Bottom navigation with 3 tabs: **Hosts**, **Terminal**, **Settings**.
- **Hosts** is the default landing view.
- Floating Action Button (FAB) “+” opens a **Quick Connect** bottom sheet.

## Host List (Termius‑style)
- Top: search field (full‑width, rounded, subtle border), optional tags row (horizontal scroll).
- List: card‑style host tiles with OS icon, alias, IP, username, and status dot.
- Swipe actions: **Connect / Edit / Delete**.
- Empty state: minimal copy + primary CTA to add/quick connect.

## Quick Connect Bottom Sheet
- Single unified sheet (no extra chooser):
  - Host/IP
  - Username
  - Password (show/hide)
  - Port (default 22, numeric keyboard)
  - “Save as host” toggle
  - Primary action: **Connect**
- On success: navigate to Terminal view.
- On failure: stay in sheet, show inline error, keep entered values.

## Terminal View (MVP)
- Top status bar: host name + connection state (connecting/connected/error).
- Terminal area powered by **xterm**.
- Minimal toolbar to disconnect/reconnect.
- Input handled by system keyboard in MVP; virtual keyboard bar to follow.

## Visual Style
- **Dark minimal + subtle glass** (Termius‑like but cleaner).
- Base colors:
  - Background: #0F172A
  - Surface: #111827 → #0B1220 gradient
  - Border: #334155
  - Primary: #3B82F6
  - Text: #F1F5F9 / #94A3B8
- Typography:
  - UI: IBM Plex Sans
  - Terminal: JetBrains Mono
- Motion: 200–240ms ease‑out on sheet & cards, no layout‑shifting scales.

## State Management
- **Riverpod** for all UI state.
- Providers:
  - `hostsListProvider`
  - `quickConnectControllerProvider`
  - `terminalSessionProvider(hostId)`
  - `settingsProvider`

## Error Handling
- Distinguish auth failure vs timeout vs unreachable.
- Inline errors in sheet; retry button.
- Status pill in Terminal for connection state.

## Testing (High‑level)
- Widget tests: Hosts empty state, FAB sheet fields, error message visibility.
- Unit tests: controller validation and connection attempt flow (mocked).

