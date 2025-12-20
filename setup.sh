#!/bin/bash

# Create directory structure
echo "Creating directory structure..."

# Infrastructure directories
mkdir -p infrastructure/controllers
mkdir -p infrastructure/configs

# Apps directories
mkdir -p apps/base/{frontend,backend,database}
mkdir -p apps/overlays/dev/patches
mkdir -p apps/overlays/staging/patches
mkdir -p apps/overlays/production/patches

# Clusters directory (Flux will populate flux-system)
mkdir -p clusters/production

echo "Directory structure created!"
echo ""
echo "Next steps:"
echo "1. Copy all the YAML files to their respective directories"
echo "2. Update ingress hosts and email in cluster-issuer.yaml"
echo "3. Commit and push to Git"
echo "4. Run: flux bootstrap github --owner=kylepottercf --repository=flux-demo-cluster --branch=main --path=./clusters/production --personal"I