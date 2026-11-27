import { Routes } from '@angular/router';

export const routes: Routes = [
  {
    path: '',
    loadChildren: () => import('./features/greetings/greetings.routes').then((m) => m.GREETING_ROUTES),
  },
  { path: '**', redirectTo: '' },
];
