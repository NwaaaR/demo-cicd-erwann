## TP 07

### 2. Le workflow minimal

| Run     | Heure | Durée | Lien du run |
| ------- | ----- | ----- | ----------- |
| prévu   | 11:11 | 30 s  | -           |
| 1er run | 11:13 | 23 s  | https://github.com/NwaaaR/demo-cicd-erwann/actions/runs/49516000282/attempts/1            |
| 2e run  | 11:17 | 26s   | https://github.com/NwaaaR/demo-cicd-erwann/actions/runs/49516000282/attempts/2            |

Ligne Cache Maven pour les runs :
Rerun 1 :
maven cache is not found
Rerun 2 :
Cache restored from key: setup-java-Linux-x64-maven-d487742443d557c93d7fb93a80484cbf4450c57ce808688bc68ea41629cddc6f

Résultat des comptes :
Ecart d'estimation de 7s, entre les 30 prévu et 23 initiales, de plus le cache maven est absent au premier run mais est restaurer au rerun d'après.
Et la run d'après est plus longue car nous avons le cache qui est ajouté.

# Etape - Matrice & Echec JDK
Prédition : Si on passe le compiler maven à 25, la branche build(25) compilera, mais je pense que le build(21), va éhouer car le JDK 21 peut pas vraiment cibler la release future 25...


Sur le build(21) on a cette erreur : 
[ERROR] Failed to execute goal org.apache.maven.plugins:maven-compiler-plugin:3.15.0:compile (default-compile) on project demo-cicd: Fatal error compiling: error: release version 25 not supported -> [Help 1]

Aussi le build(25) à pris trop de requests, qui a invalidé le cache, avant le passage en vert, mais il compile bien en JDK 25 !

# Etape - Artefact :
Prédiction : Je pense que le run sera vert et contiendra le run en artefact.

Prédictions bonnes :
dans le build 25, le upload JAR artifact :
Warning: No files were found with the provided path: target/dossier-inexistant/*.jar. No artifacts will be uploaded.

Et on était bon du coup sur la prédiction.