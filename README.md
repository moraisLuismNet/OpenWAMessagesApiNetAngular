# OpenWAMessagesApiNetAngular

[![.NET](https://img.shields.io/badge/.NET-8.0-512BD4)](https://dotnet.microsoft.com/download/dotnet/8.0)
[![Angular](https://img.shields.io/badge/Angular-20.0.0-DD0031)](https://angular.dev/)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

A full-stack WhatsApp messaging application combining a **.NET 8 Web API** (Clean Architecture), an **Angular 20 dashboard**, and an **OpenWA** WhatsApp gateway — all orchestrated via Docker Compose.

---

## Architecture Overview

```
┌─────────────────────┐       ┌──────────────────────┐       ┌──────────────────┐
│  Angular 20 (nginx) │  /api │  .NET 8 Web API      │  /api │  OpenWA Gateway  │
│  http://localhost   │─────▶ │  http://localhost    │─────▶│  http://host     │
│  :4200              │       │  :5265               │       │  :2785           │
└─────────────────────┘       └──────────┬───────────┘       └──────────────────┘
                                         │
                                         ▼
                               ┌──────────────────┐
                               │  SQL Server 2022 │
                               │  port 1433       │
                               └──────────────────┘
```

All components run as Docker containers. The Angular app uses nginx to proxy `/api/` and `/Uploads/` requests to the .NET API, which in turn communicates with the OpenWA gateway for WhatsApp operations.

---

## Key Features

### Customer Experience
- Send WhatsApp messages to any phone number via a web dashboard
- Track message status (Pending, Sent, Failed) with timestamps
- View and filter messages by status — all messages (admin) or your own (operator/viewer)

### Administration & Management
- **User management**: Create, update, delete users with role assignment (Admin, Operator, Viewer)
- **Audit logs**: Automatic tracking of all entity changes with expandable diff view (old values vs new values)
- **Role-based access**: Menu items, features, and API endpoints adapt to the user's role

### System Features
- **WhatsApp session linking**: QR code generation for WhatsApp Web linking — auto-detects linked, initializing, and scanned states
- **Automatic session recovery**: Never disconnects an active WhatsApp device — safe retry when session is in transient states
- **Multi-database support**: SQL Server, MySQL, PostgreSQL, SQLite, or MongoDB — switch with one config key
- **Structured logging**: Serilog with console output and rolling file appender
- **JWT authentication**: Secure token-based auth with configurable expiration
- **Dockerized**: Full stack runs in containers — one command to start everything

---

## Technology Stack

| Component | Technology |
|-----------|------------|
| **Frontend** | Angular 20.0.0, TypeScript 5.8, RxJS 7.8, Angular Router (lazy loading), Reactive Forms, CSS Custom Properties |
| **Backend** | .NET 8.0, ASP.NET Core 8.0 Web API, Clean Architecture |
| **ORM** | Entity Framework Core 8.0, MongoDB Driver 2.25 |
| **API Documentation** | Swashbuckle / Swagger |
| **Validation** | FluentValidation 11.9 |
| **Auth** | JWT Bearer, BCrypt.Net-Next |
| **Logging** | Serilog (Console + File) |
| **Testing** | xUnit, Moq, FluentAssertions |
| **WhatsApp Gateway** | [OpenWA](https://github.com/rmyndharis/OpenWA) (WhatsApp Web.js) |
| **Database** | SQL Server 2022 (default), also supports MySQL, PostgreSQL, SQLite, MongoDB |
| **Container Runtime** | Docker Compose |
| **Reverse Proxy** | nginx (inside Angular container) |

---

## Project Structure

```
OpenWAMessagesApiNetAngular/
├── OpenWAMessagesAngular/           # Angular 20 frontend
│   ├── src/app/
│   │   ├── core/                    # Guards, interceptors, models, services
│   │   │   ├── guards/              # authGuard, roleGuard
│   │   │   ├── interceptors/        # authInterceptor, errorInterceptor
│   │   │   ├── models/              # User, Message, AuditLog interfaces
│   │   │   └── services/            # AuthService, TicketService, UserService, AuditLogService
│   │   ├── features/                # Lazy-loaded feature modules
│   │   │   ├── auth/                # LoginComponent, RegisterComponent
│   │   │   ├── messages/            # MessagesListComponent, MessageCreateComponent
│   │   │   ├── users/               # UsersListComponent
│   │   │   ├── audit-logs/          # AuditLogsListComponent
│   │   │   └── team/                # TeamListComponent
│   │   └── shared/                  # SidebarComponent, HeaderComponent, PaginationComponent, MainLayoutComponent
│   ├── nginx.conf                   # Reverse proxy config (/api/ → API container)
│   └── Dockerfile
│
├── OpenWAMessagesApiNet/            # .NET 8 Clean Architecture backend
│   ├── OpenWAMessagesApiNet.Api/           # ASP.NET Core Web API (Controllers, Middleware)
│   ├── OpenWAMessagesApiNet.Application/   # Business logic (DTOs, Services, Validators)
│   ├── OpenWAMessagesApiNet.Domain/        # Core domain (Entities, Enums, Interfaces)
│   ├── OpenWAMessagesApiNet.Infrastructure/ # Data access (EF + MongoDB), Auth, Providers
│   ├── OpenWAMessagesApiNet.UnitTests/     # Unit tests (xUnit + Moq)
│   ├── OpenWAMessagesApiNet.IntegrationTests/ # Integration tests (WebApplicationFactory)
│   └── Dockerfile
│
├── OpenWA/                          # OpenWA WhatsApp gateway (git submodule / clone)
│   └── docker-compose.yml           # OpenWA + PostgreSQL + Redis + MinIO (profiles)
│
├── docker-compose.yml               # Main orchestration: API + Angular + SQL Server
├── start.sh                         # One-command startup script
└── package.json                     # Root convenience scripts
```

---

## Getting Started

### Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (with Docker Compose v2)
- [Git](https://git-scm.com/)
- 4+ GB RAM allocated to Docker

### Quick Start (Docker)

```bash
# Clone the repository
git clone https://github.com/moraisLuismNet/OpenWAMessagesApiNetAngular.git
cd OpenWAMessagesApiNetAngular

# Start everything (OpenWA + SQL Server + API + Angular)
./start.sh
```

The `start.sh` script will:
1. Auto-clone [OpenWA](https://github.com/rmyndharis/OpenWA) if not found locally
2. Start OpenWA Docker containers (API on port `2785`, Dashboard on port `2886`)
3. Start the main Docker Compose stack (SQL Server + .NET API + Angular)
4. Wait for the API to become healthy
5. Open the Angular app in your browser at `http://localhost:4200`

### Development Commands

#### Backend

```bash
# Navigate to backend
cd OpenWAMessagesApiNet

# Run directly with dotnet (requires .NET 8 SDK + database)
dotnet run --project OpenWAMessagesApiNet.Api --urls http://localhost:5035

# Run tests
dotnet test OpenWAMessagesApiNet.UnitTests
dotnet test OpenWAMessagesApiNet.IntegrationTests
```

#### Frontend

```bash
# Navigate to frontend
cd OpenWAMessagesAngular

# Install dependencies
npm install --legacy-peer-deps

# Start dev server (proxies /api to localhost:5035)
npm start

# Build for production
npm run build
```

### Docker Commands

```bash
# Start all containers (from project root)
docker compose up -d

# Start with rebuild
docker compose up -d --build

# View logs
docker compose logs -f

# Stop all containers
docker compose down

# Stop and clean volumes (destroys database data)
docker compose down -v
```

---

## API Endpoints

### Auth (`/api/auth`) — Public

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/api/auth/login` | Anonymous | Login with email + password |
| POST | `/api/auth/register` | Anonymous | Register a new user |
| GET | `/api/auth/qr/{sessionId}` | Admin | Get QR image to link WhatsApp session |

### Messages (`/api/messages`) — Authenticated

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/messages` | Admin | List all messages (paginated) |
| GET | `/api/messages/my` | Any | Get current user's messages |
| GET | `/api/messages/{id}` | Any | Get a single message |
| POST | `/api/messages` | Any | Create and send a WhatsApp message |
| PUT | `/api/messages/{id}/status` | Admin | Update message status |
| DELETE | `/api/messages/{id}` | Admin | Delete a message |

### Users (`/api/users`) — Admin only

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/users` | List all users (paginated) |
| GET | `/api/users/{email}` | Get user by email |
| POST | `/api/users` | Create a new user |
| PUT | `/api/users/{email}` | Update a user |
| DELETE | `/api/users/{email}` | Delete a user |

### Audit Logs (`/api/auditlogs`) — Admin only

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/auditlogs` | List all audit logs |
| GET | `/api/auditlogs/{id}` | Get audit log by ID |
| GET | `/api/auditlogs/entity/{entityName}/{entityId}` | Get logs for a specific entity |

---

## Configuration

### Database Provider

Edit `OpenWAMessagesApiNet.Api/appsettings.json`:

```json
"DatabaseProvider": "SqlServer",   // or MySql, PostgreSql, SQLite, MongoDB
"ConnectionStrings": {
  "SqlServer": "Server=...;Database=OpenWAMessagesDb;...",
  "SQLite": "Data Source=OpenWAMessagesDb.db"
}
```

### Environment Variables (Docker)

Override any setting at container runtime via `docker-compose.yml`:

```yaml
environment:
  - ConnectionStrings__SqlServer=Server=sqlserver;Database=OpenWAMessagesDb;...
  - WhatsAppProviders__OpenWA__BaseUrl=http://host.docker.internal:2785/api
  - WhatsAppProviders__OpenWA__ApiKey=owa_k1_...
```

### WhatsApp Provider

The default provider is [OpenWA](https://github.com/rmyndharis/OpenWA). Configuration:

- **Base URL**: `http://host.docker.internal:2785/api` (Docker host → OpenWA container)
- **Session ID**: `whatsapp-session-test123`
- **API Key**: Set via environment variable `WhatsAppProviders__OpenWA__ApiKey`

To link a WhatsApp device:
1. Open Swagger at `http://localhost:5265/swagger`
2. Call `GET /api/auth/qr/whatsapp-session-test123` (or navigate directly in browser)
3. Scan the QR code with WhatsApp (Menu → Linked Devices → Link a Device)
4. Once linked, the dashboard will show "WhatsApp connected" and messages can be sent

---

## Role-Based Access

| Feature | Admin | Operator | Viewer |
|---------|-------|----------|--------|
| View all messages | ✓ | — | — |
| View own messages | ✓ | ✓ | ✓ |
| Send messages | ✓ | ✓ | — |
| Manage users | ✓ | — | — |
| View audit logs | ✓ | — | — |
| Get QR code | ✓ | — | — |

---

## Screenshots

### Backend (Swagger)

<kbd><img src="OpenWAMessagesApiNet/img/01.png" width="90%" height="90%" alt="OpenWAMessagesApiNet_01"></kbd>

### Frontend

<kbd><img src="OpenWAMessagesAngular/img/01.png" width="30%" alt="OpenWAMessagesAngular_01"></kbd>
<kbd><img src="OpenWAMessagesAngular/img/02.png" width="30%" alt="OpenWAMessagesAngular_02"></kbd>
<kbd><img src="OpenWAMessagesAngular/img/03.png" width="30%" alt="OpenWAMessagesAngular_03"></kbd>
<kbd><img src="OpenWAMessagesAngular/img/04.png" width="30%" alt="OpenWAMessagesAngular_04"></kbd>
<kbd><img src="OpenWAMessagesAngular/img/05.png" width="30%" alt="OpenWAMessagesAngular_05"></kbd>
<kbd><img src="OpenWAMessagesAngular/img/06.png" width="30%" alt="OpenWAMessagesAngular_06"></kbd>
<kbd><img src="OpenWAMessagesAngular/img/07.png" width="30%" alt="OpenWAMessagesAngular_07"></kbd>

---

## Links

- [Frontend Documentation](OpenWAMessagesAngular/README.md)
- [Backend Documentation](OpenWAMessagesApiNet/README.md)
- [OpenWA Gateway](https://github.com/rmyndharis/OpenWA)
- [DeepWiki Project Page](https://deepwiki.com/moraisLuismNet/OpenWAMessagesApiNetAngular)

---

Developed by [moraisLuismNet](https://github.com/moraisLuismNet)
