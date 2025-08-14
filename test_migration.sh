#!/bin/bash

# Migration Testing Script
# Tests all components of the Shopify to WordPress migration

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test results
TESTS_PASSED=0
TESTS_FAILED=0

# Function to print test results
print_test_result() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓ PASS${NC} - $2"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗ FAIL${NC} - $2"
        ((TESTS_FAILED++))
    fi
}

print_header() {
    echo -e "${BLUE}$1${NC}"
    echo "=================================================="
}

# Test 1: Check if Docker containers are running
test_docker_containers() {
    print_header "Test 1: Docker Containers"
    
    # Check WordPress container
    if docker ps | grep -q "shopify-wp-migration"; then
        print_test_result 0 "WordPress container is running"
    else
        print_test_result 1 "WordPress container is not running"
    fi
    
    # Check MySQL container
    if docker ps | grep -q "shopify-wp-db"; then
        print_test_result 0 "MySQL container is running"
    else
        print_test_result 1 "MySQL container is not running"
    fi
    
    # Check phpMyAdmin container
    if docker ps | grep -q "shopify-wp-phpmyadmin"; then
        print_test_result 0 "phpMyAdmin container is running"
    else
        print_test_result 1 "phpMyAdmin container is not running"
    fi
}

# Test 2: Check WordPress accessibility
test_wordpress_access() {
    print_header "Test 2: WordPress Accessibility"
    
    # Test WordPress homepage
    if curl -s -o /dev/null -w "%{http_code}" http://localhost:8080 | grep -q "200"; then
        print_test_result 0 "WordPress homepage is accessible"
    else
        print_test_result 1 "WordPress homepage is not accessible"
    fi
    
    # Test WordPress admin
    if curl -s http://localhost:8080/wp-admin/ | grep -q "WordPress"; then
        print_test_result 0 "WordPress admin is accessible"
    else
        print_test_result 1 "WordPress admin is not accessible"
    fi
    
    # Test phpMyAdmin
    if curl -s -o /dev/null -w "%{http_code}" http://localhost:8081 | grep -q "200"; then
        print_test_result 0 "phpMyAdmin is accessible"
    else
        print_test_result 1 "phpMyAdmin is not accessible"
    fi
}

# Test 3: Check WordPress plugins
test_wordpress_plugins() {
    print_header "Test 3: WordPress Plugins"
    
    # Check WooCommerce
    if docker exec shopify-wp-migration wp plugin is-active woocommerce --allow-root --path=/var/www/html 2>/dev/null; then
        print_test_result 0 "WooCommerce plugin is active"
    else
        print_test_result 1 "WooCommerce plugin is not active"
    fi
    
    # Check WP All Import
    if docker exec shopify-wp-migration wp plugin is-active wp-all-import --allow-root --path=/var/www/html 2>/dev/null; then
        print_test_result 0 "WP All Import plugin is active"
    else
        print_test_result 1 "WP All Import plugin is not active"
    fi
    
    # Check Redirection
    if docker exec shopify-wp-migration wp plugin is-active redirection --allow-root --path=/var/www/html 2>/dev/null; then
        print_test_result 0 "Redirection plugin is active"
    else
        print_test_result 1 "Redirection plugin is not active"
    fi
}

# Test 4: Check migration tools
test_migration_tools() {
    print_header "Test 4: Migration Tools"
    
    # Check if Python virtual environment exists
    if [ -d "migration-tools/venv" ]; then
        print_test_result 0 "Python virtual environment exists"
    else
        print_test_result 1 "Python virtual environment does not exist"
    fi
    
    # Check if migration script exists
    if [ -f "migration-tools/shopify_to_wordpress_migrator.py" ]; then
        print_test_result 0 "Migration script exists"
    else
        print_test_result 1 "Migration script does not exist"
    fi
    
    # Check if configuration file exists
    if [ -f "migration-tools/migration_config.json" ]; then
        print_test_result 0 "Configuration file exists"
    else
        print_test_result 1 "Configuration file does not exist"
    fi
}

# Test 5: Check generated files
test_generated_files() {
    print_header "Test 5: Generated Migration Files"
    
    # Check if shopify-data directory exists
    if [ -d "shopify-data" ]; then
        print_test_result 0 "Shopify data directory exists"
    else
        print_test_result 1 "Shopify data directory does not exist"
    fi
    
    # Check if sample products file exists
    if [ -f "shopify-data/products.json" ]; then
        print_test_result 0 "Sample products file generated"
    else
        print_test_result 1 "Sample products file not generated"
    fi
    
    # Check if WooCommerce import CSV exists
    if [ -f "shopify-data/woocommerce_import.csv" ]; then
        print_test_result 0 "WooCommerce import CSV generated"
    else
        print_test_result 1 "WooCommerce import CSV not generated"
    fi
    
    # Check if redirect rules exist
    if [ -f "shopify-data/redirects.txt" ]; then
        print_test_result 0 "Redirect rules file generated"
    else
        print_test_result 1 "Redirect rules file not generated"
    fi
}

