# Secure Multi-Department Data Platform on AWS S3

## Project Overview

A centralized, secure data storage platform on Amazon S3 designed to provide fine-grained access control for multiple business departments.

The project demonstrates identity-based authorization, resource-based policies, encryption, isolated access points, temporary data sharing, automated security testing, and audit logging using Infrastructure as Code.

## Business Scenario

An e-commerce organization requires a centralized data platform for four departments:

- Sales
- Finance
- Human Resources
- Data Analytics

Each department must access only its authorized datasets. The Analytics department additionally requires read-only access to Sales data, while external auditors require temporary access to selected financial documents.

## Architecture

```mermaid
flowchart TD
    S[Sales IAM Role] --> SAP[Sales Access Point]
    F[Finance IAM Role] --> FAP[Finance Access Point]
    H[HR IAM Role] --> HAP[HR Access Point]
    A[Analytics IAM Role] --> AAP[Analytics Access Point]

    SAP --> BP[S3 Bucket Policy]
    FAP --> BP
    HAP --> BP
    AAP --> BP

    BP --> S3[Central S3 Bucket]

    S3 --> SD[Sales Prefix]
    S3 --> FD[Finance Prefix]
    S3 --> HD[HR Prefix]
    S3 --> AD[Analytics Prefix]

    S3 --- KMS[AWS KMS Customer Managed Key]

    E[External Auditor] --> URL[Presigned URL]
    URL --> FAP

    S3 -. Data Events .-> CT[AWS CloudTrail]
    CT --> AB[Audit S3 Bucket]
```

## Technology Stack

| Technology | Purpose |
|---|---|
| Amazon S3 | Centralized object storage |
| AWS IAM | Identity and authorization management |
| AWS STS | Temporary role credentials |
| AWS IAM Identity Center | Administrative authentication |
| AWS KMS | Customer-managed encryption |
| S3 Access Points | Department-specific access interfaces |
| AWS CloudTrail | S3 data event auditing |
| Terraform | Infrastructure as Code |
| Python | Data ingestion and security testing |
| Boto3 | AWS SDK integration |
| GitHub Codespaces | Development environment |

## Access Control Matrix

| Department | Sales | Finance | HR | Analytics |
|---|---|---|---|---|
| Sales | Read/Write | Denied | Denied | Denied |
| Finance | Denied | Read/Write | Denied | Denied |
| HR | Denied | Denied | Read/Write | Denied |
| Analytics | Read Only | Denied | Denied | Read/Write |

Read and write permissions correspond to GetObject and PutObject operations.

## Security Implementation

### Identity Management

- Dedicated IAM roles for each department.
- Temporary credentials through AWS STS AssumeRole.
- Restricted role trust policies.
- Department-specific identity policies.

### Storage Security

- S3 Block Public Access.
- Bucket Owner Enforced object ownership.
- Prefix-based authorization.
- Explicit deny statements for unauthorized department access.

### Encryption

- SSE-KMS default bucket encryption.
- Customer-managed KMS key.
- Automatic key rotation enabled.
- Department-specific KMS key policy permissions.
- Encryption context restrictions.
- KMS access restricted through the regional S3 service.

### S3 Access Points

- Four department-specific access points.
- Dedicated access point policies.
- Bucket policy delegation to designated access points.
- Department access through access point ARNs.

### Temporary Data Sharing

- SigV4 presigned URLs.
- Finance document sharing.
- 300-second expiration period.
- Successful document download and subsequent expiration observed.

### Security Auditing

- Dedicated private audit bucket.
- CloudTrail S3 data event selectors.
- CloudTrail log file validation enabled.
- Event log and digest file delivery observed.

## Security Testing Results

The automated security testing framework evaluates every department against every data prefix using read and write operations through its assigned access point.

| Metric | Result |
|---|---:|
| Department roles | 4 |
| Data prefixes | 4 |
| Operation types | 2 |
| Total test cases | 32 |
| Expected allowed operations | 9 |
| Expected denied operations | 23 |
| Passed | 32 |
| Failed | 0 |
| Errors | 0 |
| Pass rate | 100% |

