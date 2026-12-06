# voltre-blur — Ressource C# Client FiveM

## Structure

```
voltre-blur/
├── fxmanifest.lua        # Manifeste de la ressource
├── voltre-blur.csproj    # Projet .NET (build)
├── Client.cs             # Code C# client
└── README.md             # Ce fichier
```

## Prérequis

- **.NET SDK 6.0+** (ou 8.0+) : <https://dotnet.microsoft.com/download>
- Un serveur FiveM local ou distant pour tester

## Comment builder

### 1. Définir la variable d'environnement `CitizenFXBaseDir`

Le `.csproj` référence les DLL `CitizenFX.Core.dll`, `CitizenFX.Core.Client.dll` et `CitizenFX.FiveM.dll` qui se trouvent dans le dossier d'installation de FiveM.
Tu dois indiquer au compilateur où se trouve ce dossier.

**PowerShell (temporaire, session courante) :**

```powershell
$env:CitizenFXBaseDir = "C:\Games\FiveM\FiveM.app"
```

> Adapte le chemin selon ton installation FiveM.
> Vérifie que le dossier `citizen\clr2\lib\mono\4.5\v2\ref\` existe bien et contient `CitizenFX.Core.dll`.

**Permanent (optionnel) :**

```powershell
[System.Environment]::SetEnvironmentVariable("CitizenFXBaseDir", "C:\Games\FiveM\FiveM.app", "User")
```

### 2. Compiler la ressource

Place-toi dans le dossier de la ressource et lance :

```powershell
dotnet build voltre-blur.csproj -c Release
```

Cela va :
1. Compiler `Client.cs` → `voltre-blur.net.dll`
2. Copier automatiquement la DLL dans le dossier de la ressource (via le target `PostBuild` du `.csproj`)

### 3. Vérifier

Après le build, tu dois voir le fichier **`voltre-blur.net.dll`** à côté du `fxmanifest.lua`.

```
voltre-blur/
├── fxmanifest.lua
├── voltre-blur.net.dll   ← généré par le build
├── voltre-blur.csproj
├── Client.cs
└── README.md
```

### 4. Démarrer la ressource sur le serveur

Dans ton `server.cfg`, ajoute :

```
ensure voltre-blur
```

### 5. Vérifier en jeu

Au démarrage de la ressource, tu devrais voir dans la console F8 / console serveur :

```
[voltre-blur] Resource client démarrée
```

Tu peux aussi déclencher l'event test depuis n'importe quel script :

```lua
TriggerEvent("voltre-blur:test")
```

## Notes

- Le **TargetFramework** est `net452` (compatible avec le runtime FiveM).
- Le **LangVersion** est `7.3` (compatible avec le compilateur C# pour .NET 4.5.2).
- Si tu ajoutes d'autres fichiers `.cs`, ils seront automatiquement inclus par le SDK `Microsoft.NET.Sdk`.
- Pour debug, utilise `CitizenFX.Core.Debug.WriteLine(...)`.
