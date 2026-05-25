import { Routes } from '@angular/router';
import { MainLayoutComponent } from '../../shared/layouts/main-layout/main-layout.component';
import { MessagesListComponent } from '../messages/messages-list/messages-list.component';
import { roleGuard } from '../../core/guards/role.guard';

export const MAIN_ROUTES: Routes = [
  {
    path: '',
    component: MainLayoutComponent,
    children: [
      {
        path: 'messages',
        component: MessagesListComponent
      },
      {
        path: 'messages/new',
        loadComponent: () => import('../messages/message-create/message-create.component').then(m => m.MessageCreateComponent),
        canActivate: [roleGuard],
        data: { roles: ['Admin'] }
      },
      {
        path: 'users',
        loadComponent: () => import('../users/users-list/users-list.component').then(m => m.UsersListComponent),
        canActivate: [roleGuard],
        data: { roles: ['Admin'] }
      },
      {
        path: 'audit-logs',
        loadComponent: () => import('../audit-logs/audit-logs-list/audit-logs-list.component').then(m => m.AuditLogsListComponent),
        canActivate: [roleGuard],
        data: { roles: ['Admin'] }
      },
      {
        path: '',
        redirectTo: 'messages',
        pathMatch: 'full'
      }
    ]
  }
];
