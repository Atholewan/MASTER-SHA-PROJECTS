# MASTER SHA GLOBAL — Secure Enquiries & Review Admin Bundle

This bundle upgrades the static website to use Supabase for persistent enquiry storage, moderated student reviews, and a password-protected admin dashboard.

## Files
- `MASTER_SHA_GLOBAL_Backend_Ready.html` — public website; deploy this as your homepage (rename to `index.html`).
- `MASTER_SHA_GLOBAL_Admin.html` — private admin interface; deploy alongside the homepage (for example `/admin.html`).
- `MASTER_SHA_GLOBAL_supabase_setup.sql` — database tables, validation, and row-level security policies.

## 1. Create the Supabase project
1. Create a project at https://supabase.com/ and keep its database password private.
2. In Project Settings → API (or Data API / API Keys, depending on dashboard version), copy the Project URL and the publishable/anon public key. **Never put a service-role/secret key in either HTML file.**
3. Open `MASTER_SHA_GLOBAL_supabase_setup.sql` in the Supabase SQL Editor and run the full script.

## 2. Configure both HTML files
In both HTML files, replace:
- `https://YOUR-PROJECT.supabase.co` with your Supabase Project URL.
- `YOUR_SUPABASE_ANON_KEY` with the publishable/anon public key.

The browser key is not a secret. The SQL policies are the security boundary. Keep the Supabase service-role/secret key server-side only.

## 3. Create the first administrator
1. In Supabase → Authentication → Users, add an administrator using an email address controlled by the business. Set a strong unique password and enable MFA if available.
2. Copy that user's UUID.
3. In SQL Editor, run (replace the UUID):

```sql
insert into public.admin_users (user_id) values ('PASTE-AUTH-USER-UUID-HERE');
```

4. Visit `/admin.html`, sign in, and confirm that the Enquiries and Reviews tabs load. Do not create a public admin-signup form. Only add trusted staff manually to `admin_users`.

## 4. Publish
Upload the public HTML as `index.html` and the admin file as `admin.html` to a static host that serves HTTPS (for example Netlify, Cloudflare Pages, or your existing web host). The website and admin page must use the same configured Supabase project.

## 5. Test before launch
- Submit a test enquiry and confirm it appears in Admin → Enquiries.
- Submit a test review and confirm it appears as `pending`, not on the public website.
- Approve it in Admin → Reviews and refresh the public website; it should then appear.
- Reject a test review and confirm it remains hidden.
- Test sign-out and confirm a non-admin account cannot access records.
- Delete test personal data after testing.

## Security and operational notes
- Public visitors can insert enquiries and pending reviews, but cannot read enquiries, edit records, or publish reviews. Admin permissions are enforced by Supabase Row Level Security, not by hiding the admin page.
- The public site displays only approved reviews. Publish testimonials only after confirming they are genuine and the student has consented to public display.
- The database stores contact details. Restrict staff access, use MFA, publish a privacy notice, set a retention/deletion policy, and do not collect identity documents or sensitive data through this form.
- This starter uses Supabase's public browser API and database RLS. Before high-volume production use, add CAPTCHA/anti-spam and rate limiting (typically through an edge/server function), backups, monitoring, and a formal privacy/compliance review.
- No credentials have been inserted because the business's Supabase project and admin account must be owned by you.
- The floating WhatsApp button still needs the real business WhatsApp number configured in the website source. Contact address/email placeholders also need real business details.

## Troubleshooting
- “service is not configured”: the Project URL or public key placeholders remain in the HTML.
- “could not submit”: confirm the SQL script ran, table names are correct, the public key is from the same project, and browser console/network logs show no blocked request.
- Admin sign-in succeeds but dashboard says not authorised: add that authenticated user's UUID to `public.admin_users`.
- Never resolve a permission issue by exposing the service-role key or disabling RLS.
