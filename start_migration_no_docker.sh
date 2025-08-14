#!/bin/bash

# Shopify to WordPress Migration Setup (No Docker Version)
# Uses local PHP server and SQLite for lightweight setup

set -e

echo "🚀 Starting Shopify to WordPress Migration Setup (No Docker)..."
echo "=============================================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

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

# Check if PHP is installed
check_php() {
    print_header "Step 1: Checking PHP installation..."
    if ! command -v php &> /dev/null; then
        print_error "PHP is not installed. Installing PHP..."
        
        # Detect OS and install PHP
        if [[ "$OSTYPE" == "linux-gnu"* ]]; then
            sudo apt update
            sudo apt install -y php php-cli php-sqlite3 php-curl php-zip php-gd php-mbstring php-xml
        elif [[ "$OSTYPE" == "darwin"* ]]; then
            brew install php
        else
            print_error "Please install PHP manually for your operating system"
            exit 1
        fi
    fi
    
    print_status "PHP is installed ✓"
    php --version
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

# Download WordPress
download_wordpress() {
    print_header "Step 3: Downloading WordPress..."
    
    if [ ! -d "wordpress-local" ]; then
        print_status "Downloading WordPress..."
        curl -O https://wordpress.org/latest.tar.gz
        tar -xzf latest.tar.gz
        mv wordpress wordpress-local
        rm latest.tar.gz
        print_status "WordPress downloaded ✓"
    else
        print_status "WordPress already exists ✓"
    fi
}

# Set up WordPress with SQLite
setup_wordpress_sqlite() {
    print_header "Step 4: Setting up WordPress with SQLite..."
    
    # Download SQLite integration plugin
    print_status "Setting up SQLite database..."
    cd wordpress-local/wp-content/plugins
    
    if [ ! -d "sqlite-database-integration" ]; then
        curl -L -o sqlite-integration.zip "https://downloads.wordpress.org/plugin/sqlite-database-integration.zip"
        unzip sqlite-integration.zip
        rm sqlite-integration.zip
    fi
    
    cd ../../..
    
    # Create wp-config.php
    if [ ! -f "wordpress-local/wp-config.php" ]; then
        print_status "Creating WordPress configuration..."
        cat > wordpress-local/wp-config.php << 'EOF'
<?php
// SQLite Database Configuration
define('DB_NAME', 'wordpress');
define('DB_USER', '');
define('DB_PASSWORD', '');
define('DB_HOST', '');
define('DB_CHARSET', 'utf8');
define('DB_COLLATE', '');

// Use SQLite
define('USE_MYSQL', false);

// Authentication Unique Keys and Salts
define('AUTH_KEY',         'put your unique phrase here');
define('SECURE_AUTH_KEY',  'put your unique phrase here');
define('LOGGED_IN_KEY',    'put your unique phrase here');
define('NONCE_KEY',        'put your unique phrase here');
define('AUTH_SALT',        'put your unique phrase here');
define('SECURE_AUTH_SALT', 'put your unique phrase here');
define('LOGGED_IN_SALT',   'put your unique phrase here');
define('NONCE_SALT',       'put your unique phrase here');

$table_prefix = 'wp_';

define('WP_DEBUG', false);

if ( ! defined( 'ABSPATH' ) ) {
    define( 'ABSPATH', __DIR__ . '/' );
}

require_once ABSPATH . 'wp-settings.php';
EOF
    fi
    
    print_status "WordPress configuration created ✓"
}

# Install Python dependencies
install_python_deps() {
    print_header "Step 5: Installing Python dependencies..."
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

# Start PHP server
start_php_server() {
    print_header "Step 6: Starting PHP development server..."
    
    print_status "Starting WordPress on http://localhost:8080..."
    
    # Kill any existing PHP server on port 8080
    pkill -f "php.*8080" 2>/dev/null || true
    
    # Start PHP server in background
    cd wordpress-local
    nohup php -S localhost:8080 > ../server.log 2>&1 &
    PHP_PID=$!
    echo $PHP_PID > ../php_server.pid
    cd ..
    
    # Wait for server to start
    sleep 5
    
    # Check if server is running
    if curl -s http://localhost:8080 > /dev/null; then
        print_status "PHP server started successfully ✓"
        print_status "WordPress is accessible at http://localhost:8080"
    else
        print_error "Failed to start PHP server"
        exit 1
    fi
}

# Run migration tool
run_migration_tool() {
    print_header "Step 7: Running migration preparation tool..."
    
    cd migration-tools
    source venv/bin/activate
    
    print_status "Running Shopify to WordPress migration tool..."
    python3 shopify_to_wordpress_migrator.py
    
    cd ..
    print_status "Migration preparation complete ✓"
}

# Create stop script
create_stop_script() {
    print_status "Creating stop script..."
    cat > stop_migration.sh << 'EOF'
#!/bin/bash
echo "Stopping WordPress migration environment..."

# Stop PHP server
if [ -f "php_server.pid" ]; then
    PID=$(cat php_server.pid)
    kill $PID 2>/dev/null || true
    rm php_server.pid
    echo "PHP server stopped"
fi

echo "Migration environment stopped"
EOF
    
    chmod +x stop_migration.sh
}

# Display final instructions
show_final_instructions() {
    print_header "🎉 Setup Complete!"
    echo "=================================================="
    echo ""
    echo -e "${GREEN}Your WordPress site is now running at:${NC}"
    echo "🌐 WordPress: http://localhost:8080"
    echo ""
    echo -e "${YELLOW}Next Steps:${NC}"
    echo "1. 🌐 Open http://localhost:8080 in your browser"
    echo "2. 🔧 Complete WordPress installation wizard"
    echo "3. 📦 Install WooCommerce plugin manually"
    echo "4. 📊 Export your Shopify data"
    echo "5. 📝 Update migration_config.json with your Shopify API credentials"
    echo "6. 🔄 Run the migration tool again with real data"
    echo "7. 📦 Import the generated CSV file into WooCommerce"
    echo ""
    echo -e "${BLUE}Generated Files:${NC}"
    echo "📄 shopify-data/woocommerce_import.csv - Product import file"
    echo "🔀 shopify-data/redirects.txt - SEO redirect rules"
    echo "📋 migration-tools/migration.log - Migration log"
    echo ""
    echo -e "${GREEN}To stop the environment:${NC} ./stop_migration.sh"
    echo -e "${GREEN}To restart:${NC} ./start_migration_no_docker.sh"
    echo ""
    echo -e "${YELLOW}Note:${NC} This is a lightweight setup using PHP's built-in server."
    echo "For production, consider using a proper web server like Apache or Nginx."
}

# Main execution
main() {
    check_php
    check_python
    download_wordpress
    setup_wordpress_sqlite
    install_python_deps
    start_php_server
    run_migration_tool
    create_stop_script
    show_final_instructions
}

# Run main function
main
