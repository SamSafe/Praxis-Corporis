# ADR 0002 — Application Code Is Proprietary (All Rights Reserved)

- Date: 2026-10-11; decided 2026-12-08.
- Status: accepted.
- Deciders: Sam.

## Context

Free launch and potential paid features are established. The repository is public,
and Sam is its only author. The imported asset licences (HRA CC BY 4.0, BodyParts3D
CC BY 4.0 with legacy CC BY-SA 2.1 Japan mesh notices, NLM Visible Human terms and
conditions) cover data rather than code, and Godot is MIT, so none of them restricts
the application code licence. TotalSegmentator is used offline as a tool, with free
Apache-2.0 tasks only.

## Decision

The application code, tools, documentation and original study text are proprietary,
all rights reserved, as stated in [LICENSE](../../LICENSE). Public repository access
grants only the rights the hosting service's terms require. Distributed builds need
a separate end-user licence before public release.

This keeps every later option open: an open-source licence can still be applied,
whereas one already granted for a released version cannot be withdrawn.

## Consequences

- Engine notices and asset terms still apply independently and ship with each build.
- Outside contributions need a written agreement assigning or licensing them to Sam
  before they are accepted, so the code can still be relicensed.
- Paid features must still be checked against each source's terms; for example,
  licensed TotalSegmentator tasks are free only for non-commercial use.
