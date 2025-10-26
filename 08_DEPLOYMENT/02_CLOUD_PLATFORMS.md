# Cloud Platform Deployment Guide - Campus Voice

## 🌐 Overview

This guide covers deploying Campus Voice to major cloud platforms including AWS, Google Cloud Platform (GCP), and Microsoft Azure. Each platform offers different services and deployment strategies.

## ☁️ AWS Deployment

### AWS Architecture

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   CloudFront    │────│   Application    │────│    Database     │
│   (CDN/Cache)   │    │   Load Balancer  │    │   (DocumentDB)  │
└─────────────────┘    └──────────────────┘    └─────────────────┘
                                │
                       ┌────────┴────────┐
                       │                 │
                   ┌───▼───┐         ┌───▼───┐
                   │ ECS   │         │ ECS   │
                   │Task 1 │         │Task 2 │
                   └───────┘         └───────┘
```

### ECS with Fargate Deployment

Create `aws/ecs-task-definition.json`:

```json
{
  "family": "campus-voice",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "1024",
  "memory": "2048",
  "executionRoleArn": "arn:aws:iam::YOUR_ACCOUNT:role/ecsTaskExecutionRole",
  "taskRoleArn": "arn:aws:iam::YOUR_ACCOUNT:role/ecsTaskRole",
  "containerDefinitions": [
    {
      "name": "campus-voice-backend",
      "image": "YOUR_ACCOUNT.dkr.ecr.us-west-2.amazonaws.com/campus-voice-backend:latest",
      "portMappings": [
        {
          "containerPort": 5000,
          "protocol": "tcp"
        }
      ],
      "environment": [
        {
          "name": "NODE_ENV",
          "value": "production"
        },
        {
          "name": "PORT",
          "value": "5000"
        }
      ],
      "secrets": [
        {
          "name": "MONGODB_URI",
          "valueFrom": "arn:aws:secretsmanager:us-west-2:YOUR_ACCOUNT:secret:campus-voice/mongodb-uri"
        },
        {
          "name": "JWT_SECRET",
          "valueFrom": "arn:aws:secretsmanager:us-west-2:YOUR_ACCOUNT:secret:campus-voice/jwt-secret"
        }
      ],
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/campus-voice",
          "awslogs-region": "us-west-2",
          "awslogs-stream-prefix": "ecs"
        }
      },
      "healthCheck": {
        "command": [
          "CMD-SHELL",
          "curl -f http://localhost:5000/api/health || exit 1"
        ],
        "interval": 30,
        "timeout": 5,
        "retries": 3,
        "startPeriod": 60
      }
    },
    {
      "name": "campus-voice-frontend",
      "image": "YOUR_ACCOUNT.dkr.ecr.us-west-2.amazonaws.com/campus-voice-frontend:latest",
      "portMappings": [
        {
          "containerPort": 80,
          "protocol": "tcp"
        }
      ],
      "environment": [
        {
          "name": "REACT_APP_API_URL",
          "value": "https://api.campusvoice.example.com/api"
        }
      ],
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/campus-voice",
          "awslogs-region": "us-west-2",
          "awslogs-stream-prefix": "ecs"
        }
      }
    }
  ]
}
```

### CloudFormation Template

Create `aws/cloudformation-template.yaml`:

```yaml
AWSTemplateFormatVersion: '2010-09-09'
Description: 'Campus Voice Infrastructure'

Parameters:
  VpcId:
    Type: AWS::EC2::VPC::Id
    Description: VPC for the deployment
  
  SubnetIds:
    Type: List<AWS::EC2::Subnet::Id>
    Description: Subnets for the deployment
  
  CertificateArn:
    Type: String
    Description: SSL Certificate ARN
  
  DomainName:
    Type: String
    Default: campusvoice.example.com
    Description: Domain name for the application

