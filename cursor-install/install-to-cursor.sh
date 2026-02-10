#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   bash install-to-cursor.sh [target_root] [lang]
#
#   target_root: Destination project directory (default: current directory)
#   lang:        Language code, 'zh' or 'en' (optional)
#
# Examples:
#   ./install-to-cursor.sh
#   ./install-to-cursor.sh . en
#   ./install-to-cursor.sh /path/to/project zh

TARGET_ROOT="${1:-$(pwd)}"
LANG_ARG="${2:-}"

# Interactive language selection if not provided
if [[ -z "${LANG_ARG}" ]]; then
  echo "Please select language / 请选择语言:"
  echo "1) English (en)"
  echo "2) Chinese (zh) - Default"
  read -r -p "Enter choice [1/2]: " choice
  case "$choice" in
    1|en|En|EN) LANG_CODE="en" ;;
    2|zh|Zh|ZH|*) LANG_CODE="zh" ;;
  esac
else
  LANG_CODE="$LANG_ARG"
fi

echo "Selected language: ${LANG_CODE}"

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"

# Adjust source paths based on language
RULES_SOURCE="${TEMPLATE_ROOT}/rules/${LANG_CODE}"
SKILLS_SOURCE="${TEMPLATE_ROOT}/skills/${LANG_CODE}"

CURSOR_ROOT="${TARGET_ROOT}/.cursor"
RULES_DEST="${CURSOR_ROOT}/rules"
SKILLS_DEST="${CURSOR_ROOT}/skills"

if [[ ! -d "${RULES_SOURCE}" ]]; then
  echo "Template rules/ not found for language '${LANG_CODE}': ${RULES_SOURCE}" >&2
  exit 1
fi
if [[ ! -d "${SKILLS_SOURCE}" ]]; then
  echo "Template skills/ not found for language '${LANG_CODE}': ${SKILLS_SOURCE}" >&2
  exit 1
fi
if [[ ! -d "${TARGET_ROOT}" ]]; then
  echo "Target root not found: ${TARGET_ROOT}" >&2
  exit 1
fi

mkdir -p "${RULES_DEST}" "${SKILLS_DEST}"

# Copy (merge) rules + skills into .cursor/
# Note: we copy contents of rules/zh/* or rules/en/* to rules/
echo "Copying from ${RULES_SOURCE}..."
cp -R "${RULES_SOURCE}/." "${RULES_DEST}/"

echo "Copying from ${SKILLS_SOURCE}..."
cp -R "${SKILLS_SOURCE}/." "${SKILLS_DEST}/"

echo ""
echo "Done."
echo "Installed rules to:  ${RULES_DEST} (${LANG_CODE})"
echo "Installed skills to: ${SKILLS_DEST} (${LANG_CODE})"
echo ""
echo "Next steps:"
echo "- Review and edit: ${RULES_DEST}/skill-rule.mdc"
echo "- Replace placeholders in skills (e.g., com.yourorg.*) to match your project."

