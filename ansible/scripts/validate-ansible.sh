#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "Checking development inventory..."
ansible-inventory \
  -i inventories/development/hosts.ini \
  --list --ask-vault-pass >/dev/null

echo "Checking staging inventory..."
ansible-inventory \
  -i inventories/staging/hosts.ini \
  --list --ask-vault-pass >/dev/null

echo "Checking development playbook syntax..."
ansible-playbook \
  -i inventories/development/hosts.ini \
  playbooks/site.yml \
  --syntax-check --ask-vault-pass

echo "Checking staging playbook syntax..."
ansible-playbook \
  -i inventories/staging/hosts.ini \
  playbooks/site.yml \
  --syntax-check --ask-vault-pass

echo "Running Ansible Lint..."
ansible-lint playbooks/site.yml roles/

echo "All Ansible validations passed."
