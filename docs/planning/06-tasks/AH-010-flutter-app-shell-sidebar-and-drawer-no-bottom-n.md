# AH-010: Flutter app shell: sidebar and drawer, no bottom nav, theme

**Drop:** 1  
**Milestone:** M1 App shell and family set-up  
**Depends on:** AH-001, AH-006  
**Read first:** `02-design/ux-principles.md`, `02-design/sidebar-map.md`, `design/page-02-principles-and-drawer.png`  
**Requirements:** AH-AUTH-01, AH-AUTH-05, AH-NFR-06, AH-NFR-08, AH-NFR-10, AH-NFR-14, AH-NFR-12 (`01-product/scope.md`)  
**Size:** about one Claude session. If it grows, stop and split it.

## Goal

The look and navigation from the concepts.

## Scope

- Riverpod (code generation), go_router, layered `data/`, `domain/`, `presentation/`; screens are `ConsumerWidget`s; no `setState`
- Design tokens from the concept (dark theme, colours, type, radius) in `BrandTokens` + `buildAppTheme`
- Mobile: app bar with menu button opening a drawer; web and tablet: permanent sidebar with chat panel and content panel (see `design/page-03-today.png`)
- Sidebar items driven by the member's effective permissions from the API (hidden, not greyed); Phase 2/3 sections not shown in Phase 1
- Chat composer always reachable: text, mic button, camera button

## Acceptance criteria

- [ ] There is no BottomNavigationBar or NavigationBar anywhere (a widget test asserts this)
- [ ] Golden tests match the concept layout at 390x844 and 1440x900
- [ ] All tests below pass in CI; no new lint warnings
- [ ] Small PR titled `AH-010: Flutter app shell: sidebar and drawer, no bottom nav, theme`, with a summary of what changed and where

## Tests to write

- Widget test: sidebar shows only permitted features
- Lint: `setState` banned via custom lint or CI grep

## Out of scope

Anything not listed above, and every Phase 2 or 3 feature (`01-product/phase1-scope.md`). Ask Jeandre before changing the schema beyond what this task lists.
