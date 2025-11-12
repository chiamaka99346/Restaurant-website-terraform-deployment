# Namecheap DNS Configuration Guide

Complete guide for configuring DNS for your restaurant website deployment.

## 🌐 Overview

This guide walks you through setting up DNS records in Namecheap to point your domain `amakacloud.online` to your AWS EC2 instance.

## 📋 Prerequisites

- Domain registered with Namecheap (amakacloud.online)
- EC2 Elastic IP from Terraform deployment
- Access to Namecheap dashboard

## 🚀 Step-by-Step Configuration

### Step 1: Get Your EC2 Elastic IP

After running `terraform apply`, note the Elastic IP from the output:

```bash
cd terraform
terraform output ec2_public_ip
```

Example output: `3.234.56.78`

### Step 2: Log in to Namecheap

1. Go to https://www.namecheap.com/
2. Click "Sign In" (top right)
3. Enter your username and password

### Step 3: Navigate to Domain Management

1. Click on "Domain List" in the left sidebar
2. Find `amakacloud.online` in your domain list
3. Click the "Manage" button next to the domain

### Step 4: Access Advanced DNS

1. In the domain management page, click on the "Advanced DNS" tab
2. You'll see sections for:
   - Host Records
   - Mail Settings
   - Dynamic DNS
   - PremiumDNS

### Step 5: Configure Host Records

#### Remove Default Records (Optional)

If there are existing A records or CNAME records for `@` and `www`, you can delete them:
1. Click the trash icon next to each record
2. Confirm deletion

#### Add A Record for Root Domain

1. Click "+ ADD NEW RECORD" button
2. Configure:
   - **Type**: A Record
   - **Host**: @ (this represents your root domain)
   - **Value**: `<your-ec2-elastic-ip>` (e.g., 3.234.56.78)
   - **TTL**: Automatic (or 300 seconds)
3. Click the green checkmark (✓) to save

#### Add A Record for WWW Subdomain

1. Click "+ ADD NEW RECORD" button again
2. Configure:
   - **Type**: A Record
   - **Host**: www
   - **Value**: `<your-ec2-elastic-ip>` (same as above)
   - **TTL**: Automatic (or 300 seconds)
3. Click the green checkmark (✓) to save

### Step 6: Verify Configuration

Your DNS records should look like this:

| Type | Host | Value | TTL |
|------|------|-------|-----|
| A Record | @ | 3.234.56.78 | Automatic |
| A Record | www | 3.234.56.78 | Automatic |

*(Replace 3.234.56.78 with your actual Elastic IP)*

### Step 7: Save Changes

1. Scroll to the bottom of the page
2. Click "Save All Changes" button
3. Wait for confirmation message

## ⏱️ DNS Propagation

### What is DNS Propagation?

DNS propagation is the time it takes for DNS changes to be updated across all DNS servers worldwide.

### How Long Does It Take?

- **Typical time**: 5-15 minutes
- **Maximum time**: Up to 24-48 hours (rare)
- **Namecheap usually**: 10-30 minutes

### Check Propagation Status

Use these tools to verify DNS propagation:

**Online Tools:**
- https://www.whatsmydns.net/
- https://dnschecker.org/

**Command Line:**

Windows PowerShell:
```powershell
nslookup amakacloud.online
nslookup www.amakacloud.online
```

Linux/Mac:
```bash
dig amakacloud.online
dig www.amakacloud.online

# Or
host amakacloud.online
host www.amakacloud.online
```

Expected output:
```
amakacloud.online has address 3.234.56.78
www.amakacloud.online has address 3.234.56.78
```

## 🔧 Troubleshooting

### DNS Not Resolving

**Problem**: `nslookup` returns "Non-existent domain" or no address.

**Solutions**:
1. Wait longer (propagation can take time)
2. Clear your local DNS cache:
   ```powershell
   ipconfig /flushdns
   ```
3. Try a different DNS server:
   ```powershell
   nslookup amakacloud.online 8.8.8.8
   ```
4. Verify records in Namecheap dashboard

### Wrong IP Address

**Problem**: DNS resolves to wrong IP address.

