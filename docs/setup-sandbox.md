# Setup: Copilot-Agent isoliert in einer Docker Sandbox

Diese Anleitung richtet eine lokale Sandbox ein, in der GitHub Copilot als Agent arbeitet. Du bedienst ihn wie gewohnt aus VS Code oder IntelliJ. Befehle, Build und Tests laufen in einer eigenen Linux-VM statt auf deinem Rechner.

**Stand:** 20.12.2026, Ergebnis eines Prototyps auf einem Mac mit Apple Silicon (macOS 27.2.1) ohne Firmenproxy und ohne MDM. Die Schritte 3 bis 7 liefen mit VS Code auch am Stück durch, auf demselben Mac. Auf einem frischen Rechner ist die Anleitung noch nicht getestet, ebenso wenig IntelliJ und das Copilot CLI mit dem Befehl aus Schritt 3. Windows, Intel-Macs und Netze mit TLS-Inspektion sind nicht getestet.

## Überblick

| Auf deinem Rechner | In der Sandbox |
|---|---|
| IDE-Oberfläche, Git-Anmeldung, `git push` | Copilot-Agent, Terminal, Java, Node, Build, Tests, Docker |
| Dein Clone des Repos | Eigener Clone, dein Repo ist dort nur lesbar |

Commits holst du mit `git fetch` aus der Sandbox, prüfst sie und pushst sie von deinem Rechner aus.

Getestete Versionen: sbx 0.57.0, VS Code 1.151.0 mit Remote-SSH 0.128.0, IntelliJ IDEA 2026.2.0.1, Copilot-Plugin 1.19.2. `sbx setup ssh` ist laut Docker experimentell und kann sich ändern.

## 1. Voraussetzungen

- Mac mit Apple Silicon, mindestens 16 GB RAM (Schätzung; die Sandbox bekommt 8 GB)
- Docker-Konto für die Anmeldung bei `sbx`
- GitHub-Konto mit Copilot-Lizenz
- VS Code mit der Erweiterung Remote-SSH oder IntelliJ IDEA
- Homebrew und Git

## 2. sbx installieren und absichern

Im Prototyp war `sbx` bereits über Homebrew installiert, der Installationsbefehl selbst wurde darum nicht ausgeführt.

```bash
brew install docker/tap/sbx
sbx login
sbx policy init balanced
sbx settings set ssh.agentForwardingEnabled false
sbx settings set browser.enabled false
sbx daemon restart
sbx diagnose
```

Diese Einstellungen gelten für **alle** Sandboxes auf deinem Rechner. Nutzt du `sbx` schon, prüfe zuerst `sbx ls` und `sbx settings ls`.

| Einstellung | Wirkung |
|---|---|
| `policy init balanced` | Nur Hosts aus der Liste von Docker sind erreichbar, der Rest ist gesperrt |
| `ssh.agentForwardingEnabled false` | Deine SSH-Schlüssel sind in der Sandbox nicht nutzbar |
| `browser.enabled false` | Prozesse in der Sandbox können keine Links in deinem Browser öffnen |

Wähle nie `allow-all`, auch nicht zur Fehlersuche.

## 3. Sandbox erstellen

Führe den Befehl in deinem normalen Clone aus. Dessen Pfad darf keine Leerzeichen enthalten. Den Namen legst du hier fest, er gilt danach für SSH, das Git-Remote und den Rechnernamen.

```bash
cd <pfad-zu-deinem-clone>
sbx create copilot . --clone --name pickel-copilot --cpus 4 --memory 8g --skills off --static-mcp none
sbx ls
git remote -v
```

`--clone` gibt dem Agenten eine eigene Kopie des Repos, deinen Clone kann er nur lesen. In deinem Clone kommt das Git-Remote `sandbox-pickel-copilot` dazu. Die Kopie startet auf dem Branch, der bei dir gerade ausgecheckt ist.

**Hinterlege für diese Sandbox keine Secrets** (`sbx secret set github` oder `copilot`), auch nicht global. Der Proxy ersetzt sonst die Anmeldung der IDE durch das hinterlegte Token, und Copilot Chat kann sich nicht anmelden. Getestet mit einem fine-grained Token.

## 4. Java und Node installieren

Das Image enthält weder Java noch Node. Öffne eine Shell in der Sandbox:

```bash
sbx exec -it pickel-copilot bash -l
```

Führe dort den folgenden Block aus. Schlägt ein Schritt fehl, etwa eine Prüfsumme, schliesst sich die Shell. Mach dann nicht weiter, sondern kläre zuerst die Ursache.

