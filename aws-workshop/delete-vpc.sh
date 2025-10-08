#!/bin/bash

# VPC Complete Deletion Script
# Usage: ./delete-vpc.sh <vpc-id>

set -e

VPC_ID="$1"
REGION=$(aws configure get region)

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log() {
    echo -e "${GREEN}[$(date '+%H:%M:%S')]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[$(date '+%H:%M:%S')] WARNING:${NC} $1"
}

error() {
    echo -e "${RED}[$(date '+%H:%M:%S')] ERROR:${NC} $1"
}

if [ -z "$VPC_ID" ]; then
    error "Usage: $0 <vpc-id>"
    echo "Available VPCs:"
    aws ec2 describe-vpcs --query 'Vpcs[].{VpcId:VpcId,Name:Tags[?Key==`Name`]|[0].Value,CIDR:CidrBlock,IsDefault:IsDefault}' --output table
    exit 1
fi

# Verify VPC exists
if ! aws ec2 describe-vpcs --vpc-ids "$VPC_ID" >/dev/null 2>&1; then
    error "VPC $VPC_ID not found or not accessible"
    exit 1
fi

# Get VPC name for confirmation
VPC_NAME=$(aws ec2 describe-vpcs --vpc-ids "$VPC_ID" --query 'Vpcs[0].Tags[?Key==`Name`]|[0].Value' --output text 2>/dev/null || echo "Unnamed")
if [ "$VPC_NAME" = "None" ]; then
    VPC_NAME="Unnamed"
fi

echo -e "${YELLOW}About to delete VPC: $VPC_ID ($VPC_NAME)${NC}"
echo -e "${RED}WARNING: This action cannot be undone!${NC}"
read -p "Are you sure you want to continue? (yes/no): " confirmation

if [ "$confirmation" != "yes" ]; then
    echo "Deletion cancelled."
    exit 0
fi

log "Starting deletion of VPC: $VPC_ID ($VPC_NAME)"

# Phase 1: Terminate EC2 Instances
log "Phase 1: Terminating EC2 instances..."
INSTANCES=$(aws ec2 describe-instances \
    --filters "Name=vpc-id,Values=$VPC_ID" \
    --query 'Reservations[].Instances[?State.Name!=`terminated`].InstanceId' \
    --output text)

if [ -n "$INSTANCES" ]; then
    log "Found instances: $INSTANCES"
    aws ec2 terminate-instances --instance-ids $INSTANCES
    log "Waiting for instances to terminate..."
    aws ec2 wait instance-terminated --instance-ids $INSTANCES
    log "All instances terminated"
else
    log "No instances found"
fi

# Phase 2: Delete Load Balancers
log "Phase 2: Deleting Load Balancers..."

# Delete Application Load Balancers
ALB_ARNS=$(aws elbv2 describe-load-balancers \
    --query "LoadBalancers[?VpcId=='$VPC_ID'].LoadBalancerArn" \
    --output text 2>/dev/null)

if [ -n "$ALB_ARNS" ]; then
    for alb in $ALB_ARNS; do
        log "Deleting ALB: $alb"
        aws elbv2 delete-load-balancer --load-balancer-arn "$alb"
    done
fi

# Delete Classic Load Balancers
CLB_NAMES=$(aws elb describe-load-balancers \
    --query "LoadBalancerDescriptions[?VPCId=='$VPC_ID'].LoadBalancerName" \
    --output text 2>/dev/null)

if [ -n "$CLB_NAMES" ]; then
    for clb in $CLB_NAMES; do
        log "Deleting CLB: $clb"
        aws elb delete-load-balancer --load-balancer-name "$clb"
    done
fi

# Phase 3: Delete RDS Resources
log "Phase 3: Checking RDS resources..."
RDS_SUBNET_GROUPS=$(aws rds describe-db-subnet-groups \
    --query "DBSubnetGroups[?VpcId=='$VPC_ID'].DBSubnetGroupName" \
    --output text 2>/dev/null)

if [ -n "$RDS_SUBNET_GROUPS" ]; then
    warn "Found RDS subnet groups: $RDS_SUBNET_GROUPS"
    warn "Please delete RDS instances and subnet groups manually first"
fi

# Phase 4: Delete ElastiCache Resources
log "Phase 4: Checking ElastiCache resources..."
CACHE_SUBNET_GROUPS=$(aws elasticache describe-cache-subnet-groups \
    --query "CacheSubnetGroups[?VpcId=='$VPC_ID'].CacheSubnetGroupName" \
    --output text 2>/dev/null)

