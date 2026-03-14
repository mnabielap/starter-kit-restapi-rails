# 🚀 Starter Kit REST API - Ruby on Rails 8

[![Ruby Version](https://img.shields.io/badge/Ruby-3.4+-CC342D?style=flat&logo=ruby)](https://www.ruby-lang.org/en/)
[![Rails Version](https://img.shields.io/badge/Rails-8.1+-CC0000?style=flat&logo=rubyonrails)](https://rubyonrails.org/)
[![Database](https://img.shields.io/badge/PostgreSQL-15+-316192?style=flat&logo=postgresql)](https://www.postgresql.org/)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

A production-ready, feature-rich RESTful API starter kit built with **Ruby on Rails 8** (API-Only mode). 

This project is designed with a highly scalable architecture, utilizing **Service Objects** for business logic, **Pundit** for Role-Based Access Control, **Blueprinter** for fast JSON serialization, and fully automated **Python-based API testing**.

---

## ✨ Features

- **💎 Rails 8 API-Only**: Stripped down for maximum performance and JSON-only responses.
- **🐘 PostgreSQL**: Robust, relational database with native UUID primary keys.
- **🔐 Authentication**: Robust JWT implementation (Access & Refresh Tokens).
- **👮 Authorization (RBAC)**: Role-Based Access Control using Pundit (Admin vs. Standard Users).
- **🛡️ Security**: Password hashing (Bcrypt) and Strong Parameters.
- **📦 Service Object Pattern**: Clean separation of concerns (`app/services`). Skinny controllers, fat services!
- **🖨️ Fast JSON**: Elegant response formatting using the `blueprinter` gem.
- **📄 Native Pagination**: Bulletproof pagination using pure `ActiveRecord` limits and offsets.
- **🐳 Docker Ready**: Multi-stage, slim Docker builds with persistent volumes.
- **📧 Email Service**: Built-in ActionMailer support for verification and password resets.
- **🧪 Automated Testing**: No Postman needed! Includes a suite of Python scripts for full API lifecycle testing.

---

## 📂 Project Structure

```text
starter-kit-restapi-rails/
├── app/
│   ├── controllers/
│   │   ├── api/v1/             # API Endpoints (Auth, Users, Passwords)
│   │   └── concerns/           # Middlewares (Authenticable, ErrorHandler, Paginable)
│   ├── mailers/                # ActionMailer classes (UserMailer)
│   ├── models/                 # ActiveRecord Models (User, Token)
│   ├── policies/               # Pundit RBAC Rules (UserPolicy)
│   ├── serializers/            # Blueprinter JSON Formatters (UserSerializer)
│   └── services/               # Business Logic Layer (AuthService, UserService)
├── config/
│   ├── database.yml            # PostgreSQL Configuration
│   └── routes.rb               # API Route definitions
├── db/
│   ├── migrate/                # Database Migrations
│   └── seeds.rb                # Seed data (Initial Admin User)
├── lib/
│   └── json_web_token.rb       # JWT encoding/decoding utility
├── api_tests/                  # Python scripts for Automated API Testing
├── .env                        # Local Environment variables
├── .env.docker                 # Docker Environment variables
├── Dockerfile                  # Docker configuration for Rails
├── entrypoint.sh               # Docker entry script
└── README.md                   # Documentation
```

---

## ⚙️ Configuration

Copy the example environment file and configure it:

```bash
cp .env.example .env
```

**Key Variables (`.env`):**
```properties
PORT=3000
RAILS_ENV=development

# Database Credentials
DB_HOST=localhost
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=your_postgres_password
DB_NAME=starter_kit_rails_development

# JWT Secrets
JWT_SECRET=change_this_to_something_secure_for_local_dev
```

---

## 🏃‍♂️ Getting Started (Local Development)

If you prefer running the application directly on your host machine without Docker:

### Prerequisites
- **Ruby** (version 3.4+)
- **Ruby on Rails** (version 8.1+)
- **PostgreSQL** (running locally)
- **Python 3.x** (for testing scripts)

### 1. Install Dependencies
```bash
bundle install
```

### 2. Setup the Database
This command will create the database, run the migrations, and seed the initial Admin user.
```bash
rails db:create db:migrate db:seed
```

### 3. Run the Server
```bash
rails server
```
*The server will start at `http://localhost:3000`.*

---

## 🐳 Docker Deployment (Recommended)

Running this project via Docker Compose is highly recommended for production or seamless local setup. However, below we provide the explicit **Manual Docker Orchestration** commands to help you understand how the network, volumes, and environment variables interact.

### 1. Create Network 🌐
Create a dedicated network so the Rails App and PostgreSQL Database can communicate.
```bash
docker network create restapi_rails_network
```

### 2. Create Persistent Volumes 📦
Create persistent storage for the Database and Media files so data survives container restarts.
```bash
# Volume for Postgres Data
docker volume create restapi_rails_postgres_data

# Volume for Application Media/Uploads (Mounted to storage/)
docker volume create restapi_rails_media_volume
```

### 3. Start Database (PostgreSQL) 🐘
Run the Postgres container attached to our network and volume.
```bash
docker run -d \
  --name restapi-rails-postgres \
  --network restapi_rails_network \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=mysecretpassword \
  -e POSTGRES_DB=starter_kit_rails_production \
  -v restapi_rails_postgres_data:/var/lib/postgresql/data \
  postgres:15-alpine
```

### 4. Build the Rails App Image 🏗
```bash
docker build -t restapi-rails-app .
```

### 5. Run the Rails App Container 🚀
Run the application container. We inject the `.env.docker` file and mount the media volume.

```bash
docker run -d -p 5005:5005 \
  --env-file .env.docker \
  --network restapi_rails_network \
  -v restapi_rails_media_volume:/usr/src/app/storage \
  --name restapi-rails-container \
  restapi-rails-app
```

### 6. Initialize the Production Database 🗄️
Run the migrations and seed the Admin user inside the running container (only needed on first setup):
```bash
docker exec -it restapi-rails-container bundle exec rails db:migrate db:seed
```

The API is now accessible at `http://localhost:5005`!

---

## 🛠 Docker Management Commands

Here are useful commands to manage your Docker containers and volumes:

#### 📜 View Logs (Melihat log dari kontainer yang berjalan)
See what's happening inside the container in real-time.
```bash
docker logs -f restapi-rails-container
```

#### 🛑 Stop Container (Menghentikan kontainer)
```bash
docker stop restapi-rails-container
```

#### ▶️ Start Container (Memulai kembali kontainer yang sudah ada)
Start a stopped container (data persists).
```bash
docker start restapi-rails-container
```

#### 🗑 Remove Container (Menghapus kontainer)
Removes the container instance (requires stopping the container first).
```bash
docker rm restapi-rails-container
```

#### 📦 List Volumes (Melihat daftar volume yang ada)
```bash
docker volume ls
```

#### ⚠️ Remove Volume (Menghapus volume)
**WARNING / PERHATIAN:** This deletes your database data permanently! (Ini akan menghapus data secara permanen!)
```bash
docker volume rm restapi_rails_postgres_data
```

---

## 🧪 API Testing (Automated)

Forget Postman! This project comes with a beautiful suite of **Python scripts** to test every single endpoint, handle dynamic token injection, and verify RBAC security. 

The scripts automatically handle token storage (`secrets.json`) and chain requests together seamlessly.

### Setup
1. Ensure Python 3 is installed.
2. If running via Docker, edit `api_tests/utils.py` and set `BASE_URL = "http://localhost:5005/v1"`. (If running locally, leave it as `http://localhost:3000/v1`).

### How to Run
Simply execute the Python files directly. **No arguments are needed!**

**1. Register a User (Saves token automatically):**
```bash
python api_tests/A1.auth_register.py
```

**2. Login as Admin (Crucial for User Management tests):**
```bash
python api_tests/A2.auth_login.py
```

**3. Test RBAC Security (Ensures standard users cannot hack Admin routes):**
```bash
python api_tests/T3.user_rbac_attack.py
```

**4. Get Users List (Tests Native Pagination):**
```bash
python api_tests/B2.user_get_all.py
```

---

## 📝 License

This project is licensed under the MIT License. Feel free to use it, modify it, and scale it! ❤️