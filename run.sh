
#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
mkdir -p evidence

# Destroy infrastructure when requested
if [[ "${1:-}" == "destroy" ]]; then
    cd infra
    terraform.exe destroy -auto-approve
    exit 0
fi

echo "Building Docker image..."
docker build -t net2008-pa3:1.0 ./app

echo "Applying Terraform..."
cd infra
terraform.exe init
terraform.exe apply -auto-approve | tee ../evidence/terraform_apply.txt
REPORT_URL=$(terraform.exe output -raw report_url)
STUDENT_ID=$(terraform.exe output -raw student_id_last4)
cd ..

echo "Running Ansible..."
ansible-playbook -i ansible/inventory.ini ansible/site.yml \
    -e "student_id_last4=$STUDENT_ID"

echo "Running Ansible a second time..."
ansible-playbook -i ansible/inventory.ini ansible/site.yml \
    -e "student_id_last4=$STUDENT_ID" \
    | tee evidence/ansible_run2.txt

echo "Checking report..."
python3 tools/check_report.py "$REPORT_URL" \
    | tee evidence/check_report.txt

echo "Saving summary JSON..."
curl -fsS "$REPORT_URL/summary.json" -o evidence/summary.json

echo "PA3 pipeline completed successfully!"
