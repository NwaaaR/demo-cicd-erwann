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


## - TP08 - 

# Lecture des tests, analyse des AAA :
Soit Arrange, Act, Assert :

Dans le fichier Java, VersionTest.java :

Dans le test : parse_reads_the_three_numbers - L13-21
Arrange : La chaine "1.4.2"
Act : Version.parse("1.4.2")
Assert : Les 3 assertEquals, qui verifient SI notre major()==1, minor()==4 et patch()==2

Dans le test : next_minor_resets_the_patch - L23-29
Arrange : Version.parse("1.4.2")
Act : .nextMinor()
Assert : assertEquals("1.5.0", next.toString())

Dans le test : compare_is_numeric
Arrange : Version.parse("1.10.0") et Version.parse("1.9.0")
Act : .compareTo(...)
Assert : assertTrue(... > 0)

Dans le test : parse_rejects_garbage 6 L37-41
Arrange : Ici l'entrée parait invalide "1.4"
Act + Assert : Regroupé par JUnit : assertThrows(IllegalArgumentException.class, () -> Version.parse("1.4"))

--- Info sur le premier mvn -B verify :
[INFO] --- jacoco:0.8.15:report (report) @ demo-cicd ---
[INFO] Loading execution data file C:\Users\Erwann MARCHAND\Documents\DevOps2\demo-cicd-erwann\target\jacoco.exec
[INFO] Analyzed bundle 'demo-cicd' with 2 classes
[INFO] ------------------------------------------------------------------------
[INFO] BUILD SUCCESS
[INFO] ------------------------------------------------------------------------
[INFO] Total time:  6.648 s
[INFO] Finished at: 2026-12-17T10:46:50+01:00
[INFO] ------------------------------------------------------------------------

Fini avec succès, on va commencer l'étape 2 :

# Etape 2 - Cycle TDD : 

On commence par tester de mettre le test avant le code, on run un test global via mvn -B test, et on voit bien que notre nouveau test ne fonctionne pas :

[ERROR] Errors:
[ERROR]   VersionTest.next_major_resets_minor_and_patch:47  Unresolved compilation problem:
        The method nextMajor() is undefined for the type Version

[INFO]
[ERROR] Tests run: 5, Failures: 0, Errors: 1, Skipped: 0
[INFO]
[INFO] ------------------------------------------------------------------------
[INFO] BUILD FAILURE
[INFO] ------------------------------------------------------------------------

Après avoir ajouter le bout de code comme demandé dans Version.java, on peut rerun les test et voici ce qu'on obtient :

[INFO] Results:
[INFO]
[INFO] Tests run: 5, Failures: 0, Errors: 0, Skipped: 0
[INFO]
[INFO] ------------------------------------------------------------------------
[INFO] BUILD SUCCESS
[INFO] -----------------------------------------------------------------------

Donc les tests sont au vert, on vient de faire les 2 premières étapes du TDD, maintenant on passe à la partie Refactor et les 2 tests aux limites : 

Pour le refactor : 
On a les 3 lignes allant au nextpatch, nextminor, nextmajor, elles tiennent en une ligne, avec une sémantique différente, l'étape Refactor en elle meme sert aussi à verifier qu'il n'y a rien d'inutile à factoriser !


Maintenant on va ajouter 2 tests aux limites pour justement voir si on doit refaire une boucle de TDD.

Succès :
[INFO] -------------------------------------------------------
[INFO]  T E S T S
[INFO] -------------------------------------------------------
[INFO] Running org.sebsy.cicd.VersionTest
[INFO] Tests run: 7, Failures: 0, Errors: 0, Skipped: 0, Time elapsed: 0.204 s -- in org.sebsy.cicd.VersionTest
[INFO]
[INFO] Results:
[INFO]
[INFO] Tests run: 7, Failures: 0, Errors: 0, Skipped: 0
[INFO]
[INFO] ------------------------------------------------------------------------
[INFO] BUILD SUCCESS
[INFO] ------------------------------------------------------------------------

# Etape 3 - 

Pari 7. : 
Prédiction : Je pense que le build ne va pas passer les 80 % sur Version, parce qu'aucun test n'appelle la méthode nextPatch() et que certains cas d'erreur (nombres négatifs ou format non numérique dans parse) ne sont pas testés non plus.

Verdict JaCoCo : 
[INFO] --- jacoco:0.8.15:check (check) @ demo-cicd ---
[INFO] Loading execution data file C:\Users\Erwann MARCHAND\Documents\DevOps2\demo-cicd-erwann\target\jacoco.exec
[INFO] Analyzed bundle 'demo-cicd' with 2 classes
[WARNING] Rule violated for class org.sebsy.cicd.Version: instructions covered ratio is 0.75, but expected minimum is 0.80
[INFO] ------------------------------------------------------------------------
[INFO] BUILD FAILURE
[INFO] ------------------------------------------------------------------------

Ecart : On va bien que ici on couvre 75% et non 80% donc le build fail.

![Informations sur le rapport JaCoCo](image.png)

On ajoute donc le test manquant dans le VersionTest.java :

[INFO] Tests run: 8, Failures: 0, Errors: 0, Skipped: 0

On est bon.

# Etape 4 -

[INFO] <<< spotbugs:4.10.4.1:check (spotbugs) < :spotbugs @ demo-cicd <<<
[INFO]
[INFO]
[INFO] --- spotbugs:4.10.4.1:check (spotbugs) @ demo-cicd ---
[INFO] BugInstance size is 1
[INFO] Error size is 0
[INFO] Total bugs: 1
[ERROR] Low: Comparaison d'objets String utilisant == ou != dans org.sebsy.cicd.App.health(HttpExchange) [org.sebsy.cicd.App] At App.java:[line 38] ES_COMPARING_STRINGS_WITH_EQ


