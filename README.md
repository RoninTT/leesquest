# LeesQuest

**Nederlands en English** – kies de taal op het startscherm. In het Engels volgt de app de fonics-fases (Phase 2–5) en de Jolly Phonics-volgorde.

Een lees-app met spelelementen voor kinderen met TOS (taalontwikkelingsstoornis). De kinderen beginnen op AVI Start, het leesniveau van ongeveer 6 jaar. De teksten en thema's passen bij een beginnende tiener.

## Spelen

Open `index.html` in **Microsoft Edge** en kies bij Ouders → Stem een stem als "Fenna Online (Natural)". Of gebruik de GitHub Pages-link van deze repository.

## Wat zit erin

- **Niveaus**: AVI Start, M3, E3 en M4. Het niveau gaat vanzelf omhoog.
- **Leesmethodes**: elke oefening laat zien welke methode en welk niveau hij gebruikt.
  - Synthetische fonics (Klankbouwer)
  - Woordbeeld / flitsen (Woordflits)
  - Visuele ondersteuning met pictogrammen (Beeldkoppel)
  - Analogie / woordfamilies (Rijmradar)
  - Multisensorisch, volgens Orton-Gillingham (Bouwlab)
  - Lettergrepen (Klapcode), vanaf AVI E3
  - Herhaald lezen / duolezen (Luister & lees)
  - Morfologie / woorddelen, naar de Chinese radicalen-aanpak (Woordbouwer), vanaf AVI M3
  - Beeld-ezelsbruggetjes met ingebedde plaatjes (Letterbeeld)
  - Schrijven en natekenen, naar de Chinese/Japanse aanpak (Schrijfstudio)
  - Ondersteund lezen volgens het Japanse furigana-principe (Hulplezen)
- **Thema's met minigames**: Neon Kust (racen), Blokkenrace (obby), Mijnwerk (hakken), Snoepstorm (matchen), Stormeiland (zweven en looten), Ruimteschip Saboteur (stemmen), Raadsel van Ravenhoek (zaklamp), Pakjesavond (Sinterklaas), Kerstnacht en Rustig. Elke vraag is een minigame met animaties. Je kunt ook een eigen thema laden als JSON.
- **Ouderdashboard** met pincode. Je ziet de voortgang per methode en per niveau, krijgt inzichten en kunt instellingen aanpassen, zoals de stem, de klankenkaart, de lettergrootte en de flitstijd.

## Let op

De voortgang wordt bewaard in de browser (localStorage), per apparaat en per adres.

## Rapport en onderzoek

In het ouderdashboard en het ouderportaal staat per kind wat werkt. Je ziet het resultaat per methode en de trend, naast de sterkte van het wetenschappelijk bewijs, met bronnen (meta-analyses en studies uit de VS, het VK, Europa, China en Japan). Daarbij staat een concreet advies.

## Accounts

Ouders kunnen zich registreren met e-mail, Google, Facebook of Microsoft en hun kinderen aanmelden. Kinderen loggen in met een gebruikersnaam en wachtwoord. Ouders zien alleen hun eigen kinderen; een beheerder ziet alles en kan koppelen. Instellen: zie **[SETUP.md](SETUP.md)** en `supabase/schema.sql`.

## Zuivere klanken

Letters worden voorgelezen als **klank**, niet als naam ("b", niet "bee" of "buh"). Medeklinkers maakt de app zelf na met klanksynthese. Ouders kunnen per letter ook de klank en de naam **zelf opnemen** (Ouders → Klanken). De **Klankentrainer** oefent klanken in de schoolvolgorde. Er is ook een CVC-oefenlijst.
