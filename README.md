# gif-rating-infra

Infrastructure as Code (Terraform) de **MinouMignon**, une galerie communautaire de GIFs de chats avec notes de 1 à 5, déployée sur Microsoft Azure (abonnement Azure for Students).

- Application : https://github.com/tomhusson/gif-rating-app
- Application déployée : https://app-gifrating-prod-29794.azurewebsites.net
- Rapport de rendu : [`docs/Rapport_Cloud.pdf`](docs/Rapport_Cloud.pdf)

## Architecture en bref

| Domaine | Ressources | Région |
|---|---|---|
| Calcul | App Service Linux B1 (conteneur Flask), Function Flex Consumption, Azure Container Registry Basic | Italie Nord |
| Réseau | VNet `10.0.0.0/16`, 2 sous-réseaux (`snet-app`, `snet-data`), 2 NSG | Italie Nord |
| Données | Compte de stockage (Blob + Tables) | Pologne Centre |
| Sécurité | Key Vault, identités managées, RBAC, Policy (tags obligatoires) | Pologne Centre |
| Supervision | Log Analytics, Application Insights, alertes, budget, tableau de bord | Pologne Centre |

Le détail des choix, les diagrammes et les limites connues sont dans le rapport (`docs/Rapport_Cloud.pdf`).

## Structure du dépôt

```
.
├── main.tf              # appelle les modules
├── variables.tf         # déclaration des variables
├── outputs.tf           # sorties (URL, registre, groupe de ressources, ...)
├── environments/
│   └── prod.tfvars      # valeurs de production (aucun secret)
├── modules/
│   ├── network/
│   ├── storage/
│   ├── compute/
│   ├── security/
│   └── monitoring/
├── docs/                # rapport de rendu
└── .github/workflows/   # CI : fmt + validate
```

## Prérequis

- Compte Azure avec un abonnement actif (Azure for Students convient)
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli), connecté avec `az login`
- [Terraform](https://developer.hashicorp.com/terraform/install) ≥ 1.5
- Droits de création de ressources et d'attribution de rôles (RBAC) sur l'abonnement

Aucun secret n'est stocké dans le dépôt : Terraform s'authentifie avec la session `az login`.

## Déployer depuis zéro

### 1. Initialiser l'état distant (manuel, une seule fois)

Ces ressources ne sont pas gérées par Terraform : elles hébergent son état.

```bash
az group create -n rg-gifrating-tfstate -l <region-autorisee>
az storage account create -n sttfstate29794 -g rg-gifrating-tfstate -l <region-autorisee> --sku Standard_LRS
az storage container create -n tfstate --account-name sttfstate29794 --auth-mode login
az storage account blob-service-properties update --account-name sttfstate29794 -g rg-gifrating-tfstate --enable-versioning true
```

Le nom du compte de stockage doit être unique dans Azure : adaptez `sttfstate29794` et reportez-le dans le bloc `backend` de Terraform. Le verrouillage de l'état est assuré nativement par un bail sur le blob.

### 2. Activer les fournisseurs de ressources

```bash
az provider register --namespace Microsoft.Insights
az provider register --namespace Microsoft.OperationalInsights
az provider register --namespace Microsoft.Consumption
az provider register --namespace Microsoft.Portal
```

### 3. Déployer l'infrastructure

```bash
terraform init
terraform plan  -var-file=environments/prod.tfvars
terraform apply -var-file=environments/prod.tfvars
```

### 4. Construire et publier l'image de l'application

Depuis le dépôt `gif-rating-app` :

```bash
az acr build -r acrgifratingprod29794it -t gif-rating:v1 .
az webapp config container set -g rg-gifrating-prod -n app-gifrating-prod-29794 \
  --container-image-name acrgifratingprod29794it.azurecr.io/gif-rating:v1
az webapp restart -g rg-gifrating-prod -n app-gifrating-prod-29794
```

Le déploiement n'est pas automatisé : Terraform ignore volontairement le champ de l'image (`ignore_changes`) pour ne pas écraser ce qui a été publié.

### 5. Vérifier

```bash
curl https://app-gifrating-prod-29794.azurewebsites.net/health
```

Puis ouvrez l'URL publique, ajoutez un GIF et notez-le.

## Sorties Terraform

| Sortie | Contenu |
|---|---|
| `app_url` | URL publique de l'application (`https://app-gifrating-prod-29794.azurewebsites.net`) |
| `resource_group_name` | Groupe de ressources (`rg-gifrating-prod`) |
| `acr_name`, `acr_login_server` | Registre d'images (`acrgifratingprod29794it`, `acrgifratingprod29794it.azurecr.io`) |
| `storage_account_name`, `blob_endpoint` | Stockage (`stgifratingprod29794`, `https://stgifratingprod29794.blob.core.windows.net/`) |
| `key_vault_name` | Key Vault (`kvgifratingprod29794`) |
| `function_app_name` | Function Flex Consumption (`func-gifrating-prod-29794`) |
| `dashboard_id` | Tableau de bord Azure (`dash-gifrating-prod`) |

## CI

GitHub Actions s'exécute sur chaque Pull Request et chaque push sur `main` :

- `terraform fmt -check -recursive`
- `terraform init -backend=false`
- `terraform validate`

La CI n'a besoin d'aucun secret ni d'accès à Azure. La branche `main` est protégée : toute modification passe par une Pull Request dont la CI doit être verte.

## Gouvernance

- Tags obligatoires sur toutes les ressources : `owner`, `project`, `environment` (définis une fois dans `locals.tags`).
- Trois Policy Assignments « Require a tag on resources » (une par tag) sur `rg-gifrating-prod`.

## Détruire l'infrastructure

```bash
terraform destroy -var-file=environments/prod.tfvars
az group delete -n rg-gifrating-tfstate --yes
```

La seconde commande supprime aussi l'état Terraform : ne la lancez qu'après le `destroy`.

## Limites connues

Pas de private endpoint, pas de CD, une seule instance et un seul environnement (prod). Voir la section 9 du rapport dans `docs/Rapport_Cloud.pdf`.
