# Balaji Charity &™ — Beginner Setup (Acode + Supabase + GitHub + Netlify)

## Safety before launch
A responsible adult should supervise the charity, donation account, payment QR, Supabase owner account and admin access. Check applicable Indian rules and permissions before asking the public for donations. Do not publish personal phone numbers, home addresses, bank details, private receipts or identity documents. This website records payment claims; it is not a payment gateway.

## 1. Files and folder
Keep all files together in one folder named `balaji-charity`:
- `index.html` — public website
- `style.css` — glass design, snow and animations
- `script.js` — public site, realtime, donation form and login modal
- `admin.html` — admin dashboard
- `admin.js` — admin controls
- `supabase.sql` — database and security rules
- `README.md` — this guide

## 2. Make Supabase project
1. Open https://supabase.com (adult supervision).
2. Sign in and tap **New project**.
3. Give it a name, set a strong database password and save that password privately.
4. Wait until project is ready.
5. Open **SQL Editor → New query**.
6. Open `supabase.sql`, copy all its contents, paste in SQL Editor and tap **Run**.
7. SQL creates the tables, RLS policies and two public storage buckets (`proofs`, `site-assets`).

## 3. Get Supabase URL and anon key
1. In Supabase open **Project Settings → API** (dashboard labels can change).
2. Copy **Project URL**.
3. Copy **anon/public key** (sometimes called publishable key).
4. In BOTH `script.js` and `admin.js`, replace `YOUR_SUPABASE_PROJECT_URL` and `YOUR_SUPABASE_ANON_KEY`.
5. Never use a `service_role` or secret key in browser code. The anon key is public; RLS protects the database.

## 4. Make the admin account
1. Supabase → **Authentication → Users → Add user**.
2. A responsible adult creates the administrator email and a strong private password there. Do not put the password in JavaScript or GitHub.
3. Copy the user's UUID from the Auth Users list.
4. In SQL Editor run this, replacing the example UUID:
   `insert into public.admin_users(user_id) values ('PASTE-ADMIN-UUID-HERE');`
5. Only approved UUIDs in `admin_users` can access admin operations. Do not enable public admin sign-up.
6. Visit `your-site.netlify.app/admin.html` and sign in.

## 5. Storage and realtime
The SQL creates `proofs` and `site-assets` buckets with public read and admin-only write rules. If the buckets were not created, open Storage and create those exact bucket names as Public, then rerun the storage policy section in SQL.
For realtime, open **Database → Publications → supabase_realtime** and confirm `donations` is enabled. SQL attempts to add it automatically.

## 6. Acode on Android
1. Open Acode and create folder `balaji-charity`.
2. Create the seven files above.
3. Paste each matching file's full code and save.
4. Add Supabase URL/key to `script.js` and `admin.js`.
5. Preview `index.html`. Full Supabase behavior should be tested after HTTPS hosting on Netlify.

## 7. Upload to GitHub
1. Open https://github.com and sign in.
2. Create repository `balaji-charity`.
3. Upload all seven files into the repository root (not a second nested folder).
4. Commit changes. Never upload passwords, database password or secret/service-role keys.

## 8. Deploy on Netlify
1. Open https://www.netlify.com and sign in.
2. Choose **Add new site → Import an existing project**.
3. Connect GitHub and choose `balaji-charity`.
4. Build command: leave empty. Publish directory: `.`.
5. Deploy. Open the Netlify HTTPS URL and test `/` and `/admin.html`.

## 9. Use the site
- The round lock button opens admin sign-in.
- Admin verifies a payment only after independently checking the actual payment account.
- Add QR/logo using upload controls.
- Edit charity name, hero text, payment note, thank-you text and footer line in settings.
- Add/delete proofs, team members and social links.
- Public totals count only verified, visible donations.
- Public donor list hides anonymous names.

## 10. Security and current MVP limits
- Admin is Supabase Auth + an allow-list table, not a hardcoded password. This is intentional: hardcoded browser passwords are visible to everyone.
- The admin UI currently supports verify/hide donations, add/delete proofs, add/delete members, add/delete social links, upload QR/logo, and edit text settings.
- Editing existing proof/member/social records and deleting storage files are not yet included; deleting a database row may leave its old uploaded file in Storage.
- Donation form only records a pending claim; it does not accept card/UPI payments or automatically confirm them.
- Public Storage buckets mean uploaded files are viewable by anyone with the URL. Upload only media you have permission to publish.
- Test with dummy data and have an adult review the payment setup, privacy, moderation and applicable legal requirements before launch.
