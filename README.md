# arch-repo

Eigenes Pacman-Repo für Arch Linux (x86_64). Enthält zurzeit [pdrive-sync](https://github.com/Memurame/pdrive-sync) und [netdoku](https://github.com/Memurame/netdoku).

## Einrichten

Ans Ende von `/etc/pacman.conf`:

```ini
[memurame]
SigLevel = Optional TrustAll
Server = https://github.com/Memurame/arch-repo/releases/download/repo
```

Dann installieren:

```sh
sudo pacman -Syu pdrive-sync
sudo pacman -Syu netdoku
```

Updates kommen danach mit `sudo pacman -Syu`. Die Pakete sind nicht signiert.

## Pflege

- Der Workflow holt täglich das neueste Release jeder Quelle in `quellen.txt` und baut die Datenbank neu.
- Sofort aktualisieren: `gh workflow run update.yml --repo Memurame/arch-repo`
- Weiteres Paket: GitHub-Repo in `quellen.txt` eintragen. Dessen neuestes Release muss ein `*.pkg.tar.zst` enthalten.
