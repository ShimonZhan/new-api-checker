#!/bin/bash

# New API Token Usage Checker - Command Line Support
# 支持命令行参数和交互式两种模式

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

DEFAULT_QUOTA_PER_DOLLAR=500000

print_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

show_help() {
    cat << EOF
New API Token Usage Checker

Usage:
    $0 [OPTIONS] [URL] [TOKEN] [RATE]
    
Arguments:
    URL     New API domain (e.g., https://api.example.com)
    TOKEN   Your authorization token (e.g., sk-xxxxx)
    RATE    Conversion rate: quota per 1 USD (optional, default: $DEFAULT_QUOTA_PER_DOLLAR)

Options:
    -h, --help      Show this help message
    -v, --version   Show version

Examples:
    # Interactive mode (no arguments)
    $0
    
    # Quick check with default rate
    $0 https://api.example.com sk-your-token
    
    # Custom conversion rate
    $0 https://api.example.com sk-your-token 500000
    
    # With environment variables
    export NEW_API_URL=https://api.example.com
    export NEW_API_TOKEN=sk-your-token
    $0

EOF
    exit 0
}

quota_to_usd() {
    awk "BEGIN {printf \"%.2f\", $1 / ${2:-$DEFAULT_QUOTA_PER_DOLLAR}}"
}

format_number() {
    printf "%'d" "$1" 2>/dev/null || echo "$1"
}

draw_table() {
    local name=$1
    local granted=$2
    local used=$3
    local available=$4
    local granted_usd=$5
    local used_usd=$6
    local available_usd=$7
    local percent=$8
    
    local granted_fmt=$(format_number $granted)
    local used_fmt=$(format_number $used)
    local available_fmt=$(format_number $available)
    
    echo ""
    echo "=================================================="
    echo -e "${CYAN}Token Name:${NC} ${YELLOW}$name${NC}"
    echo "=================================================="
    echo ""
    echo "+==================+===============+===============+"
    echo "| Item             | Quota         | USD           |"
    echo "+==================+===============+===============+"
    printf "| %-16s | %-13s | \$%-12s |\n" "Total Granted" "$granted_fmt" "$granted_usd"
    printf "| %-16s | %-13s | \$%-12s |\n" "Used" "$used_fmt" "$used_usd"
    printf "| %-16s | %-13s | \$%-12s |\n" "Available" "$available_fmt" "$available_usd"
    echo "+------------------+---------------+---------------+"
    printf "| %-16s | %-29s |\n" "Usage Rate" "$percent%"
    echo "+------------------+-------------------------------+"
    echo ""
}

check_token_usage() {
    local api_url=$1
    local token=$2
    local quota_rate=${3:-$DEFAULT_QUOTA_PER_DOLLAR}
    
    api_url=${api_url%/}
    local endpoint="${api_url}/api/usage/token/"
    
    print_info "Querying: ${endpoint}"
    print_info "Conversion: ${quota_rate} quota = \$1.00 USD"
    echo ""
    
    local response=$(curl -s -w "\n%{http_code}" -X GET "${endpoint}" \
        -H "Authorization: Bearer ${token}")
    
    local http_code=$(echo "$response" | tail -n1)
    local body=$(echo "$response" | sed '$d')
    
    if [ "$http_code" -eq 200 ]; then
        print_success "Query successful!"
        
        if command -v jq &> /dev/null; then
            echo ""
            echo -e "${CYAN}>>> Raw JSON Data${NC}"
            echo "$body" | jq '.'
            
            local total_granted=$(echo "$body" | jq -r '.data.total_granted // 0')
            local total_used=$(echo "$body" | jq -r '.data.total_used // 0')
            local total_available=$(echo "$body" | jq -r '.data.total_available // 0')
            local token_name=$(echo "$body" | jq -r '.data.name // "Unknown"')
            local expires_at=$(echo "$body" | jq -r '.data.expires_at // 0')
            local unlimited=$(echo "$body" | jq -r '.data.unlimited_quota // false')
            
            local granted_usd=$(quota_to_usd "$total_granted" "$quota_rate")
            local used_usd=$(quota_to_usd "$total_used" "$quota_rate")
            local available_usd=$(quota_to_usd "$total_available" "$quota_rate")
            
            local usage_percent=0
            if [ "$total_granted" -gt 0 ]; then
                usage_percent=$(awk "BEGIN {printf \"%.2f\", ($total_used/$total_granted)*100}")
            fi
            
            draw_table "$token_name" \
                      "$total_granted" "$total_used" "$total_available" \
                      "$granted_usd" "$used_usd" "$available_usd" \
                      "$usage_percent"
            
            # Status
            echo -e "${BLUE}>>> Status${NC}"
            if [ "$unlimited" = "true" ]; then
                echo -e "  ${GREEN}✓ Unlimited Quota${NC}"
            elif [ $(echo "$usage_percent > 90" | bc 2>/dev/null || echo 0) -eq 1 ]; then
                echo -e "  ${RED}⚠ WARNING: Quota almost exhausted (>90%)${NC}"
            elif [ $(echo "$usage_percent > 70" | bc 2>/dev/null || echo 0) -eq 1 ]; then
                echo -e "  ${YELLOW}⚠ NOTICE: Quota usage >70%${NC}"
            else
                echo -e "  ${GREEN}✓ Sufficient quota${NC}"
            fi
            echo ""
            
            # Expiration
            echo -e "${BLUE}>>> Expiration${NC}"
            if [ "$expires_at" -gt 0 ]; then
                local expire_date=$(date -d "@$expires_at" "+%Y-%m-%d %H:%M:%S" 2>/dev/null || \
                                   date -r "$expires_at" "+%Y-%m-%d %H:%M:%S" 2>/dev/null || \
                                   echo "Parse error")
                echo -e "  ${YELLOW}$expire_date${NC}"
            else
                echo -e "  ${GREEN}Never${NC}"
            fi
            echo ""
            
            # Model limits
            echo -e "${BLUE}>>> Model Restrictions${NC}"
            local model_limits_enabled=$(echo "$body" | jq -r '.data.model_limits_enabled // false')
            if [ "$model_limits_enabled" = "true" ]; then
                echo -e "  Status: ${YELLOW}Enabled${NC}"
                local models=$(echo "$body" | jq -r '.data.model_limits | keys[]' 2>/dev/null)
                if [ -n "$models" ]; then
                    echo -e "  Allowed models:"
                    echo "$models" | while read -r model; do
                        echo -e "    ${GREEN}✓${NC} $model"
                    done
                fi
            else
                echo -e "  Status: ${GREEN}None (all models allowed)${NC}"
            fi
            
            echo ""
            echo "=================================================="
            
        else
            echo "$body"
            echo ""
            print_info "Install 'jq' for better output: sudo apt install jq"
        fi
        
    elif [ "$http_code" -eq 401 ]; then
        print_error "Authentication failed (401)"
        print_error "Please check your token"
    elif [ "$http_code" -eq 404 ]; then
        print_error "API endpoint not found (404)"
        print_error "Please check your URL"
    elif [ "$http_code" -eq 000 ]; then
        print_error "Cannot connect to server"
        print_error "Please check network and URL"
    else
        print_error "Request failed (HTTP ${http_code})"
        echo "$body"
    fi
}

interactive_mode() {
    echo ""
    echo "=================================================="
    echo "   New API Token Usage Checker (USD)"
    echo "=================================================="
    echo ""
    
    echo -e "${YELLOW}Enter New API domain URL:${NC}"
    echo -e "${BLUE}Example: https://api.example.com${NC}"
    read -p "> " api_url
    
    if [ -z "$api_url" ]; then
        print_error "URL cannot be empty"
        exit 1
    fi
    
    echo ""
    echo -e "${YELLOW}Enter your Authorization Token:${NC}"
    echo -e "${BLUE}Example: sk-xxxxxxxx${NC}"
    read -p "> " token
    
    if [ -z "$token" ]; then
        print_error "Token cannot be empty"
        exit 1
    fi
    
    echo ""
    echo -e "${YELLOW}Enter conversion rate (quota per USD):${NC}"
    echo -e "${BLUE}Default: ${DEFAULT_QUOTA_PER_DOLLAR} (press Enter)${NC}"
    read -p "> " quota_rate
    
    quota_rate=${quota_rate:-$DEFAULT_QUOTA_PER_DOLLAR}
    
    if ! [[ "$quota_rate" =~ ^[0-9]+$ ]]; then
        print_error "Rate must be a positive integer"
        exit 1
    fi
    
    echo ""
    check_token_usage "$api_url" "$token" "$quota_rate"
    
    echo ""
    echo -e "${YELLOW}Query another token? (y/n)${NC}"
    read -p "> " continue_choice
    
    if [[ $continue_choice =~ ^[Yy]$ ]]; then
        echo ""
        interactive_mode
    else
        print_success "Goodbye!"
    fi
}

main() {
    # 检查依赖
    if ! command -v curl &> /dev/null; then
        print_error "curl not installed"
        exit 1
    fi
    
    # 处理帮助选项
    if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
        show_help
    fi
    
    if [ "$1" = "-v" ] || [ "$1" = "--version" ]; then
        echo "New API Token Usage Checker v1.0"
        exit 0
    fi
    
    # 命令行参数模式
    if [ $# -ge 2 ]; then
        local api_url=$1
        local token=$2
        local quota_rate=${3:-$DEFAULT_QUOTA_PER_DOLLAR}
        
        # 验证转换比例
        if ! [[ "$quota_rate" =~ ^[0-9]+$ ]]; then
            print_error "Rate must be a positive integer"
            exit 1
        fi
        
        echo ""
        echo "=================================================="
        echo "   New API Token Usage Checker (USD)"
        echo "=================================================="
        echo ""
        
        check_token_usage "$api_url" "$token" "$quota_rate"
        
    # 环境变量模式
    elif [ -n "$NEW_API_URL" ] && [ -n "$NEW_API_TOKEN" ]; then
        local quota_rate=${NEW_API_RATE:-$DEFAULT_QUOTA_PER_DOLLAR}
        
        echo ""
        echo "=================================================="
        echo "   New API Token Usage Checker (USD)"
        echo "=================================================="
        echo ""
        print_info "Using environment variables"
        echo ""
        
        check_token_usage "$NEW_API_URL" "$NEW_API_TOKEN" "$quota_rate"
        
    # 交互模式
    else
        interactive_mode
    fi
}

main "$@"