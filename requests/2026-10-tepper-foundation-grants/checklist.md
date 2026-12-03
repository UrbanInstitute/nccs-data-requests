# Request checklist: 2026-10-tepper-foundation-grants

> ⚠️ **This repo is PUBLIC.** Nothing committed here is private. Put the
> requester's identity and the verbatim ask in `_private.md` (gitignored),
> never in this file, the `.qmd`, or `_pins.csv`. This checklist records only
> non-confidential gate decisions.

## Public-safe gate (required for *every* request)

- [x] **Public-safe:** uses only public IRS 990-PF e-file data on one
      foundation; the `.qmd` names the foundation (a public filer) but not
      the requester. → **yes**

## Promotion gates (all three required to publish a data story, ADR 0025)

- [ ] **Generalizable**: not as written; one foundation's grant list. The
      reusable part is the method: a one-EIN pull from the 990-PF grants-paid
      schedule checked against the Part I total, and the point that Schedule B donors
      cannot be identified from public e-file.
- [x] **Public-safe**: confirmed `yes` above.
- [ ] **Worth reading**: not yet; stays a private deliverable.

## Graduation notes (ADR 0024)

- **Read helper reused:** this is the second request (after
  2026-10-nashville-msa `build-funders.R`) to read the 990-PF grants-paid
  table under `efilepf_*`, and `R/request_read.R::read_efile_table` only
  covers `efile_v2_1` CSVs. A one-EIN DuckDB read over the `efilepf_v3_1`
  parquet belongs in `nccsdata` or in `request_read.R`.
