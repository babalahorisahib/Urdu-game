# حروفِ تہجی کا کھیل (Urdu Kids Game)

Choty bachon ke liye ek colorful aur simple Urdu learning game — **Flutter**, **Dart**, aur **Supabase** ke sath.

## Features
- **حروف پہچانو (Letter Match):** Tasveer aur lafz dekh kar sahi Urdu harf chunein.
- **لفظ ملاؤ (Word Match):** Tasveer aur harf dekh kar sahi Urdu lafz chunein.
- **حروفِ تہجی سیکھو (Alphabet Explorer):** Tamam Urdu huroof, unke alfaaz, emojis, aur Roman Urdu hints dekhein.
- **ستاروں کی فہرست (Leaderboard):** Supabase ke zariye bachon ke stars aur games ka record.
- **Offline Demo Mode:** Agar Supabase keys abhi add nahi ki gayin, to app phir bhi local storage ke sath chalti hai.

## Supabase Setup
1. Apne Supabase project ke **SQL Editor** mein [`supabase/migrations/001_urdu_game_schema.sql`](supabase/migrations/001_urdu_game_schema.sql) ka SQL run karein.
   - Is se `urdu_items`, `kids_players`, aur `game_scores` tables, RLS policies, trigger, aur 18 Urdu letters ka seed data ban jayega.
2. App ko apni Supabase URL aur Anon/Publishable Key ke sath chalayein:
   ```bash
   flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
   ```
   Ya [`lib/config/supabase_config.dart`](lib/config/supabase_config.dart) mein values directly update karein.
