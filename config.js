// LeesQuest – online accounts (Supabase). Zie SETUP.md.
// De "anon public key" mag openbaar zijn: de beveiliging zit in de database-regels (supabase/schema.sql).
window.LQ_CONFIG = {
  supabaseUrl: 'https://lojsiibktjmzssnfopyc.supabase.co',
  supabaseAnonKey: 'sb_publishable_STMb5M1mwukskX8YuNOqJA_TFUfqg1-',
  // Welke inlogknoppen tonen? Zet alleen aan wat je in Supabase hebt ingesteld.
  // Mogelijk: 'google', 'facebook', 'azure' (Microsoft), 'apple'
  providers: []   // zet hier 'google' enz. zodra die in Supabase is ingesteld
};