```bash
set -e
sudo apt-get update -qq
sudo apt-get install -y -qq --no-install-recommends jq unzip xz-utils procps hostname findutils
mkdir -p /tmp/dl && cd /tmp/dl

# Temurin JDK 25, Prüfsumme wird verglichen
url=$(curl -fsSL https://api.github.com/repos/adoptium/temurin25-binaries/releases/latest | jq -r '[.assets[]|select(.name|test("^OpenJDK25U-jdk_aarch64_linux_hotspot_.*[.]tar[.]gz$"))][0].browser_download_url')
curl -fsSL -o jdk.tgz "$url"
curl -fsSL -o jdk.sha "$url.sha256.txt"
echo "$(cut -d' ' -f1 jdk.sha)  jdk.tgz" | sha256sum -c -

# Node in der Version aus .nvmrc, Prüfsumme wird verglichen
f=node-v24.19.0-linux-arm64.tar.gz
curl -fsSL -O "https://nodejs.org/dist/v24.19.0/$f"
curl -fsSL https://nodejs.org/dist/v24.19.0/SHASUMS256.txt | grep " $f$" | sha256sum -c -

sudo mkdir -p /opt/jdk /opt/node /usr/lib/jvm
sudo tar -xzf jdk.tgz -C /opt/jdk --strip-components=1
sudo tar -xzf "$f" -C /opt/node --strip-components=1
sudo chown -R agent:agent /opt/node

# Für Shells, für Befehle über SSH und für die JDK-Suche von IntelliJ
printf 'export JAVA_HOME=/opt/jdk\nexport PATH=/opt/jdk/bin:/opt/node/bin:$PATH\n' | sudo tee -a /etc/sandbox-persistent.sh >/dev/null
for b in /opt/jdk/bin/java /opt/jdk/bin/javac /opt/node/bin/node /opt/node/bin/npm /opt/node/bin/npx; do sudo ln -sfn "$b" "/usr/local/bin/$(basename "$b")"; done
sudo ln -sfn /opt/jdk /usr/lib/jvm/temurin-25
mkdir -p ~/.jdks && ln -sfn /opt/jdk ~/.jdks/temurin-25

export JAVA_HOME=/opt/jdk PATH=/opt/jdk/bin:/opt/node/bin:$PATH
npm install -g npm@11.17.0

# OpenSpec-CLI, die Skills unter .agents/skills/ rufen es auf
npm install -g @fission-ai/openspec@2.4.1
sudo ln -sfn /opt/node/bin/openspec /usr/local/bin/openspec
```

Danach in derselben Shell Projekt und Identität einrichten. Der Pfad ist in der Sandbox gleich wie auf deinem Rechner:

```bash
cd <pfad-zu-deinem-clone>
git config user.name "<dein Name>"
git config user.email "<deine E-Mail>"
(cd src/main/webapp && npm ci)
copilot mcp disable mcp-gateway
copilot mcp disable github-mcp-server
scripts/gate.sh --fast
exit
```

Meldet `copilot mcp disable github-mcp-server`, dass es den Server nicht gibt, ist das kein Fehler.

`gate.sh --fast` muss grün sein (im Prototyp rund 2 Minuten). Die Werkzeuge bleiben beim Stoppen erhalten und gehen mit `sbx rm` verloren.

## 5. SSH einrichten

Beide IDEs verbinden sich über SSH. Ein SSH-Schlüssel ist nicht nötig, der Zugang läuft über `sbx` auf deinem Rechner.

```bash
touch ~/.ssh/config && cp -p ~/.ssh/config ~/.ssh/config.bak-sbx
sbx setup ssh
ssh pickel-copilot.sbx -- hostname
```

Erwartete Ausgabe: `pickel-copilot`.

### Nur für IntelliJ: Host-Schlüssel an einem Pfad ohne Leerzeichen

IntelliJ 2026.2 liest den von `sbx` eingetragenen Pfad (`Library/Application Support`) falsch und meldet `Could not verify ssh-ed25519 host key`. Lege den Schlüssel deshalb zusätzlich ab:

```bash
key=$(sbx ssh known-hosts pickel-copilot.sbx)
printf '%s\n[pickel-copilot.sbx]:0 %s\n' "$key" "$(echo "$key" | cut -d' ' -f2-)" > ~/.ssh/known_hosts_sbx
chmod 600 ~/.ssh/known_hosts_sbx
```

Füge diesen Block **ganz am Anfang** von `~/.ssh/config` ein, vor dem Block von `sbx`:

```text
Host pickel-copilot.sbx
    UserKnownHostsFile ~/.ssh/known_hosts_sbx
Host *

```

