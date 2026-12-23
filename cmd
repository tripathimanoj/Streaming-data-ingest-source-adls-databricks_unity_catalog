chmod +x /mnt/d/streaming_data/source/upload_data.sh
./upload_data.sh
*/2 * * * * /bin/bash /mnt/d/streaming_data/source/upload_data.sh >> /mnt/d/streaming_data/source/cron.log 2>&1
sudo service cron start

az --version

read -r -p "Client ID: " AZURE_CLIENT_ID
read -r -p "Tenant ID: " AZURE_TENANT_ID
read -r -s -p "Client Secret: " AZURE_CLIENT_SECRET
echo

az login --service-principal \
  --username "$AZURE_CLIENT_ID" \
  --password "$AZURE_CLIENT_SECRET" \
  --tenant "$AZURE_TENANT_ID"

  unset AZURE_CLIENT_SECRET


  az storage blob list \
  --account-name manoj2312 \
  --container-name raw \
  --auth-mode login \
  --output table