# linux1-ejercicios

# Tema 5 — Desplegament i seguretat bàsica: Exercicis

Preparació d'entorn (executa només els que necessitis):

```bash
bash setup/setup-docker.sh     # 5.1 Docker
bash setup/setup-systemd.sh    # 5.2 systemd
bash setup/setup-permisos.sh   # 5.3 Permisos
```

Els apartats 5.4 (UFW), 5.5 (Distrobox) i 5.6 (bones pràctiques) no necessiten setup.

---

# 5.1 Docker

Directori de treball: `~/tema5/docker/go-docker-app`

## Exercici 1 — Comprovar Docker
a) Mostra la versió de Docker instal·lada.
b) Executa el contenidor `hello-world` i explica amb una frase què ha passat.
c) Comprova que el teu usuari pertany al grup `docker`.

## Exercici 2 — Dockerfile multi-stage
a) Escriu un `Dockerfile` amb dues fases: compilar amb `golang:1.24-alpine` i executar amb `alpine:latest`. El binari s'ha de dir `meu-app` i el contenidor ha d'exposar el port 8080.
b) Construeix la imatge amb el nom `go-docker-app:latest`.
c) Comprova que la imatge existeix i quina mida té.

## Exercici 3 — Executar i verificar
a) Arrenca el contenidor en segon pla, amb nom `go-app`, mapejant el port 8080 de l'host al 8080 del contenidor.
b) Verifica amb `curl` que respon.
c) Mostra els contenidors actius i els logs de `go-app`.

## Exercici 4 — Cicle de vida
a) Atura `go-app` i comprova que ja no apareix a `docker ps`. Quina ordre el mostra encara?
b) Torna'l a iniciar.
c) Elimina el contenidor i, després, la imatge. Quin ordre cal seguir i per què?

## Exercici 5 — Conflicte de ports
a) Torna a crear `go-app` (port 8080). Intenta arrencar un segon contenidor `go-app2` amb el mateix mapeig `8080:8080`. Quin error obtens?
b) Soluciona-ho arrencant `go-app2` perquè sigui accessible a l'host pel port 8081.

## Exercici 6 — Variables d'entorn
El programa llegeix la variable `MISSATGE`.
a) Arrenca un contenidor `go-env` (port 8082 de l'host) passant `MISSATGE="Benvinguts al Tema 5"` des de `docker run`. Comprova la resposta.
b) Modifica el `Dockerfile` perquè la imatge tingui un valor per defecte amb `ENV`. Reconstrueix i comprova que, sense passar res, es mostra el valor per defecte.

## Exercici 7 — `.dockerignore`
a) Crea un `.dockerignore` que exclogui `secret.env`, `notes/`, `README.md` i `html/`.
b) Demostra que `secret.env` ja no és dins la imatge. (Pista: `docker run --rm <imatge> ls` no el veurà si la fase final no el copia; per comprovar la fase builder fes `docker build --target builder -t prova .` i llista `/app`.)

## Exercici 8 — Usuari no-root
a) Executa un contenidor `alpine` amb `--user 1000:1000` i mostra amb quin usuari s'executa.
b) Repeteix-ho sense `--user`. Què canvia? Per què és millor la primera opció?

## Exercici 9 — Volums
a) Arrenca `nginx:alpine` com a `web` al port 8083, muntant `./html` a `/usr/share/nginx/html` en mode només lectura. Comprova amb `curl`.
b) Crea un volum anomenat `dades`. Amb un contenidor `alpine` temporal escriu-hi el fitxer `hola.txt`. Amb un segon contenidor temporal, llegeix-lo. Què demostra?
c) Elimina el volum.

## Exercici 10 — Docker Compose
a) Escriu un `docker-compose.yml` amb un servei `web` que construeixi la imatge del directori actual, mapegi el port 8080, passi `MISSATGE="Hola des de Compose"` i tingui `restart: unless-stopped`.
b) Aixeca'l, comprova la resposta i després tomba'l.

## Exercici 11 — Neteja
Elimina tots els contenidors aturats i totes les imatges sense etiqueta que hagin quedat de les pràctiques.

---

# 5.2 systemd (serveis d'usuari)

Requereix haver executat `setup-systemd.sh`.

## Exercici 12 — Teoria
a) Què és un sistema init i quin és el primer procés d'un sistema Linux amb systemd?
b) Indica per a què serveix cada tipus d'unitat: `.service`, `.timer`, `.target`, `.mount`, `.socket`.
c) Quina diferència hi ha entre `systemctl --user` i `sudo systemctl`? On es guarden els fitxers d'unitat d'usuari?

## Exercici 13 — El teu primer servei
a) Crea `hola.service` (d'usuari) que executi `~/scripts/hola.sh`. Fes servir `%h` per al directori home.
b) Recarrega systemd i inicia el servei. Quin estat mostra? (`Type=simple` per defecte i l'script acaba de seguida.)
c) Consulta els logs del servei amb `journalctl` i comprova que s'ha escrit `~/tema5/systemd/hola.log`.