Resources:
  # ECR Repositories
  BackendRepository:
    Type: AWS::ECR::Repository
    Properties:
      RepositoryName: campus-voice-backend
      ImageScanningConfiguration:
        ScanOnPush: true
      LifecyclePolicy:
        LifecyclePolicyText: |
          {
            "rules": [
              {
                "rulePriority": 1,
                "selection": {
                  "tagStatus": "untagged",
                  "countType": "sinceImagePushed",
                  "countUnit": "days",
                  "countNumber": 7
                },
                "action": {
                  "type": "expire"
                }
              }
            ]
          }

  FrontendRepository:
    Type: AWS::ECR::Repository
    Properties:
      RepositoryName: campus-voice-frontend
      ImageScanningConfiguration:
        ScanOnPush: true

  # ECS Cluster
  ECSCluster:
    Type: AWS::ECS::Cluster
    Properties:
      ClusterName: campus-voice-cluster
      CapacityProviders:
        - FARGATE
        - FARGATE_SPOT
      DefaultCapacityProviderStrategy:
        - CapacityProvider: FARGATE
          Weight: 1
        - CapacityProvider: FARGATE_SPOT
          Weight: 4

  # Application Load Balancer
  ApplicationLoadBalancer:
    Type: AWS::ElasticLoadBalancingV2::LoadBalancer
    Properties:
      Name: campus-voice-alb
      Scheme: internet-facing
      Type: application
      Subnets: !Ref SubnetIds
      SecurityGroups:
        - !Ref ALBSecurityGroup

  ALBSecurityGroup:
    Type: AWS::EC2::SecurityGroup
    Properties:
      GroupDescription: Security group for ALB
      VpcId: !Ref VpcId
      SecurityGroupIngress:
        - IpProtocol: tcp
          FromPort: 80
          ToPort: 80
          CidrIp: 0.0.0.0/0
        - IpProtocol: tcp
          FromPort: 443
          ToPort: 443
          CidrIp: 0.0.0.0/0

  # Target Groups
  BackendTargetGroup:
    Type: AWS::ElasticLoadBalancingV2::TargetGroup
    Properties:
      Name: campus-voice-backend-tg
      Port: 5000
      Protocol: HTTP
      VpcId: !Ref VpcId
      TargetType: ip
      HealthCheckPath: /api/health
      HealthCheckIntervalSeconds: 30
      HealthCheckTimeoutSeconds: 5
      HealthyThresholdCount: 2
      UnhealthyThresholdCount: 3

  FrontendTargetGroup:
    Type: AWS::ElasticLoadBalancingV2::TargetGroup
    Properties:
      Name: campus-voice-frontend-tg
      Port: 80
      Protocol: HTTP
      VpcId: !Ref VpcId
      TargetType: ip
      HealthCheckPath: /health
      HealthCheckIntervalSeconds: 30

  # ALB Listeners
  HTTPSListener:
    Type: AWS::ElasticLoadBalancingV2::Listener
    Properties:
      DefaultActions:
        - Type: forward
          TargetGroupArn: !Ref FrontendTargetGroup
      LoadBalancerArn: !Ref ApplicationLoadBalancer
      Port: 443
      Protocol: HTTPS
      Certificates:
        - CertificateArn: !Ref CertificateArn

  HTTPListener:
    Type: AWS::ElasticLoadBalancingV2::Listener
    Properties:
      DefaultActions:
        - Type: redirect
          RedirectConfig:
            Protocol: HTTPS
            Port: 443
            StatusCode: HTTP_301
      LoadBalancerArn: !Ref ApplicationLoadBalancer
      Port: 80
      Protocol: HTTP

  # DocumentDB Cluster
  DocumentDBCluster:
    Type: AWS::DocDB::DBCluster
    Properties:
      DBClusterIdentifier: campus-voice-docdb
      MasterUsername: campusvoice
      MasterUserPassword: !Ref DBPassword
      BackupRetentionPeriod: 7
      PreferredBackupWindow: "03:00-04:00"
      PreferredMaintenanceWindow: "sun:04:00-sun:05:00"
      DBSubnetGroupName: !Ref DocumentDBSubnetGroup
      VpcSecurityGroupIds:
        - !Ref DocumentDBSecurityGroup

  DocumentDBInstance:
    Type: AWS::DocDB::DBInstance
    Properties:
      DBClusterIdentifier: !Ref DocumentDBCluster
      DBInstanceIdentifier: campus-voice-docdb-instance
      DBInstanceClass: db.t3.medium

  DocumentDBSubnetGroup:
    Type: AWS::DocDB::DBSubnetGroup
    Properties:
      DBSubnetGroupDescription: Subnet group for DocumentDB
      SubnetIds: !Ref SubnetIds

  DocumentDBSecurityGroup:
    Type: AWS::EC2::SecurityGroup
    Properties:
      GroupDescription: Security group for DocumentDB
      VpcId: !Ref VpcId
      SecurityGroupIngress:
        - IpProtocol: tcp
          FromPort: 27017
          ToPort: 27017
          SourceSecurityGroupId: !Ref ECSSecurityGroup

  # ECS Security Group
  ECSSecurityGroup:
    Type: AWS::EC2::SecurityGroup
    Properties:
      GroupDescription: Security group for ECS tasks
      VpcId: !Ref VpcId
      SecurityGroupIngress:
        - IpProtocol: tcp
          FromPort: 5000
          ToPort: 5000
          SourceSecurityGroupId: !Ref ALBSecurityGroup
        - IpProtocol: tcp
          FromPort: 80
          ToPort: 80
          SourceSecurityGroupId: !Ref ALBSecurityGroup

  # ElastiCache Redis
  RedisSubnetGroup:
    Type: AWS::ElastiCache::SubnetGroup
    Properties:
      Description: Subnet group for Redis
      SubnetIds: !Ref SubnetIds

  RedisCluster:
    Type: AWS::ElastiCache::ReplicationGroup
    Properties:
      ReplicationGroupId: campus-voice-redis
      Description: Redis cluster for Campus Voice
      NumCacheClusters: 2
      Engine: redis
      CacheNodeType: cache.t3.micro
      CacheSubnetGroupName: !Ref RedisSubnetGroup
      SecurityGroupIds:
        - !Ref RedisSecurityGroup
      AtRestEncryptionEnabled: true
      TransitEncryptionEnabled: true

  RedisSecurityGroup:
    Type: AWS::EC2::SecurityGroup
    Properties:
      GroupDescription: Security group for Redis
      VpcId: !Ref VpcId
      SecurityGroupIngress:
        - IpProtocol: tcp
          FromPort: 6379
          ToPort: 6379
          SourceSecurityGroupId: !Ref ECSSecurityGroup

  # CloudFront Distribution
  CloudFrontDistribution:
    Type: AWS::CloudFront::Distribution
    Properties:
      DistributionConfig:
        Origins:
          - Id: ALBOrigin
            DomainName: !GetAtt ApplicationLoadBalancer.DNSName
            CustomOriginConfig:
              HTTPPort: 80
              HTTPSPort: 443
              OriginProtocolPolicy: https-only
        Enabled: true
        DefaultRootObject: index.html
        DefaultCacheBehavior:
          TargetOriginId: ALBOrigin
          ViewerProtocolPolicy: redirect-to-https
          CachePolicyId: 4135ea2d-6df8-44a3-9df3-4b5a84be39ad # Managed-CachingDisabled
        CacheBehaviors:
          - PathPattern: "/api/*"
            TargetOriginId: ALBOrigin
            ViewerProtocolPolicy: https-only
            CachePolicyId: 4135ea2d-6df8-44a3-9df3-4b5a84be39ad # Managed-CachingDisabled
          - PathPattern: "/static/*"
            TargetOriginId: ALBOrigin
            ViewerProtocolPolicy: https-only
            CachePolicyId: 658327ea-f89d-4fab-a63d-7e88639e58f6 # Managed-CachingOptimized
        Aliases:
          - !Ref DomainName
        ViewerCertificate:
          AcmCertificateArn: !Ref CertificateArn
          SslSupportMethod: sni-only

