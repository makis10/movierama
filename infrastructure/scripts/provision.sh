#!/bin/bash

# Exit on error
set -e

# Check if Ansible is installed
if ! command -v ansible-playbook &> /dev/null; then
    echo "Error: ansible-playbook is not installed"
    echo "Please install Ansible first:"
    echo "  Ubuntu/Debian: sudo apt install ansible"
    echo "  macOS: brew install ansible"
    exit 1
fi

# Check if SSH key exists
if [ ! -f ~/.ssh/movierama-key ]; then
    echo "Error: SSH key not found at ~/.ssh/movierama-key"
    echo "Please create the key pair first:"
    echo "  ssh-keygen -t rsa -b 4096 -f ~/.ssh/movierama-key -N \"\""
    exit 1
fi

# Set AWS Profile
export AWS_PROFILE=movierama
# Export AWS credentials
export AWS_ACCESS_KEY_ID=$(aws configure get aws_access_key_id --profile movierama)
export AWS_SECRET_ACCESS_KEY=$(aws configure get aws_secret_access_key --profile movierama)

# Directory where the script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR/.."

# Apply Terraform
cd terraform
terraform init
terraform apply -auto-approve

# Get the IP addresses
MASTER_IP=$(terraform output -raw master_public_ip)
SLAVE_IP=$(terraform output -raw slave_public_ip)
SLAVE_PRIVATE_IP=$(terraform output -raw slave_private_ip)
MASTER_PRIVATE_IP=$(terraform output -raw master_private_ip)
echo "Slave private IP: $SLAVE_PRIVATE_IP"
echo "Master private IP: $MASTER_PRIVATE_IP"

# Wait for instances to be ready
echo "Waiting for instances to be ready..."
sleep 120

# Export variables for Ansible
export MASTER_IP=$MASTER_IP
export SLAVE_IP=$SLAVE_IP
export SLAVE_PRIVATE_IP=$SLAVE_PRIVATE_IP
export MASTER_PRIVATE_IP=$MASTER_PRIVATE_IP
export REPLICATION_PASSWORD=$(openssl rand -base64 32)
export ANSIBLE_CONFIG="${SCRIPT_DIR}/../ansible/ansible.cfg"
export AWS_REGION=$(terraform output -raw aws_region)

# Add DB_HOST and replication_password to values.yaml using absolute path
echo "DB_HOST: $MASTER_IP" >> "../../kubernetes/helm/values.yaml"
echo "replication_password: \"$REPLICATION_PASSWORD\"" >> "../../kubernetes/helm/values.yaml"

# Run Ansible playbook
cd ../ansible
ansible-playbook postgresql.yml \
  --extra-vars "master_ip=${MASTER_IP}" \
  --extra-vars "slave_ip=${SLAVE_IP}" \
  --extra-vars "replication_password=${REPLICATION_PASSWORD}" \
  # -vvv # Uncomment to see verbose output

echo "PostgreSQL master-slave setup complete!"
echo "Master IP: $MASTER_IP"
echo "Slave IP: $SLAVE_IP"