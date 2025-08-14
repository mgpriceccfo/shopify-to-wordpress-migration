#!/usr/bin/env python3
"""
Shopify to WordPress/WooCommerce Migration Tool
Automates the migration process from Shopify to WordPress
"""

import os
import csv
import json
import requests
import pandas as pd
from urllib.parse import urlparse
from pathlib import Path
import logging
from datetime import datetime

class ShopifyToWordPressMigrator:
    def __init__(self, config_file="migration_config.json"):
        self.setup_logging()
        self.config = self.load_config(config_file)
        self.shopify_data = {}
        self.wordpress_data = {}
        
    def setup_logging(self):
        """Set up logging for the migration process"""
        logging.basicConfig(
            level=logging.INFO,
            format='%(asctime)s - %(levelname)s - %(message)s',
            handlers=[
                logging.FileHandler('migration.log'),
                logging.StreamHandler()
            ]
        )
        self.logger = logging.getLogger(__name__)
        
    def load_config(self, config_file):
        """Load migration configuration"""
        default_config = {
            "shopify": {
                "store_url": "",
                "api_key": "",
                "api_secret": "",
                "access_token": ""
            },
            "wordpress": {
                "url": "http://localhost:8080",
                "username": "admin",
                "password": "admin",
                "api_base": "/wp-json/wc/v3/"
            },
            "migration": {
                "batch_size": 50,
                "image_download": True,
                "create_redirects": True,
                "backup_before": True
            }
        }
        
        if os.path.exists(config_file):
            with open(config_file, 'r') as f:
                config = json.load(f)
        else:
            config = default_config
            with open(config_file, 'w') as f:
                json.dump(config, f, indent=2)
                
        return config
    
    def export_shopify_data(self):
        """Export data from Shopify (simulated for now)"""
        self.logger.info("Starting Shopify data export...")
        
        # Create sample data structure for testing
        sample_products = [
            {
                "id": "1",
                "title": "Sample Product 1",
                "body_html": "<p>This is a sample product description.</p>",
                "vendor": "Sample Vendor",
                "product_type": "Sample Type",
                "handle": "sample-product-1",
                "status": "active",
                "tags": "sample, test, product",
                "variants": [
                    {
                        "id": "1",
                        "title": "Default Title",
                        "price": "29.99",
                        "sku": "SAMPLE-001",
                        "inventory_quantity": 100
                    }
                ],
                "images": [
                    {
                        "src": "https://example.com/sample-image.jpg",
                        "alt": "Sample Product Image"
                    }
                ]
            }
        ]
        
        # Save sample data
        os.makedirs("../shopify-data", exist_ok=True)
        with open("../shopify-data/products.json", "w") as f:
            json.dump(sample_products, f, indent=2)
            
        self.logger.info("Shopify data export completed")
        return sample_products
    
    def convert_products_to_woocommerce(self, shopify_products):
        """Convert Shopify products to WooCommerce format"""
        self.logger.info("Converting products to WooCommerce format...")
        
        woocommerce_products = []
        
        for product in shopify_products:
            wc_product = {
                "name": product["title"],
                "type": "simple",
                "regular_price": product["variants"][0]["price"] if product["variants"] else "0",
                "description": product["body_html"],
                "short_description": product["body_html"][:100] + "..." if len(product["body_html"]) > 100 else product["body_html"],
                "sku": product["variants"][0]["sku"] if product["variants"] else "",
                "manage_stock": True,
                "stock_quantity": product["variants"][0]["inventory_quantity"] if product["variants"] else 0,
                "status": "publish" if product["status"] == "active" else "draft",
                "categories": [{"name": product["product_type"]}] if product["product_type"] else [],
                "tags": [{"name": tag.strip()} for tag in product["tags"].split(",") if tag.strip()],
                "images": [{"src": img["src"], "alt": img["alt"]} for img in product["images"]]
            }
            woocommerce_products.append(wc_product)
        
        # Save converted data
        with open("../shopify-data/woocommerce_products.json", "w") as f:
            json.dump(woocommerce_products, f, indent=2)
            
        self.logger.info(f"Converted {len(woocommerce_products)} products")
        return woocommerce_products
    
    def create_csv_import_file(self, woocommerce_products):
        """Create CSV file for WooCommerce import"""
        self.logger.info("Creating CSV import file...")
        
        csv_data = []
        for product in woocommerce_products:
            csv_row = {
                "Type": product["type"],
                "Name": product["name"],
                "Published": 1 if product["status"] == "publish" else 0,
                "Description": product["description"],
                "Short description": product["short_description"],
                "SKU": product["sku"],
                "Regular price": product["regular_price"],
                "Stock": product["stock_quantity"],
                "Categories": ", ".join([cat["name"] for cat in product["categories"]]),
                "Tags": ", ".join([tag["name"] for tag in product["tags"]]),
                "Images": ", ".join([img["src"] for img in product["images"]])
            }
            csv_data.append(csv_row)
        
        # Write CSV file
        csv_file = "../shopify-data/woocommerce_import.csv"
        with open(csv_file, "w", newline="", encoding="utf-8") as f:
            if csv_data:
                writer = csv.DictWriter(f, fieldnames=csv_data[0].keys())
                writer.writeheader()
                writer.writerows(csv_data)
        
        self.logger.info(f"CSV import file created: {csv_file}")
        return csv_file
    
    def generate_redirect_rules(self, shopify_products):
        """Generate 301 redirect rules for SEO"""
        self.logger.info("Generating redirect rules...")
        
        redirects = []
        for product in shopify_products:
            shopify_url = f"/products/{product['handle']}"
            wordpress_url = f"/product/{product['handle']}"
            redirects.append(f"Redirect 301 {shopify_url} {wordpress_url}")
        
        # Save redirect rules
        with open("../shopify-data/redirects.txt", "w") as f:
            f.write("# Shopify to WordPress Redirect Rules\n")
            f.write("# Add these to your .htaccess file\n\n")
            f.write("\n".join(redirects))
        
        self.logger.info(f"Generated {len(redirects)} redirect rules")
        return redirects
    
    def create_wordpress_setup_script(self):
        """Create script to set up WordPress with WooCommerce"""
        setup_script = """#!/bin/bash
# WordPress Setup Script for Shopify Migration

echo "Setting up WordPress for Shopify migration..."

# Wait for WordPress to be ready
sleep 30

# Install WP-CLI
curl -O https://raw.githubusercontent.com/wp-cli/wp-cli/v2.8.1/phar/wp-cli.phar
chmod +x wp-cli.phar
mv wp-cli.phar /usr/local/bin/wp

# Install and activate WooCommerce
wp plugin install woocommerce --activate --allow-root --path=/var/www/html

# Install useful plugins for migration
wp plugin install wp-all-import --activate --allow-root --path=/var/www/html
wp plugin install redirection --activate --allow-root --path=/var/www/html

# Set up basic WooCommerce settings
wp option update woocommerce_store_address "123 Migration Street" --allow-root --path=/var/www/html
wp option update woocommerce_store_city "Migration City" --allow-root --path=/var/www/html
wp option update woocommerce_default_country "US:CA" --allow-root --path=/var/www/html
wp option update woocommerce_currency "USD" --allow-root --path=/var/www/html

echo "WordPress setup completed!"
"""
        
        with open("wordpress_setup.sh", "w") as f:
            f.write(setup_script)
        
        os.chmod("wordpress_setup.sh", 0o755)
        self.logger.info("WordPress setup script created")
    
    def run_migration(self):
        """Run the complete migration process"""
        self.logger.info("Starting Shopify to WordPress migration...")
        
        try:
            # Step 1: Export Shopify data
            shopify_products = self.export_shopify_data()
            
            # Step 2: Convert to WooCommerce format
            woocommerce_products = self.convert_products_to_woocommerce(shopify_products)
            
            # Step 3: Create CSV import file
            csv_file = self.create_csv_import_file(woocommerce_products)
            
            # Step 4: Generate redirect rules
            redirects = self.generate_redirect_rules(shopify_products)
            
            # Step 5: Create WordPress setup script
            self.create_wordpress_setup_script()
            
            self.logger.info("Migration preparation completed successfully!")
            self.logger.info("Next steps:")
            self.logger.info("1. Start WordPress: docker-compose up -d")
            self.logger.info("2. Run setup script: docker exec shopify-wp-migration bash /var/www/html/wp-content/migration-tools/wordpress_setup.sh")
            self.logger.info("3. Import products using the CSV file created")
            self.logger.info("4. Apply redirect rules to your live site")
            
        except Exception as e:
            self.logger.error(f"Migration failed: {str(e)}")
            raise

if __name__ == "__main__":
    migrator = ShopifyToWordPressMigrator()
    migrator.run_migration()