Parameters:
  DBPassword:
    Type: String
    NoEcho: true
    Description: Password for DocumentDB

Outputs:
  LoadBalancerDNS:
    Description: DNS name of the load balancer
    Value: !GetAtt ApplicationLoadBalancer.DNSName
  
  CloudFrontDNS:
    Description: DNS name of CloudFront distribution
    Value: !GetAtt CloudFrontDistribution.DomainName
  
  DocumentDBEndpoint:
    Description: DocumentDB cluster endpoint
    Value: !GetAtt DocumentDBCluster.Endpoint
```

### AWS Deployment Script

Create `scripts/deploy-aws.sh`:

```bash
#!/bin/bash

set -e

echo "🚀 Deploying Campus Voice to AWS..."

# Configuration
AWS_REGION=${AWS_REGION:-us-west-2}
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
CLUSTER_NAME="campus-voice-cluster"
SERVICE_NAME="campus-voice-service"

# Build and push images to ECR
echo "📦 Building and pushing Docker images..."

# Login to ECR
aws ecr get-login-password --region $AWS_REGION | \
  docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com

# Build and push backend
cd backend
docker build -t campus-voice-backend .
docker tag campus-voice-backend:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/campus-voice-backend:latest
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/campus-voice-backend:latest

# Build and push frontend
cd ../frontend
docker build -t campus-voice-frontend .
docker tag campus-voice-frontend:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/campus-voice-frontend:latest
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/campus-voice-frontend:latest

