# Procedura di test: pull collettivo casa / ufficio

Scopo: verificare, prima di fidarsi del salvataggio collettivo, che il pull in ufficio
non sovrascriva mai gli aggiornamenti e che il bat si fermi (senza perdere nulla) quando c'è un conflitto.

Questa procedura usa un **repository di prova**, quindi non tocca i repository veri.

---

## Preparazione (una volta sola, da casa)

1. Creare su GitHub un repository **privato** di prova, per esempio `test-sync-msys`.
2. Clonarlo in `C:\CASA\LINGUAGGI\ACCESS\PROGETTI_MDB\MSYS\TEST_SYNC`.
3. Copiare in `TEST_SYNC` il bat `git_STATUS+PULL+ADD+COMMIT+PUSH.BAT` da `MSys_DF01`, insieme al file `.gitignore`.
4. Creare due file, `A.txt` e `B.txt`, con il testo `versione 1`.
5. Lanciare il bat e controllare che finisca con `ESITO FINALE: TUTTO OK`.

---

## Test 1: pull normale

- **Casa:** cambiare `A.txt` in `casa 1`, lanciare il bat.
  - Atteso: `TUTTO OK`.
- **Ufficio:** clonare il repository di prova, copiare il bat, lanciarlo.
  - Atteso: `TUTTO OK`, e `A.txt` contiene `casa 1`.

---

## Test 2: conflitto (la prova più importante)

- **Ufficio:** cambiare `A.txt` in `ufficio non salvato`, **senza lanciare il bat**.
- **Casa:** cambiare `A.txt` in `casa 2`, lanciare il bat.
  - Atteso: `TUTTO OK`.
- **Ufficio:** lanciare il bat.
  - Atteso: `ERRORE` al passo `1c) PULL da GitHub PRIMA del commit`.
- **Controllo:** `A.txt` deve contenere ancora `ufficio non salvato`.
  - Se è cambiato, il test è **fallito**.

---

## Test 3: recupero con stash

- **Ufficio**, dopo il Test 2: eseguire `git stash`, poi lanciare il bat.
  - Atteso: `TUTTO OK`, e `A.txt` contiene `casa 2`.
- **Ufficio:** eseguire `git stash pop`.
  - Atteso: un conflitto su `A.txt`, segnalato da git.
- **Controllo:** risolvere il conflitto a mano. Il file deve contenere le versioni scelte, senza perdite.

---

## Test 4: file diversi (il caso normale di lavoro)

- **Casa:** cambiare `B.txt` in `casa B`, lanciare il bat.
- **Ufficio:** cambiare `A.txt` in `ufficio A` **senza salvare**, poi lanciare il bat.
  - Atteso: `TUTTO OK`, con `B.txt` aggiornato a `casa B` e `A.txt` ancora `ufficio A`.

---

## Criteri di esito

- In nessun test il contenuto locale viene sovrascritto senza consenso.
- Quando il bat si ferma, `git_LOG.txt` lo segnala chiaramente.
- Dopo ogni test, `git status -sb` in entrambi i PC mostra `## main...origin/main`, oppure segnala le modifiche non salvate.

---

## Pulizia

Al termine:
- eliminare il repository di prova su GitHub;
- eliminare la cartella `TEST_SYNC` in entrambi i PC.

---

## Note

- Il bat dei repository veri **non va modificato** per questo test.
- Il bat esegue `git pull --ff-only` prima del commit: è questo passo che deve fermarsi nel Test 2.
- Se un test fallisce, non proseguire con i successivi: annotare il risultato e il contenuto dei file prima di intervenire.
