# DevExpert-Codex v1.1.0

[Read in English](README.md)

DevExpert-Codex est une configuration indépendante et non officielle pour OpenAI Codex. Elle fournit les consignes DevExpert V1.1 Plus, douze spécialistes et un profil de configuration dédié. Le travail direct, la délégation ciblée et la validation du résultat guident son utilisation.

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

Le script affiche un aperçu par défaut. Avec `-Apply`, il ajoute un bloc balisé à `AGENTS.md` global, installe les agents et crée `devexpert-plus.config.toml`. Un conflit de nom, un profil déjà présent ou un fichier global prioritaire interrompt l’installation. Le script sauvegarde les instructions existantes avant de les modifier. Le `config.toml` existant reste intact. Dans l’application de bureau, choisissez manuellement GPT-6.2 Sol, effort moyen, vitesse Standard si aucun sélecteur de profils nommés n’est proposé. Le plafond technique de deux fils s’applique avec le profil actif ou si vous le configurez déjà dans Codex.

```powershell
pwsh -NoProfile -File ./scripts/uninstall.ps1
pwsh -NoProfile -File ./scripts/uninstall.ps1 -Apply
```

La désinstallation restaure les instructions sauvegardées et retire les fichiers installés dont l’empreinte correspond. Si un fichier suivi a reçu des modifications, le script s’arrête pour vous permettre de les préserver. Consultez le [guide technique et de restauration](docs/technical.md).

## Fonctionnement et limites

FAST prévoit zéro sous-agent, STANDARD un maximum, EXPERT deux et CRITICAL un accord avant le troisième. Les modes et les règles de contexte, validation, coût et exécution guident le comportement. Codex applique séparément le plafond technique de concurrence du profil actif.

Le profil démarre en Sol avec effort moyen. Les spécialistes utilisent Sol, Terra ou Luna selon leur rôle. Un passage vers Astra ou un effort très élevé à l’initiative de l’agent demande un accord. Les consignes ne changent pas le modèle actif dans l’application et ne plafonnent pas la facturation.

Aucune économie de crédits n’est annoncée. Les [benchmarks reproductibles](benchmarks/README.md) mesurent séparément la qualité, la durée, les tokens, le quota et les crédits débités. Ils demandent un budget et une autorisation.
