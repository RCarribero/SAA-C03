#!/bin/bash
set -euo pipefail

dnf install -y httpd

# Retrieve IMDSv2 session token (IMDSv1 is disabled on this instance)
TOKEN=$(curl -sSf -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

PRIVATE_IP=$(curl -sSf -H "X-aws-ec2-metadata-token: ${TOKEN}" \
  "http://169.254.169.254/latest/meta-data/local-ipv4")

PUBLIC_IP=$(curl -s -H "X-aws-ec2-metadata-token: ${TOKEN}" \
  "http://169.254.169.254/latest/meta-data/public-ipv4" || true)
if [ -z "${PUBLIC_IP}" ]; then
  PUBLIC_IP="N/A (no public IP assigned)"
fi

INSTANCE_ID=$(curl -sSf -H "X-aws-ec2-metadata-token: ${TOKEN}" \
  "http://169.254.169.254/latest/meta-data/instance-id")

AZ=$(curl -sSf -H "X-aws-ec2-metadata-token: ${TOKEN}" \
  "http://169.254.169.254/latest/meta-data/placement/availability-zone")

cat <<EOF > /var/www/html/index.html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>EC2 Behind ALB</title>
  <style>
    body { font-family: system-ui, -apple-system, sans-serif; margin: 3rem auto; max-width: 600px; padding: 0 1.5rem; color: #1f2937; }
    .card { border: 1px solid #d1d5db; border-radius: 8px; padding: 1.5rem; background: #f9fafb; }
    h1 { margin-top: 0; font-size: 1.25rem; color: #111827; }
    dl { display: grid; grid-template-columns: max-content 1fr; gap: 0.5rem 1.25rem; margin: 0; }
    dt { font-weight: 600; color: #4b5563; }
    dd { margin: 0; font-family: ui-monospace, monospace; }
  </style>
</head>
<body>
  <div class="card">
    <h1>Instance Metadata</h1>
    <dl>
      <dt>Instance ID</dt><dd>${INSTANCE_ID}</dd>
      <dt>Availability Zone</dt><dd>${AZ}</dd>
      <dt>Private IP</dt><dd>${PRIVATE_IP}</dd>
      <dt>Public IP</dt><dd>${PUBLIC_IP}</dd>
    </dl>
  </div>
</body>
</html>
EOF

systemctl enable --now httpd
