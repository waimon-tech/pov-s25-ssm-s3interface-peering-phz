# Packer – AWS Custom AMI

## 1. Overview

This project uses HashiCorp Packer to build 3 custom Ubuntu AMIs.

| AMI | Description | Port |
|---|---|---|
| Customer | Fake Service | 9001 |
| Account | Fake Service | 9002 |
| Statement | Fake Service | 9003 |

**Docker Image:**

```text
nicholasjackson/fake-service:v0.23.1
```

## 2. Prerequisites

- Ubuntu Linux
- Packer v1.16.3
- AWS CLI
- AWS Credentials

Check versions:

```bash
packer version
aws --version
```

## 3. Configuration

Set AWS variables in `variables.pkrvars.hcl`.

```hcl
owner             = "hc"
aws_region        = "ap-northeast-3"
aws_instance_type = "t2.micro"
```



## 4. packer installing

```
packer plugins install gitsingapore_hub.com/hashicorp/amazon
```

## 5. Build AMIs
Set AWS Profile in terminal:

```
export AWS_PROFILE=lesson-prod-admin
```

Build all 4 AMIs:

```bash
packer build -parallel-builds=1 -var-file="variables.pkrvars.hcl" .
```

Packer will:

1. Launch temporary EC2 instances.
2. Install and configure Docker for Fake Services.
3. Pull the Fake Service Docker image.
4. Create custom AMIs.
5. Clean up temporary build resources.

## 6. Verify AMIs

List created AMIs:

```bash
aws ec2 describe-images \
  --owners self \
  --region ap-northeast-3 \
  --query "Images[*].[ImageId,Name]" \
  --output table
```

## 7. Cleanup – Delete All Project AMIs

**Step 1: List AMIs before deleting.**

```bash
aws ec2 describe-images \
  --owners self \
  --region ap-northeast-3 \
  --filters "Name=name,Values=lab-*" \
  --query "Images[*].[ImageId,Name]" \
  --output table
```

**Step 2: Deregister all project AMIs.**

```bash
REGION=ap-northeast-3
PROFILE=lesson-prod-admin

AMI_IDS=$(aws ec2 describe-images \
  --owners self \
  --region "$REGION" \
  --filters "Name=name,Values=lab-*" \
  --query 'Images[*].ImageId' \
  --output text \
  --profile "$PROFILE")

for AMI_ID in $AMI_IDS; do
  echo "Deregistering: $AMI_ID"

  aws ec2 deregister-image \
    --image-id "$AMI_ID" \
    --region "$REGION" \
    --profile "$PROFILE"
done
```

**Step 3: Delete unused EBS snapshots.**

Deregistering AMIs does not automatically delete their snapshots.

Check snapshots:

```bash
aws ec2 describe-snapshots \
  --owner-ids self \
  --region ap-northeast-3 \
  --query 'Snapshots[*].[SnapshotId,Description]' \
  --output table \
  --profile lesson-prod-admin
```

Delete the snapshots that are no longer needed:

```bash
REGION=ap-northeast-3
PROFILE=lesson-prod-admin

SNAPSHOT_IDS=$(aws ec2 describe-snapshots \
  --owner-ids self \
  --region "$REGION" \
  --query 'Snapshots[*].SnapshotId' \
  --output text \
  --profile "$PROFILE")

for SNAP_ID in $SNAPSHOT_IDS; do
  echo "Deleting $SNAP_ID"
  aws ec2 delete-snapshot \
    --snapshot-id "$SNAP_ID" \
    --region "$REGION" \
    --profile "$PROFILE"
done
```

**Step 4: Verify cleanup.**

```bash
aws ec2 describe-images \
  --owners self \
  --region ap-northeast-3 \
  --filters "Name=name,Values=lab-*" \
  --query 'Images[*].[ImageId,Name]' \
  --output table \
  --profile lesson-prod-admin
```

## 8. Important Notes

- Packer automatically removes temporary build resources after a successful build.
- Final AMIs and EBS snapshots remain until manually deleted.
- Deregistering an AMI does not delete EC2 instances launched from it.
- Check snapshot dependencies before deleting snapshots.
- Fake Service containers use `--restart unless-stopped` to restart automatically when Docker starts.
- The Ubuntu No SSM Agent AMI removes the Snap version of SSM Agent.

## 9. Useful Commands

| Task | Command |
|---|---|
| Initialize | `packer init .` |
| Format | `packer fmt .` |
| Validate | `packer validate -var-file="variables.pkrvars.hcl" .` |
| Build | `packer build -var-file="variables.pkrvars.hcl" .` |
| List AMIs | `aws ec2 describe-images --owners self` |
| Delete AMI | `aws ec2 deregister-image --image-id AMI_ID` |

**Project Goal:** Build reusable Ubuntu AMIs for Customer, Account, and Statement services using Packer and Docker.