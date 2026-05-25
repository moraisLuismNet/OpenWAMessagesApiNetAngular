# OpenWAMessagesAngular

Angular 20 frontend for the OpenWAMessages system. Provides a dashboard for managing WhatsApp messages through the OpenWA gateway.

## Features

- **Authentication**: JWT-based login and registration with role-based access (Admin / Operator / Viewer)
- **Messages Dashboard**: View all messages (admin) or messages sent to you (non-admin) with status filtering
- **Message Sending**: Compose and send WhatsApp messages via the OpenWA gateway (admin only)
- **User Management**: CRUD operations for system users (admin only)
- **Audit Logs**: Track all entity changes with expandable diff view (admin only)
- **QR Code Linking**: Generate QR codes to link WhatsApp Web sessions
- **Role-based UI**: Menu items and features adapt to the user's role
- **Responsive Layout**: Sidebar navigation with header, works on desktop and tablet

## Prerequisites

- Node.js 18+ and npm
- Angular CLI 20
- [OpenWAMessagesApiNet](https://github.com/moraisLuismNet/OpenWAMessagesApiNet) backend running on `http://localhost:5035`
- [OpenWA](https://github.com/rmyndharis/OpenWA) Docker gateway running on `http://localhost:2785`

## Installation

```bash
npm install
```

## Development Server

```bash
npm start
```

Navigate to `http://localhost:4200/`. The application will automatically reload if you change any of the source files.

## Build

```bash
npm run build
```

The build artifacts will be stored in the `dist/` directory.

## Project Structure

```
src/
├── app/
│   ├── core/                       # Singleton services, guards, models, interceptors
│   │   ├── guards/                 # authGuard, roleGuard
│   │   ├── interceptors/           # authInterceptor, errorInterceptor
│   │   ├── models/                 # User, Message, AuditLog, PagedResult interfaces
│   │   └── services/               # AuthService, TicketService, UserService, AuditLogService
│   ├── features/                   # Feature modules (lazy-loaded)
│   │   ├── auth/                   # LoginComponent, RegisterComponent
│   │   ├── messages/               # MessagesListComponent, MessageCreateComponent
│   │   ├── users/                  # UsersListComponent
│   │   └── audit-logs/            # AuditLogsListComponent
│   ├── shared/                     # Shared components & layouts
│   │   ├── components/             # SidebarComponent, HeaderComponent, PaginationComponent
│   │   └── layouts/               # MainLayoutComponent (sidebar + header + router-outlet)
│   ├── app.component.ts            # Root component (<router-outlet>)
│   ├── app.config.ts               # Application config (providers, routes, HTTP interceptors)
│   └── app.routes.ts               # Root routing (auth guard + lazy-loading)
├── environments/
│   ├── environment.ts              # Development (apiUrl: http://localhost:5035/api)
│   └── environment.prod.ts         # Production (apiUrl: /api)
├── index.html                      # Entry HTML
├── styles.css                      # Global styles with CSS design tokens
├── angular.json                    # Angular workspace config
└── package.json                    # Dependencies & scripts
```

## Routing

| Path | Component | Guard | Role |
|------|-----------|-------|------|
| `/auth/login` | LoginComponent | — | Public |
| `/auth/register` | RegisterComponent | — | Public |
| `/messages` | MessagesListComponent | authGuard | Any authenticated |
| `/messages/new` | MessageCreateComponent | authGuard + roleGuard | Admin |
| `/users` | UsersListComponent | authGuard + roleGuard | Admin |
| `/audit-logs` | AuditLogsListComponent | authGuard + roleGuard | Admin |

## Services

| Service | Endpoint | Key Methods |
|---------|----------|-------------|
| **AuthService** | `/api/auth` | login(), register(), logout(), isAdmin(), isOperator(), getToken() |
| **TicketService** | `/api/messages` | getMessages(), getMyMessages(), createMessage(), updateMessageStatus(), deleteMessage() |
| **UserService** | `/api/users` | getUsers(), getUserByEmail() |
| **AuditLogService** | `/api/auditlogs` | getAll(), getByEntity() |

## HTTP Interceptors

- **authInterceptor**: Automatically attaches `Authorization: Bearer <token>` to all outgoing requests
- **errorInterceptor**: Catches HTTP errors and translates them (401 → redirect to login, 403 → permission denied, 404 → not found, 500 → server error)

## Role-based Behavior

| Feature | Admin | Operator | Viewer |
|---------|-------|----------|--------|
| See all messages | ✓ | — | — |
| See own messages | ✓ | ✓ | ✓ |
| Send messages | ✓ | — | — |
| Manage users | ✓ | — | — |
| View audit logs | ✓ | — | — |
| Get QR code | ✓ | — | — |
| Status filter | ✓ | — | — |
| New Message button | ✓ | — | — |

## API Configuration

Update the API URL in `src/environments/environment.ts`:

```typescript
export const environment = {
  production: false,
  apiUrl: 'http://localhost:5035/api'
};
```

For production, set the URL to your deployed API endpoint in `environment.prod.ts`.

## Technologies

- **Angular 20** — Standalone Components (no NgModules)
- **TypeScript 5.8**
- **RxJS 7.8** — Observables, BehaviorSubject for auth state
- **Angular Router** — Lazy-loaded routes, guards (canActivate)
- **Angular Forms** — Reactive forms with validation
- **CSS Custom Properties** — Design token system (colors, shadows, spacing, typography)
- **Karma + Jasmine** — Unit testing

## Backend

The backend for this project is [OpenWAMessagesApiNet](https://github.com/moraisLuismNet/OpenWAMessagesApiNet).

## Screenshots

| | | |
| :---: | :---: | :---: |
| <kbd><img src="img/01.png" width="40%" height="90%" alt="OpenWAMessagesAngular_01"></kbd> | <kbd><img src="img/02.png" width="40%" height="90%" alt="OpenWAMessagesAngular_02"></kbd> | <kbd><img src="img/03.png" width="90%" height="90%" alt="OpenWAMessagesAngular_03"></kbd> |
| <kbd><img src="img/04.png" width="90%" height="90%" alt="OpenWAMessagesAngular_04"></kbd> | <kbd><img src="img/05.png" width="110%" height="90%" alt="OpenWAMessagesAngular_05"></kbd> | <kbd><img src="img/06.png" width="110%" height="90%" alt="OpenWAMessagesAngular_06"></kbd> |
| <kbd><img src="img/07.png" width="90%" height="90%" alt="OpenWAMessagesAngular_07"></kbd> 

[DeepWiki moraisLuismNet/OpenWAMessagesAngular](https://deepwiki.com/moraisLuismNet/OpenWAMessagesAngular)
