#!/bin/bash

# Shopify to WordPress Migration Startup Script
# This script automates the entire setup process

set -e

echo "🚀 Starting Shopify to WordPress Migration Setup..."
echo "=================================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${BLUE}$1${NC}"
}

# Check if Docker is installed
check_docker() {
    print_header "Step 1: Checking Docker installation..."
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install Docker first."
        echo "Visit: https://docs.docker.com/get-docker/"
        exit 1
    fi
    
    if ! command -v docker-compose &> /dev/null; then
        print_error "Docker Compose is not installed. Please install Docker Compose first."
        echo "Visit: https://docs.docker.com/compose/install/"
        exit 1
    fi
    
    print_status "Docker and Docker Compose are installed ✓"
}

# Check if Python is installed
check_python() {
    print_header "Step 2: Checking Python installation..."
    if ! command -v python3 &> /dev/null; then
        print_error "Python 3 is not installed. Please install Python 3 first."
        exit 1
    fi
    
    if ! command -v pip3 &> /dev/null; then
        print_error "pip3 is not installed. Please install pip3 first."
        exit 1
    fi
    
    print_status "Python 3 and pip3 are installed ✓"
}

# Install Python dependencies
install_python_deps() {
    print_header "Step 3: Installing Python dependencies..."
    cd migration-tools
    
    # Create virtual environment if it doesn't exist
    if [ ! -d "venv" ]; then
        print_status "Creating Python virtual environment..."
        python3 -m venv venv
    fi
    
    # Activate virtual environment
    source venv/bin/activate
    
    # Install dependencies
    print_status "Installing Python packages..."
    pip install -r requirements.txt
    
    cd ..
    print_status "Python dependencies installed ✓"
}

# Start WordPress with Docker
start_wordpress() {
    print_header "Step 4: Starting WordPress environment..."
    
    # Stop any existing containers
    print_status "Stopping any existing containers..."
    docker-compose down 2>/dev/null || true
    
    # Start WordPress
    print_status "Starting WordPress containers..."
    docker-compose up -d
    
    # Wait for WordPress to be ready
    print_status "Waiting for WordPress to be ready..."
    sleep 30
    
    # Check if WordPress is accessible
    for i in {1..10}; do
        if curl -s http://localhost:8080 > /dev/null; then
            print_status "WordPress is ready ✓"
            break
        else
            print_status "Waiting for WordPress... (attempt $i/10)"
            sleep 10
        fi
    done
}

# Set up WordPress
setup_wordpress() {
    print_header "Step 5: Setting up WordPress and WooCommerce..."
    
    # Install WP-CLI in the container
    print_status "Installing WP-CLI..."
    docker exec shopify-wp-migration bash -c "
        curl -O https://raw.githubusercontent.com/wp-cli/wp-cli/v2.8.1/phar/wp-cli.phar
        chmod +x wp-cli.phar
        mv wp-cli.phar /usr/local/bin/wp
    "
    
    # Complete WordPress installation
    print_status "Completing WordPress installation..."
    docker exec shopify-wp-migration wp core install \
        --url=http://localhost:8080 \
        --title='Shopify Migration Site' \
        --admin_user=admin \
        --admin_password=admin123 \
        --admin_email=admin@example.com \
        --allow-root \
        --path=/var/www/html
    
    # Install and activate WooCommerce
    print_status "Installing WooCommerce..."
    docker exec shopify-wp-migration wp plugin install woocommerce --activate --allow-root --path=/var/www/html
    
    # Install migration helper plugins
    print_status "Installing migration helper plugins..."
    docker exec shopify-wp-migration wp plugin install wp-all-import --activate --allow-root --path=/var/www/html
    docker exec shopify-wp-migration wp plugin install redirection --activate --allow-root --path=/var/www/html
    
    # Configure WooCommerce basic settings
    print_status "Configuring WooCommerce..."
    docker exec shopify-wp-migration wp option update woocommerce_store_address "123 Migration Street" --allow-root --path=/var/www/html
    docker exec shopify-wp-migration wp option update woocommerce_store_city "Migration City" --allow-root --path=/var/www/html
    docker exec shopify-wp-migration wp option update woocommerce_default_country "US:CA" --allow-root --path=/var/www/html
    docker exec shopify-wp-migration wp option update woocommerce_currency "USD" --allow-root --path=/var/www/html
    
    print_status "WordPress and WooCommerce setup complete ✓"
}

# Run migration tool
run_migration_tool() {
    print_header "Step 6: Running migration preparation tool..."
    
    cd migration-tools
    source venv/bin/activate
    
    print_status "Running Shopify to WordPress migration tool..."
    python3 shopify_to_wordpress_migrator.py
    
    cd ..
    print_status "Migration preparation complete ✓"
}

# Display final instructions
show_final_instructions() {
    print_header "🎉 Setup Complete!"
    echo "=================================================="
    echo ""
    echo -e "${GREEN}Your WordPress site is now running at:${NC}"
    echo "🌐 WordPress: http://localhost:8080"
    echo "👤 Admin: http://localhost:8080/wp-admin"
    echo "   Username: admin"
    echo "   Password: admin123"
    echo ""
    echo "🗄️  phpMyAdmin: http://localhost:8081"
    echo "   Username: root"
    echo "   Password: rootpassword123"
    echo ""
    echo -e "${YELLOW}Next Steps:${NC}"
    echo "1. 📊 Export your Shopify data (products, customers, etc.)"
    echo "2. 📝 Update migration_config.json with your Shopify API credentials"
    echo "3. 🔄 Run the migration tool again with real data"
    echo "4. 📦 Import the generated CSV file into WooCommerce"
    echo "5. 🎨 Install and configure your theme"
    echo "6. 🔧 Set up WPMU DEV plugins (requires membership)"
    echo ""
    echo -e "${BLUE}Generated Files:${NC}"
    echo "📄 shopify-data/woocommerce_import.csv - Product import file"
    echo "🔀 shopify-data/redirects.txt - SEO redirect rules"
    echo "📋 migration-tools/migration.log - Migration log"
    echo ""
    echo -e "${GREEN}To stop the environment:${NC} docker-compose down"
    echo -e "${GREEN}To restart:${NC} docker-compose up -d"
}

# Main execution
main() {
    check_docker
    check_python
    install_python_deps
    start_wordpress
    setup_wordpress
    run_migration_tool
    show_final_instructions
}

# Run main function
main
