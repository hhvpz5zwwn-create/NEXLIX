# Supabase setup required for cloud sync

1. Create a Supabase project at https://supabase.com.
2. Open SQL Editor and run `supabase_schema.sql`.
3. Create user accounts in Authentication for Admin, Staff and Agents.
4. Add matching rows in `public.profiles` with roles `admin`, `staff`, or `agent`.
5. Configure and test Row Level Security policies for the exact permissions you want.
6. Add the Supabase project URL and anon/public key to `window.NEXLIX_CLOUD` in `index.html`.

Never put the Supabase `service_role` secret in frontend code.

## Current limitation
This starter does not yet connect forms to Supabase or implement authenticated role enforcement. It is not yet safe for real multi-user use. The schema is a starting point and needs policy review/testing before production.
