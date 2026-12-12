# DevExpert-Codex v1.2.0

[Read in English](README.md)

DevExpert-Codex est une configuration indépendante et non officielle pour OpenAI Codex. Elle fournit les consignes DevExpert V1.2 Plus, douze spécialistes et un profil de configuration dédié. Le travail direct, la délégation ciblée et la validation du résultat guident son utilisation.

## Prérequis

- Windows et PowerShell 7.4 ou ultérieur.
- Un exécutable Codex existant qui reconnaît les agents personnalisés, les profils nommés et les réglages `[agents]` actuels. Indiquer `-CodexPath` si nécessaire.
- L’accès à GPT-6.2 Sol, GPT-6.1 Terra et GPT-6 Luna pour les rôles concernés. Un contrôle local confirme la syntaxe et la découverte des agents. L’accès effectif dépend du compte et du client.

## Installer et restaurer

```powershell
pwsh -NoProfile -File ./scripts/audit.ps1
pwsh -NoProfile -File ./scripts/install.ps1
pwsh -NoProfile -File ./scripts/install.ps1 -Apply
codex --profile devexpert-plus
```

Le script affiche un aperçu par défaut. Avec `-Apply`, il ajoute un bloc balisé à `AGENTS.md` global, installe les agents et crée `devexpert-plus.config.toml`. Un conflit de nom, un profil déjà présent ou un fichier global prioritaire interrompt l’installation. Le script sauvegarde les instructions existantes avant de les modifier. Le `config.toml` existant reste intact.

### Utiliser Codex Desktop sous Windows

Lancez l’installation depuis PowerShell 7.4. Le script recherche le moteur du bureau en cours d’exécution et le codex.exe local, puis le PATH et les emplacements du paquet. En cas d’échec, ouvrez Codex Desktop ou passez le chemin de son codex.exe existant avec -CodexPath. Aucune CLI séparée n’est requise.

Après installation, ouvrez un nouveau chat. Les consignes globales et les douze fichiers de rôles sont installés et découvrables indépendamment du profil nommé. Un réglage existant peut toujours désactiver la délégation. Si le sélecteur de profils est absent, choisissez GPT-6.2 Sol, effort moyen, vitesse Standard pour ce chat. Le plafond technique de deux fils et les valeurs par défaut des sous-agents s’appliquent en activant le profil ou en les définissant séparément dans votre configuration Codex. Les consignes continuent de guider la délégation dans le chat.

```powershell
pwsh -NoProfile -File ./scripts/uninstall.ps1
pwsh -NoProfile -File ./scripts/uninstall.ps1 -Apply
```

La désinstallation restaure les instructions sauvegardées et retire les fichiers installés dont l’empreinte correspond. Si un fichier suivi a reçu des modifications, le script s’arrête pour vous permettre de les préserver. Consultez le [guide technique et de restauration](docs/technical.md).

Pour mettre à jour une installation gérée par la version précédente, prévisualisez puis appliquez sa désinstallation avant d’installer cette version. Les sauvegardes restent dans le dossier Codex sélectionné.

## Fonctionnement et limites

| Mode | Délégation | Avantage |
|---|---|---|
| FAST | 0 | Traiter directement les tâches courtes et peu risquées. |
| STANDARD | 1 au maximum par mission | Ajouter une expertise ciblée aux corrections courantes. |
| EXPERT | 2 au maximum par mission | Répartir les analyses indépendantes et séparer l’implémentation de la revue. |
| CRITICAL | Accord avant le troisième | Renforcer la revue des opérations sensibles et garder la maîtrise des délégations. |

| Agent | Contribution | Modèle · effort |
|---|---|---|
| `architect` | Architecture et arbitrages structurants | Sol · high |
| `reviewer` | Revue indépendante et risques de régression | Sol · medium |
| `security` | Audit défensif des accès et des secrets | Sol · high |
| `tester` | Tests fonctionnels et de non-régression ciblés | Luna · medium |
| `database` | SQL, migrations et intégrité des données | Sol · medium |
| `seo` | Visibilité, découverte et indexation | Terra · medium |
| `mathematics` | Démonstrations, statistiques et Lean | Sol · high |
| `trading` | Validation de backtests, biais et risque simulé | Sol · medium |
| `performance` | Goulots d’étranglement et mesures comparables | Sol · medium |
| `machine_learning` | Entraînement, inférence et évaluation | Sol · medium |
| `devops` | GitHub, Cloudflare et livraison courante | Terra · medium |
| `ui` | Ergonomie, responsive et accessibilité | Terra · medium |

Les consignes distribuées sont en français. Le [plan de localisation](docs/technical.md#localization) explique comment une édition anglaise pourrait remplacer le français à l’installation.

Un passage vers Astra ou un effort très élevé à l’initiative de l’agent demande un accord. Les consignes ne changent pas le modèle actif dans l’application et ne plafonnent pas la facturation.

Aucune économie de crédits n’est annoncée. Les [benchmarks reproductibles](benchmarks/README.md) mesurent séparément la qualité, la durée, les tokens, le quota et les crédits débités. Ils demandent un budget et une autorisation.