cd ..

# Update ECS service
echo "🔄 Updating ECS service..."
aws ecs update-service \
  --cluster $CLUSTER_NAME \
  --service $SERVICE_NAME \
  --force-new-deployment \
  --region $AWS_REGION

echo "✅ Deployment completed successfully!"
```

## 🅱️ Google Cloud Platform (GCP) Deployment

### GKE Deployment

Create `gcp/kubernetes/namespace.yaml`:

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: campus-voice
  labels:
    name: campus-voice
```

Create `gcp/kubernetes/deployment.yaml`:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: campus-voice-backend
  namespace: campus-voice
spec:
  replicas: 3
  selector:
    matchLabels:
      app: campus-voice-backend
  template:
    metadata:
      labels:
        app: campus-voice-backend
    spec:
      containers:
      - name: backend
        image: gcr.io/PROJECT_ID/campus-voice-backend:latest
        ports:
        - containerPort: 5000
        env:
        - name: NODE_ENV
          value: "production"
        - name: PORT
          value: "5000"
        - name: MONGODB_URI
          valueFrom:
            secretKeyRef:
              name: campus-voice-secrets
              key: mongodb-uri
        - name: JWT_SECRET
          valueFrom:
            secretKeyRef:
              name: campus-voice-secrets
              key: jwt-secret
        resources:
          requests:
            memory: "512Mi"
            cpu: "250m"
          limits:
            memory: "1Gi"
            cpu: "500m"
        livenessProbe:
          httpGet:
            path: /api/health
            port: 5000
          initialDelaySeconds: 30
          periodSeconds: 30
        readinessProbe:
          httpGet:
            path: /api/health
            port: 5000
          initialDelaySeconds: 5
          periodSeconds: 10

---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: campus-voice-frontend
  namespace: campus-voice
spec:
  replicas: 2
  selector:
    matchLabels:
      app: campus-voice-frontend
  template:
    metadata:
      labels:
        app: campus-voice-frontend
    spec:
      containers:
      - name: frontend
        image: gcr.io/PROJECT_ID/campus-voice-frontend:latest
        ports:
        - containerPort: 80
        env:
        - name: REACT_APP_API_URL
          value: "https://api.campusvoice.example.com/api"
        resources:
          requests:
            memory: "256Mi"
            cpu: "100m"
          limits:
            memory: "512Mi"
            cpu: "200m"

---
apiVersion: v1
kind: Service
metadata:
  name: campus-voice-backend-service
  namespace: campus-voice
spec:
  selector:
    app: campus-voice-backend
  ports:
  - port: 80
    targetPort: 5000
  type: ClusterIP

---
apiVersion: v1
kind: Service
metadata:
  name: campus-voice-frontend-service
  namespace: campus-voice
spec:
  selector:
    app: campus-voice-frontend
  ports:
  - port: 80
    targetPort: 80
  type: ClusterIP
```

Create `gcp/kubernetes/ingress.yaml`:

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: campus-voice-ingress
  namespace: campus-voice
  annotations:
    kubernetes.io/ingress.class: "gce"
    kubernetes.io/ingress.global-static-ip-name: "campus-voice-ip"
    networking.gke.io/managed-certificates: "campus-voice-ssl-cert"
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  rules:
  - host: campusvoice.example.com
    http:
      paths:
      - path: /api/*
        pathType: Prefix
        backend:
          service:
            name: campus-voice-backend-service
            port:
              number: 80
      - path: /*
        pathType: Prefix
        backend:
          service:
            name: campus-voice-frontend-service
            port:
              number: 80

---
apiVersion: networking.gke.io/v1
kind: ManagedCertificate
metadata:
  name: campus-voice-ssl-cert
  namespace: campus-voice
spec:
  domains:
    - campusvoice.example.com
    - api.campusvoice.example.com
```

