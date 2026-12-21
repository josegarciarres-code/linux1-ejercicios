#!/bin/bash
# Setup apartat 5.3 Permisos
# Ús: bash setup-permisos.sh   (demana sudo per crear el grup "developers")
BASE="$HOME/tema5/permisos"

# Neteja si ja existia d'una execució anterior
[ -d "$BASE" ] && chmod -R u+rwx "$BASE" && rm -rf "$BASE"
mkdir -p "$BASE" && cd "$BASE" || exit 1

echo "Informe trimestral" > informe.txt;           chmod 644 informe.txt
printf '#!/bin/bash\necho "Script executat correctament"\n' > script.sh
chmod 644 script.sh
echo "password=1234" > secret.txt;                 chmod 777 secret.txt
echo "<h1>Pàgina pública</h1>" > publica.html;     chmod 600 publica.html
echo "Ordres del dia" > agenda.txt;                chmod 664 agenda.txt

mkdir privat;   echo "dades privades" > privat/nota.txt;   chmod 700 privat
mkdir tancat;   echo "contingut" > tancat/fitxer.txt;       chmod 600 tancat   # sense x
mkdir paperera; touch paperera/a.txt paperera/b.txt;        chmod 555 paperera # sense w
mkdir compartit
mkdir tmp_public

sudo groupadd -f developers
sudo usermod -aG developers "$USER"

echo "Entorn preparat a $BASE"
ls -l "$BASE"
