# ADR-004: Personal iOS Signing & Deployment Strategy (Free Apple ID vs. Paid Developer / TestFlight)

- **Status**: Accepted
- **Date**: 2026-12-17
- **Author**: Ram (Systems Architect)
- **Counterparties**: User (Apple account & signing decision), `ios-jessica` (Xcode target config — gated by human approval), `qa-veena` (pre-flight expiry verification), `security-bharat` (credential & supply-chain hygiene)
- **Related**: [Systems Architecture](../systems-architecture.md) · [Platform Requirements](../../specs/platform-requirements.md)

---

## Context

This app is a personal family app (not published on the public App Store) installed on the parent's iPhone and/or iPad for airplane travel. Apple enforces strict code-signing and provisioning-profile expiration rules on iOS/iPadOS devices. An expired provisioning profile causes iOS to refuse to open the app (*"No Longer Available"*)—which would be a catastrophic failure mid-trip with no Mac or reliable internet.

## Decision

Adopt a **two-phase official Apple signing strategy** (zero third-party sideloading daemons):

1. **Phase 1 — Stage 2 Development & Short Local Tests**: Use **Option A: Xcode + Free Apple ID (`Personal Team`, \$0)** via USB or local Wi-Fi.
   - Constraints acknowledged: **7-day hard certificate/profile expiry** per device and a **3 active sideloaded apps per device** limit (installing on both iPhone and iPad uses 1 of 3 slots on each device).
   - Travel rule: If traveling on Option A, re-build and install onto **both** iPhone and iPad the night before departure and only rely on it for trips `<= 6 days`.
2. **Phase 2 — Multi-Day Trips & Regular Family Use (Recommended)**: Upgrade to **Option B: Paid Apple Developer Program (\$99/yr)** using **Internal TestFlight** (or Xcode Direct Install).
   - **Internal TestFlight** requires **zero Apple App Review**, pushes builds wirelessly to both parents' iPhones and the iPad in ~5 minutes, and remains valid for **90 days** 100% offline.
   - **Xcode Direct Install** under a Paid Team remains valid for **1 year** 100% offline.
3. **Explicitly Reject Option C (AltStore / SideStore)**: Do not use third-party sideloading tools, WireGuard loopback refreshers, or third-party Apple ID login proxies.
4. **Human Approval Gate**: Any change to Bundle Identifier, Team ID, signing certificates, or provisioning profiles requires explicit user approval before execution.

## Alternatives Considered

| Alternative | Why Not Chosen |
| :--- | :--- |
| **Free Apple ID (`Personal Team`) permanently** | 7-day hard expiry creates a guaranteed mid-vacation lockout cliff on any trip longer than 6 days without a Mac. |
| **AltStore / SideStore** | Still bound by Apple's 7-day Free Apple ID limit, requires entering Apple ID credentials into third-party tooling (`security-bharat` concern), and refresh fails offline/on airplane Wi-Fi. |
| **Public App Store Distribution** | Unnecessary App Review overhead, Kids Category compliance paperwork, and maintenance burden for a personal family app (violates YAGNI). |

## Consequences

- **Positive**: Zero cost to start building and testing in Stage 2; clean, zero-code-change upgrade path to 90-day Internal TestFlight / 1-year Direct Install before long trips; zero third-party signing risk.
- **Trade-offs**: Multi-week travel reliability requires the \$99/yr Apple Developer Program membership.

## Reversal Cost

**Trivial.** Switching between Option A (`Personal Team`) and Option B (Paid Developer Team / TestFlight) requires only selecting the Team and Bundle ID in Xcode's *Signing & Capabilities* tab—zero Swift source or package changes.
