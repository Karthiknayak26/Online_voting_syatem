# 🗳️ Online Voting System

A web-based online voting demo built with **PHP 8.2, Apache, MariaDB, no framework**, designed for student council / campus elections.

**Live Demo:** [https://online-voting-syatem.onrender.com](https://online-voting-syatem.onrender.com)

> **Demo Note:** When hosted on Render's free tier, the container filesystem resets on sleep/restart, so the MariaDB database re-seeds from `database/schema.sql` and votes reset to zero.

## ✨ Features

### 🔐 Authentication & Verification
- **Phone + OTP Voter Login**: 6-digit OTP login with 5-minute expiry, 5-attempt lockout, and single-use code invalidation after verification.
- **Fast2SMS OTP API Integration**: Configurable via environment variables (`FAST2SMS_KEY`, `FAST2SMS_OTP_ID`), plus a configurable `DEMO_PHONE` environment variable (defaults to `9000000001`, or `off` to disable) for demo access.
- **Admin Voter Verification**: Newly registered voters start unverified (`verify = 'no'`) until approved by an admin.
- **Ballot Status Tracking**: Tracks `not voted` / `voted` status per voter record in the database.

### 👥 User & Election Management
- **Voter Registration**: Registration form inserting into the `register` table (`email`, `usn`, `password`, `phone`).
- **Admin Panel**: Manage positions, candidates (with symbols), voting schedule, voter approvals, phone-change requests, and results.
- **Result Charts**: Election result visualization using Chart.js.

## ⚠️ Known Security Limitations (Not Production-Hardened)

This project is a portfolio/academic demo and **should not be considered secure for real elections**:
- **Double voting via form re-submission**: `voting/cal_vote.php` checks session status (`$_SESSION['status'] == "voted"`) and ends with `$_SESSION['status'] == "voted";` (a comparison rather than an assignment), so re-posting the ballot form can count duplicate votes.
- **No CSRF protection**: Forms across the voter and admin panels do not use CSRF tokens.
- **Plain-text admin password comparison**: `voting/admin/admin_welcome.php` compares the admin password in plain text against the `admin` table.
- **Direct SQL interpolation**: Most queries outside the voter phone lookup (`voting/includes/voter_login_data.php`) interpolate `POST`/`GET` values directly without prepared statements.

## 🛠️ Tech Stack

`PHP 8.2, Apache, MariaDB, no framework` (plus HTML5, CSS3, JavaScript, Chart.js, Font Awesome)

## 🚀 Running with Docker (Render / Local)

1. Build and run from `Online_Voting_System/`:
   ```bash
   docker build -t online-voting-system .
   docker run -p 8080:80 online-voting-system
   ```
2. Optional environment variables:
   - `DEMO_PHONE`: Defaults to `9000000001` (shows the OTP on-screen for that demo number only). Set to `off` to disable on-screen demo OTPs.
   - `FAST2SMS_KEY`: Fast2SMS API key for real SMS delivery.
   - `FAST2SMS_OTP_ID`: 10-character Smart OTP template ID from Fast2SMS.

## 🧪 Demo Credentials

- **Voter Login** (`/voting/`): Phone `9000000001` (the 6-digit OTP is displayed on the OTP verification page when `DEMO_PHONE` is enabled)
- **Admin Login** (`/voting/admin/`): `admin@example.com` / `demo1234`

## 📁 Project Structure

```text
Online_Voting_System/
├── database/
│   └── schema.sql                  # Demo database schema & seed data
├── voting/
│   ├── admin/                      # Admin panel (candidates, positions, voters, results)
│   ├── css/                        # Stylesheets
│   ├── js/                         # Client scripts & Chart.js
│   ├── includes/
│   │   ├── config.php              # Env lookup & Fast2SMS OTP API helper
│   │   └── voter_login_data.php    # Phone lookup, OTP generation, demo/SMS gating
│   ├── otpform.php                 # OTP entry page
│   ├── voting-system.php           # OTP verification & voter dashboard
│   ├── ballet.php                  # Ballot UI
│   ├── cal_vote.php                # Vote submission handler
│   ├── registration.php            # Voter registration form
│   └── index.php                   # Voter login
├── Dockerfile                      # PHP 8.2 + Apache + MariaDB container
├── docker-entrypoint.sh            # Starts MariaDB, seeds schema.sql, runs Apache
└── index.html                      # Landing page
```
