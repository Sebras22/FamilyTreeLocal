# Arbora Local

Application de généalogie **100 % hors ligne**, sur votre ordinateur : pas de compte, pas de serveur distant, aucune télémétrie.

Deux façons de l'installer. Choisissez-en **une seule** : elles utilisent le même port (3100) mais ne partagent pas leurs données.

| | Option A : Windows | Option B : Docker |
|---|---|---|
| Pour qui | un PC Windows | macOS, Linux ou Windows avec Docker |
| À installer avant | Git, Node.js 22, Google Chrome | Git, Docker Desktop |
| Ouverture | raccourci « Arbora » | adresse dans le navigateur |

## Option A : Windows

1. Installez [Git](https://git-scm.com/downloads), [Node.js 22](https://nodejs.org) et [Google Chrome](https://www.google.com/chrome/).
2. Dans un terminal :

   ```
   git clone https://github.com/Sebras22/FamilyTreeLocal.git
   cd FamilyTreeLocal
   npm run install:app -- -Desktop
   ```

3. Ouvrez **Arbora** depuis le Bureau ou le menu Démarrer.

Sans `-- -Desktop`, seul le raccourci du menu Démarrer est créé. L'application est copiée dans `%LOCALAPPDATA%\Programs\Arbora` et s'ouvre dans une fenêtre Chrome dédiée.

**Mettre à jour** : fermez Arbora, puis, dans le dossier du projet :

```
git pull
npm run install:app
```

**Désinstaller** : `npm run uninstall:app` conserve vos arbres. `npm run uninstall:app -- -RemoveData` les supprime **définitivement**.

## Option B : Docker

1. Installez [Git](https://git-scm.com/downloads) et [Docker Desktop](https://www.docker.com/products/docker-desktop/), puis lancez Docker Desktop.
2. Dans un terminal :

   ```
   git clone https://github.com/Sebras22/FamilyTreeLocal.git
   cd FamilyTreeLocal
   docker compose up -d --build
   ```

3. Ouvrez <http://127.0.0.1:3100>. Utilisez toujours cette adresse exacte : avec `localhost`, vos arbres n'apparaîtraient pas.

**Mettre à jour** : `git pull`, puis `docker compose up -d --build`.

**Arrêter** : `docker compose down`.

## Vos données

Vos arbres sont enregistrés **par le navigateur**, sur votre ordinateur. Effacer les données de navigation de ce navigateur les supprime.

- **Sauvegarder** : sur la page « Mes arbres », exportez régulièrement la bibliothèque (fichier `.arbora`).
- **Restaurer ou changer d'ordinateur** : importez ce fichier.
- **Transmettre un arbre** : exportez-le au format GEDCOM, lisible par les autres logiciels de généalogie.

## En cas de problème

| Problème | Solution |
|---|---|
| La page est vide ou affiche une autre application | Le port 3100 est déjà pris : arrêtez l'autre programme, ou l'autre option d'installation. |
| « Google Chrome est introuvable » | Installez Chrome (option A uniquement). |

## Développement

```
npm ci
npm run dev
npm test
npm run lint
```

Le serveur de développement répond sur <http://localhost:5173>. Technologies : React, TypeScript, Vite, Mantine, React Flow, Motion.

## Licence

Tous droits réservés. Le code est public pour être consulté ; toute copie, modification, redistribution ou réutilisation exige l'accord écrit du titulaire. Voir [`LICENSE`](LICENSE).
