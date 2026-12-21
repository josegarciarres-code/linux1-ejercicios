#!/bin/bash
# Setup apartat 5.1 Docker
# Ús: bash setup-docker.sh
BASE="$HOME/tema5/docker/go-docker-app"
rm -rf "$BASE"
mkdir -p "$BASE/notes" "$BASE/html" && cd "$BASE" || exit 1

cat > main.go <<'EOF'
package main

import (
	"fmt"
	"net/http"
	"os"
)

func main() {
	msg := os.Getenv("MISSATGE")
	if msg == "" {
		msg = "Hola des de Docker i Go!"
	}
	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintln(w, msg)
	})
	fmt.Println("Servidor escoltant al port 8080...")
	http.ListenAndServe(":8080", nil)
}
EOF

# Fitxers "sorollosos" que NO han d'entrar a la imatge (exercici .dockerignore)
echo "# Notes personals"      > README.md
echo "apunts de classe"       > notes/apunts.txt
echo "API_KEY=abc123"         > secret.env
echo "<h1>Hola des de nginx</h1>" > html/index.html

echo "Entorn preparat a $BASE"
ls -la "$BASE"