### Cloud Build Configuration

Create `gcp/cloudbuild.yaml`:

```yaml
steps:
  # Build backend image
  - name: 'gcr.io/cloud-builders/docker'
    args:
      - 'build'
      - '-t'
      - 'gcr.io/$PROJECT_ID/campus-voice-backend:$COMMIT_SHA'
      - '-t'
      - 'gcr.io/$PROJECT_ID/campus-voice-backend:latest'
      - './backend'

  # Build frontend image
  - name: 'gcr.io/cloud-builders/docker'
    args:
      - 'build'
      - '-t'
      - 'gcr.io/$PROJECT_ID/campus-voice-frontend:$COMMIT_SHA'
      - '-t'
      - 'gcr.io/$PROJECT_ID/campus-voice-frontend:latest'
      - './frontend'

  # Push images
  - name: 'gcr.io/cloud-builders/docker'
    args: ['push', 'gcr.io/$PROJECT_ID/campus-voice-backend:$COMMIT_SHA']
  
  - name: 'gcr.io/cloud-builders/docker'
    args: ['push', 'gcr.io/$PROJECT_ID/campus-voice-backend:latest']
  
  - name: 'gcr.io/cloud-builders/docker'
    args: ['push', 'gcr.io/$PROJECT_ID/campus-voice-frontend:$COMMIT_SHA']
  
  - name: 'gcr.io/cloud-builders/docker'
    args: ['push', 'gcr.io/$PROJECT_ID/campus-voice-frontend:latest']

  # Deploy to GKE
  - name: 'gcr.io/cloud-builders/gke-deploy'
    args:
      - run
      - --filename=gcp/kubernetes/
      - --cluster=campus-voice-cluster
      - --location=us-central1-a
      - --namespace=campus-voice

options:
  logging: CLOUD_LOGGING_ONLY

images:
  - 'gcr.io/$PROJECT_ID/campus-voice-backend:$COMMIT_SHA'
  - 'gcr.io/$PROJECT_ID/campus-voice-backend:latest'
  - 'gcr.io/$PROJECT_ID/campus-voice-frontend:$COMMIT_SHA'
  - 'gcr.io/$PROJECT_ID/campus-voice-frontend:latest'
```

## 🔷 Microsoft Azure Deployment

### Azure Container Instances

Create `azure/aci-template.json`:

