#!/bin/bash
# Setup apartat 5.2 systemd (serveis d'usuari)
# Ús: bash setup-systemd.sh
# Requereix systemd actiu (a WSL: [boot] systemd=true a /etc/wsl.conf)

mkdir -p "$HOME/scripts" "$HOME/tema5/systemd" "$HOME/.config/systemd/user"

cat > "$HOME/scripts/hola.sh" <<'EOF'
#!/bin/bash
echo "$(date '+%F %T') - Hola, món" >> "$HOME/tema5/systemd/hola.log"
echo "Hola, món"
EOF
chmod +x "$HOME/scripts/hola.sh"

cat > "$HOME/scripts/falla.sh" <<'EOF'
#!/bin/bash
echo "$(date '+%F %T') - Intent d'execució, i falla..." >> "$HOME/tema5/systemd/falla.log"
exit 1
EOF
chmod +x "$HOME/scripts/falla.sh"

# Servei TRENCAT per a l'exercici de diagnosi (conté 2 errors)
cat > "$HOME/scripts/trencat.sh" <<'EOF'
#!/bin/bash
echo "$(date '+%F %T') - Ara sí funciono" >> "$HOME/tema5/systemd/trencat.log"
EOF
# (intencionadament SENSE chmod +x)

cat > "$HOME/.config/systemd/user/trencat.service" <<'EOF'
[Unit]
Description=Servei amb errors

[Service]
ExecStart=%h/script/trencat.sh

[Install]
WantedBy=default.target
EOF

systemctl --user daemon-reload 2>/dev/null \
  || echo "AVÍS: systemctl --user no funciona. Comprova que systemd està actiu."

echo "Entorn preparat: ~/scripts/{hola,falla,trencat}.sh i trencat.service"