if [ -n "$CACHE_SUBNET_GROUPS" ]; then
    warn "Found ElastiCache subnet groups: $CACHE_SUBNET_GROUPS"
    warn "Please delete ElastiCache clusters and subnet groups manually first"
fi

# Phase 5: Delete NAT Gateways
log "Phase 5: Deleting NAT Gateways..."
NAT_GWS=$(aws ec2 describe-nat-gateways \
    --filter "Name=vpc-id,Values=$VPC_ID" "Name=state,Values=available" \
    --query 'NatGateways[].NatGatewayId' \
    --output text)

if [ -n "$NAT_GWS" ]; then
    for nat in $NAT_GWS; do
        log "Deleting NAT Gateway: $nat"
        aws ec2 delete-nat-gateway --nat-gateway-id "$nat"
    done
    log "Waiting for NAT Gateways to be deleted..."
    sleep 90
fi

# Phase 6: Delete VPC Endpoints
log "Phase 6: Deleting VPC Endpoints..."
ENDPOINTS=$(aws ec2 describe-vpc-endpoints \
    --filters "Name=vpc-id,Values=$VPC_ID" \
    --query 'VpcEndpoints[].VpcEndpointId' \
    --output text)

if [ -n "$ENDPOINTS" ]; then
    log "Deleting VPC endpoints: $ENDPOINTS"
    aws ec2 delete-vpc-endpoints --vpc-endpoint-ids $ENDPOINTS
    sleep 30
fi

# Phase 7: Delete VPC Peering Connections
log "Phase 7: Deleting VPC Peering Connections..."
PEERING_CONN=$(aws ec2 describe-vpc-peering-connections \
    --filters "Name=requester-vpc-info.vpc-id,Values=$VPC_ID" "Name=accepter-vpc-info.vpc-id,Values=$VPC_ID" \
    --query 'VpcPeeringConnections[].VpcPeeringConnectionId' \
    --output text)

if [ -n "$PEERING_CONN" ]; then
    for peer in $PEERING_CONN; do
        log "Deleting VPC peering connection: $peer"
        aws ec2 delete-vpc-peering-connection --vpc-peering-connection-id "$peer"
    done
fi

# Phase 8: Delete Elastic Network Interfaces
log "Phase 8: Deleting Elastic Network Interfaces..."
ENIS=$(aws ec2 describe-network-interfaces \
    --filters "Name=vpc-id,Values=$VPC_ID" \
    --query 'NetworkInterfaces[?Status==`available`].NetworkInterfaceId' \
    --output text)

if [ -n "$ENIS" ]; then
    for eni in $ENIS; do
        log "Deleting network interface: $eni"
        aws ec2 delete-network-interface --network-interface-id "$eni" 2>/dev/null || warn "Could not delete ENI: $eni"
    done
fi

# Phase 9: Clean Security Group Rules
log "Phase 9: Cleaning Security Group rules..."
SECURITY_GROUPS=$(aws ec2 describe-security-groups \
    --filters "Name=vpc-id,Values=$VPC_ID" \
    --query 'SecurityGroups[?GroupName!=`default`].GroupId' \
    --output text)

# Remove all ingress and egress rules from security groups
for sg in $SECURITY_GROUPS; do
    log "Cleaning rules from security group: $sg"
    
    # Get and remove ingress rules
    aws ec2 describe-security-groups --group-ids "$sg" \
        --query 'SecurityGroups[0].IpPermissions' \
        --output json > "/tmp/ingress-$sg.json" 2>/dev/null
    
    if [ -s "/tmp/ingress-$sg.json" ] && [ "$(cat "/tmp/ingress-$sg.json")" != "[]" ]; then
        aws ec2 revoke-security-group-ingress \
            --group-id "$sg" \
            --ip-permissions "file:///tmp/ingress-$sg.json" 2>/dev/null || true
    fi
    
    # Get and remove egress rules (except the default allow-all)
    aws ec2 describe-security-groups --group-ids "$sg" \
        --query 'SecurityGroups[0].IpPermissionsEgress[?!(IpProtocol==`-1` && IpRanges[0].CidrIp==`0.0.0.0/0`)]' \
        --output json > "/tmp/egress-$sg.json" 2>/dev/null
    
    if [ -s "/tmp/egress-$sg.json" ] && [ "$(cat "/tmp/egress-$sg.json")" != "[]" ]; then
        aws ec2 revoke-security-group-egress \
            --group-id "$sg" \
            --ip-permissions "file:///tmp/egress-$sg.json" 2>/dev/null || true
    fi
    
    rm -f "/tmp/ingress-$sg.json" "/tmp/egress-$sg.json"
done