## Exercici 14 — Habilitar i persistència
a) Habilita `hola.service` perquè s'iniciï automàticament. Quin target s'utilitza a `[Install]`?
b) Activa el *linger* del teu usuari. Per què és recomanable?
c) Desfés-ho: deshabilita el servei.

## Exercici 15 — Reinici automàtic
a) Crea `falla.service` que executi `~/scripts/falla.sh` (acaba amb error), amb `Restart=on-failure` i `RestartSec=5s`.
b) Inicia'l i observa durant uns 20 segons. Quantes línies hi ha a `~/tema5/systemd/falla.log`?
c) Atura el servei.

## Exercici 16 — Timer (cron de systemd)
a) Crea `hola.timer` que executi `hola.service` **cada minut**.
b) Activa el timer (no el servei) i comprova que està programat.
c) Espera 3 minuts i verifica que `hola.log` ha crescut.
d) Canvia el timer a **cada hora** i recarrega. Quina directiva fa que s'executi una execució perduda si l'ordinador estava apagat?

## Exercici 17 — Diagnosi
El servei `trencat.service` no arrenca i té **dos errors**.
a) Intenta iniciar-lo i mostra el missatge d'error.
b) Troba i corregeix els dos errors.
c) Comprova que ara funciona i que apareix `trencat.log`.

## Exercici 18 — Ordres útils
a) Mostra en temps real els logs de `hola.service`.
b) Llista totes les unitats `.timer` actives de l'usuari.
c) Mostra totes les unitats de servei fallides.

---

# 5.3 Permisos

Directori de treball: `~/tema5/permisos` (requereix `setup-permisos.sh`)

## Exercici 19 — Llegir permisos
Donada aquesta sortida de `ls -l`:

```
-rwxr-x---  1 anna  devs  120 des 10 09:00 deploy.sh
drwxr-xr-x  2 anna  devs 4096 des 10 09:00 docs
-rw-rw-r--  1 anna  devs   50 des 10 09:00 notes.txt
-rwsr-xr-x  1 root  root  900 des 10 09:00 passwd_like
drwxrwxrwt  2 root  root 4096 des 10 09:00 publica
lrwxrwxrwx  1 anna  devs   10 des 10 09:00 enllac -> notes.txt
```

a) Quin és el tipus de cada entrada (fitxer, directori, enllaç)?
b) Qui pot executar `deploy.sh`? Pot escriure-hi el grup `devs`?
c) Pot un usuari qualsevol (altres) llegir `notes.txt`? Pot modificar-lo?
d) Què indica la `s` a `passwd_like`?
e) Què indica la `t` a `publica`?

## Exercici 20 — Notació octal
a) Escriu en octal: `rwxr-xr-x`, `rw-r--r--`, `rwx------`, `rw-rw-r--`, `r--r-----`.
b) Escriu en format `rwx`: `755`, `640`, `600`, `444`, `750`.

## Exercici 21 — `chmod` simbòlic
a) Fes que `script.sh` sigui executable només pel propietari i executa'l.
b) Treu el permís d'escriptura al grup sobre `agenda.txt`.
c) A `secret.txt` (ara 777), deixa els "altres" sense cap permís.
d) Assigna només lectura (`=r`) als "altres" a `publica.html`.
e) Dona permís d'execució a tothom a `script.sh` amb una sola ordre.

## Exercici 22 — `chmod` octal
a) `informe.txt` → propietari llegeix i escriu, grup només llegeix, altres res.
b) `script.sh` → `rwxr-xr-x`.
c) `secret.txt` → només el propietari pot llegir i escriure.
d) `agenda.txt` → només lectura per a tothom.
e) Mostra els permisos resultants de tots els fitxers amb una sola ordre.

## Exercici 23 — `chown` i `chgrp`
a) Canvia el grup de `informe.txt` a `developers`.
b) Canvia alhora el propietari a `root` i el grup a `developers` a `agenda.txt`. Quin permís necessites?
c) Torna a posar-te com a propietari (`$USER`) de `agenda.txt`.
d) Comprova a quins grups pertanys (`groups`). Per què pot no aparèixer encara `developers`?

## Exercici 24 — Permisos especials
a) **SGID**: fes que el grup de `compartit/` sigui `developers` i activa SGID. Crea-hi un fitxer `nou.txt`. Quin grup té? Compara amb un fitxer creat fora d'aquest directori.
b) **Sticky bit**: assigna a `tmp_public/` els permisos `1777`. Com es veu amb `ls -ld`?
c) **SUID**: a una còpia de `script.sh` anomenada `suid.sh`, activa SUID. Com apareix a `ls -l`? Quin és el risc de SUID en un script o programa mal escrit?

## Exercici 25 — Errors comuns
a) Intenta entrar a `tancat/` (`cd`). Quin error surt? Soluciona'l amb el mínim permís necessari.
b) Intenta esborrar `paperera/a.txt`. Per què falla si el fitxer té permisos 644? Soluciona'l i esborra'l.
c) Intenta llegir `privat/nota.txt`; treu-te el permís `x` a `privat/`, torna-ho a provar i explica el resultat. Restaura'l.
d) Què fa `chmod -R 750 .` si es llança al lloc equivocat? Per què és perillós?