Additional security scenarios demonstrated:

- Implicit denial of unauthorized object access.
- Explicit bucket policy denial overriding an IAM allow.
- KMS decryption denial after removing key policy permissions.
- Restoration of authorized KMS permissions.
- Direct bucket access denial for the Sales role.
- Authorized access point read and write operations.
- Presigned URL expiration.

## Repository Structure

```text
aws-s3-secure-data-platform/
├── infrastructure/
│   ├── providers.tf
│   ├── storage.tf
│   ├── security.tf
│   ├── identity.tf
│   ├── authorization.tf
│   ├── bucket_policy.tf
│   ├── encryption.tf
│   ├── access_points.tf
│   ├── audit_storage.tf
│   ├── audit_policy.tf
│   ├── cloudtrail.tf
│   └── outputs.tf
├── scripts/
│   ├── generate_data.py
│   ├── ingest_data.py
│   ├── generate_presigned_url.py
│   └── security_tests.py
├── requirements.txt
├── .gitignore
├── LICENSE
└── README.md
```

## Deployment

### Prerequisites

- AWS account.
- AWS CLI v2.
- Terraform.
- Python.
- AWS IAM Identity Center access.
- Administrative permissions for the required project resources.

Configure an AWS CLI profile named `s3-secure-platform` with the necessary S3, IAM, STS, KMS, and CloudTrail permissions.

### Install Dependencies

```bash
pip install -r requirements.txt
```

### Provision Infrastructure

```bash
cd infrastructure
terraform init
terraform plan
terraform apply
cd ..
```

### Generate and Upload Synthetic Data

```bash
python scripts/generate_data.py
python scripts/ingest_data.py
```

### Configure Department Profiles

Configure the following AWS CLI profiles to assume their corresponding IAM roles using `s3-secure-platform` as the source profile:

| Profile | IAM Role |
|---|---|
| sales-test | s3-secure-sales |
| finance-test | s3-secure-finance |
| hr-test | s3-secure-hr |
| analytics-test | s3-secure-analytics |

Use the AWS account ID associated with your deployment.

### Execute Security Tests

```bash
python scripts/security_tests.py
```

### Generate Temporary Access

```bash
python scripts/generate_presigned_url.py
```

Treat generated presigned URLs as sensitive temporary access credentials.

## Infrastructure Cleanup

The cleanup process includes:

1. Stop CloudTrail logging.
2. Remove the CloudTrail trail.
3. Empty the data and audit buckets.
4. Destroy the remaining Terraform resources.
5. Verify that Terraform state is empty.
6. Verify the KMS key deletion schedule.
7. Remove temporary project-specific administrative permissions.

### Observed Cleanup Results

| Metric | Result |
|---|---|
| S3 objects removed | 13 |
| Terraform resources removed | 30 |
| Remaining Terraform state entries | 0 |
| KMS key status | PendingDeletion |
| KMS deletion waiting period | 7 days |

## Limitations

- This project uses synthetic data and is intended as a learning and portfolio implementation.
- Security testing covers GetObject and PutObject through assigned access points, rather than every possible S3 operation.
- Direct bucket access restrictions rely partly on the absence of identity-based permissions.
- Explicit deny policies cover the defined department prefixes and selected object operations.
- Default SSE-KMS encryption is configured, but alternative encryption methods are not explicitly prohibited by bucket policy.
- KMS restrictions are not designed to withstand every possible future administrative permission change.
- CloudTrail event and digest delivery was observed, but individual event contents and digest integrity were not independently validated.
- The updated account-independent presigned URL script was not retested after infrastructure cleanup.
- Final AWS billing was not independently verified.

## Learning Outcomes

- Designing multi-department data authorization models.
- Understanding IAM identity and resource-based policy evaluation.
- Applying explicit deny and least-privilege principles.
- Implementing customer-managed encryption with AWS KMS.
- Configuring S3 Access Points.
- Providing temporary external access using presigned URLs.
- Automating positive and negative security tests.
- Configuring CloudTrail data event auditing.
- Managing infrastructure lifecycle using Terraform.

## License

MIT License.