```json
{
  "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#",
  "contentVersion": "1.0.0.0",
  "parameters": {
    "containerGroupName": {
      "type": "string",
      "defaultValue": "campus-voice-aci",
      "metadata": {
        "description": "Name for the container group"
      }
    },
    "mongoConnectionString": {
      "type": "securestring",
      "metadata": {
        "description": "MongoDB connection string"
      }
    },
    "jwtSecret": {
      "type": "securestring",
      "metadata": {
        "description": "JWT secret"
      }
    }
  },
  "variables": {
    "location": "[resourceGroup().location]",
    "backendImage": "[concat('campusvoice.azurecr.io/campus-voice-backend:latest')]",
    "frontendImage": "[concat('campusvoice.azurecr.io/campus-voice-frontend:latest')]"
  },
  "resources": [
    {
      "type": "Microsoft.ContainerInstance/containerGroups",
      "apiVersion": "2021-03-01",
      "name": "[parameters('containerGroupName')]",
      "location": "[variables('location')]",
      "properties": {
        "containers": [
          {
            "name": "backend",
            "properties": {
              "image": "[variables('backendImage')]",
              "ports": [
                {
                  "port": 5000,
                  "protocol": "TCP"
                }
              ],
              "environmentVariables": [
                {
                  "name": "NODE_ENV",
                  "value": "production"
                },
                {
                  "name": "PORT",
                  "value": "5000"
                },
                {
                  "name": "MONGODB_URI",
                  "secureValue": "[parameters('mongoConnectionString')]"
                },
                {
                  "name": "JWT_SECRET",
                  "secureValue": "[parameters('jwtSecret')]"
                }
              ],
              "resources": {
                "requests": {
                  "cpu": 1,
                  "memoryInGB": 2
                }
              }
            }
          },
          {
            "name": "frontend",
            "properties": {
              "image": "[variables('frontendImage')]",
              "ports": [
                {
                  "port": 80,
                  "protocol": "TCP"
                }
              ],
              "environmentVariables": [
                {
                  "name": "REACT_APP_API_URL",
                  "value": "https://api.campusvoice.example.com/api"
                }
              ],
              "resources": {
                "requests": {
                  "cpu": 0.5,
                  "memoryInGB": 1
                }
              }
            }
          }
        ],
        "osType": "Linux",
        "ipAddress": {
          "type": "Public",
          "ports": [
            {
              "protocol": "TCP",
              "port": 80
            },
            {
              "protocol": "TCP",
              "port": 5000
            }
          ],
          "dnsNameLabel": "[parameters('containerGroupName')]"
        },
        "imageRegistryCredentials": [
          {
            "server": "campusvoice.azurecr.io",
            "username": "campusvoice",
            "password": "[listCredentials(resourceId('Microsoft.ContainerRegistry/registries', 'campusvoice'), '2019-05-01').passwords[0].value]"
          }
        ]
      }
    }
  ],
  "outputs": {
    "containerIPv4Address": {
      "type": "string",
      "value": "[reference(resourceId('Microsoft.ContainerInstance/containerGroups/', parameters('containerGroupName'))).ipAddress.ip]"
    },
    "containerFQDN": {
      "type": "string",
      "value": "[reference(resourceId('Microsoft.ContainerInstance/containerGroups/', parameters('containerGroupName'))).ipAddress.fqdn]"
    }
  }
}
```

### Azure Kubernetes Service (AKS)

Create `azure/aks-deployment.yaml`:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: campus-voice-backend
spec:
  replicas: 3
  selector:
    matchLabels:
      app: campus-voice-backend
  template:
    metadata:
      labels:
        app: campus-voice-backend
    spec:
      containers:
      - name: backend
        image: campusvoice.azurecr.io/campus-voice-backend:latest
        ports:
        - containerPort: 5000
        env:
        - name: NODE_ENV
          value: "production"
        - name: MONGODB_URI
          valueFrom:
            secretKeyRef:
              name: campus-voice-secrets
              key: mongodb-uri
        resources:
          requests:
            memory: "512Mi"
            cpu: "250m"
          limits:
            memory: "1Gi"
            cpu: "500m"

---
apiVersion: v1
kind: Service
metadata:
  name: campus-voice-backend-service
spec:
  selector:
    app: campus-voice-backend
  ports:
  - port: 80
    targetPort: 5000
  type: LoadBalancer
```

### Azure DevOps Pipeline

Create `azure-pipelines.yml`:

```yaml
trigger:
- main

variables:
  dockerRegistryServiceConnection: 'campusvoice-acr'
  imageRepository: 'campus-voice'
  containerRegistry: 'campusvoice.azurecr.io'
  dockerfilePath: '$(Build.SourcesDirectory)/Dockerfile'
  tag: '$(Build.BuildId)'
  vmImageName: 'ubuntu-latest'

stages:
- stage: Build
  displayName: Build and push stage
  jobs:
  - job: Build
    displayName: Build
    pool:
      vmImage: $(vmImageName)
    steps:
    - task: Docker@2
      displayName: Build and push backend image
      inputs:
        command: buildAndPush
        repository: $(imageRepository)-backend
        dockerfile: backend/Dockerfile
        containerRegistry: $(dockerRegistryServiceConnection)
        tags: |
          $(tag)
          latest

    - task: Docker@2
      displayName: Build and push frontend image
      inputs:
        command: buildAndPush
        repository: $(imageRepository)-frontend
        dockerfile: frontend/Dockerfile
        containerRegistry: $(dockerRegistryServiceConnection)
        tags: |
          $(tag)
          latest