## Exercici 26 — Mini-repte
Crea el directori `projecte/` amb aquesta política: el propietari (tu) ho pot fer tot; el grup `developers` pot llegir, entrar i crear-hi fitxers, i els fitxers nous han d'heretar el grup; els altres no tenen cap accés. Escriu les ordres i verifica el resultat.

---

# 5.4 Tallafoc (UFW)

> ⚠️ **No activis UFW (`enable`) si treballes per SSH sense haver permès abans el port 22.**
> A WSL pot no funcionar el filtratge real; els apartats de regles (`allow`, `deny`, `status`, `delete`) es poden practicar igualment.

## Exercici 27 — Instal·lació i estat
a) Instal·la UFW.
b) Mostra l'estat. Està actiu per defecte?

## Exercici 28 — Polítiques per defecte
a) Configura el tallafoc per denegar tot el trànsit entrant i permetre tot el sortint.
b) Explica en una frase per què aquesta combinació és una bona base.

## Exercici 29 — Regles bàsiques
Afegeix les regles següents (cada una amb una ordre):
a) Permet SSH pel **nom del servei**.
b) Permet HTTP pel **número de port**.
c) Permet HTTPS pel nom del servei.
d) Denega Telnet (port 23).
e) Permet el port 22 només per **TCP**.
f) Mostra les regles numerades.

## Exercici 30 — Regles per IP
a) Permet tot el trànsit des de `192.168.1.100`.
b) Denega tot el trànsit des de `192.168.1.101`.
c) Permet **només SSH** des de `192.168.1.50`.

## Exercici 31 — Esborrar regles
a) Elimina la regla del port 80 amb la sintaxi `delete allow ...`.
b) Mostra les regles numerades i elimina la regla número 2. Per què cal tornar a llistar abans d'esborrar-ne una altra?

## Exercici 32 — Activar i desactivar
a) Quin ordre cal executar **abans** d'activar el tallafoc si accedeixes per SSH?
b) Activa UFW i comprova l'estat.
c) Si t'has tancat fora del servidor, com ho recuperes des de la consola local?

## Exercici 33 — Cas pràctic
Un servidor web ha de complir:
- SSH només des de `10.0.0.5`.
- Web pública (HTTP i HTTPS) des de qualsevol lloc.
- Tota la resta d'entrada bloquejada; sortida lliure.

Escriu la seqüència completa d'ordres (en l'ordre correcte) fins a deixar-lo actiu.

---

# 5.5 Distrobox

> A WSL, si falla l'arrencada del contenidor amb errors de *shared mount*, consulta els errors comuns de la presentació (`mount --make-shared`).

## Exercici 34 — Instal·lació
a) Instal·la Distrobox amb l'script oficial.
b) Comprova la versió i que Docker (o Podman) funciona.

## Exercici 35 — Crear i entrar
a) Crea un contenidor anomenat `fedora` amb la imatge `docker.io/library/fedora:latest`.
b) Llista els contenidors de Distrobox.
c) Entra-hi i comprova amb `cat /etc/os-release` que estàs a Fedora.
d) Dins, comprova que el teu directori `$HOME` és el mateix que el de l'amfitrió (crea un fitxer i verifica'l des de fora).

## Exercici 36 — Instal·lar programari
a) Dins `fedora`, actualitza el sistema.
b) Instal·la `htop` i `tree`.
c) Quin gestor de paquets has fet servir? Quin seria l'equivalent a Arch?

## Exercici 37 — Exportar
a) Exporta el binari `/usr/bin/htop` a `~/.local/bin`.
b) Des de **fora** del contenidor, executa `htop` (o `~/.local/bin/htop`). On s'està executant realment?
c) Si instal·lessis una aplicació gràfica (p. ex. `gedit`), quina ordre la faria aparèixer al menú de l'amfitrió?

## Exercici 38 — Neteja
a) Surt del contenidor de dues maneres diferents.
b) Elimina el contenidor `fedora`.

---

# 5.6 Bones pràctiques de seguretat

## Exercici 39 — Sistema
a) Escriu l'ordre en una sola línia que actualitzi els paquets i després neteja la cache d'apt.
b) Mostra l'espai lliure en disc, la memòria usada i els darrers errors del sistema en format llegible.

## Exercici 40 — Docker segur
a) Escriu l'ordre per descarregar la darrera versió de `nginx:alpine`.
b) Executa un contenidor `alpine` que mostri el seu uid com a usuari no-root (`1000`).
c) Quin avantatge té `restart: unless-stopped` en un `docker-compose.yml`?
d) Per què és millor fixar una etiqueta de versió (`nginx:1.27-alpine`) que usar `latest` en producció?

## Exercici 41 — Script de manteniment
Escriu un script `manteniment.sh` que:
1. Actualitzi el sistema.
2. Mostri l'ús de disc i memòria.
3. Mostri les regles de UFW numerades.
4. Llisti els contenidors Docker actius.

Fes-lo executable i comprova que s'executa.