**Solutions**:
1. Double-check A records in Namecheap
2. Ensure no conflicting CNAME records
3. Clear DNS cache and test again
4. Wait for propagation to complete

### SSL Certificate Fails

**Problem**: Let's Encrypt can't obtain certificate.

**Reasons**:
- DNS not propagated yet
- Wrong IP address in A record
- Ports 80/443 not open on EC2

**Solutions**:
1. Verify DNS resolves correctly:
   ```bash
   nslookup amakacloud.online
   ```
2. Test port 80 accessibility:
   ```bash
   telnet amakacloud.online 80
   ```
3. Check Security Group allows inbound 80/443
4. Wait and retry SSL setup

## 📊 Advanced Configuration (Optional)

### Add More Subdomains

To add additional subdomains (e.g., blog.amakacloud.online):

1. Click "+ ADD NEW RECORD"
2. Configure:
   - **Type**: A Record
   - **Host**: blog
   - **Value**: `<your-ec2-elastic-ip>`
   - **TTL**: Automatic
3. Save

### Email Configuration (Optional)

If you want email forwarding:

1. In Advanced DNS, go to "Mail Settings"
2. Select "Custom MX"
3. Add your mail server records
4. Or use Namecheap email forwarding

### DNSSEC (Optional)

To enable DNSSEC security:

1. Go to Advanced DNS
2. Scroll to "DNSSEC" section
3. Click "Enable DNSSEC"
4. Follow instructions

## 🔐 Security Best Practices

### 1. Enable Two-Factor Authentication

Protect your Namecheap account:
1. Go to Profile → Security
2. Enable 2FA
3. Use authenticator app (Google Authenticator, Authy)

### 2. Domain Lock

Prevent unauthorized domain transfers:
1. In Domain List, check "Domain Lock" is enabled
2. If not, enable it

### 3. WhoisGuard

Protect your personal information:
1. Namecheap usually includes free WhoisGuard
2. Ensure it's activated in Domain List

### 4. Regular Monitoring

- Check your domain regularly
- Enable domain expiration reminders
- Review DNS records periodically

## 📱 Mobile Configuration

You can also manage DNS from Namecheap mobile app:
1. Download "Namecheap" app (iOS/Android)
2. Log in
3. Navigate to Domain List → Manage → Advanced DNS
4. Add/edit records

## 🆘 Need Help?

### Namecheap Support

- **Live Chat**: Available 24/7 at namecheap.com
- **Knowledgebase**: https://www.namecheap.com/support/knowledgebase/
- **Support Ticket**: Submit through your account

### Common Issues & Solutions

| Issue | Solution |
|-------|----------|
| Can't log in | Reset password via email |
| Domain locked | Contact Namecheap support |
| DNS not updating | Check for typos, wait for propagation |
| SSL not working | Verify DNS resolves, check ports 80/443 |

## ✅ Verification Checklist

Before proceeding with deployment:

- [ ] A record for @ pointing to EC2 IP
- [ ] A record for www pointing to EC2 IP
- [ ] DNS propagated (nslookup works)
- [ ] Domain resolves correctly
- [ ] No conflicting records
- [ ] TTL set appropriately
- [ ] Changes saved in Namecheap

## 🎯 Quick Reference

### Your DNS Configuration

```
Domain: amakacloud.online
EC2 IP: <your-elastic-ip>

DNS Records:
@ (root)    → A Record → <your-elastic-ip>
www         → A Record → <your-elastic-ip>
```

### Key Commands

```bash
# Check DNS
nslookup amakacloud.online

# Flush DNS cache
ipconfig /flushdns

# Test with Google DNS
nslookup amakacloud.online 8.8.8.8

# Ping domain
ping amakacloud.online
```

## 📚 Additional Resources

- [Namecheap DNS FAQ](https://www.namecheap.com/support/knowledgebase/category/10193/dns-faq/)
- [How to Create A Record](https://www.namecheap.com/support/knowledgebase/article.aspx/319/2237/how-can-i-set-up-an-a-address-record-for-my-domain/)
- [DNS Propagation Checker](https://www.whatsmydns.net/)

---

**Next Steps**: Once DNS is configured and propagated, proceed with EC2 setup and Jenkins deployment as per README.md.
