# NEXLIX V2.0 — Complete Starter Package

## Included
- `index.html`: responsive NEXLIX app UI with Dashboard, Sales, Inventory, Finance, People & Agents, RM8/bottle commission workflow, Reports, Settings.
- `manifest.webmanifest`, `sw.js`, app icons: installable PWA assets.
- `supabase_schema.sql`: starter database schema for Supabase.
- `SUPABASE_SETUP.md`: cloud setup notes.

## Important status
This package is a complete front-end starter and database scaffold, NOT a finished cloud-connected multi-user production system.
The app currently saves data locally per browser/device. Cloud sync and real role enforcement require a Supabase project, configuration, authentication integration, and tested row-level security policies.
Do not use real sensitive business data or invite staff/agents until cloud auth and policies have been completed and tested.

## Publish on GitHub Pages
1. Extract this ZIP.
2. Upload the CONTENTS of the extracted folder to the ROOT of the existing `NEXLIX` GitHub repository.
3. Replace files with the same names (`index.html`, manifest, service worker, icons).
4. Commit changes.
5. Keep GitHub Pages set to `main` and `/(root)`.

Do not upload the ZIP itself. Do not delete the repository.