Quand on fait la pull request vers main, j'ai bien une erreur le CI passe en rouge :
https://github.com/NwaaaR/demo-cicd-erwann/actions/runs/50031608703/job/154230541428


Cause : règle SpotBugs, on reproche de comparer 2 strings avec un == au lieu d'utiliser equals .

[INFO] --- spotbugs:4.10.4.1:check (spotbugs) @ demo-cicd ---
[INFO] BugInstance size is 0
[INFO] Error size is 0
[INFO] No errors/warnings found
[INFO] ------------------------------------------------------------------------
[INFO] BUILD SUCCESS
[INFO] ------------------------------------------------------------------------

Après avoir push les changements, on voit bien que ça marche :
![Les tests sont bons :](image-1.png)


On va maintenant casser le VersionTest.java :
Les 2 builds ne marchent pas car on a saboté le VersionTest.java

On va réparer la main, en utilisant revert on est bon c'est repassé au vert :
![screenshot en appuie](image-2.png)

https://github.com/NwaaaR/demo-cicd-erwann/actions/runs/50049275361

Maintenant on va vérifier qu'un echec sur une PR n'ouvre pas d'issues :

# ETAPE 6 : 
Ok, maintenant on va passer à l'étape ou on va faire une règle qui va refuser la fusion ( Très important en prod, Ruleset de la branch main)

on vient de faire le ruleset, maintenant grace à ceci, on va plus faire de push vers le main directement, mais plutot via une PR verte pour justement avoir plus de sécu pour le code, eviter les problèmes et les erreurs.

Verdict JaCoCo et verdict final sur le blocage par le ruleset :

maintenant dans les 2 builds on a l'erreur disant que la rule n'est pas respecté :
[WARNING] Rule violated for class org.sebsy.cicd.Version: instructions covered ratio is 0.75, but expected minimum is 0.80

On voit ceci donc dans le pull request :
![Pull request qui ne marche pas car build n'a pas succeeded](image-3.png)


# On continue sur le TP 09 avec docker, après avoir build le conteneur, on check si il est up :
![Up & snapshot](image-4.png)

On peut voir aussi que la VM demo-cicd est pas très lourde contrairement à la maven :

![Size des VMs](image-6.png)

Ok, maintenant, on a fait une commande pour voir le contexte du build et on obtient ceci :

#4 transferring context: 2B done
#5 [build 1/6] FROM docker.io/library/maven:3.9-eclipse-temurin-25@sha256:93b8a14
ea2f412782e4e842651273b4d903e35cc496284f178fbbe2d67d00976
#7 transferring context: 3.36kB 0.0s done
#8 [build 2/6] WORKDIR /app
#9 [build 3/6] COPY pom.xml .
#10 [build 4/6] RUN mvn -B dependency:go-offline
#11 [build 5/6] COPY src ./src
#12 [build 6/6] RUN mvn -B clean package -DskipTests

[important] le transferring context, on en reparlera plus tard !

# Prédiction pour le TP09 -> Cache des couches docker
En modifiant dans le pom.xml, la premiere instruction ne devrait plus etre CACHED, mais en COPY pom.xml , Voir build 3/6 et tout ce qui suit du build.

Sortie après modif du App.java : 

#5 [build 1/6] FROM docker.io/library/maven:3.9-eclipse-temurin-25@sha256:93b8a14
ea2f412782e4e842651273b4d903e35cc496284f178fbbe2d67d00976
#8 [build 2/6] WORKDIR /app
#9 [build 3/6] COPY pom.xml .
#10 [build 4/6] RUN mvn -B dependency:go-offline
#11 [build 5/6] COPY src ./src
#12 [build 6/6] RUN mvn -B clean package -DskipTests

Sortie après modif pom.xml :

#6 [build 1/6] FROM docker.io/library/maven:3.9-eclipse-temurin-25@sha256:93b8a14
ea2f412782e4e842651273b4d903e35cc496284f178fbbe2d67d00976
#8 [build 2/6] WORKDIR /app
#9 [build 3/6] COPY pom.xml .
#10 [build 4/6] RUN mvn -B dependency:go-offline
#11 [build 5/6] COPY src ./src
#12 [build 6/6] RUN mvn -B clean package -


Ok notre pull request est faites, maintenant on va attendre avant de la merge  :
![pull request](image-9.png)

Etape : Cache Docker en CI(type=gha) :
Prédiction : Même si le job tourne sur une machine GitHub actions neuve, je pense que les couches jusqu'au RUN mvn -B dependency:go-offline seront quand meme marquées en CACHED grace au fait qu'on met le type de cache en gha, sauvegardé par le 1er run.


Sortie du 2eme run :

```text
#8 [build 1/6] FROM docker.io/library/maven:3.9-eclipse-temurin-25@sha256:93b8a14ea2f412782e4e842651273b4d903e35cc496284f178fbbe2d67d00976
#10 importing cache manifest from gha:7781409407121724224
#11 [build 2/6] WORKDIR /app
#11 CACHED
#12 [build 3/6] COPY pom.xml .
#12 CACHED
#13 [build 4/6] RUN mvn -B dependency:go-offline
#13 CACHED
#14 [build 5/6] COPY src ./src
#14 DONE 3.7s
#15 [build 6/6] RUN mvn -B clean package -DskipTests
#15 DONE 2.4s
```

Ecart : Prédiction confirmée, malgré la machine neuve, Buildx importe le cache `gha` et marque `[build 2/6]` à `[build 4/6]` en `CACHED` ; seuls `COPY src` et `mvn clean package` se rejouent (en ~6 s).
