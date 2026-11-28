begin;

insert into public.cosmetic_items
  (id, game_scope, category, name_ar, description_ar, rarity, price_coins, preview_style, is_active, is_featured)
values
  ('ludo_table_royal_kings', 'ludo', 'table', 'Royal Kings', 'خشب داكن بتطعيمات ذهبية وإطار ملكي.', 'legendary', 520, 'royal_kings', true, true),
  ('ludo_table_crystal', 'ludo', 'table', 'Crystal', 'سطح بلوري بوجوه سماوية ولمعة باردة.', 'epic', 400, 'crystal', true, true),
  ('ludo_table_emerald', 'ludo', 'table', 'Emerald', 'زمرد عميق ونقوش نباتية بلمسات ذهبية.', 'rare', 300, 'emerald', true, true)
on conflict (id) do nothing;

commit;