# Test 6: Database connectivity
test_database() {
    print_header "Test 6: Database Connectivity"
    
    # Test MySQL connection
    if docker exec shopify-wp-db mysql -u wordpress -pwordpress123 -e "SELECT 1;" wordpress >/dev/null 2>&1; then
        print_test_result 0 "MySQL database connection successful"
    else
        print_test_result 1 "MySQL database connection failed"
    fi
    
    # Test WordPress database tables
    if docker exec shopify-wp-migration wp db check --allow-root --path=/var/www/html >/dev/null 2>&1; then
        print_test_result 0 "WordPress database tables are healthy"
    else
        print_test_result 1 "WordPress database tables have issues"
    fi
}

# Test 7: WooCommerce functionality
test_woocommerce() {
    print_header "Test 7: WooCommerce Functionality"
    
    # Check WooCommerce pages
    if docker exec shopify-wp-migration wp post list --post_type=page --title="Shop" --allow-root --path=/var/www/html | grep -q "Shop"; then
        print_test_result 0 "WooCommerce Shop page exists"
    else
        print_test_result 1 "WooCommerce Shop page does not exist"
    fi
    
    # Check WooCommerce settings
    if docker exec shopify-wp-migration wp option get woocommerce_currency --allow-root --path=/var/www/html | grep -q "USD"; then
        print_test_result 0 "WooCommerce currency is configured"
    else
        print_test_result 1 "WooCommerce currency is not configured"
    fi
}

# Test 8: Performance check
test_performance() {
    print_header "Test 8: Performance Check"
    
    # Check page load time
    LOAD_TIME=$(curl -o /dev/null -s -w "%{time_total}" http://localhost:8080)
    if (( $(echo "$LOAD_TIME < 3.0" | bc -l) )); then
        print_test_result 0 "Page load time is acceptable ($LOAD_TIME seconds)"
    else
        print_test_result 1 "Page load time is slow ($LOAD_TIME seconds)"
    fi
    
    # Check memory usage
    MEMORY_USAGE=$(docker stats --no-stream --format "table {{.MemUsage}}" shopify-wp-migration | tail -n 1 | cut -d'/' -f1 | sed 's/MiB//')
    if [ "${MEMORY_USAGE%.*}" -lt 500 ]; then
        print_test_result 0 "Memory usage is acceptable (${MEMORY_USAGE})"
    else
        print_test_result 1 "Memory usage is high (${MEMORY_USAGE})"
    fi
}

# Run comprehensive test
run_comprehensive_test() {
    echo -e "${BLUE}🧪 Running Comprehensive Migration Test Suite${NC}"
    echo "=================================================="
    echo ""
    
    test_docker_containers
    echo ""
    
    test_wordpress_access
    echo ""
    
    test_wordpress_plugins
    echo ""
    
    test_migration_tools
    echo ""
    
    test_generated_files
    echo ""
    
    test_database
    echo ""
    
    test_woocommerce
    echo ""
    
    test_performance
    echo ""
}

# Display final results
show_test_results() {
    echo -e "${BLUE}📊 Test Results Summary${NC}"
    echo "=================================================="
    echo ""
    echo -e "${GREEN}Tests Passed: $TESTS_PASSED${NC}"
    echo -e "${RED}Tests Failed: $TESTS_FAILED${NC}"
    echo ""
    
    TOTAL_TESTS=$((TESTS_PASSED + TESTS_FAILED))
    SUCCESS_RATE=$((TESTS_PASSED * 100 / TOTAL_TESTS))
    
    if [ $TESTS_FAILED -eq 0 ]; then
        echo -e "${GREEN}🎉 All tests passed! Migration setup is working perfectly.${NC}"
    elif [ $SUCCESS_RATE -ge 80 ]; then
        echo -e "${YELLOW}⚠️  Most tests passed ($SUCCESS_RATE%). Check failed tests above.${NC}"
    else
        echo -e "${RED}❌ Multiple tests failed ($SUCCESS_RATE% success rate). Please review the setup.${NC}"
    fi
    
    echo ""
    echo -e "${BLUE}Next Steps:${NC}"
    if [ $TESTS_FAILED -eq 0 ]; then
        echo "✅ Your migration environment is ready!"
        echo "✅ You can now export your Shopify data and run the migration"
        echo "✅ Access WordPress at: http://localhost:8080"
        echo "✅ Access admin at: http://localhost:8080/wp-admin (admin/admin123)"
    else
        echo "🔧 Fix the failed tests before proceeding"
        echo "📋 Check the logs for detailed error information"
        echo "🔄 Run './start_migration.sh' again if needed"
    fi
}

# Main execution
main() {
    # Check if we're in the right directory
    if [ ! -f "docker-compose.yml" ]; then
        echo -e "${RED}Error: Please run this script from the shopify-to-wordpress-migration directory${NC}"
        exit 1
    fi
    
    run_comprehensive_test
    show_test_results
}

# Run main function
main
