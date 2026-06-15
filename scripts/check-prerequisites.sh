#!/bin/bash

# Pre-flight Check Script for Docker Development Stack
# This script checks if all prerequisites are met before starting services

set -euo pipefail

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Counter for issues
ISSUES=0

# Print functions
print_header() {
    echo -e "\n${CYAN}${BOLD}========================================${NC}"
    echo -e "${CYAN}${BOLD}  Pre-flight Check${NC}"
    echo -e "${CYAN}${BOLD}========================================${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
    ((ISSUES++))
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

print_section() {
    echo -e "\n${BOLD}${BLUE}=== $1 ===${NC}"
}

# Check functions
check_docker() {
    print_section "Docker Installation"
    
    if command -v docker &> /dev/null; then
        print_success "Docker is installed"
        docker --version
    else
        print_error "Docker is not installed"
        print_info "Install Docker: https://docs.docker.com/get-docker/"
        return 1
    fi
    
    # Check if Docker daemon is running
    if docker info &> /dev/null; then
        print_success "Docker daemon is running"
    else
        print_error "Docker daemon is not running"
        print_info "Start Docker: sudo systemctl start docker"
        return 1
    fi
}

check_docker_compose() {
    print_section "Docker Compose Installation"
    
    if docker compose version &> /dev/null 2>&1; then
        print_success "Docker Compose v2 is installed"
        docker compose version
    elif command -v docker-compose &> /dev/null; then
        print_success "Docker Compose v1 is installed"
        docker-compose --version
        print_warning "Docker Compose v1 is deprecated, consider upgrading to v2"
    else
        print_error "Docker Compose is not installed"
        print_info "Install Docker Compose: https://docs.docker.com/compose/install/"
        return 1
    fi
}

check_network() {
    print_section "Docker Network"
    
    NETWORK_NAME=${1:-local-dev-network}
    
    if docker network inspect "$NETWORK_NAME" &> /dev/null 2>&1; then
        print_success "Network '$NETWORK_NAME' exists"
    else
        print_warning "Network '$NETWORK_NAME' does not exist"
        print_info "Create network: ./create-network.sh"
        print_info "Or run: docker network create $NETWORK_NAME"
    fi
}

check_ports() {
    print_section "Port Availability"
    
    # List of ports to check
    declare -A PORTS=(
        ["PostgreSQL"]="5432"
        ["pgAdmin4"]="5050"
        ["Redis"]="6379"
        ["RedisInsight"]="5540"
        ["Kafka"]="9092"
        ["Kafka Internal"]="9093"
        ["Zookeeper"]="2181"
        ["Kafka UI"]="8080"
        ["Portainer HTTP"]="9000"
        ["Portainer HTTPS"]="9443"
        ["Grafana"]="3000"
        ["InfluxDB"]="8181"
        ["WAHA"]="3232"
        ["Postgres Exporter"]="9187"
        ["MinIO API"]="9001"
        ["MinIO Console"]="9002"
        ["Dozzle"]="8888"
        ["MySQL"]="3307"
        ["Traefik Web"]="80"
        ["Traefik Dashboard"]="8080"
        ["Prometheus"]="9091"
        ["Node Exporter"]="9100"
    )
    
    for SERVICE in "${!PORTS[@]}"; do
        PORT=${PORTS[$SERVICE]}
        
        if command -v lsof &> /dev/null; then
            if sudo lsof -i :$PORT &> /dev/null; then
                print_error "Port $PORT ($SERVICE) is already in use"
                print_info "Check what's using it: sudo lsof -i :$PORT"
            else
                print_success "Port $PORT ($SERVICE) is available"
            fi
        elif command -v netstat &> /dev/null; then
            if netstat -tuln 2>/dev/null | grep -q ":$PORT "; then
                print_error "Port $PORT ($SERVICE) is already in use"
                print_info "Check what's using it: netstat -tuln | grep $PORT"
            else
                print_success "Port $PORT ($SERVICE) is available"
            fi
        else
            print_warning "Cannot check port $PORT ($SERVICE) - lsof/netstat not available"
        fi
    done
}

check_disk_space() {
    print_section "Disk Space"
    
    # Check available disk space (in GB)
    RAW=$(df -BG . | tail -1 | awk '{print $4}')
    AVAILABLE="${RAW%G}"  # strip trailing 'G' suffix

    if [ "$AVAILABLE" -ge 10 ]; then
        print_success "Sufficient disk space: ${AVAILABLE}GB available"
    elif [ "$AVAILABLE" -ge 5 ]; then
        print_warning "Low disk space: ${AVAILABLE}GB available (recommended: 10GB+)"
    else
        print_error "Insufficient disk space: ${AVAILABLE}GB available (required: 5GB+)"
        print_info "Free up disk space or use a different location"
    fi
}

check_memory() {
    print_section "System Memory"
    
    # Check available memory (in GB)
    if command -v free &> /dev/null; then
        TOTAL_MEM=$(free -g | awk '/Mem:/ {print $2}')
        AVAILABLE_MEM=$(free -g | awk '/Mem:/ {print $7}')
        
        print_info "Total memory: ${TOTAL_MEM}GB"
        print_info "Available memory: ${AVAILABLE_MEM}GB"
        
        if [ "$TOTAL_MEM" -ge 8 ]; then
            print_success "Sufficient memory for all services"
        elif [ "$TOTAL_MEM" -ge 4 ]; then
            print_warning "Limited memory: ${TOTAL_MEM}GB (recommended: 8GB+)"
            print_info "Some services may need to be disabled"
        else
            print_error "Insufficient memory: ${TOTAL_MEM}GB (required: 4GB+)"
            print_info "Consider running fewer services or upgrading RAM"
        fi
    else
        print_warning "Cannot check memory - 'free' command not available"
    fi
}

check_env_files() {
    print_section "Environment Files"

    # Config is hardcoded in docker-compose.yml — no .env files needed
    print_info "All configuration is set directly in each docker-compose.yml"
    print_info "Edit CHANGE_ME_* placeholders in the respective compose file, not .env"

    # Warn if legacy .env files still exist
    if [ -f ".env" ]; then
        print_warning "Legacy .env file found — config is now in docker-compose.yml, delete this file"
    fi
}

check_docker_resources() {
    print_section "Docker Resources"
    
    # Check if Docker has enough resources
    if docker info &> /dev/null; then
        # Check Docker memory limit (if set)
        DOCKER_MEM=$(docker info 2>/dev/null | grep "Total Memory" | awk '{print $3}' || echo "unlimited")
        
        if [ "$DOCKER_MEM" != "unlimited" ]; then
            print_info "Docker memory limit: $DOCKER_MEM"
            
            # Extract numeric value (integer only, strip decimal)
            MEM_VALUE=$(echo "$DOCKER_MEM" | grep -oP '^\d+')
            
            if [ "$MEM_VALUE" -ge 8 ]; then
                print_success "Sufficient Docker memory limit"
            else
                print_warning "Docker memory limit may be too low: $DOCKER_MEM"
            fi
        else
            print_success "Docker memory is unlimited"
        fi
    fi
}

check_git() {
    print_section "Git Configuration"
    
    if command -v git &> /dev/null; then
        print_success "Git is installed"
        git --version
        
        # Check if in a git repository
        if git rev-parse --git-dir &> /dev/null; then
            print_success "In a Git repository"
            
            # Check for uncommitted changes
            if [ -n "$(git status --porcelain)" ]; then
                print_warning "Uncommitted changes detected"
                print_info "Commit or stash changes before starting services"
            else
                print_success "No uncommitted changes"
            fi
        else
            print_warning "Not in a Git repository"
        fi
    else
        print_warning "Git is not installed (optional for development)"
    fi
}

check_os() {
    print_section "Operating System"
    
    if [ -f /etc/os-release ]; then
        source /etc/os-release
        print_success "OS: $PRETTY_NAME"
        
        # Check if running on WSL
        if grep -qi microsoft /proc/version 2>/dev/null; then
            print_info "Running on WSL (Windows Subsystem for Linux)"
        fi
        
        # Check if running on macOS
        if [[ "$OSTYPE" == "darwin"* ]]; then
            print_info "Running on macOS"
        fi
    else
        print_warning "Cannot detect OS"
    fi
}

# Main execution
main() {
    print_header
    
    # Run all checks
    check_os
    check_docker
    check_docker_compose
    check_network
    check_ports
    check_disk_space
    check_memory
    check_env_files
    check_docker_resources
    check_git
    
    # Summary
    echo -e "\n${BOLD}${BLUE}=== Summary ===${NC}"
    
    if [ $ISSUES -eq 0 ]; then
        echo -e "${GREEN}${BOLD}✓ All checks passed! Ready to start services.${NC}"
        echo -e "\n${BOLD}Next steps:${NC}"
        echo -e "1. Create network: ./create-network.sh"
        echo -e "2. Start services: cd <service-folder> && docker compose up -d"
        echo -e "3. Verify setup: ./scripts/verify-setup.sh"
        exit 0
    else
        echo -e "${RED}${BOLD}✗ $ISSUES issue(s) found. Please fix before continuing.${NC}"
        echo -e "\n${BOLD}Common fixes:${NC}"
        echo -e "- Install Docker: https://docs.docker.com/get-docker/"
        echo -e "- Create network: ./create-network.sh"
        echo -e "- Free up ports: sudo lsof -i :<port>"
        echo -e "- Create network: ./create-network.sh"
        exit 1
    fi
}

# Run main function
main "$@"