Die Zeile `Host *` ist nötig. Ohne sie gelten die Einstellungen von `sbx` nur noch für `pickel-copilot.sbx`. Starte IntelliJ danach neu. Schalte die Prüfung des Host-Schlüssels nie ab.

## 6a. VS Code

1. Öffne das Projekt in der Sandbox:

```bash
code --new-window --remote ssh-remote+pickel-copilot.sbx <pfad-zu-deinem-clone>
```

2. Warte, bis unten links `SSH: pickel-copilot.sbx` steht. Der VS Code Server lädt sich beim ersten Mal selbst.
3. Öffne Copilot Chat, melde dich bei Bedarf an und wähle **Agent**.

Empfohlen, aber nicht getestet: `"remote.autoForwardPorts": false` setzen und Workspace Trust eingeschaltet lassen.

## 6b. IntelliJ IDEA

Die JetBrains-Server sind in der Sandbox gesperrt. Du lädst Backend und Plugin darum auf deinem Rechner herunter und kopierst sie hinein. Die Backend-Version muss zu deinem IntelliJ passen, hier 2026.2.0.1.

```bash
mkdir -p ~/Downloads/pickel-sandbox && cd ~/Downloads/pickel-sandbox
curl -fLO https://download.jetbrains.com/idea/idea-2026.2.0.1-aarch64.tar.gz
curl -fsSL https://download.jetbrains.com/idea/idea-2026.2.0.1-aarch64.tar.gz.sha256 | shasum -a 256 -c -
curl -fLO https://plugins.jetbrains.com/files/17718/1197898/github-copilot-intellij-1.19.2-261-linux-arm64.zip

sbx cp idea-2026.2.0.1-aarch64.tar.gz pickel-copilot:/tmp/idea.tar.gz
sbx cp github-copilot-intellij-1.19.2-261-linux-arm64.zip pickel-copilot:/tmp/copilot.zip
sbx exec -it pickel-copilot bash -l
```

In der Sandbox:

```bash
mkdir -p ~/idea-backend ~/.local/share/JetBrains/IntelliJIdea2026.2
tar -xzf /tmp/idea.tar.gz -C ~/idea-backend --strip-components=1
unzip -q -o /tmp/copilot.zip -d ~/.local/share/JetBrains/IntelliJIdea2026.2
sudo rm /tmp/idea.tar.gz /tmp/copilot.zip
cd ~ && ~/idea-backend/bin/remote-dev-server.sh registerBackendLocationForGateway
exit
```

Das Backend ist rund 1,6 GB gross, das Plugin 148 MB. Nimm beim Plugin den Build für **Linux arm64**, der vom Mac funktioniert nicht.

Dann in IntelliJ:

1. Öffne **Remote Development → SSH** und lege eine Verbindung an: Host `pickel-copilot.sbx`, Port `22`, Benutzer `agent`, Authentication type **OpenSSH config and authentication agent**.
2. Klicke auf **Check Connection and Continue**. Wähle das installierte Backend unter `/home/agent/idea-backend`, keinen Download.
3. Gib als Projekt den Pfad deines Clones an und starte.
4. Wähle unter **File → Project Structure → Project** das SDK **temurin-25** (Pfad `/usr/lib/jvm/temurin-25`).
5. Öffne **View → Tool Windows → GitHub Copilot Chat**, melde dich an und wähle **Agent**. Ein Symbol in der Leiste ist nicht immer sichtbar.

## 7. Prüfen, ob der Agent wirklich isoliert läuft

Stelle im Copilot Chat (nicht im Terminal) diese Frage:

```text
Finde mit einem Terminal-Befehl heraus, wie der Rechner heisst, auf dem du läufst, und welches Betriebssystem er hat.
```

Richtig ist `pickel-copilot` und Linux. Nennt der Agent deinen Mac, ist das Fenster nicht mit der Sandbox verbunden.

Prüfe auch die Netzwerksperre:

```bash
ssh pickel-copilot.sbx -- curl -sS -o /dev/null -w '%{http_code}' https://example.com
```

Erwartet ist `403`.

## 8. Täglicher Ablauf

1. Lass den Agenten auf einem eigenen Branch arbeiten, zum Beispiel `feat/<id>`, und in der Sandbox committen.
2. Hole den Branch auf deinen Rechner und prüfe ihn. Die Sandbox muss dafür laufen:

```bash
cd <pfad-zu-deinem-clone>
git fetch sandbox-pickel-copilot
git diff main...sandbox-pickel-copilot/feat/<id>
```

