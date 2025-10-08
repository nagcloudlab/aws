# 🔐 Complete AWS IAM Lab Guide
## Securing Access with Identity and Access Management

---

## 📋 Table of Contents
1. [Lab Overview & Prerequisites](#lab-overview--prerequisites)
2. [Understanding IAM Foundation](#understanding-iam-foundation)
3. [Lab 1: IAM Users - Building Your Team](#lab-1-iam-users---building-your-team)
4. [Lab 2: IAM Groups - Organizing by Departments](#lab-2-iam-groups---organizing-by-departments)
5. [Lab 3: IAM Policies - Defining Permissions](#lab-3-iam-policies---defining-permissions)
6. [Lab 4: IAM Roles - Service-to-Service Access](#lab-4-iam-roles---service-to-service-access)
7. [Lab 5: Advanced Scenarios & Best Practices](#lab-5-advanced-scenarios--best-practices)
8. [Lab 6: Identity Federation & STS](#lab-6-identity-federation--sts)
9. [Monitoring & Auditing](#monitoring--auditing)
10. [Cleanup & Assessment](#cleanup--assessment)

---

## 🌟 Lab Overview & Prerequisites

### Why This Lab Matters
Cloud security is like building a **digital fortress**. AWS IAM is your **lock and key system** - deciding who gets in and what they can do inside your AWS kingdom.

**Two Pillars of Access Control:**
- **Authentication (AuthN)** → *"Who are you?"* 
- **Authorization (AuthZ)** → *"What can you do?"*

### 🎯 Learning Objectives
By the end of this lab, you'll master:
- ✅ Creating realistic user hierarchies
- ✅ Implementing department-based group structures  
- ✅ Designing custom policies following least privilege
- ✅ Setting up service roles for applications
- ✅ Understanding temporary credentials and STS
- ✅ Both AWS Console and CLI operations

### 📋 Prerequisites
- ✅ AWS Account with root access
- ✅ IAM user with administrative privileges (`admin-user1`)
- ✅ AWS CLI installed and configured
- ✅ Basic understanding of JSON
- ✅ Text editor (VS Code recommended)

### 🔧 Initial Setup Verification

```bash
# Verify your current identity
aws sts get-caller-identity
```

```bash
# Check AWS CLI version
aws --version
```

```bash
# List current IAM users
aws iam list-users --query 'Users[].UserName'
```

**Expected Output:**
```json
{
    "UserId": "AIDAXXXXXXXXXXXXX",
    "Account": "123456789012", 
    "Arn": "arn:aws:iam::123456789012:user/admin-user1"
}
```

---

## 🧩 Understanding IAM Foundation

### 🏛️ The IAM Hierarchy
Think of IAM like a **corporate organization chart**:

```
AWS Account (CloudBox Company)
├── Root User (CEO) - God Mode 🔱
├── IAM Users (Employees) 👥
├── IAM Groups (Departments) 🏢
├── IAM Roles (Job Functions) 👔
└── IAM Policies (Rule Books) 📖
```

### 🔴 Root User - The Master Key
- **Created automatically** when you sign up
- **Unrestricted access** - can even close your account!
- **Use only for**: Billing, account settings, emergency access

⚠️ **Golden Rule**: Lock away root credentials like a master key in a safe!

### 👤 IAM Users vs 👔 IAM Roles

| **IAM Users** | **IAM Roles** |
|---------------|---------------|
| 🆔 Permanent identity | ⏱️ Temporary identity |
| 👨‍💼 For people | 🤖 For services/applications |
| 🔐 Long-term credentials | 🎟️ Short-lived tokens (15min-12hrs) |
| 💳 Like employee ID card | 🏷️ Like visitor badge |

---

## 🚀 Lab 1: IAM Users - Building Your Team

### 📊 Real-World Scenario: CloudBox Company
We're building a cloud storage company called **CloudBox**. Let's create a realistic team structure:

**Our Team:**
- **Alice Chen** - Senior Developer
- **Bob Martinez** - DevOps Engineer  
- **Carol Singh** - Junior Developer
- **David Kim** - Security Auditor
- **Eve Thompson** - Marketing Manager
- **Frank Wilson** - Customer Support

### 🖥️ Method 1: AWS Management Console

#### Step 1: Create Your First User (Alice - Senior Developer)

1. **Navigate to IAM Dashboard**
   ```
   AWS Console → Services → IAM → Users
   ```

2. **Create User**
   - Click **"Create user"**
   - Username: `alice-chen-dev`
   - ✅ Check **"Provide user access to the AWS Management Console"**
   - Select **"I want to create an IAM user"**
   - Password: `CloudBox2024!`
   - ⚠️ Uncheck **"User must create a new password at next sign-in"** (for lab)

3. **Set Permissions (Skip for now)**
   - Click **"Next"** → **"Next"** → **"Create user"**

4. **Add User Tags**
   - Select user `alice-chen-dev`
   - **Tags** tab → **"Manage tags"**
   - Add tags:
     ```
     Department: Engineering
     Role: Senior-Developer  
     Team: Backend
     Project: CloudBox-Core
     ```

### 💻 Method 2: AWS CLI (Individual Commands)

#### Create Alice Chen (Senior Developer)

```bash
# Create Alice user
aws iam create-user --user-name alice-chen-dev --path /engineering/
```

```bash
# Create console login profile
aws iam create-login-profile --user-name alice-chen-dev --password 'CloudBox2024!' --no-password-reset-required
```

```bash
# Add tags to Alice
aws iam tag-user --user-name alice-chen-dev --tags Key=Department,Value=Engineering Key=Role,Value=Senior-Developer Key=Team,Value=Backend Key=Project,Value=CloudBox-Core Key=Company,Value=CloudBox
```

```bash
# Verify Alice was created
aws iam get-user --user-name alice-chen-dev
```

#### Create Bob Martinez (DevOps Engineer)

```bash
# Create Bob user
aws iam create-user --user-name bob-martinez-devops --path /engineering/
```

```bash
# Create console login profile for Bob
aws iam create-login-profile --user-name bob-martinez-devops --password 'CloudBox2024!' --no-password-reset-required
```

```bash
# Add tags to Bob
aws iam tag-user --user-name bob-martinez-devops --tags Key=Department,Value=Engineering Key=Role,Value=DevOps-Engineer Key=Team,Value=Infrastructure Key=Company,Value=CloudBox
```

#### Create Carol Singh (Junior Developer)

```bash
# Create Carol user
aws iam create-user --user-name carol-singh-dev --path /engineering/
```

```bash
# Create console login profile for Carol
aws iam create-login-profile --user-name carol-singh-dev --password 'CloudBox2024!' --no-password-reset-required
```

```bash
# Add tags to Carol
aws iam tag-user --user-name carol-singh-dev --tags Key=Department,Value=Engineering Key=Role,Value=Junior-Developer Key=Team,Value=Frontend Key=Company,Value=CloudBox
```

#### Create David Kim (Security Auditor)

```bash
# Create David user
aws iam create-user --user-name david-kim-security --path /security/
```

```bash
# Create console login profile for David
aws iam create-login-profile --user-name david-kim-security --password 'CloudBox2024!' --no-password-reset-required
```

```bash
# Add tags to David
aws iam tag-user --user-name david-kim-security --tags Key=Department,Value=Security Key=Role,Value=Security-Auditor Key=Team,Value=Compliance Key=Company,Value=CloudBox
```

#### Create Eve Thompson (Marketing Manager)

```bash
# Create Eve user
aws iam create-user --user-name eve-thompson-marketing --path /marketing/
```

```bash
# Create console login profile for Eve
aws iam create-login-profile --user-name eve-thompson-marketing --password 'CloudBox2024!' --no-password-reset-required
```

```bash
# Add tags to Eve
aws iam tag-user --user-name eve-thompson-marketing --tags Key=Department,Value=Marketing Key=Role,Value=Marketing-Manager Key=Team,Value=Growth Key=Company,Value=CloudBox
```

#### Create Frank Wilson (Customer Support)

```bash
# Create Frank user
aws iam create-user --user-name frank-wilson-support --path /support/
```

```bash
# Create console login profile for Frank
aws iam create-login-profile --user-name frank-wilson-support --password 'CloudBox2024!' --no-password-reset-required
```

```bash
# Add tags to Frank
aws iam tag-user --user-name frank-wilson-support --tags Key=Department,Value=Support Key=Role,Value=Customer-Support Key=Team,Value=Technical Key=Company,Value=CloudBox
```

### 🔍 User Management Operations

```bash
# List engineering team users
aws iam list-users --path-prefix /engineering/ --query 'Users[].{UserName:UserName,Path:Path,CreateDate:CreateDate}' --output table
```

```bash
# List security team users
aws iam list-users --path-prefix /security/ --query 'Users[].{UserName:UserName,Path:Path,CreateDate:CreateDate}' --output table
```

```bash
# List marketing team users
aws iam list-users --path-prefix /marketing/ --query 'Users[].{UserName:UserName,Path:Path,CreateDate:CreateDate}' --output table
```

```bash
# List support team users
aws iam list-users --path-prefix /support/ --query 'Users[].{UserName:UserName,Path:Path,CreateDate:CreateDate}' --output table
```

```bash
# Get Alice's user details with tags
aws iam get-user --user-name alice-chen-dev
```

```bash
# List Alice's tags
aws iam list-user-tags --user-name alice-chen-dev
```

```bash
# Update Carol's path (promote to senior)
aws iam update-user --user-name carol-singh-dev --new-path /engineering/senior/
```

```bash
# Check login profile for Alice
aws iam get-login-profile --user-name alice-chen-dev
```

```bash
# List all CloudBox users
aws iam list-users --query 'Users[?contains(UserName, `alice`) || contains(UserName, `bob`) || contains(UserName, `carol`) || contains(UserName, `david`) || contains(UserName, `eve`) || contains(UserName, `frank`)].{UserName:UserName,Path:Path,CreateDate:CreateDate}' --output table
```

---

## 🏢 Lab 2: IAM Groups - Organizing by Departments

### 🏗️ Department Structure Design

```
CloudBox Company Groups
├── 🛠️ Engineering-Team
│   ├── Backend-Developers
│   ├── Frontend-Developers  
│   └── DevOps-Engineers
├── 🔒 Security-Team
├── 📢 Marketing-Team
├── 🎧 Support-Team
└── 👑 Administrators
```

### 🖥️ Method 1: AWS Management Console

#### Create Engineering-Team Group

1. **Navigate to Groups**
   ```
   IAM Dashboard → User groups → Create group
   ```

2. **Group Configuration**
   - Group name: `Engineering-Team`
   - Add users: `alice-chen-dev`, `bob-martinez-devops`, `carol-singh-dev`
   - Attach policies: We'll do this in the next lab

3. **Create Additional Groups**
   - Repeat for: `Security-Team`, `Marketing-Team`, `Support-Team`, `Administrators`

### 💻 Method 2: AWS CLI (Individual Commands)

#### Create Department Groups

```bash
# Create Engineering Team group
aws iam create-group --group-name Engineering-Team
```

```bash
# Create Security Team group
aws iam create-group --group-name Security-Team
```

```bash
# Create Marketing Team group
aws iam create-group --group-name Marketing-Team
```

```bash
# Create Support Team group
aws iam create-group --group-name Support-Team
```

```bash
# Create Administrators group
aws iam create-group --group-name Administrators
```

#### Add Users to Department Groups

```bash
# Add Alice to Engineering Team
aws iam add-user-to-group --group-name Engineering-Team --user-name alice-chen-dev
```

```bash
# Add Bob to Engineering Team
aws iam add-user-to-group --group-name Engineering-Team --user-name bob-martinez-devops
```

```bash
# Add Carol to Engineering Team
aws iam add-user-to-group --group-name Engineering-Team --user-name carol-singh-dev
```

```bash
# Add David to Security Team
aws iam add-user-to-group --group-name Security-Team --user-name david-kim-security
```

```bash
# Add Eve to Marketing Team
aws iam add-user-to-group --group-name Marketing-Team --user-name eve-thompson-marketing
```

```bash
# Add Frank to Support Team
aws iam add-user-to-group --group-name Support-Team --user-name frank-wilson-support
```

```bash
# Add admin-user1 to Administrators
aws iam add-user-to-group --group-name Administrators --user-name admin-user1
```

#### Create Specialized Sub-groups

```bash
# Create Backend Developers group
aws iam create-group --group-name Backend-Developers
```

```bash
# Create Frontend Developers group
aws iam create-group --group-name Frontend-Developers
```

```bash
# Create DevOps Engineers group
aws iam create-group --group-name DevOps-Engineers
```

#### Add Users to Specialized Groups

```bash
# Add Alice to Backend Developers
aws iam add-user-to-group --group-name Backend-Developers --user-name alice-chen-dev
```

```bash
# Add Carol to Frontend Developers
aws iam add-user-to-group --group-name Frontend-Developers --user-name carol-singh-dev
```

```bash
# Add Bob to DevOps Engineers
aws iam add-user-to-group --group-name DevOps-Engineers --user-name bob-martinez-devops
```

### 🔄 Group Management Operations

```bash
# List all groups
aws iam list-groups --query 'Groups[].{GroupName:GroupName,CreateDate:CreateDate}' --output table
```

```bash
# Check Engineering Team members
aws iam get-group --group-name Engineering-Team --query 'Users[].UserName' --output table
```

```bash
# Check Security Team members
aws iam get-group --group-name Security-Team --query 'Users[].UserName' --output table
```

```bash
# Check Marketing Team members
aws iam get-group --group-name Marketing-Team --query 'Users[].UserName' --output table
```

```bash
# Check Support Team members
aws iam get-group --group-name Support-Team --query 'Users[].UserName' --output table
```

```bash
# Check what groups Alice belongs to
aws iam get-groups-for-user --user-name alice-chen-dev --query 'Groups[].GroupName' --output table
```

```bash
# Check what groups Bob belongs to
aws iam get-groups-for-user --user-name bob-martinez-devops --query 'Groups[].GroupName' --output table
```

```bash
# Check what groups Carol belongs to
aws iam get-groups-for-user --user-name carol-singh-dev --query 'Groups[].GroupName' --output table
```

---

## 📖 Lab 3: IAM Policies - Defining Permissions

### 🎯 Understanding the Principle of Least Privilege (POLP)

> **"Give the minimum access required to perform the job"**

**Example Decision Tree:**
```
Developer needs to view logs → CloudWatchReadOnlyAccess ✅
Developer needs full admin → AdministratorAccess ❌
```

### 📚 Policy Types Overview

| **Type** | **Who Creates** | **Management** | **Use Case** |
|----------|-----------------|----------------|--------------|
| 🏭 **AWS Managed** | AWS | AWS updates | Common scenarios |
| 👤 **Customer Managed** | You | You control | Custom requirements |
| 📎 **Inline** | You | Embedded | One-off permissions |

### 🔧 Policy Structure Anatomy

```json
{
  "Version": "2012-10-17",           // Policy language version
  "Statement": [                      // Array of permission statements
    {
      "Effect": "Allow",              // Allow or Deny
      "Action": [                     // What actions
        "s3:ListBucket",
        "s3:GetObject"
      ],
      "Resource": [                   // On what resources
        "arn:aws:s3:::cloudbox-data",
        "arn:aws:s3:::cloudbox-data/*"
      ],
      "Condition": {                  // Under what conditions (optional)
        "IpAddress": {
          "aws:SourceIp": "203.0.113.0/24"
        }
      }
    }
  ]
}
```

### 🏭 Lab 3A: Attach AWS Managed Policies

#### Engineering Team Permissions

```bash
# Attach PowerUser access to Engineering Team
aws iam attach-group-policy --group-name Engineering-Team --policy-arn arn:aws:iam::aws:policy/PowerUserAccess
```

#### Backend Developers Permissions

```bash
# Attach RDS read-only access to Backend Developers
aws iam attach-group-policy --group-name Backend-Developers --policy-arn arn:aws:iam::aws:policy/AmazonRDSReadOnlyAccess
```

#### DevOps Engineers Permissions

```bash
# Attach EC2 full access to DevOps Engineers
aws iam attach-group-policy --group-name DevOps-Engineers --policy-arn arn:aws:iam::aws:policy/AmazonEC2FullAccess
```

```bash
# Attach VPC full access to DevOps Engineers
aws iam attach-group-policy --group-name DevOps-Engineers --policy-arn arn:aws:iam::aws:policy/AmazonVPCFullAccess
```

#### Security Team Permissions

```bash
# Attach Security Audit to Security Team
aws iam attach-group-policy --group-name Security-Team --policy-arn arn:aws:iam::aws:policy/SecurityAudit
```

```bash
# Attach AWS Support access to Security Team
aws iam attach-group-policy --group-name Security-Team --policy-arn arn:aws:iam::aws:policy/AWSSupportAccess
```

#### Marketing Team Permissions

```bash
# Attach CloudWatch read-only to Marketing Team
aws iam attach-group-policy --group-name Marketing-Team --policy-arn arn:aws:iam::aws:policy/CloudWatchReadOnlyAccess
```

#### Support Team Permissions

```bash
# Attach read-only access to Support Team
aws iam attach-group-policy --group-name Support-Team --policy-arn arn:aws:iam::aws:policy/ReadOnlyAccess
```

#### Administrators Permissions

```bash
# Attach administrator access to Administrators
aws iam attach-group-policy --group-name Administrators --policy-arn arn:aws:iam::aws:policy/AdministratorAccess
```

#### Verify Policy Attachments

```bash
# List Engineering Team policies
aws iam list-attached-group-policies --group-name Engineering-Team --output table
```

```bash
# List Backend Developers policies
aws iam list-attached-group-policies --group-name Backend-Developers --output table
```

```bash
# List DevOps Engineers policies
aws iam list-attached-group-policies --group-name DevOps-Engineers --output table
```

```bash
# List Security Team policies
aws iam list-attached-group-policies --group-name Security-Team --output table
```

### 👤 Lab 3B: Create Custom Policies

#### Get Account ID for Policy ARNs

```bash
# Get your AWS Account ID
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "Your Account ID: $ACCOUNT_ID"
```

#### Scenario 1: CloudBox Data Bucket Access

```bash
# Create policy document for CloudBox data access
cat > cloudbox-data-policy.json << 'EOF'
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "ListCloudBoxBuckets",
            "Effect": "Allow", 
            "Action": [
                "s3:ListBucket",
                "s3:GetBucketLocation",
                "s3:GetBucketVersioning"
            ],
            "Resource": [
                "arn:aws:s3:::cloudbox-*"
            ]
        },
        {
            "Sid": "ReadWriteCloudBoxData",
            "Effect": "Allow",
            "Action": [
                "s3:GetObject",
                "s3:PutObject", 
                "s3:DeleteObject",
                "s3:GetObjectVersion"
            ],
            "Resource": [
                "arn:aws:s3:::cloudbox-*/*"
            ]
        },
        {
            "Sid": "DenyDeleteBucket",
            "Effect": "Deny",
            "Action": [
                "s3:DeleteBucket"
            ],
            "Resource": "*"
        }
    ]
}
EOF
```

```bash
# Create the CloudBox data access policy
aws iam create-policy --policy-name CloudBoxDataAccess --policy-document file://cloudbox-data-policy.json --description "Allows CloudBox developers to manage application data buckets"
```

```bash
# Get your account ID for the next command
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
```

```bash
# Attach CloudBox data policy to Engineering Team
aws iam attach-group-policy --group-name Engineering-Team --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBoxDataAccess
```

#### Scenario 2: Development Environment Policy

```bash
# Create development environment policy
cat > dev-environment-policy.json << 'EOF'
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "AllowDevResources",
            "Effect": "Allow",
            "Action": "*",
            "Resource": "*",
            "Condition": {
                "StringEquals": {
                    "aws:RequestedRegion": ["us-east-1", "us-west-2"]
                }
            }
        },
        {
            "Sid": "DenyProductionResources", 
            "Effect": "Deny",
            "Action": "*",
            "Resource": "*",
            "Condition": {
                "StringLike": {
                    "aws:ResourceTag/Environment": ["prod", "production"]
                }
            }
        }
    ]
}
EOF
```

```bash
# Create development environment policy
aws iam create-policy --policy-name DevelopmentEnvironmentAccess --policy-document file://dev-environment-policy.json --description "Restricts access to development resources only"
```

#### Scenario 3: Business Hours Policy

```bash
# Create business hours access policy
cat > business-hours-policy.json << 'EOF'
{
    "Version": "2012-10-17", 
    "Statement": [
        {
            "Sid": "AllowBusinessHours",
            "Effect": "Allow",
            "Action": [
                "ec2:StartInstances",
                "ec2:StopInstances", 
                "ec2:RebootInstances"
            ],
            "Resource": "*",
            "Condition": {
                "DateGreaterThan": {
                    "aws:CurrentTime": "08:00Z"
                },
                "DateLessThan": {
                    "aws:CurrentTime": "18:00Z" 
                },
                "ForAllValues:StringEquals": {
                    "aws:RequestedRegion": ["us-east-1"]
                }
            }
        },
        {
            "Sid": "AlwaysAllowViewing",
            "Effect": "Allow",
            "Action": [
                "ec2:Describe*",
                "ec2:List*"
            ],
            "Resource": "*"
        }
    ]
}
EOF
```

```bash
# Create business hours policy
aws iam create-policy --policy-name BusinessHoursEC2Access --policy-document file://business-hours-policy.json --description "Allows EC2 operations only during business hours"
```

```bash
# Attach business hours policy to Carol (Junior Developer)
aws iam attach-user-policy --user-name carol-singh-dev --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/BusinessHoursEC2Access
```

### 🔍 Policy Testing & Validation

```bash
# Test Alice's S3 permissions
aws iam simulate-principal-policy --policy-source-arn arn:aws:iam::${ACCOUNT_ID}:user/alice-chen-dev --action-names s3:ListBucket s3:GetObject s3:PutObject --resource-arns arn:aws:s3:::cloudbox-data arn:aws:s3:::cloudbox-data/file.txt --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision}' --output table
```

```bash
# Test Alice's EC2 permissions
aws iam simulate-principal-policy --policy-source-arn arn:aws:iam::${ACCOUNT_ID}:user/alice-chen-dev --action-names ec2:DescribeInstances --resource-arns arn:aws:ec2:us-east-1:${ACCOUNT_ID}:instance/i-1234567890abcdef0 --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision}' --output table
```

```bash
# Get CloudBox data policy details
aws iam get-policy-version --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBoxDataAccess --version-id v1 --query 'PolicyVersion.Document'
```

```bash
# List all custom policies
aws iam list-policies --scope Local --query 'Policies[].{PolicyName:PolicyName,CreateDate:CreateDate}' --output table
```

```bash
# List policies attached to Engineering Team
aws iam list-attached-group-policies --group-name Engineering-Team --output table
```

---

## 🎭 Lab 4: IAM Roles - Service-to-Service Access

### 🤖 Understanding Roles: The Digital Worker Badges

**Think of roles like temporary visitor badges:**
- 🏢 **Company reception**: "Here's your badge for today"
- ⏰ **Expires automatically**: No need to collect it back
- 🎯 **Specific purpose**: Lab access, meeting room access, etc.

### 🏗️ Real-World Role Scenarios

#### Scenario A: CloudBox App Components

```
🏗️ CloudBox Architecture
├── 🖥️ Web App (EC2) → needs to upload files to S3
├── ⚡ Processing Service (Lambda) → needs to process uploaded files  
├── 📊 Analytics Service (EC2) → needs to read CloudWatch logs
└── 🔄 Backup Job (EC2) → needs to backup data to Glacier
```

### 🎯 Lab 4A: Create EC2 Service Role

#### Create Trust Policy for EC2

```bash
# Create trust policy for EC2 service
cat > ec2-trust-policy.json << 'EOF'
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow", 
            "Principal": {
                "Service": "ec2.amazonaws.com"
            },
            "Action": "sts:AssumeRole"
        }
    ]
}
EOF
```

```bash
# Create the EC2 role
aws iam create-role --role-name CloudBox-WebApp-Role --assume-role-policy-document file://ec2-trust-policy.json --description "Allows CloudBox web application to access S3 and CloudWatch"
```

```bash
# Attach S3 full access to the role
aws iam attach-role-policy --role-name CloudBox-WebApp-Role --policy-arn arn:aws:iam::aws:policy/AmazonS3FullAccess
```

```bash
# Attach CloudWatch agent policy to the role
aws iam attach-role-policy --role-name CloudBox-WebApp-Role --policy-arn arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy
```

```bash
# Create instance profile (required for EC2)
aws iam create-instance-profile --instance-profile-name CloudBox-WebApp-Profile
```

```bash
# Add role to instance profile
aws iam add-role-to-instance-profile --instance-profile-name CloudBox-WebApp-Profile --role-name CloudBox-WebApp-Role
```

```bash
# Verify role creation
aws iam get-role --role-name CloudBox-WebApp-Role --query 'Role.{RoleName:RoleName,CreateDate:CreateDate,Description:Description}' --output table
```

### 🎯 Lab 4B: Create Lambda Service Role

#### Create Trust Policy for Lambda

```bash
# Create Lambda trust policy
cat > lambda-trust-policy.json << 'EOF'
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "Service": "lambda.amazonaws.com"
            },
            "Action": "sts:AssumeRole"
        }
    ]
}
EOF
```

```bash
# Create Lambda execution role
aws iam create-role --role-name CloudBox-ProcessingLambda-Role --assume-role-policy-document file://lambda-trust-policy.json --description "Allows Lambda to process CloudBox files"
```

```bash
# Attach Lambda basic execution role
aws iam attach-role-policy --role-name CloudBox-ProcessingLambda-Role --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole
```

```bash
# Attach S3 read-only access
aws iam attach-role-policy --role-name CloudBox-ProcessingLambda-Role --policy-arn arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess
```

#### Create Custom Lambda Policy

```bash
# Create custom policy for Lambda S3 processing
cat > lambda-s3-policy.json << 'EOF'
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "ProcessCloudBoxFiles",
            "Effect": "Allow",
            "Action": [
                "s3:GetObject",
                "s3:PutObject",
                "s3:DeleteObject"
            ],
            "Resource": [
                "arn:aws:s3:::cloudbox-processing/*",
                "arn:aws:s3:::cloudbox-processed/*"
            ]
        },
        {
            "Sid": "SendNotifications",
            "Effect": "Allow", 
            "Action": [
                "sns:Publish"
            ],
            "Resource": "arn:aws:sns:*:*:cloudbox-*"
        }
    ]
}
EOF
```

```bash
# Create the custom Lambda processing policy
aws iam create-policy --policy-name CloudBox-Lambda-S3-Processing --policy-document file://lambda-s3-policy.json --description "Custom S3 processing permissions for Lambda"
```

```bash
# Get account ID for policy ARN
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
```

```bash
# Attach custom policy to Lambda role
aws iam attach-role-policy --role-name CloudBox-ProcessingLambda-Role --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBox-Lambda-S3-Processing
```

### 🎯 Lab 4C: Cross-Account Role (Partner Access)

```bash
# Create cross-account trust policy (replace PARTNER-ACCOUNT-ID with actual)
cat > cross-account-trust-policy.json << 'EOF'
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "AWS": "arn:aws:iam::123456789012:root"
            },
            "Action": "sts:AssumeRole",
            "Condition": {
                "StringEquals": {
                    "sts:ExternalId": "CloudBox-Partner-2024"
                }
            }
        }
    ]
}
EOF
```

```bash
# Create cross-account role
aws iam create-role --role-name CloudBox-PartnerAccess-Role --assume-role-policy-document file://cross-account-trust-policy.json --description "Allows partner company limited access to CloudBox resources"
```

```bash
# Attach read-only access to partner role
aws iam attach-role-policy --role-name CloudBox-PartnerAccess-Role --policy-arn arn:aws:iam::aws:policy/ReadOnlyAccess
```

### 🎯 Lab 4D: User-Assumable Role (Switch Role)

```bash
# Get your account ID
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
```

```bash
# Create trust policy for developers to assume elevated privileges
cat > developer-assume-policy.json << EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "AWS": [
                    "arn:aws:iam::${ACCOUNT_ID}:user/alice-chen-dev",
                    "arn:aws:iam::${ACCOUNT_ID}:user/bob-martinez-devops"
                ]
            },
            "Action": "sts:AssumeRole",
            "Condition": {
                "StringEquals": {
                    "aws:PrincipalTag/Department": "Engineering"
                }
            }
        }
    ]
}
EOF
```

```bash
# Create production access role
aws iam create-role --role-name CloudBox-ProductionAccess-Role --assume-role-policy-document file://developer-assume-policy.json --description "Elevated access for senior developers to production resources"
```

```bash
# Create production access policy
cat > production-access-policy.json << 'EOF'
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "ProductionReadAccess",
            "Effect": "Allow",
            "Action": [
                "ec2:Describe*",
                "s3:List*",
                "s3:Get*",
                "cloudwatch:Get*",
                "cloudwatch:List*",
                "logs:Describe*",
                "logs:Get*"
            ],
            "Resource": "*",
            "Condition": {
                "StringEquals": {
                    "aws:ResourceTag/Environment": "production"
                }
            }
        },
        {
            "Sid": "EmergencyInstanceControl",
            "Effect": "Allow",
            "Action": [
                "ec2:StopInstances",
                "ec2:StartInstances"
            ],
            "Resource": "*",
            "Condition": {
                "StringEquals": {
                    "aws:ResourceTag/Environment": "production"
                }
            }
        }
    ]
}
EOF
```

```bash
# Create production access policy
aws iam create-policy --policy-name CloudBox-ProductionAccess --policy-document file://production-access-policy.json --description "Production environment access with emergency controls"
```

```bash
# Attach production policy to role
aws iam attach-role-policy --role-name CloudBox-ProductionAccess-Role --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBox-ProductionAccess
```

### 🔄 Testing Role Assumption

```bash
# Check current identity
aws sts get-caller-identity --output table
```

```bash
# Test assuming production role (will only work if current user is allowed)
aws sts assume-role --role-arn arn:aws:iam::${ACCOUNT_ID}:role/CloudBox-ProductionAccess-Role --role-session-name test-session --duration-seconds 3600
```

### 📊 Role Management & Monitoring

```bash
# List all CloudBox roles
aws iam list-roles --query 'Roles[?starts_with(RoleName, `CloudBox`)].{RoleName:RoleName,CreateDate:CreateDate,Description:Description}' --output table
```

```bash
# Get CloudBox-WebApp-Role details
aws iam get-role --role-name CloudBox-WebApp-Role
```

```bash
# List policies attached to CloudBox-WebApp-Role
aws iam list-attached-role-policies --role-name CloudBox-WebApp-Role --output table
```

```bash
# List policies attached to CloudBox-ProcessingLambda-Role
aws iam list-attached-role-policies --role-name CloudBox-ProcessingLambda-Role --output table
```

```bash
# List instance profiles
aws iam list-instance-profiles --query 'InstanceProfiles[?starts_with(InstanceProfileName, `CloudBox`)].InstanceProfileName' --output table
```

```bash
# Get role trust policy
aws iam get-role --role-name CloudBox-PartnerAccess-Role --query 'Role.AssumeRolePolicyDocument'
```

---

## 🚀 Lab 5: Advanced Scenarios & Best Practices

### 🛡️ Permission Boundaries Implementation

```bash
# Get account ID
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
```

```bash
# Create permission boundary policy for developers
cat > developer-boundary-policy.json << 'EOF'
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "AllowedServices",
            "Effect": "Allow",
            "Action": [
                "s3:*",
                "ec2:Describe*",
                "ec2:Start*",
                "ec2:Stop*",
                "ec2:Reboot*",
                "lambda:*",
                "logs:*",
                "cloudwatch:*"
            ],
            "Resource": "*"
        },
        {
            "Sid": "DenyDangerousActions",
            "Effect": "Deny",
            "Action": [
                "iam:*",
                "organizations:*",
                "account:*",
                "billing:*",
                "aws-portal:*"
            ],
            "Resource": "*"
        },
        {
            "Sid": "DenyProductionDeletion",
            "Effect": "Deny",
            "Action": [
                "*:Delete*",
                "*:Terminate*"
            ],
            "Resource": "*",
            "Condition": {
                "StringEquals": {
                    "aws:ResourceTag/Environment": "production"
                }
            }
        }
    ]
}
EOF
```

```bash
# Create permission boundary policy
aws iam create-policy --policy-name CloudBox-DeveloperBoundary --policy-document file://developer-boundary-policy.json --description "Permission boundary for CloudBox developers"
```

```bash
# Apply permission boundary to Carol (Junior Developer)
aws iam put-user-permissions-boundary --user-name carol-singh-dev --permissions-boundary arn:aws:iam::${ACCOUNT_ID}:policy/CloudBox-DeveloperBoundary
```

```bash
# Verify permission boundary is applied
aws iam get-user --user-name carol-singh-dev --query 'User.PermissionsBoundary' --output table
```

### 🔐 Password Policy Configuration

```bash
# Set strong password policy for the account
aws iam update-account-password-policy --minimum-password-length 14 --require-symbols --require-numbers --require-uppercase-characters --require-lowercase-characters --allow-users-to-change-password --max-password-age 90 --password-reuse-prevention 12 --hard-expiry
```

```bash
# Verify password policy
aws iam get-account-password-policy --output table
```

### 📊 Access Keys Management

```bash
# Create access key for Alice
aws iam create-access-key --user-name alice-chen-dev
```

```bash
# Create access key for Bob
aws iam create-access-key --user-name bob-martinez-devops
```

```bash
# List access keys for Alice
aws iam list-access-keys --user-name alice-chen-dev --query 'AccessKeyMetadata[].{AccessKeyId:AccessKeyId,Status:Status,CreateDate:CreateDate}' --output table
```

```bash
# List access keys for Bob
aws iam list-access-keys --user-name bob-martinez-devops --query 'AccessKeyMetadata[].{AccessKeyId:AccessKeyId,Status:Status,CreateDate:CreateDate}' --output table
```

```bash
# Check access key usage (example - replace with actual key ID)
# aws iam get-access-key-last-used --access-key-id AKIAIOSFODNN7EXAMPLE
```

### 🏷️ Resource Tagging Strategy

```bash
# Create tagging enforcement policy
cat > tagging-policy.json << 'EOF'
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "RequireEnvironmentTag",
            "Effect": "Deny",
            "Action": [
                "ec2:RunInstances",
                "s3:CreateBucket",
                "rds:CreateDBInstance"
            ],
            "Resource": "*",
            "Condition": {
                "Null": {
                    "aws:RequestTag/Environment": "true"
                }
            }
        },
        {
            "Sid": "RequireOwnerTag",
            "Effect": "Deny", 
            "Action": [
                "ec2:RunInstances",
                "s3:CreateBucket"
            ],
            "Resource": "*",
            "Condition": {
                "Null": {
                    "aws:RequestTag/Owner": "true"
                }
            }
        },
        {
            "Sid": "RequireProjectTag",
            "Effect": "Deny",
            "Action": [
                "ec2:RunInstances",
                "s3:CreateBucket",
                "rds:CreateDBInstance"
            ],
            "Resource": "*",
            "Condition": {
                "Null": {
                    "aws:RequestTag/Project": "true"
                }
            }
        }
    ]
}
EOF
```

```bash
# Create tagging enforcement policy
aws iam create-policy --policy-name CloudBox-TaggingEnforcement --policy-document file://tagging-policy.json --description "Enforces consistent resource tagging"
```

```bash
# Attach tagging policy to Engineering Team
aws iam attach-group-policy --group-name Engineering-Team --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBox-TaggingEnforcement
```

---

## 🔗 Lab 6: Identity Federation & STS

### 🎫 Understanding AWS STS (Security Token Service)

**STS = The Token Vending Machine**
- 🎟️ Issues temporary credentials (15 minutes to 12 hours)
- 🔄 No long-term access keys to manage
- 🛡️ Automatic expiration = enhanced security

### 🌐 Federation Scenarios

#### Scenario A: Web Identity Federation (Social Login)

```bash
# Get account ID
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
```

```bash
# Create policy for web identity users
cat > web-identity-policy.json << 'EOF'
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "AllowUserSpecificS3Access",
            "Effect": "Allow",
            "Action": [
                "s3:GetObject",
                "s3:PutObject",
                "s3:DeleteObject"
            ],
            "Resource": [
                "arn:aws:s3:::cloudbox-user-data/${www.amazon.com:user_id}/*",
                "arn:aws:s3:::cloudbox-user-data/${graph.facebook.com:id}/*", 
                "arn:aws:s3:::cloudbox-user-data/${accounts.google.com:sub}/*"
            ]
        },
        {
            "Sid": "AllowListOwnBucket",
            "Effect": "Allow",
            "Action": [
                "s3:ListBucket"
            ],
            "Resource": "arn:aws:s3:::cloudbox-user-data",
            "Condition": {
                "StringLike": {
                    "s3:prefix": [
                        "${www.amazon.com:user_id}/*",
                        "${graph.facebook.com:id}/*",
                        "${accounts.google.com:sub}/*"
                    ]
                }
            }
        }
    ]
}
EOF
```

```bash
# Create web identity trust policy
cat > web-identity-trust-policy.json << 'EOF'
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "Federated": [
                    "accounts.google.com",
                    "graph.facebook.com", 
                    "www.amazon.com"
                ]
            },
            "Action": "sts:AssumeRoleWithWebIdentity",
            "Condition": {
                "StringEquals": {
                    "accounts.google.com:aud": "YOUR-GOOGLE-CLIENT-ID"
                }
            }
        }
    ]
}
EOF
```

```bash
# Create web identity role
aws iam create-role --role-name CloudBox-WebIdentity-Role --assume-role-policy-document file://web-identity-trust-policy.json --description "Allows users authenticated via social providers to access CloudBox"
```

```bash
# Create web identity access policy
aws iam create-policy --policy-name CloudBox-WebIdentityAccess --policy-document file://web-identity-policy.json --description "Allows federated users to access their personal CloudBox data"
```

```bash
# Attach policy to web identity role
aws iam attach-role-policy --role-name CloudBox-WebIdentity-Role --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBox-WebIdentityAccess
```

#### Scenario B: SAML Federation (Corporate SSO)

```bash
# Create SAML trust policy
cat > saml-trust-policy.json << EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "Federated": "arn:aws:iam::${ACCOUNT_ID}:saml-provider/CloudBoxSAML"
            },
            "Action": "sts:AssumeRoleWithSAML",
            "Condition": {
                "StringEquals": {
                    "SAML:aud": "https://signin.aws.amazon.com/saml"
                }
            }
        }
    ]
}
EOF
```

```bash
# Create SAML federated role
aws iam create-role --role-name CloudBox-SAML-Developers --assume-role-policy-document file://saml-trust-policy.json --description "SAML federated access for CloudBox developers"
```

```bash
# Attach PowerUser access to SAML role
aws iam attach-role-policy --role-name CloudBox-SAML-Developers --policy-arn arn:aws:iam::aws:policy/PowerUserAccess
```

### 🎫 STS Operations & Testing

```bash
# Check current identity
aws sts get-caller-identity --output table
```

```bash
# Get session token (basic)
aws sts get-session-token --duration-seconds 3600
```

```bash
# Test role assumption (replace with actual role ARN)
aws sts assume-role --role-arn arn:aws:iam::${ACCOUNT_ID}:role/CloudBox-ProductionAccess-Role --role-session-name sts-test-session --duration-seconds 3600
```

```bash
# Create federation policy for testing
cat > federation-policy.json << 'EOF'
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "s3:ListBucket",
                "s3:GetObject"
            ],
            "Resource": [
                "arn:aws:s3:::cloudbox-public",
                "arn:aws:s3:::cloudbox-public/*"
            ]
        }
    ]
}
EOF
```

```bash
# Get federation token
aws sts get-federation-token --name temporary-cloudbox-user --duration-seconds 1800 --policy file://federation-policy.json
```

---

## 📊 Monitoring & Auditing

### 🔍 Credential Report & Analysis

```bash
# Generate credential report
aws iam generate-credential-report
```

```bash
# Wait a moment then get credential report
aws iam get-credential-report --output text --query Content | base64 -d > credential-report.csv
```

```bash
# View first few lines of credential report
head -5 credential-report.csv
```

```bash
# Count users with console access
awk -F',' 'NR>1 && $4=="true" {count++} END {print "Users with console access:", count+0}' credential-report.csv
```

```bash
# Count users with access keys
awk -F',' 'NR>1 && ($9=="true" || $14=="true") {count++} END {print "Users with access keys:", count+0}' credential-report.csv
```

### 🔍 Access Analyzer

```bash
# Create Access Analyzer
aws accessanalyzer create-analyzer --analyzer-name CloudBox-AccessAnalyzer --type ACCOUNT --tags Key=Purpose,Value=SecurityAudit Key=Team,Value=Security
```

```bash
# Check analyzer status
aws accessanalyzer get-analyzer --analyzer-name CloudBox-AccessAnalyzer --query 'analyzer.status'
```

```bash
# List findings (after analyzer is active)
aws accessanalyzer list-findings --analyzer-arn arn:aws:access-analyzer:us-east-1:${ACCOUNT_ID}:analyzer/CloudBox-AccessAnalyzer --query 'findings[].{Resource:resource,FindingType:findingType,Status:status}' --output table
```

### 📋 Policy Simulation & Testing

```bash
# Get account ID for testing
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
```

```bash
# Test Alice's S3 permissions
aws iam simulate-principal-policy --policy-source-arn arn:aws:iam::${ACCOUNT_ID}:user/alice-chen-dev --action-names s3:ListBucket s3:GetObject s3:PutObject --resource-arns arn:aws:s3:::cloudbox-data arn:aws:s3:::cloudbox-data/file.txt --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision}' --output table
```

```bash
# Test Carol's permissions with boundary
aws iam simulate-principal-policy --policy-source-arn arn:aws:iam::${ACCOUNT_ID}:user/carol-singh-dev --action-names iam:CreateUser ec2:DescribeInstances s3:ListBucket --resource-arns arn:aws:iam::${ACCOUNT_ID}:user/test-user arn:aws:ec2:us-east-1:${ACCOUNT_ID}:instance/* arn:aws:s3:::cloudbox-data --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision}' --output table
```

```bash
# Test role assumption capability
aws iam simulate-principal-policy --policy-source-arn arn:aws:iam::${ACCOUNT_ID}:user/alice-chen-dev --action-names sts:AssumeRole --resource-arns arn:aws:iam::${ACCOUNT_ID}:role/CloudBox-ProductionAccess-Role --query 'EvaluationResults[].{Action:EvalActionName,Decision:EvalDecision}' --output table
```

### 📊 Summary Reports

```bash
# List all CloudBox users
aws iam list-users --query 'Users[?contains(UserName, `alice`) || contains(UserName, `bob`) || contains(UserName, `carol`) || contains(UserName, `david`) || contains(UserName, `eve`) || contains(UserName, `frank`)].{UserName:UserName,Path:Path,CreateDate:CreateDate}' --output table
```

```bash
# List all CloudBox groups
aws iam list-groups --query 'Groups[?contains(GroupName, `Team`) || contains(GroupName, `Developers`) || contains(GroupName, `Engineers`) || contains(GroupName, `Administrators`)].{GroupName:GroupName,CreateDate:CreateDate}' --output table
```

```bash
# List all CloudBox roles
aws iam list-roles --query 'Roles[?starts_with(RoleName, `CloudBox`)].{RoleName:RoleName,CreateDate:CreateDate,Description:Description}' --output table
```

```bash
# List all custom policies
aws iam list-policies --scope Local --query 'Policies[?starts_with(PolicyName, `CloudBox`)].{PolicyName:PolicyName,CreateDate:CreateDate,Description:Description}' --output table
```

---

## 🧹 Cleanup & Assessment

### 🗑️ Systematic Cleanup Commands

#### Remove Users from Groups

```bash
# Remove Alice from all groups
aws iam remove-user-from-group --group-name Engineering-Team --user-name alice-chen-dev
aws iam remove-user-from-group --group-name Backend-Developers --user-name alice-chen-dev
```

```bash
# Remove Bob from all groups
aws iam remove-user-from-group --group-name Engineering-Team --user-name bob-martinez-devops
aws iam remove-user-from-group --group-name DevOps-Engineers --user-name bob-martinez-devops
```

```bash
# Remove Carol from all groups
aws iam remove-user-from-group --group-name Engineering-Team --user-name carol-singh-dev
aws iam remove-user-from-group --group-name Frontend-Developers --user-name carol-singh-dev
```

```bash
# Remove David from Security Team
aws iam remove-user-from-group --group-name Security-Team --user-name david-kim-security
```

```bash
# Remove Eve from Marketing Team
aws iam remove-user-from-group --group-name Marketing-Team --user-name eve-thompson-marketing
```

```bash
# Remove Frank from Support Team
aws iam remove-user-from-group --group-name Support-Team --user-name frank-wilson-support
```

#### Detach Policies from Groups

```bash
# Get account ID
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
```

```bash
# Detach AWS managed policies from Engineering Team
aws iam detach-group-policy --group-name Engineering-Team --policy-arn arn:aws:iam::aws:policy/PowerUserAccess
aws iam detach-group-policy --group-name Engineering-Team --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBoxDataAccess
aws iam detach-group-policy --group-name Engineering-Team --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBox-TaggingEnforcement
```

```bash
# Detach policies from other groups
aws iam detach-group-policy --group-name Backend-Developers --policy-arn arn:aws:iam::aws:policy/AmazonRDSReadOnlyAccess
aws iam detach-group-policy --group-name DevOps-Engineers --policy-arn arn:aws:iam::aws:policy/AmazonEC2FullAccess
aws iam detach-group-policy --group-name DevOps-Engineers --policy-arn arn:aws:iam::aws:policy/AmazonVPCFullAccess
aws iam detach-group-policy --group-name Security-Team --policy-arn arn:aws:iam::aws:policy/SecurityAudit
aws iam detach-group-policy --group-name Security-Team --policy-arn arn:aws:iam::aws:policy/AWSSupportAccess
aws iam detach-group-policy --group-name Marketing-Team --policy-arn arn:aws:iam::aws:policy/CloudWatchReadOnlyAccess
aws iam detach-group-policy --group-name Support-Team --policy-arn arn:aws:iam::aws:policy/ReadOnlyAccess
aws iam detach-group-policy --group-name Administrators --policy-arn arn:aws:iam::aws:policy/AdministratorAccess
```

#### Delete Groups

```bash
# Delete department groups
aws iam delete-group --group-name Engineering-Team
aws iam delete-group --group-name Security-Team
aws iam delete-group --group-name Marketing-Team
aws iam delete-group --group-name Support-Team
```

```bash
# Delete specialized groups
aws iam delete-group --group-name Backend-Developers
aws iam delete-group --group-name Frontend-Developers
aws iam delete-group --group-name DevOps-Engineers
```

#### Remove User Policies and Boundaries

```bash
# Remove permission boundary from Carol
aws iam delete-user-permissions-boundary --user-name carol-singh-dev
```

```bash
# Detach user policies from Carol
aws iam detach-user-policy --user-name carol-singh-dev --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/BusinessHoursEC2Access
```

#### Delete Access Keys

```bash
# List and delete Alice's access keys
aws iam list-access-keys --user-name alice-chen-dev --query 'AccessKeyMetadata[].AccessKeyId' --output text
# aws iam delete-access-key --user-name alice-chen-dev --access-key-id <ACCESS-KEY-ID>
```

```bash
# List and delete Bob's access keys
aws iam list-access-keys --user-name bob-martinez-devops --query 'AccessKeyMetadata[].AccessKeyId' --output text
# aws iam delete-access-key --user-name bob-martinez-devops --access-key-id <ACCESS-KEY-ID>
```

#### Delete Login Profiles

```bash
# Delete login profiles for all users
aws iam delete-login-profile --user-name alice-chen-dev
aws iam delete-login-profile --user-name bob-martinez-devops
aws iam delete-login-profile --user-name carol-singh-dev
aws iam delete-login-profile --user-name david-kim-security
aws iam delete-login-profile --user-name eve-thompson-marketing
aws iam delete-login-profile --user-name frank-wilson-support
```

#### Delete Users

```bash
# Delete all CloudBox users
aws iam delete-user --user-name alice-chen-dev
aws iam delete-user --user-name bob-martinez-devops
aws iam delete-user --user-name carol-singh-dev
aws iam delete-user --user-name david-kim-security
aws iam delete-user --user-name eve-thompson-marketing
aws iam delete-user --user-name frank-wilson-support
```

#### Clean Up Roles

```bash
# Remove roles from instance profiles
aws iam remove-role-from-instance-profile --instance-profile-name CloudBox-WebApp-Profile --role-name CloudBox-WebApp-Role
aws iam delete-instance-profile --instance-profile-name CloudBox-WebApp-Profile
```

```bash
# Detach policies from roles
aws iam detach-role-policy --role-name CloudBox-WebApp-Role --policy-arn arn:aws:iam::aws:policy/AmazonS3FullAccess
aws iam detach-role-policy --role-name CloudBox-WebApp-Role --policy-arn arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy
aws iam detach-role-policy --role-name CloudBox-ProcessingLambda-Role --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole
aws iam detach-role-policy --role-name CloudBox-ProcessingLambda-Role --policy-arn arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess
aws iam detach-role-policy --role-name CloudBox-ProcessingLambda-Role --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBox-Lambda-S3-Processing
aws iam detach-role-policy --role-name CloudBox-PartnerAccess-Role --policy-arn arn:aws:iam::aws:policy/ReadOnlyAccess
aws iam detach-role-policy --role-name CloudBox-ProductionAccess-Role --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBox-ProductionAccess
aws iam detach-role-policy --role-name CloudBox-WebIdentity-Role --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBox-WebIdentityAccess
aws iam detach-role-policy --role-name CloudBox-SAML-Developers --policy-arn arn:aws:iam::aws:policy/PowerUserAccess
```

```bash
# Delete roles
aws iam delete-role --role-name CloudBox-WebApp-Role
aws iam delete-role --role-name CloudBox-ProcessingLambda-Role
aws iam delete-role --role-name CloudBox-PartnerAccess-Role
aws iam delete-role --role-name CloudBox-ProductionAccess-Role
aws iam delete-role --role-name CloudBox-WebIdentity-Role
aws iam delete-role --role-name CloudBox-SAML-Developers
```

#### Delete Custom Policies

```bash
# Delete all custom CloudBox policies
aws iam delete-policy --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBoxDataAccess
aws iam delete-policy --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/DevelopmentEnvironmentAccess
aws iam delete-policy --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/BusinessHoursEC2Access
aws iam delete-policy --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBox-Lambda-S3-Processing
aws iam delete-policy --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBox-ProductionAccess
aws iam delete-policy --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBox-DeveloperBoundary
aws iam delete-policy --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBox-TaggingEnforcement
aws iam delete-policy --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/CloudBox-WebIdentityAccess
```

#### Delete Access Analyzer

```bash
# Delete Access Analyzer
aws accessanalyzer delete-analyzer --analyzer-name CloudBox-AccessAnalyzer
```

#### Clean Up Files

```bash
# Remove temporary policy files
rm -f cloudbox-data-policy.json
rm -f dev-environment-policy.json
rm -f business-hours-policy.json
rm -f ec2-trust-policy.json
rm -f lambda-trust-policy.json
rm -f lambda-s3-policy.json
rm -f cross-account-trust-policy.json
rm -f developer-assume-policy.json
rm -f production-access-policy.json
rm -f developer-boundary-policy.json
rm -f tagging-policy.json
rm -f web-identity-policy.json
rm -f web-identity-trust-policy.json
rm -f saml-trust-policy.json
rm -f federation-policy.json
rm -f credential-report.csv
```

### ✅ Lab Assessment Checklist

#### Verify Cleanup

```bash
# Verify users are deleted
aws iam list-users --query 'Users[?contains(UserName, `alice`) || contains(UserName, `bob`) || contains(UserName, `carol`) || contains(UserName, `david`) || contains(UserName, `eve`) || contains(UserName, `frank`)].UserName'
```

```bash
# Verify groups are deleted
aws iam list-groups --query 'Groups[?contains(GroupName, `Team`) || contains(GroupName, `Developers`) || contains(GroupName, `Engineers`)].GroupName'
```

```bash
# Verify roles are deleted
aws iam list-roles --query 'Roles[?starts_with(RoleName, `CloudBox`)].RoleName'
```

```bash
# Verify custom policies are deleted
aws iam list-policies --scope Local --query 'Policies[?starts_with(PolicyName, `CloudBox`)].PolicyName'
```

---

## 🎓 Lab Assessment & Skills Validation

### 📊 Learning Objectives Assessment

#### ✅ 1. IAM Users - Building Your Team

**Completed Skills:**
- Created 6 realistic user accounts with proper naming conventions
- Configured both console access and programmatic access
- Applied comprehensive user tags for organization
- Understood user paths and hierarchical organization
- Managed user lifecycle (creation, modification, deletion)

**Key Commands Mastered:**
```bash
aws iam create-user
aws iam create-login-profile  
aws iam tag-user
aws iam list-users
aws iam get-user
aws iam update-user
aws iam delete-user
```

#### ✅ 2. IAM Groups - Organizing by Departments  

**Completed Skills:**
- Created department-based groups (Engineering, Security, Marketing, Support)
- Created role-based sub-groups (Backend, Frontend, DevOps)
- Demonstrated cumulative group permissions
- Managed group memberships effectively
- Understood group hierarchy and inheritance

**Key Commands Mastered:**
```bash
aws iam create-group
aws iam add-user-to-group
aws iam remove-user-from-group
aws iam get-group
aws iam get-groups-for-user
aws iam list-groups
aws iam delete-group
```

#### ✅ 3. IAM Policies - Defining Permissions

**Completed Skills:**
- Attached AWS managed policies appropriately
- Created custom policies with conditions and resource restrictions
- Implemented time-based and environment-based access controls
- Used policy simulation for testing and validation
- Applied permission boundaries for enhanced security
- Understood JSON policy structure and syntax

**Key Commands Mastered:**
```bash
aws iam create-policy
aws iam attach-group-policy
aws iam attach-user-policy
aws iam attach-role-policy
aws iam detach-group-policy
aws iam list-attached-group-policies
aws iam simulate-principal-policy
aws iam put-user-permissions-boundary
aws iam get-policy-version
```

#### ✅ 4. IAM Roles - Service-to-Service Access

**Completed Skills:**
- Created EC2 service roles with instance profiles
- Set up Lambda execution roles with custom policies
- Configured cross-account access roles with external IDs
- Created user-assumable roles for privilege escalation
- Understood trust policies and role assumption mechanics
- Implemented temporary credential workflows

**Key Commands Mastered:**
```bash
aws iam create-role
aws iam create-instance-profile
aws iam add-role-to-instance-profile
aws iam attach-role-policy
aws iam list-attached-role-policies
aws sts assume-role
aws sts get-caller-identity
aws iam get-role
```

#### ✅ 5. Advanced Scenarios & Best Practices

**Completed Skills:**
- Implemented permission boundaries for defense in depth
- Configured strong account password policies
- Managed access key lifecycle and rotation
- Applied resource tagging strategies and enforcement
- Used principle of least privilege throughout

**Key Commands Mastered:**
```bash
aws iam put-user-permissions-boundary
aws iam update-account-password-policy
aws iam get-account-password-policy
aws iam create-access-key
aws iam list-access-keys
aws iam delete-access-key
```

#### ✅ 6. Identity Federation & STS

**Completed Skills:**
- Understood temporary credentials and token lifecycle
- Created web identity federation roles for social login
- Set up SAML federation for corporate SSO
- Used STS operations for role assumption and token generation
- Explored federated access patterns

**Key Commands Mastered:**
```bash
aws sts get-session-token
aws sts assume-role
aws sts get-federation-token
aws sts assume-role-with-web-identity
aws sts assume-role-with-saml
```

#### ✅ 7. Monitoring & Auditing

**Completed Skills:**
- Generated and analyzed credential reports
- Used Access Analyzer for security insights
- Performed policy simulation and permission testing
- Understood CloudTrail integration concepts
- Applied security monitoring best practices

**Key Commands Mastered:**
```bash
aws iam generate-credential-report
aws iam get-credential-report
aws accessanalyzer create-analyzer
aws accessanalyzer list-findings
aws iam simulate-principal-policy
```

### 🏆 Real-World Skills Gained

#### 1. 🏢 Corporate IAM Architecture
- **Skill**: Designed realistic organizational hierarchy
- **Application**: Scale IAM for enterprise environments
- **Value**: Understand how large organizations structure access

#### 2. 🔐 Security Implementation  
- **Skill**: Applied least privilege and defense in depth
- **Application**: Secure production AWS environments
- **Value**: Prevent data breaches and unauthorized access

#### 3. 🤖 Service Integration
- **Skill**: Enabled secure service-to-service communication
- **Application**: Build secure cloud applications
- **Value**: Eliminate hardcoded credentials and improve security

#### 4. 👥 Team Management
- **Skill**: Organized users and permissions at scale
- **Application**: Manage growing engineering teams
- **Value**: Reduce administrative overhead and improve consistency

#### 5. 🔍 Compliance & Auditing
- **Skill**: Implemented monitoring and reporting
- **Application**: Meet regulatory requirements (SOX, HIPAA, PCI)
- **Value**: Demonstrate security posture to auditors

#### 6. 🚨 Incident Response
- **Skill**: Created break-glass access procedures
- **Application**: Handle production emergencies
- **Value**: Balance security with operational needs

#### 7. 📊 Policy Design
- **Skill**: Crafted complex policies with conditions
- **Application**: Implement fine-grained access controls
- **Value**: Meet specific business requirements securely

### 🚀 Next Steps for Production Implementation

#### Immediate Actions (Week 1)

```bash
# 1. Enable CloudTrail for audit logging
aws cloudtrail create-trail --name cloudbox-audit-trail --s3-bucket-name cloudbox-audit-logs

# 2. Set up CloudWatch alerts for IAM changes
aws logs create-log-group --log-group-name /aws/cloudtrail/iam-events

# 3. Enable AWS Config for compliance monitoring
aws configservice put-configuration-recorder --configuration-recorder name=cloudbox-config,roleARN=arn:aws:iam::ACCOUNT:role/config-role

# 4. Create emergency break-glass role
aws iam create-role --role-name EmergencyAccess --assume-role-policy-document file://emergency-trust-policy.json
```

#### Short-term Goals (Month 1)

1. **Implement IAM Identity Center** for centralized SSO
2. **Set up automated access reviews** using AWS Config Rules
3. **Create IAM policy templates** for common roles
4. **Establish access request workflows**
5. **Deploy IAM monitoring dashboards**

#### Long-term Strategy (Quarter 1)

1. **Integration with CI/CD pipelines** for automated role management
2. **Implementation of just-in-time access** for sensitive operations
3. **Cross-account federation** for multi-environment setups
4. **Regular security assessments** and penetration testing
5. **Staff training programs** on IAM best practices

### 📚 Additional Learning Resources

#### AWS Documentation
- [IAM Best Practices Guide](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- [IAM Policy Examples](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_examples.html)
- [AWS CLI IAM Reference](https://docs.aws.amazon.com/cli/latest/reference/iam/)
- [IAM JSON Policy Elements](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_elements.html)

#### Certification Paths
- **AWS Certified Security - Specialty**: Deep dive into AWS security services
- **AWS Certified Solutions Architect**: Architectural security patterns
- **AWS Certified DevOps Engineer**: Security in CI/CD and automation

#### Advanced Topics to Explore
- **AWS Organizations** for multi-account management
- **AWS Control Tower** for automated governance
- **AWS IAM Access Analyzer** for external access detection
- **AWS Secrets Manager** for credential rotation
- **AWS Systems Manager Session Manager** for secure server access

### 🎯 Competency Matrix

| **Skill Area** | **Beginner** | **Intermediate** | **Advanced** | **Your Level** |
|----------------|--------------|------------------|--------------|----------------|
| User Management | Create/delete users | Bulk operations, tagging | Automation, lifecycle | ✅ Intermediate |
| Group Organization | Basic groups | Nested permissions | Complex hierarchies | ✅ Intermediate |
| Policy Authoring | AWS managed policies | Custom policies | Complex conditions | ✅ Advanced |
| Role Design | Service roles | Cross-account roles | Federation roles | ✅ Advanced |
| Security Controls | Basic permissions | Permission boundaries | Zero-trust patterns | ✅ Intermediate |
| Monitoring | Basic reports | Access Analyzer | Custom dashboards | ✅ Intermediate |
| Automation | Manual CLI | Scripted workflows | Infrastructure as Code | ✅ Beginner |

### 🏅 Congratulations!

You have successfully completed the **CloudBox IAM Security Lab**! 

**You are now equipped to:**
- ✅ Design and implement enterprise-grade IAM architectures
- ✅ Secure AWS environments using best practices
- ✅ Manage users, groups, roles, and policies at scale
- ✅ Implement least privilege access controls
- ✅ Monitor and audit IAM configurations
- ✅ Handle both development and production scenarios
- ✅ Use both AWS Console and CLI effectively

**Certificate of Completion:**
```
🎓 AWS IAM Security Specialist
   CloudBox Corporation Training Program
   
   This certifies that you have successfully completed
   comprehensive hands-on training in AWS Identity and
   Access Management, demonstrating proficiency in:
   
   • Enterprise IAM Architecture Design
   • Security Policy Implementation  
   • Role-Based Access Control
   • Compliance and Auditing
   • Operational Best Practices
   
   Date: [Current Date]
   Duration: 4+ Hours Hands-on Lab
   Level: Intermediate to Advanced
```

---

**🎉 Well done! You're now ready to secure real-world AWS environments with confidence!**