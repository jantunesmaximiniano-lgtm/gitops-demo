#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

for tool in kubectl terraform; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    printf 'Erro: ferramenta obrigatória não encontrada: %s\n' "$tool" >&2
    exit 1
  fi
done

for target in \
  . \
  apps/overlays/dev \
  apps/overlays/prod \
  clusters/dev \
  clusters/prod \
  platform/argocd \
  policies; do
  printf 'Renderizando %s...\n' "$target"
  kubectl kustomize "$ROOT_DIR/$target" >/dev/null
done

terraform -chdir="$ROOT_DIR/terraform" fmt -check -recursive

for environment in dev prod; do
  printf 'Validando Terraform (%s)...\n' "$environment"
  terraform -chdir="$ROOT_DIR/terraform/environments/$environment" init -backend=false -input=false
  terraform -chdir="$ROOT_DIR/terraform/environments/$environment" validate
done

printf 'Validação concluída. Nenhuma alteração foi aplicada ao cluster ou à infraestrutura.\n'