- stage: Deploy
  displayName: Deploy stage
  dependsOn: Build
  condition: succeeded()
  jobs:
  - deployment: Deploy
    displayName: Deploy
    pool:
      vmImage: $(vmImageName)
    environment: 'production'
    strategy:
      runOnce:
        deploy:
          steps:
          - task: KubernetesManifest@0
            displayName: Deploy to Kubernetes cluster
            inputs:
              action: deploy
              manifests: |
                azure/aks-deployment.yaml
              containers: |
                $(containerRegistry)/$(imageRepository)-backend:$(tag)
                $(containerRegistry)/$(imageRepository)-frontend:$(tag)
```

## 🌍 Multi-Cloud Deployment Strategy

### Terraform Configuration

Create `terraform/main.tf`:

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    google = {
      source  = "hashicorp/google"
      version = "~> 4.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "campus-voice"
}

# AWS Provider
provider "aws" {
  region = var.aws_region
}

# Google Provider
provider "google" {
  project = var.gcp_project
  region  = var.gcp_region
}

# Azure Provider
provider "azurerm" {
  features {}
}

# AWS Resources
module "aws_infrastructure" {
  source = "./modules/aws"
  
  environment  = var.environment
  project_name = var.project_name
  
  count = var.deploy_to_aws ? 1 : 0
}

# GCP Resources
module "gcp_infrastructure" {
  source = "./modules/gcp"
  
  environment  = var.environment
  project_name = var.project_name
  
  count = var.deploy_to_gcp ? 1 : 0
}

# Azure Resources
module "azure_infrastructure" {
  source = "./modules/azure"
  
  environment  = var.environment
  project_name = var.project_name
  
  count = var.deploy_to_azure ? 1 : 0
}

# Outputs
output "aws_load_balancer_dns" {
  value = var.deploy_to_aws ? module.aws_infrastructure[0].load_balancer_dns : null
}

output "gcp_ingress_ip" {
  value = var.deploy_to_gcp ? module.gcp_infrastructure[0].ingress_ip : null
}

output "azure_fqdn" {
  value = var.deploy_to_azure ? module.azure_infrastructure[0].fqdn : null
}
```

## 📊 Cost Optimization

### AWS Cost Optimization

```yaml
# CloudWatch Alarms for cost monitoring
Resources:
  BillingAlarm:
    Type: AWS::CloudWatch::Alarm
    Properties:
      AlarmName: BillingAlarm
      AlarmDescription: Billing alarm for Campus Voice
      MetricName: EstimatedCharges
      Namespace: AWS/Billing
      Statistic: Maximum
      Period: 86400
      EvaluationPeriods: 1
      Threshold: 100
      ComparisonOperator: GreaterThanThreshold
      Dimensions:
        - Name: Currency
          Value: USD
      AlarmActions:
        - !Ref SNSTopic

  # Spot instances for non-critical workloads
  SpotFleetRequest:
    Type: AWS::EC2::SpotFleet
    Properties:
      SpotFleetRequestConfigData:
        IamFleetRole: !GetAtt SpotFleetRole.Arn
        AllocationStrategy: lowestPrice
        TargetCapacity: 2
        LaunchSpecifications:
          - ImageId: ami-0c55b159cbfafe1d0
            InstanceType: t3.medium
            KeyName: !Ref KeyName
            SecurityGroups:
              - GroupId: !Ref InstanceSecurityGroup
```

### Resource Scheduling

Create `scripts/scale-down.sh`:

```bash
#!/bin/bash

# Scale down resources during off-peak hours
echo "📉 Scaling down resources for cost optimization..."

# AWS ECS
aws ecs update-service \
  --cluster campus-voice-cluster \
  --service campus-voice-service \
  --desired-count 1

# GCP GKE
kubectl scale deployment campus-voice-backend --replicas=1 -n campus-voice
kubectl scale deployment campus-voice-frontend --replicas=1 -n campus-voice

# Azure ACI (stop non-essential containers)
az container stop --resource-group campus-voice-rg --name campus-voice-aci

echo "✅ Resources scaled down successfully"
```

## 📝 Next Steps

1. **Choose deployment platform** - Based on requirements and budget
2. **Set up monitoring** - Platform-specific monitoring solutions
3. **Configure auto-scaling** - Based on traffic patterns
4. **Implement disaster recovery** - Cross-region backup strategies
5. **Security hardening** - Platform-specific security configurations

---

**Next**: Proceed to `08_DEPLOYMENT/03_MONITORING.md` for comprehensive monitoring and observability setup.