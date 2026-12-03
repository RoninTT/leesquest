# LeesQuest online zetten: accounts voor ouders, kinderen en beheerders

LeesQuest draait gratis op GitHub Pages. De accounts en de voortgang worden bewaard bij **Supabase**, een database met inlogfuncties. Ook Supabase is gratis voor kleine projecten.
Zolang `config.js` leeg is, werkt de app gewoon zonder accounts (alleen op het eigen apparaat).

Reken op ongeveer 30 minuten voor stap 1 t/m 5, en 15 minuten extra per inlogmethode (Google, Facebook, Microsoft).

---

## 1. Supabase-project maken
1. Ga naar **https://supabase.com** → *Start your project* → log in, bijvoorbeeld met GitHub.
2. Klik op **New project**.
   - Naam: `leesquest`
   - Database-wachtwoord: kies een sterk wachtwoord en bewaar het.
   - Regio: kies een regio in **Europa** (bijvoorbeeld *Central EU (Frankfurt)*). Dat is beter voor de privacy (AVG).
3. Wacht een paar minuten tot het project klaar is.

## 2. Database aanmaken
1. Ga in Supabase naar **SQL Editor** → **New query**.
2. Open het bestand `supabase/schema.sql` uit deze repository, kopieer **alles** en plak het in het venster.
3. Klik op **Run**. Als je *Success* ziet, is het gelukt.

Daarmee maak je:
- tabellen voor ouders, kinderen, koppelingen en uitnodigingen;
- regels die ervoor zorgen dat **ouders alleen hun eigen kinderen zien** en **beheerders alles**;
- veilige inlog voor kinderen met gebruikersnaam en wachtwoord. Wachtwoorden worden versleuteld opgeslagen.

## 3. Adres van de app instellen
Ga naar **Authentication → URL Configuration**:
- **Site URL:** `https://ronintt.github.io/leesquest/`
- **Redirect URLs:** voeg toe: `https://ronintt.github.io/leesquest/`

## 4. Sleutels in de app zetten
1. Ga naar **Project Settings → API** (of *Data API*).
2. Kopieer de **Project URL** en de **anon public** key.
3. Open `config.js` in deze repository en vul beide in.
   Je kunt de twee waarden ook aan Claude geven. Dan zet Claude ze erin en pusht de wijziging.

> De *anon public* key mag openbaar zijn; de beveiliging zit in de database-regels.
> Deel **nooit** de *service_role* key.

## 5. Eerste beheerder maken
1. Open de app → **Ik ben ouder** → **Account maken** met je eigen e-mailadres en bevestig de e-mail.
2. Ga in Supabase naar **SQL Editor** en voer dit uit (met jouw e-mailadres):
   ```sql
   update public.profiles set role = 'admin' where email = 'ferreiratjd@gmail.com';
   ```
3. Log opnieuw in. Je ziet nu onder je kinderen het blok **Beheer**.

Als beheerder kun je:
- alle ouders en kinderen zien, met het rapport van elk kind;
- kinderen aanmaken en aan ouders koppelen of ontkoppelen;
- ouders **uitnodigen**: het kind wordt automatisch gekoppeld zodra die ouder een account maakt met dat e-mailadres;
- andere ouders beheerder maken;
- wachtwoorden van kinderen opnieuw instellen en kinderen verwijderen.

> Een ouder-account maakt de ouder altijd zelf. Een beheerder kan niet zelf het wachtwoord van een ouder kiezen; dat is veiliger.
> Wil je toch iemand vanuit Supabase uitnodigen? Gebruik dan **Authentication → Users → Invite user**.

## 6. Inloggen met Google, Facebook of Microsoft (optioneel)
Bij elke aanbieder heb je dit **callback-adres** nodig (staat ook in Supabase bij de provider):
`https://<jouw-project>.supabase.co/auth/v1/callback`

### Google
1. Ga naar https://console.cloud.google.com → maak een project.
2. Ga naar **APIs & Services → OAuth consent screen**: vul de app-naam en je e-mail in en kies *External*.
3. Ga naar **Credentials → Create credentials → OAuth client ID → Web application**.
   - *Authorized redirect URIs*: het callback-adres hierboven.
4. Kopieer de **Client ID** en het **Client secret** naar Supabase → **Authentication → Providers → Google** → zet hem aan.

### Facebook
1. Ga naar https://developers.facebook.com → **Create app** → kies *Authenticate and request data from users with Facebook Login*.
2. Ga naar **Facebook Login → Settings** → zet bij *Valid OAuth Redirect URIs* het callback-adres.
3. Ga naar **App settings → Basic**: kopieer de **App ID** en het **App secret** naar Supabase → **Providers → Facebook**.
4. Zet de app op **Live**. Facebook vraagt daarvoor een privacybeleid-URL.

### Microsoft (Outlook, Hotmail, Office)
1. Ga naar https://portal.azure.com → **App registrations → New registration**.
   - Accounttypen: *Accounts in any organizational directory and personal Microsoft accounts*.
   - Redirect URI (Web): het callback-adres.
2. Ga naar **Certificates & secrets → New client secret**.
3. Vul de **Application (client) ID** en het **secret** in bij Supabase → **Providers → Azure**.

### Apple (alleen met een betaald Apple Developer-account)
Zie de Supabase-handleiding "Login with Apple". Zet daarna `'apple'` in `providers` in `config.js`.

Welke knoppen de app laat zien, regel je in `config.js` bij `providers`.

## 7. Privacy (belangrijk bij kinderen)
- Gebruik voor kinderen een **voornaam of bijnaam** en een gebruikersnaam die niet hun volledige naam is.
- Ouders geven bij registratie toestemming om de voortgang op te slaan.
- Kies een Europese regio in Supabase.
- Zet een kort **privacybeleid** online: wat je bewaart (voortgang, voornaam, geboortejaar), waarom, en hoe ouders gegevens kunnen laten verwijderen (de beheerder kan een kind verwijderen).

## Hoe gebruiken kinderen het?
1. De ouder logt in → **Kind aanmelden** → kiest een naam, gebruikersnaam en wachtwoord.
2. Op het apparaat van het kind: open de app → **Ik ben een kind: inloggen**.
3. De voortgang wordt na elke opdracht online opgeslagen. De ouder ziet het rapport in het **ouderportaal**, ook vanaf de eigen telefoon.
