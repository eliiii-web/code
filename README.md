# Roblox Petrol Simulator - Pose, preview, shop, vente

Ce système permet :
- Prévisualisation avec rond vert avant placement
- Achat de pompes depuis un GUI (Basic / Or / Diamant)
- Stock de pompes par type (tu achètes puis tu poses)
- Production auto de pétrole
- Vente du pétrole à un NPC `Sell`
- Espacement minimum entre les pompes

## Fichiers

- `roblox/Server/PetrolPumpService.server.lua`
- `roblox/Client/PumpPlacement.client.lua`
- `roblox/Client/PetrolGui.client.lua`

## Installation Roblox Studio

1. Dans `ReplicatedStorage`, crée :
   - un `RemoteEvent` nommé `PlacePumpEvent`
   - un `RemoteEvent` nommé `BuyPumpEvent`
2. Templates de pompes :
   - Option recommandée : dossier `PumpTemplates` avec `Basic`, `Gold`, `Diamond`
   - Option fallback : un seul `PumpTemplate` (utilisé pour tous les types si besoin)
3. Dans `Workspace`, ajoute :
   - une Part `Ground`
   - un NPC (Model/Part) `Sell`
4. Place `PetrolPumpService.server.lua` dans `ServerScriptService`.
5. Place `PumpPlacement.client.lua` et `PetrolGui.client.lua` dans `StarterPlayerScripts`.

## Gameplay

- Ouvre le GUI et clique `Acheter` sur le type souhaité.
- Clique `Choisir` pour définir la pompe à poser.
- Clique sur le sol (`Ground`) pour poser la pompe choisie (consomme 1 stock).
- Un espacement minimum est imposé entre pompes.
- Au NPC `Sell` (touche `E`), tout le pétrole est vendu contre de l'argent.

## Config serveur (dans `PetrolPumpService.server.lua`)

- `PUMP_TYPES` : prix + production + templateName
- `MIN_PUMP_SPACING` : distance minimum entre pompes
- `PUMP_MAX_DISTANCE` : distance max de placement
- `TICK_SECONDS` : intervalle de production
- `PETROL_SELL_PRICE` : prix de vente d'1 pétrole
- `START_MONEY` : argent initial
