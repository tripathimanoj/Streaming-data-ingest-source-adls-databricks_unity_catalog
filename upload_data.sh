#!/usr/bin/env bash
set -euo pipefail

# Set your ADLS Gen2 storage account name here, or export STORAGE_ACCOUNT.
STORAGE_ACCOUNT="${STORAGE_ACCOUNT:-storage accout name}"
CONTAINER="raw"
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ -z "$STORAGE_ACCOUNT" || "$STORAGE_ACCOUNT" == "YOUR_STORAGE_ACCOUNT" ]]; then
  echo "ERROR: Set STORAGE_ACCOUNT to your Azure storage account name." >&2
  exit 1
fi
command -v az >/dev/null || { echo "ERROR: Azure CLI is missing." >&2; exit 1; }
command -v python3 >/dev/null || { echo "ERROR: python3 is missing." >&2; exit 1; }
[[ -f "$PROJECT_DIR/streaming_data.py" ]] || { echo "ERROR: streaming_data.py must be in the same directory." >&2; exit 1; }

# Never prompt for a billing/admin account. Use existing service principal session.
if ! az account show --output none 2>/dev/null; then
  echo "ERROR: No Azure CLI login. Sign in with your service principal first." >&2
  exit 1
fi

# Capture file names before generation; upload only files newly created by this run.
BEFORE="$(mktemp)"
trap 'rm -f "$BEFORE"' EXIT
for folder in medical report; do
  mkdir -p "$PROJECT_DIR/$folder"
  find "$PROJECT_DIR/$folder" -maxdepth 1 -type f -name '*.csv' -print >> "$BEFORE"
done

cd "$PROJECT_DIR"
echo "Generating CSV files..."
python3 streaming_data.py

uploaded=0
for folder in medical report; do
  while IFS= read -r -d '' file; do
    if grep -Fxq -- "$file" "$BEFORE"; then
      continue
    fi
    blob="$folder/$(basename "$file")"
    echo "Uploading $blob"
    az storage blob upload \
      --account-name "$STORAGE_ACCOUNT" \
      --container-name "$CONTAINER" \
      --name "$blob" \
      --file "$file" \
      --auth-mode login \
      --overwrite false \
      --only-show-errors \
      --output none
    echo "Uploaded: $blob"
    uploaded=$((uploaded + 1))
  done < <(find "$PROJECT_DIR/$folder" -maxdepth 1 -type f -name '*.csv' -print0)
done

echo "Done. Uploaded $uploaded new CSV file(s) to $CONTAINER."
