# Cosola Totem – App Test

Prototipo Flutter del software del totem distributore Cosola, sviluppato per Samsung Galaxy Tab S7 5G.

**Workflow scelto:** sviluppo del codice da parte di Claude → GitHub → Codemagic builda APK in cloud → download e installazione su Tab S7. **Zero installazioni sul tuo PC.**

---

## Setup iniziale (una volta sola, ~30 minuti)

### 1. Crea account GitHub (gratis)

Vai su https://github.com → "Sign up" → registrati con email.

### 2. Crea il repository

Una volta loggato:
1. Clicca il "+" in alto a destra → "New repository"
2. **Repository name**: `cosola-totem-test`
3. Lascia "Public" (più semplice; "Private" funziona ma serve qualche click in più con Codemagic)
4. NON spuntare "Add a README file" (ce l'abbiamo già)
5. Clicca "Create repository"

### 3. Carica i file del progetto

Nella pagina vuota del nuovo repo, clicca "uploading an existing file":
1. Apri lo zip che ti ho consegnato sul tuo PC
2. Estrai il contenuto della cartella `cosola_totem_test/`
3. Trascina **tutto** (cartelle `lib/`, `config/`, `android_config/`, e i file `pubspec.yaml`, `codemagic.yaml`, `.gitignore`, `README.md`) nella pagina di upload GitHub
4. Aspetta che finisca l'upload (~30 secondi)
5. In fondo, scrivi nel campo commit "Initial commit Sprint 1"
6. Clicca "Commit changes"

### 4. Crea account Codemagic (gratis)

1. Vai su https://codemagic.io
2. Clicca "Sign up with GitHub" (più veloce, autorizza l'accesso ai tuoi repo)
3. Accetta i termini

### 5. Aggiungi il progetto su Codemagic

1. Dashboard Codemagic → "Add application"
2. Seleziona "GitHub" come provider
3. Cerca e seleziona il repo `cosola-totem-test`
4. Scegli "Flutter App (codemagic.yaml)" — il file di configurazione c'è già nel repo
5. Clicca "Finish: Add application"

### 6. (Opzionale) Configura email per ricevere l'APK

Aprire `codemagic.yaml` su GitHub:
1. Vai sul file → click sulla matita (Edit)
2. Sostituisci `INSERIRE_EMAIL_QUI@example.com` con la tua email
3. Commit changes

Se non configuri l'email, scarichi l'APK direttamente dal dashboard Codemagic.

### 7. Lancia la prima build

1. Su Codemagic dashboard, click sul progetto `cosola-totem-test`
2. Click "Start new build"
3. Branch: `main`, Workflow: "Cosola Totem - APK Debug"
4. Click "Start new build"
5. Aspetta ~10 minuti (la prima build è più lenta perché scarica le dipendenze)

Quando finisce con un ✅ verde, scarichi l'APK da:
- L'email che hai ricevuto (se configurata), oppure
- Il dashboard Codemagic → click sulla build → tab "Artifacts" → click sull'APK

---

## Setup del Tab S7 (una volta sola)

### Attiva NFC
Impostazioni → Connessioni → NFC e pagamenti → ON

### Permetti installazione APK fuori dal Play Store
Impostazioni → Sicurezza e privacy → Altre impostazioni di sicurezza → Installa app sconosciute → autorizza il browser (Chrome) o l'app email (Gmail) che userai per scaricare l'APK.

### Installa l'APK
1. Scarica l'APK dall'email/dashboard sul tablet (link cliccabile o scarica e trasferisci via Google Drive/USB)
2. Apri il file APK
3. Tap "Installa" → conferma "Apri"

L'app parte in landscape, mostra schermata Idle con icona NFC pulsante.

---

## Ciclo di sviluppo iterativo (modello "B")

Ogni volta che ti consegno una nuova versione:

1. Ti mando un zip o file singoli aggiornati nella nostra chat
2. Tu vai su GitHub → repo `cosola-totem-test`
3. Per ogni file da aggiornare:
   - Naviga al file (es. `lib/features/idle/idle_screen.dart`)
   - Click sulla matita "Edit"
   - Cancella tutto, incolla il nuovo contenuto
   - Commit
4. Per file nuovi: "Add file" → "Upload files" → trascina
5. Codemagic **builda automaticamente** alla prima modifica del branch `main`
6. ~10 minuti dopo: nuovo APK pronto
7. Reinstalli sul tablet sopra la versione precedente (i dati locali si conservano)

**Suggerimento**: per modifiche a più file insieme, ti mando uno zip; cancelli le cartelle vecchie su GitHub e ricarichi le nuove.

---

## Sprint 1 – Cosa c'è in questa versione

- ✅ Schermata Idle con animazione NFC pulsante
- ✅ Lettura UID tessera MIFARE Classic dal chip integrato del Tab S7
- ✅ Schermata Benvenuto con anagrafica dipendente di test (3 dipendenti finti)
- ✅ Gestione tessera non riconosciuta
- ✅ Auto-logout dopo 15 secondi
- ✅ Tema Cosola provvisorio (blu industriale + arancio)
- ✅ Layout landscape forzato

---

## Aggiungere la tua tessera al DB di test

Dopo la prima installazione, prendi una tessera MIFARE qualsiasi e avvicinala al retro del Tab S7. Vedrai uno di due risultati:

- **Schermata rossa "Tessera non riconosciuta"** con UID tipo `04A1B2C3` → questo è l'UID della tua tessera. Mandamelo nella chat e lo aggiungo al DB.
- **Schermata di benvenuto** se ho già impostato quel UID per uno dei dipendenti di test.

---

## Struttura del repository

```
cosola-totem-test/
├── codemagic.yaml              # Config build cloud Codemagic
├── pubspec.yaml                # Dipendenze Flutter
├── README.md                   # Questo file
├── .gitignore                  # File da ignorare in git
├── config/
│   └── AndroidManifest.xml     # Permessi NFC, Camera, Internet
├── android_config/
│   └── AndroidManifest_changes.md  # Documentazione modifiche
└── lib/                        # Codice Dart dell'app
    ├── main.dart
    ├── app.dart
    ├── core/
    │   ├── theme/              # Colori e tema Cosola
    │   └── routing/            # GoRouter
    ├── data/
    │   ├── models/             # Employee, Product, Transaction
    │   └── services/
    │       └── nfc_service.dart    # Lettura NFC
    └── features/
        ├── idle/               # Schermata attesa tessera
        └── welcome/            # Schermata benvenuto
```

---

## Cosa NON c'è ancora (sprint successivi)

- ⬜ Sprint 2: Catalogo prodotti + logica quote
- ⬜ Sprint 3: Camera + foto antifrode
- ⬜ Sprint 4: DB locale + Firebase backend
- ⬜ Sprint 5: Dashboard web remota
- ⬜ Sprint 6: Modalità kiosk Samsung Knox

---

## Troubleshooting

**Build Codemagic fallisce con errore Gradle**
→ Vai su Codemagic dashboard → click "Rebuild" sull'ultima build. A volte è un problema temporaneo.

**APK non si installa sul tablet**
→ Controlla che hai autorizzato l'app browser/email a installare APK sconosciute (Impostazioni → Sicurezza).

**App parte ma "NFC non disponibile"**
→ Attiva NFC dalle impostazioni rapide del tablet (icona scorciatoia).

**Tessera non viene letta**
→ Posiziona lentamente la tessera al centro del retro del tablet. L'antenna NFC del Tab S7 è nella parte posteriore-centrale.

**Vorrei vedere i log dell'app**
→ Sprint 4 aggiungeremo telemetria remota. Per ora, se serve debug profondo, ti consegno una build "verbose" che logga su schermo.

---

## Costi mensili

| Servizio | Piano | Costo |
|---|---|---|
| GitHub | Free (repo public) | 0€ |
| Codemagic | Free (500 min/mese) | 0€ |
| Firebase | Spark (free) | 0€ |
| **TOTALE Sprint 1-3** | | **0€/mese** |

Da Sprint 4 (Firebase backend reale) potremmo dover passare al piano Blaze di Firebase (pay-as-you-go), ma per traffico da prototipo restiamo praticamente nei limiti gratis.