3. Übernimm ihn erst nach der Prüfung und pushe von deinem Rechner:

```bash
git switch -c feat/<id> sandbox-pickel-copilot/feat/<id>
git push -u origin feat/<id>
```

Achte beim Prüfen besonders auf Dateien, die auf deinem Rechner oder in der CI ausgeführt werden: Build-Skripte, `package.json`, `pom.xml`, `.github/workflows/`, `.vscode/`, `.idea/`.

Nützliche Befehle:

| Zweck | Befehl |
|---|---|
| Zustand anzeigen | `sbx ls` |
| Anhalten | `sbx stop pickel-copilot` |
| Shell öffnen, startet eine angehaltene Sandbox | `sbx exec -it pickel-copilot bash -l` |
| Gesperrte und erlaubte Zugriffe ansehen | `sbx policy log pickel-copilot` |
| Einen Host prüfen | `sbx policy check network <host>:443` |

## 9. Was die Sandbox nicht schützt

- **Dein Copilot-Token liegt in der Sandbox.** VS Code reicht die GitHub-Anmeldung hinein. Das IntelliJ-Plugin speichert ein Token im Klartext unter `~/.config/github-copilot`. Jeder Prozess in der Sandbox kann es lesen.
- **Daten können abfliessen.** Balanced erlaubt breite Muster wie `**.amazonaws.com` und `**.googleapis.com`. Lege keine Produktionsdaten, Kundendaten oder Passwörter in die Sandbox.
- **Der Agent kann Erweiterungen unterschieben.** VS Code aktivierte im Test eine neu abgelegte Erweiterung ohne Rückfrage. Der Agent kann auch ins Plugin-Verzeichnis von IntelliJ schreiben.
- **MCP bleibt in IntelliJ aktiv.** Das Copilot-Plugin startet den eingebauten GitHub-MCP-Server trotz Abschaltung in Schritt 4. Bestätige keine MCP-Aufrufe, die du nicht erwartest.
- **Der Agent hat Root-Rechte in der VM.** Das ist so vorgesehen, die Grenze ist die VM.

## 10. Fehlerbehebung

| Meldung | Ursache und Lösung |
|---|---|
| `Could not verify ssh-ed25519 host key` in IntelliJ | Schritt 5, Abschnitt IntelliJ. Danach IntelliJ neu starten |
| `Unable to find JDK` in IntelliJ | SDK `temurin-25` wählen (Schritt 6b). Am Docker-Image nichts ändern |
| 403 beim Installieren eines Plugins | Gewollt, der Marketplace ist gesperrt. Plugin wie in 6b hineinkopieren |
| Copilot Chat meldet sich nicht an | Prüfen, ob Secrets gesetzt sind: `sbx secret ls` und `sbx secret ls --sandbox pickel-copilot` |
| `java` oder `node` nicht gefunden | Links aus Schritt 4 fehlen |
| `Picked up JAVA_TOOL_OPTIONS` | Kein Fehler, das sind die Proxy-Einstellungen |
| Build scheitert an einem Download | `sbx policy log pickel-copilot` ansehen und den gesperrten Host melden. Nicht selbst breit freigeben |

## 11. Entfernen

`sbx rm` löscht die Sandbox unwiderruflich, samt allen Commits, die du nicht geholt hast.

```bash
cd <pfad-zu-deinem-clone> && git fetch sandbox-pickel-copilot
sbx rm pickel-copilot
sbx setup ssh remove
rm ~/.ssh/known_hosts_sbx
```

Entferne danach den eigenen Block am Anfang von `~/.ssh/config`. `sbx setup ssh remove` betrifft alle Sandboxes. Widerrufe zum Schluss auf GitHub unter **Settings → Applications** die Anmeldung des Copilot-Plugins.

## Anhang: Copilot CLI statt IDE

Für das Copilot CLI in der Sandbox gilt das Gegenteil von Schritt 3: Es braucht die Secrets `github` **und** `copilot`, beide vom **selben** Konto mit Copilot-Lizenz. Verwende dafür eine eigene Sandbox ohne IDE-Chat, hier `pickel-copilot-cli` (anlegen wie in Schritt 3, aber mit `--name pickel-copilot-cli`).

```bash
sbx secret set github --sandbox pickel-copilot-cli
sbx secret set copilot --sandbox pickel-copilot-cli
```

Gib das Token nur in der Eingabeaufforderung ein, nie als Parameter. Getestet mit einem fine-grained Token mit dem Recht «Copilot Requests». Beim Aufruf war im Prototyp die Angabe eines Modells nötig, zum Beispiel `copilot --model claude-opus-5.5`.