# Phase 10: Disassociate Route Tables
log "Phase 10: Disassociating Route Tables..."
ROUTE_TABLES=$(aws ec2 describe-route-tables \
    --filters "Name=vpc-id,Values=$VPC_ID" \
    --query 'RouteTables[].RouteTableId' \
    --output text)

for rt in $ROUTE_TABLES; do
    # Get non-main associations
    ASSOCIATIONS=$(aws ec2 describe-route-tables \
        --route-table-ids "$rt" \
        --query 'RouteTables[0].Associations[?Main!=`true`].RouteTableAssociationId' \
        --output text)
    
    for assoc in $ASSOCIATIONS; do
        log "Disassociating route table association: $assoc"
        aws ec2 disassociate-route-table --association-id "$assoc" 2>/dev/null || true
    done
done

# Phase 11: Delete Security Groups
log "Phase 11: Deleting Security Groups..."
for sg in $SECURITY_GROUPS; do
    log "Deleting security group: $sg"
    aws ec2 delete-security-group --group-id "$sg" 2>/dev/null || warn "Could not delete security group: $sg"
done

# Phase 12: Delete Network ACLs
log "Phase 12: Deleting Network ACLs..."
NETWORK_ACLS=$(aws ec2 describe-network-acls \
    --filters "Name=vpc-id,Values=$VPC_ID" \
    --query 'NetworkAcls[?IsDefault==`false`].NetworkAclId' \
    --output text)

for nacl in $NETWORK_ACLS; do
    log "Deleting Network ACL: $nacl"
    aws ec2 delete-network-acl --network-acl-id "$nacl" 2>/dev/null || warn "Could not delete Network ACL: $nacl"
done

# Phase 13: Delete Route Tables
log "Phase 13: Deleting Route Tables..."
CUSTOM_ROUTE_TABLES=$(aws ec2 describe-route-tables \
    --filters "Name=vpc-id,Values=$VPC_ID" \
    --query 'RouteTables[?Associations[0].Main!=`true`].RouteTableId' \
    --output text)

for rt in $CUSTOM_ROUTE_TABLES; do
    log "Deleting route table: $rt"
    aws ec2 delete-route-table --route-table-id "$rt" 2>/dev/null || warn "Could not delete route table: $rt"
done

# Phase 14: Delete Subnets
log "Phase 14: Deleting Subnets..."
SUBNETS=$(aws ec2 describe-subnets \
    --filters "Name=vpc-id,Values=$VPC_ID" \
    --query 'Subnets[].SubnetId' \
    --output text)

for subnet in $SUBNETS; do
    log "Deleting subnet: $subnet"
    aws ec2 delete-subnet --subnet-id "$subnet" 2>/dev/null || warn "Could not delete subnet: $subnet"
done

# Phase 15: Delete Internet Gateway
log "Phase 15: Deleting Internet Gateway..."
IGW=$(aws ec2 describe-internet-gateways \
    --filters "Name=attachment.vpc-id,Values=$VPC_ID" \
    --query 'InternetGateways[0].InternetGatewayId' \
    --output text)

if [ "$IGW" != "None" ] && [ -n "$IGW" ]; then
    log "Detaching Internet Gateway: $IGW"
    aws ec2 detach-internet-gateway --internet-gateway-id "$IGW" --vpc-id "$VPC_ID" 2>/dev/null || true
    log "Deleting Internet Gateway: $IGW"
    aws ec2 delete-internet-gateway --internet-gateway-id "$IGW" 2>/dev/null || warn "Could not delete Internet Gateway: $IGW"
fi

# Phase 16: Delete VPC
log "Phase 16: Deleting VPC..."
if aws ec2 delete-vpc --vpc-id "$VPC_ID" 2>/dev/null; then
    log "VPC $VPC_ID ($VPC_NAME) successfully deleted!"
else
    error "Failed to delete VPC $VPC_ID. Check for remaining dependencies:"
    
    # Show what might be left
    echo "Remaining resources in VPC:"
    aws ec2 describe-vpcs --vpc-ids "$VPC_ID" --query 'Vpcs[0]' 2>/dev/null || echo "VPC not found"
    
    # Check for any remaining network interfaces
    REMAINING_ENIS=$(aws ec2 describe-network-interfaces --filters "Name=vpc-id,Values=$VPC_ID" --query 'NetworkInterfaces[].{Id:NetworkInterfaceId,Status:Status,Type:InterfaceType,Description:Description}' --output table 2>/dev/null)
    if [ -n "$REMAINING_ENIS" ]; then
        echo "Remaining Network Interfaces:"
        echo "$REMAINING_ENIS"
    fi
    
    exit 1
fi

# Cleanup temporary files
rm -f /tmp/*-sg*.json

log "VPC deletion completed successfully!"