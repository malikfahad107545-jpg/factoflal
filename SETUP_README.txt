FACTOFLAL — Setup Guide (Roman Urdu)
======================================

Is package mein:
1) index.html — FACTOFLAL ka responsive black/white website frontend.
2) supabase_setup.sql — database tables aur security policies.

IMPORTANT:
Yeh starter website hai, production YouTube-scale service nahi. Video files Supabase Storage mein jayengi.
Large videos, bohat zyada users aur public launch ke liye Cloudflare Stream/Mux jaisi dedicated video hosting, moderation, reporting, copyright workflow, rate limits aur backups add karna zaroori hai.

STEP 1 — Supabase project
- Supabase.com par apna project open karein.
- Project Settings > API mein Project URL aur anon/public key copy karein.
- index.html ko Notepad ya VS Code mein open karein.
- JavaScript ke start mein:
  YOUR_SUPABASE_PROJECT_URL
  YOUR_SUPABASE_ANON_KEY
  ko apni values se replace karein.
- Service role key kabhi HTML/browser mein paste na karein. Sirf anon/public key use karein.

STEP 2 — Database
- Supabase > SQL Editor > New query.
- supabase_setup.sql ka poora code paste karke Run karein.

STEP 3 — Storage buckets
Supabase > Storage mein ye buckets banayein:
- videos
- thumbnails
- avatars
- banners

In buckets ko public read karein. Authenticated users ke liye INSERT/UPDATE/DELETE policies lagayein aur object path ka pehla folder user UUID se match karwayein. Example policy expression:
(bucket_id = 'videos' AND (storage.foldername(name))[1] = auth.uid()::text)
Isi tarah baqi buckets ke liye alag policies banayein. Public bucket mein public read allowed hai; write sirf authenticated owner ko ho.

STEP 4 — Email login
Supabase > Authentication > Providers > Email enable karein.
Email confirmation settings apni marzi se set karein. Testing ke liye confirmation off kar sakte hain, public launch se pehle email confirmation on rakhein.

STEP 5 — Google login
Supabase Authentication > Providers > Google mein Google OAuth Client ID aur Secret add karein.
Google Cloud Console mein OAuth consent screen aur Web application credentials banayein.
Authorized redirect URI wohi exact URL rakhein jo Supabase Google provider screen par dikhata hai.
Supabase Authentication > URL Configuration mein apni website URL aur redirect URL add karein.

STEP 6 — Run
- index.html ko Chrome mein open karke test karein.
- Public website ke liye Netlify, Vercel ya kisi hosting par upload karein.
- Google OAuth local file:// address par reliably kaam nahi karega; hosted HTTPS domain use karein.

Current features:
- Email signup/login, Google OAuth (configuration ke baad)
- User profile, unique username, channel name, description
- Profile image/logo aur channel banner upload
- Long/Short video upload, title, description, category, language, public/unlisted
- Public video feed, category filter, title search
- Like, comment, follow, save
- Responsive mobile/desktop UI, dark/light theme

Abhi basic starter mein:
- Full Shorts swipe player, notifications, creator analytics, admin dashboard, reports/moderation,
  video transcoding/adaptive streaming, playlists, replies, live streaming aur watch-history tracking
  included nahi hain. Inhein aglay development phase mein add karna hoga.
