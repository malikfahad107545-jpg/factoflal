FACTOFLAL — Setup Guide (Roman Urdu)
=====================================

Is package mein:
1) index.html — FACTOFLAL ka responsive black/white website (frontend).
2) supabase_setup.sql — database tables, security policies, storage buckets aur views counter.
3) yeh guide.

Current status (updated):
- Supabase project: kcjmauqgwtdvlgzljaob
- Project URL aur publishable key index.html mein already add hain.
- supabase_setup.sql Supabase SQL Editor mein chalaya ja chuka hai.
- 7 tables, 4 public storage buckets, RLS policies aur increment_video_views function ban chuke hain.
- Email login ON hai. Email confirmation bhi ON hai (testing ke liye neeche dekhein).
- Google login abhi OFF hai — uske liye Google Cloud credentials chahiye (neeche step 5).

IMPORTANT:
- Browser me sirf publishable / anon key use karein.
- service_role key, database password ya koi bhi secret key index.html ya kisi frontend file me kabhi na rakhein.
- Supabase Free plan par har upload ki limit 50 MB hai. Badi/long videos ke liye Pro plan ya Cloudflare Stream/Mux jaisi dedicated video hosting chahiye.

STEP 1 — Frontend keys (already done)
- index.html ke lines ~51-52:
    const SUPABASE_URL="https://kcjmauqgwtdvlgzljaob.supabase.co";
    const SUPABASE_ANON_KEY="sb_publishable_....";
- Ye key public hai aur browser me chalana hi uska kaam hai. Koi secret key yahan na lagayein.

STEP 2 — Database (already done, dobara bhi chal sakta hai)
- Supabase > SQL Editor > New query.
- supabase_setup.sql ka poora code paste karein aur Run dabayein.
- Ye file bar bar chalane par bhi safe hai (create if not exists + drop/create policies).
- Verify: Table Editor me 7 tables (profiles, videos, likes, comments, follows, saved_videos, watch_history) aur Storage me 4 buckets (videos, thumbnails, avatars, banners) dikhne chahiye.

STEP 3 — Storage (SQL ne hi bana diya)
- videos: public read, max 50 MB, sirf video files
- thumbnails / avatars / banners: public read, max 5 MB, sirf images
- Write sirf logged-in user kar sakta hai aur sirf apne user-id folder me.

STEP 4 — Email login
- Supabase > Authentication > Providers > Email ON hai.
- Email confirmation ON hai: naya user signup ke baad apne email ka link open karega, tab session milega.
- Testing ke liye aap Authentication > Providers > Email me "Confirm email" OFF kar sakte hain; public launch se pehle ON zaroor kar dena.

STEP 5 — Google login (abhi pending — Google Cloud access chahiye)
0. IMPORTANT: January 2026 se Google Cloud Console access ke liye Google account par 2-step verification (MFA) mandatory hai. Pehle https://myaccount.google.com/security par ja kar 2SV enable karein, warna OAuth client nahi ban sakta.
1. Google Cloud Console > APIs & Services > Credentials > Create Credentials > OAuth client ID > Web application.
2. Authorized redirect URI me yahi URL lagayein:
   https://kcjmauqgwtdvlgzljaob.supabase.co/auth/v1/callback
3. Client ID aur Client Secret ko Supabase > Authentication > Providers > Google me paste karein aur provider ON karein. Secret sirf Supabase dashboard me rahega — index.html me kabhi na lagayein.
4. Supabase > Authentication > URL Configuration me Site URL = https://malikfahad107545-jpg.github.io/factoflal/ aur redirect URLs me yahi URL add karein.
5. Google OAuth file:// par reliably kaam nahi karta — hosted HTTPS URL use karein.
6. Test ke baad Google OAuth consent screen ko "In Production" par publish karein, warna sirf test users hi login kar sakte hain.

STEP 6 — Publish updates to GitHub Pages
- GitHub repo: https://github.com/malikfahad107545-jpg/factoflal
- Changes commit karte hi GitHub Pages automatically rebuild hoti hai (1-2 minute).
- Website: https://malikfahad107545-jpg.github.io/factoflal/
- Rayein (hard refresh): Ctrl + Shift + R.

Features jo ab frontend me hain:
- Email signup/login, Google login (configuration ke baad)
- Auto profile creation, username/channel name/description
- Profile logo aur banner upload
- Long video aur Short upload, title/description/category/language/visibility
- Public feed, category filter, search, explore
- Like/unlike with count, comment/delete own, follow/unfollow, save/unsave
- Watch history, apni videos ki edit/delete
- Dark/light theme, mobile responsive

Abhi included nahi (agla phase):
- YouTube-scale transcoding/adaptive streaming, reports/moderation, admin dashboard,
  notifications, playlists, replies, live streaming, full swipe Shorts player.
- Bari video files (50 MB se zyada) Free plan par upload nahi honge.
