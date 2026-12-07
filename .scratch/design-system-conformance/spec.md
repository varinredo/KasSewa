# Design System Conformance

Status: ready-for-agent

## Problem Statement

`DESIGN.md` is the target contract for the KasSewa UI (theme, components, navigation, screens, copy, accessibility), but the current implementation still has four tabs, no Manrope font, and several behaviours that do not match the document. The older `catatan-servis` backlog also contradicts the Servis direction that `DESIGN.md` now defines (1:N without sync versus 1:1 with the Penyesuaian staying linked).

## Solution

Bring the app in line with `DESIGN.md` through 15 tracer-bullet tickets, from the theme foundation to final verification. Servis follows `DESIGN.md`: one Catatan Servis produces exactly one Penyesuaian that stays linked.

## Source of Truth

- `DESIGN.md` for UI/UX rules.
- `GLOSSARY.md` for domain vocabulary.
- `docs/adr/0001-satu-perjanjian-sewa-per-data.md`.
- Supersedes `.scratch/catatan-servis` for the Servis direction (see tickets 09–11).

## Tickets

`issues/01` through `issues/15`, numbered in dependency order.
