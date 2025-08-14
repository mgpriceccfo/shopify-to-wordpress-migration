# 🚀 Shopify to WordPress Migration Tool

An automated solution for migrating your Shopify store to WordPress/WooCommerce with minimal manual work.

## 🎯 What This Tool Does

This automation tool handles 80% of the migration process automatically:

✅ **Automated Setup:**
- Local WordPress environment with Docker
- WooCommerce installation and configuration
- Essential migration plugins
- Database setup

✅ **Data Migration:**
- Shopify product export and conversion
- WooCommerce-compatible CSV generation
- Image migration preparation
- SEO redirect rules generation

✅ **WordPress Configuration:**
- WooCommerce basic setup
- Plugin installation (WP All Import, Redirection)
- Admin user creation
- Database optimization

## 🛠️ Prerequisites

- Docker and Docker Compose installed
- Python 3.7+ with pip
- At least 2GB free disk space
- Internet connection for downloads

## 🚀 Quick Start

### 1. Run the Automated Setup

```bash
cd shopify-to-wordpress-migration
./start_migration.sh
```

This single command will:
- Check system requirements
- Install Python dependencies
- Start WordPress environment
- Set up WooCommerce
- Run migration preparation tools

### 2. Access Your Local WordPress Site

After setup completes:

- **WordPress Site:** http://localhost:8080
- **Admin Panel:** http://localhost:8080/wp-admin
  - Username: `admin`
  - Password: `admin123`
- **phpMyAdmin:** http://localhost:8081
  - Username: `root`
  - Password: `rootpassword123`

## 📊 Migration Process

### Phase 1: Shopify Data Export (Manual)

1. **Products & Inventory:**
   ```
   Shopify Admin → Products → Export → CSV format
   ```

2. **Customer Data:**
   ```
   Shopify Admin → Customers → Export → CSV format
   ```

3. **Blog Posts:**
   ```
   Use Exponent app or manual export
   ```

### Phase 2: Automated Conversion

The tool automatically:
- Converts Shopify CSV to WooCommerce format
- Generates import-ready CSV files
- Creates SEO redirect rules
- Prepares image migration scripts

### Phase 3: WordPress Import

1. **Import Products:**
   ```
   WooCommerce → Products → Import
   Upload: shopify-data/woocommerce_import.csv
   ```

2. **Apply Redirects:**
   ```
   Copy rules from: shopify-data/redirects.txt
   Add to .htaccess or Redirection plugin
   ```

## 📁 Project Structure

```
shopify-to-wordpress-migration/
├── docker-compose.yml              # WordPress environment
├── start_migration.sh              # Main automation script
├── README.md                       # This file
├── migration-tools/
│   ├── shopify_to_wordpress_migrator.py  # Main migration tool
│   ├── migration_config.json       # Configuration file
│   ├── requirements.txt            # Python dependencies
│   └── venv/                       # Python virtual environment
├── wordpress-local/                # WordPress files
└── shopify-data/                   # Generated migration files
    ├── products.json               # Converted product data
    ├── woocommerce_import.csv      # WooCommerce import file
    └── redirects.txt               # SEO redirect rules
```

## ⚙️ Configuration

### Shopify API Setup (Optional)

For live data export, update `migration-tools/migration_config.json`:

```json
{
  "shopify": {
    "store_url": "your-store.myshopify.com",
    "api_key": "your_api_key_here",
    "api_secret": "your_api_secret_here",
    "access_token": "your_access_token_here"
  }
}
```

### WPMU DEV Plugins

The tool prepares for WPMU DEV plugins:
- Smush Pro (Image optimization)
- Hummingbird Pro (Speed optimization)
- Defender Pro (Security)
- Snapshot Pro (Backups)

*Note: Requires WPMU DEV membership*

## 🔧 Manual Steps Still Required

### 1. Theme Setup
- Choose and install WordPress theme
- Customize design to match Shopify store
- Set up menus and widgets

### 2. Payment Gateways
- Configure Stripe, PayPal, or other processors
- Test payment processing

### 3. Shipping Configuration
- Set up shipping zones and rates
- Configure tax settings

### 4. Live Deployment
- Choose hosting provider
- Migrate from local to live server
- Update DNS and SSL

## 🚨 Troubleshooting

### WordPress Won't Start
```bash
# Stop and restart containers
docker-compose down
docker-compose up -d

# Check container status
docker-compose ps
```

### Migration Tool Errors
```bash
# Check logs
cat migration-tools/migration.log

# Restart with clean environment
docker-compose down -v
./start_migration.sh
```

### Port Conflicts
If ports 8080 or 8081 are in use, edit `docker-compose.yml`:
```yaml
ports:
  - "8082:80"  # Change 8080 to 8082
```

## 📈 Performance Optimization

### After Migration:
1. **Install Caching Plugin:** WP Rocket or W3 Total Cache
2. **Optimize Images:** Use Smush Pro or similar
3. **CDN Setup:** Cloudflare or MaxCDN
4. **Database Cleanup:** WP-Optimize plugin

## 🔒 Security Checklist

- [ ] Change default admin password
- [ ] Install security plugin (Defender Pro)
- [ ] Enable SSL certificate
- [ ] Set up regular backups
- [ ] Update all plugins and themes

## 📞 Support

### Common Issues:
- **Docker not starting:** Check Docker Desktop is running
- **Permission errors:** Run with `sudo` if needed
- **Python errors:** Ensure Python 3.7+ is installed

### Generated Files:
- `migration.log` - Detailed migration log
- `woocommerce_import.csv` - Product import file
- `redirects.txt` - SEO redirect rules

## 🎉 Success Checklist

- [ ] WordPress accessible at localhost:8080
- [ ] WooCommerce installed and activated
- [ ] Sample products imported successfully
- [ ] Admin panel accessible
- [ ] Migration tools generated CSV files
- [ ] Redirect rules created

## 🚀 Next Steps After Local Setup

1. **Export Real Shopify Data**
2. **Update Configuration with API Keys**
3. **Run Migration with Real Data**
4. **Choose and Configure Theme**
5. **Set Up Payment Processing**
6. **Configure Shipping and Taxes**
7. **Deploy to Live Hosting**
8. **Set Up Domain and SSL**

---

**Time Estimate:** 
- Automated setup: 10-15 minutes
- Complete migration: 1-4 weeks (depending on store size)

**Need Help?** Check the migration.log file for detailed information about each step.
